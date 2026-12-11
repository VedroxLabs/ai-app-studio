/// Edition codes (spec "Edition codes", U4, U5, HF-6 to HF-8).
///
/// Format: `HF1.` + base64url (no padding) of
///   version (1 B) | type (1 B) | number (2 B, big endian) | guest index (1 B)
///   | Ed25519 signature (64 B) over [signingDomain] + the first 5 bytes.
///
/// The payload carries no personal data (HF-7). The app embeds only the
/// public key and verifies offline. Pure Dart: shared with
/// `tool/edition_tool.dart`, so it must not import Flutter.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

const codePrefix = 'HF1.';
const codeVersion = 1;
const signingDomain = 'HostFolio/edition/v1';

/// Founding run is capped at 300 numbers; each carries 2 Guest codes.
const foundingCap = 300;
const guestCodesPerFounding = 2;

/// Review codes for store reviewers: separate, unnumbered on the seal.
const reviewCap = 5;

/// Public key strings passed with `--dart-define=EDITION_PUBLIC_KEY=`.
/// Real keys use [realKeyPrefix]; throwaway keys made with
/// `edition_tool.dart keygen --test` use [testKeyPrefix].
const realKeyPrefix = 'hfpk1.';
const testKeyPrefix = 'hfpk1test.';

enum EditionType {
  founding(1),
  guest(2),
  review(3);

  const EditionType(this.wire);

  final int wire;

  static EditionType? fromWire(int v) {
    for (final t in values) {
      if (t.wire == v) return t;
    }
    return null;
  }
}

class EditionCode {
  const EditionCode({
    required this.type,
    required this.number,
    required this.guestIndex,
    required this.text,
  });

  final EditionType type;

  /// Founding number 1-300 (Founding and Guest); review serial 1-5.
  final int number;

  /// 0 for Founding and Review; 1 or 2 for Guest codes.
  final int guestIndex;

  /// The code as entered.
  final String text;

  /// Three-digit number as printed on seals ("047").
  String get paddedNumber => number.toString().padLeft(3, '0');
}

/// Bytes that are signed for a code.
Uint8List signedMessage(Uint8List header) =>
    Uint8List.fromList([...utf8.encode(signingDomain), ...header]);

Uint8List encodeHeader(EditionType type, int number, int guestIndex) =>
    Uint8List.fromList([
      codeVersion,
      type.wire,
      (number >> 8) & 0xff,
      number & 0xff,
      guestIndex,
    ]);

/// Whether the (type, number, guest index) triple is inside the caps.
bool inRange(EditionType type, int number, int guestIndex) => switch (type) {
  EditionType.founding =>
    number >= 1 && number <= foundingCap && guestIndex == 0,
  EditionType.guest =>
    number >= 1 &&
        number <= foundingCap &&
        guestIndex >= 1 &&
        guestIndex <= guestCodesPerFounding,
  EditionType.review => number >= 1 && number <= reviewCap && guestIndex == 0,
};

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Uint8List? _unb64(String s) {
  try {
    final padded = s.padRight((s.length + 3) ~/ 4 * 4, '=');
    return base64Url.decode(padded);
  } on FormatException {
    return null;
  }
}

/// The parsed public key of a build.
class EditionPublicKey {
  const EditionPublicKey(this.bytes, {required this.isTest});

  final Uint8List bytes;
  final bool isTest;

  /// SHA-256 of the raw key, hex. Listed in `tool/edition_test_keys.txt` for
  /// test keys so a release build refuses them.
  String get fingerprint => hash.sha256.convert(bytes).toString();

  String get defineValue =>
      '${isTest ? testKeyPrefix : realKeyPrefix}'
      '${_b64(bytes)}';

  /// Parses a `--dart-define` value. Null when empty or malformed.
  static EditionPublicKey? parse(String value) {
    final v = value.trim();
    final isTest = v.startsWith(testKeyPrefix);
    final prefix = isTest ? testKeyPrefix : realKeyPrefix;
    if (!v.startsWith(prefix)) return null;
    final bytes = _unb64(v.substring(prefix.length));
    if (bytes == null || bytes.length != 32) return null;
    return EditionPublicKey(bytes, isTest: isTest);
  }
}

/// Why a key must not ship in a release build, or null when it may.
String? releaseKeyProblem(String defineValue, Set<String> testFingerprints) {
  if (defineValue.trim().isEmpty) {
    return 'EDITION_PUBLIC_KEY is not set (Founder item F-19).';
  }
  final key = EditionPublicKey.parse(defineValue);
  if (key == null) return 'EDITION_PUBLIC_KEY is malformed.';
  if (key.isTest) return 'EDITION_PUBLIC_KEY is a test key.';
  if (testFingerprints.contains(key.fingerprint)) {
    return 'EDITION_PUBLIC_KEY matches a listed test-key fingerprint.';
  }
  return null;
}

/// Offline verifier. Holds only the public key.
class EditionVerifier {
  EditionVerifier(this.publicKey);

  final EditionPublicKey publicKey;
  static final _ed = Ed25519();

  /// The verified code, or null when invalid, tampered, signed with another
  /// key or out of range.
  Future<EditionCode?> verify(String input) async {
    final text = input.trim();
    if (!text.startsWith(codePrefix)) return null;
    final raw = _unb64(text.substring(codePrefix.length));
    if (raw == null || raw.length != 5 + 64) return null;
    final header = Uint8List.sublistView(raw, 0, 5);
    if (header[0] != codeVersion) return null;
    final type = EditionType.fromWire(header[1]);
    if (type == null) return null;
    final number = (header[2] << 8) | header[3];
    final guestIndex = header[4];
    if (!inRange(type, number, guestIndex)) return null;
    final ok = await _ed.verify(
      signedMessage(header),
      signature: Signature(
        Uint8List.sublistView(raw, 5),
        publicKey: SimplePublicKey(publicKey.bytes, type: KeyPairType.ed25519),
      ),
    );
    if (!ok) return null;
    return EditionCode(
      type: type,
      number: number,
      guestIndex: guestIndex,
      text: text,
    );
  }

  /// Verifies a pasted string with one or more codes. A Founding bundle is
  /// the Founding code plus its two Guest codes. Returns null when any code
  /// is invalid or the codes do not belong together.
  Future<EditionHolding?> verifyEntry(String input) async {
    final tokens = RegExp(r'HF1\.[A-Za-z0-9_\-]+')
        .allMatches(input)
        .map((m) => m.group(0)!)
        .toSet()
        .toList();
    if (tokens.isEmpty) return null;
    final codes = <EditionCode>[];
    for (final t in tokens) {
      final c = await verify(t);
      if (c == null) return null;
      codes.add(c);
    }
    final founding = codes.where((c) => c.type == EditionType.founding);
    if (founding.length > 1) return null;
    if (founding.length == 1) {
      final f = founding.single;
      final guests = codes.where((c) => c != f).toList();
      for (final g in guests) {
        if (g.type != EditionType.guest || g.number != f.number) return null;
      }
      if (guests.map((g) => g.guestIndex).toSet().length != guests.length) {
        return null;
      }
      guests.sort((a, b) => a.guestIndex.compareTo(b.guestIndex));
      return EditionHolding(owned: f, guestCodes: guests);
    }
    if (codes.length != 1) return null;
    return EditionHolding(owned: codes.single, guestCodes: const []);
  }
}

/// What this phone holds: its own code plus, for a Founding owner, the Guest
/// codes to pass on.
class EditionHolding {
  const EditionHolding({required this.owned, required this.guestCodes});

  final EditionCode owned;
  final List<EditionCode> guestCodes;

  /// Seal text (spec): also used as the TalkBack label.
  String get sealText => switch (owned.type) {
    EditionType.founding =>
      'Founding Table · No. ${owned.paddedNumber} of $foundingCap',
    EditionType.guest => 'Guest of No. ${owned.paddedNumber} · Founding Table',
    EditionType.review => 'Founding Table · Review copy',
  };

  /// Founding-only layouts open for every verified code.
  bool get unlocksFoundingLayouts => true;
}

/// Signs codes. Used only by `tool/edition_tool.dart` and tests; the app
/// never holds a private key.
class EditionSigner {
  EditionSigner(this._keyPair);

  final SimpleKeyPair _keyPair;
  static final _ed = Ed25519();

  static Future<EditionSigner> fromSeed(List<int> seed) async =>
      EditionSigner(await _ed.newKeyPairFromSeed(seed));

  static Future<(EditionSigner, List<int>)> generate() async {
    final kp = await _ed.newKeyPair();
    final seed = await kp.extractPrivateKeyBytes();
    return (EditionSigner(kp), seed);
  }

  Future<EditionPublicKey> publicKey({required bool isTest}) async {
    final pk = await _keyPair.extractPublicKey();
    return EditionPublicKey(Uint8List.fromList(pk.bytes), isTest: isTest);
  }

  /// Signs a code. Refuses anything outside the caps. Callers enforce
  /// uniqueness with an issuance log.
  Future<String> sign(EditionType type, int number, int guestIndex) async {
    if (!inRange(type, number, guestIndex)) {
      throw RangeError(
        'Refused: ${type.name} number $number guest index $guestIndex is '
        'outside the allowed range.',
      );
    }
    final header = encodeHeader(type, number, guestIndex);
    final sig = await _ed.sign(signedMessage(header), keyPair: _keyPair);
    return '$codePrefix${_b64([...header, ...sig.bytes])}';
  }
}

/// One line of the issuance log: numbers and dates only, never recipients.
class IssuanceEntry {
  const IssuanceEntry(this.date, this.type, this.number, this.guestIndex);

  final String date;
  final EditionType type;
  final int number;
  final int guestIndex;

  String toCsv() => '$date,${type.name},$number,$guestIndex';

  static IssuanceEntry? parse(String line) {
    final p = line.trim().split(',');
    if (p.length != 4) return null;
    final type = EditionType.values.where((t) => t.name == p[1]);
    if (type.isEmpty) return null;
    final number = int.tryParse(p[2]);
    final gi = int.tryParse(p[3]);
    if (number == null || gi == null) return null;
    return IssuanceEntry(p[0], type.single, number, gi);
  }
}

/// Issuance rules on top of [EditionSigner]: caps, no reuse, at most two
/// Guest codes per Founding number, at most [reviewCap] Review codes.
class EditionIssuer {
  EditionIssuer(this.signer, List<IssuanceEntry> log) : log = [...log];

  final EditionSigner signer;
  final List<IssuanceEntry> log;

  bool _issued(EditionType t, int n, int gi) =>
      log.any((e) => e.type == t && e.number == n && e.guestIndex == gi);

  /// A Founding code plus [guests] Guest codes (default both), as one bundle
  /// string separated by spaces.
  Future<String> issueFounding(
    int number,
    String date, {
    int guests = 2,
  }) async {
    if (number < 1 || number > foundingCap) {
      throw RangeError('Refused: Founding numbers run 1-$foundingCap.');
    }
    if (_issued(EditionType.founding, number, 0)) {
      throw StateError('Refused: Founding No. $number was already issued.');
    }
    if (guests < 0 || guests > guestCodesPerFounding) {
      throw RangeError('Refused: at most $guestCodesPerFounding Guest codes.');
    }
    final codes = [await signer.sign(EditionType.founding, number, 0)];
    log.add(IssuanceEntry(date, EditionType.founding, number, 0));
    for (var i = 1; i <= guests; i++) {
      codes.add(await signer.sign(EditionType.guest, number, i));
      log.add(IssuanceEntry(date, EditionType.guest, number, i));
    }
    return codes.join(' ');
  }

  /// The next Guest code for a Founding number. Refuses a third.
  Future<String> issueGuest(int number, String date) async {
    if (number < 1 || number > foundingCap) {
      throw RangeError('Refused: Founding numbers run 1-$foundingCap.');
    }
    if (!_issued(EditionType.founding, number, 0)) {
      throw StateError('Refused: Founding No. $number has not been issued.');
    }
    for (var i = 1; i <= guestCodesPerFounding; i++) {
      if (!_issued(EditionType.guest, number, i)) {
        final code = await signer.sign(EditionType.guest, number, i);
        log.add(IssuanceEntry(date, EditionType.guest, number, i));
        return code;
      }
    }
    throw StateError(
      'Refused: No. $number already has $guestCodesPerFounding Guest codes.',
    );
  }

  /// The next Review code. Refuses more than [reviewCap].
  Future<String> issueReview(String date) async {
    for (var n = 1; n <= reviewCap; n++) {
      if (!_issued(EditionType.review, n, 0)) {
        final code = await signer.sign(EditionType.review, n, 0);
        log.add(IssuanceEntry(date, EditionType.review, n, 0));
        return code;
      }
    }
    throw StateError('Refused: all $reviewCap Review codes were issued.');
  }
}
