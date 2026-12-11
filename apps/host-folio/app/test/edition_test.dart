import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/app_config.dart';
import 'package:host_folio/features/data/folio_controller.dart';
import 'package:host_folio/features/edition/edition_code.dart';

import 'support.dart';

/// Every key here is generated at test time and thrown away.
void main() {
  late EditionSigner signer;
  late EditionVerifier verifier;
  late EditionPublicKey publicKey;

  setUp(() async {
    final (s, _) = await EditionSigner.generate();
    signer = s;
    publicKey = await s.publicKey(isTest: true);
    verifier = EditionVerifier(publicKey);
  });

  Future<String> rawSigned(EditionType t, int n, int gi) async {
    // Bypasses the range check, to prove the verifier checks too.
    final header = encodeHeader(t, n, gi);
    final seed = List<int>.generate(32, (i) => i);
    final kp = await Ed25519().newKeyPairFromSeed(seed);
    final s2 = EditionSigner(kp);
    final pk = await s2.publicKey(isTest: true);
    final sig = await Ed25519().sign(signedMessage(header), keyPair: kp);
    verifier = EditionVerifier(pk);
    return '$codePrefix${base64Url.encode([...header, ...sig.bytes]).replaceAll('=', '')}';
  }

  test('valid Founding, Guest and Review codes give the right seal', () async {
    final issuer = EditionIssuer(signer, []);
    final bundle = await issuer.issueFounding(47, '2026-12-07');
    final holding = (await verifier.verifyEntry(bundle))!;
    expect(holding.sealText, 'Founding Table · No. 047 of 300');
    expect(holding.guestCodes.map((g) => g.guestIndex), [1, 2]);

    final guest = (await verifier.verifyEntry(bundle.split(' ')[1]))!;
    expect(guest.sealText, 'Guest of No. 047 · Founding Table');
    expect(guest.guestCodes, isEmpty);

    final review = (await verifier.verifyEntry(
      await issuer.issueReview('2026-12-07'),
    ))!;
    expect(review.sealText, 'Founding Table · Review copy');
    expect(review.sealText, isNot(contains('No.')));
  });

  test(
    'tampered, wrong-key, garbage and out-of-range codes are rejected',
    () async {
      final code = await signer.sign(EditionType.founding, 12, 0);
      expect(await verifier.verify(code), isNotNull);

      // Flip one payload byte (number 12 -> 13).
      final raw = base64Url.decode(code.substring(4).padRight(92, '='));
      raw[3] ^= 1;
      final tampered =
          '$codePrefix${base64Url.encode(raw).replaceAll('=', '')}';
      expect(await verifier.verify(tampered), isNull);
      // Flip a signature byte.
      final raw2 = base64Url.decode(code.substring(4).padRight(92, '='));
      raw2[40] ^= 0x80;
      expect(
        await verifier.verify(
          '$codePrefix${base64Url.encode(raw2).replaceAll('=', '')}',
        ),
        isNull,
      );
      // Truncated / garbage.
      expect(await verifier.verify(code.substring(0, code.length - 4)), isNull);
      expect(await verifier.verify('HF1.!!!'), isNull);
      expect(await verifier.verify('hello'), isNull);

      // Signed with another key.
      final (other, _) = await EditionSigner.generate();
      expect(
        await verifier.verify(await other.sign(EditionType.founding, 12, 0)),
        isNull,
      );

      // Validly signed but out of range: 0, 301, guest index 3, review 6.
      for (final (t, n, gi) in [
        (EditionType.founding, 0, 0),
        (EditionType.founding, 301, 0),
        (EditionType.guest, 5, 3),
        (EditionType.guest, 5, 0),
        (EditionType.review, 6, 0),
      ]) {
        final c = await rawSigned(t, n, gi);
        expect(await verifier.verify(c), isNull, reason: '$t $n $gi');
      }
      // Control: the same path with an in-range triple verifies.
      expect(
        await verifier.verify(await rawSigned(EditionType.founding, 300, 0)),
        isNotNull,
      );
    },
  );

  test('bundle rules: mismatched guest codes are rejected', () async {
    final issuer = EditionIssuer(signer, []);
    final a = (await issuer.issueFounding(1, 'd')).split(' ');
    final b = (await issuer.issueFounding(2, 'd')).split(' ');
    expect(await verifier.verifyEntry('${a[0]} ${b[1]}'), isNull);
    expect(await verifier.verifyEntry('${a[0]} ${b[0]}'), isNull);
    expect(await verifier.verifyEntry('${a[1]} ${a[2]}'), isNull);
    expect(
      await verifier.verifyEntry('text around ${a[0]}\n${a[1]}\n${a[2]} ok'),
      isNotNull,
    );
  });

  test(
    'issuer caps: refuses 0, 301, reuse, a 3rd Guest code, a 6th Review',
    () async {
      final issuer = EditionIssuer(signer, []);
      expect(() => issuer.issueFounding(0, 'd'), throwsRangeError);
      expect(() => issuer.issueFounding(301, 'd'), throwsRangeError);
      await issuer.issueFounding(300, 'd', guests: 1);
      expect(() => issuer.issueFounding(300, 'd'), throwsStateError);
      await issuer.issueGuest(300, 'd'); // the 2nd
      expect(() => issuer.issueGuest(300, 'd'), throwsStateError); // 3rd
      expect(() => issuer.issueGuest(5, 'd'), throwsStateError); // not issued
      for (var i = 0; i < reviewCap; i++) {
        await issuer.issueReview('d');
      }
      expect(() => issuer.issueReview('d'), throwsStateError);
      expect(() => signer.sign(EditionType.founding, 301, 0), throwsRangeError);
      // Log holds numbers and dates only.
      for (final e in issuer.log) {
        expect(
          e.toCsv(),
          matches(RegExp(r'^d,(founding|guest|review),\d+,\d$')),
        );
      }
      // A reloaded log keeps refusing reuse.
      final reloaded = EditionIssuer(
        signer,
        issuer.log.map((e) => IssuanceEntry.parse(e.toCsv())!).toList(),
      );
      expect(() => reloaded.issueFounding(300, 'd'), throwsStateError);
    },
  );

  test('release key policy: missing, test, listed and real keys', () async {
    expect(releaseKeyProblem('', {}), contains('not set'));
    expect(releaseKeyProblem('nonsense', {}), contains('malformed'));
    expect(releaseKeyProblem(publicKey.defineValue, {}), contains('test key'));
    final real = EditionPublicKey(publicKey.bytes, isTest: false);
    expect(releaseKeyProblem(real.defineValue, {}), isNull);
    expect(
      releaseKeyProblem(real.defineValue, {real.fingerprint}),
      contains('listed'),
    );
    // Test keys never activate in a release build; no key = codes inactive.
    expect(
      AppConfig.editionKey(define: publicKey.defineValue, releaseMode: true),
      isNull,
    );
    expect(
      AppConfig.editionKey(define: publicKey.defineValue, releaseMode: false),
      isNotNull,
    );
    expect(AppConfig.editionKey(define: '', releaseMode: false), isNull);
    expect(
      AppConfig.editionPublicKeyDefine,
      isEmpty,
    ); // tests build without a key
  });

  test('controller stores a bundle and offers both Guest codes', () async {
    final c = await newController(verifier: verifier);
    final bundle = await EditionIssuer(signer, []).issueFounding(47, 'd');
    expect(await c.enterCode('HF1.bogus'), isFalse);
    expect(c.edition, isNull);
    expect(await c.enterCode(bundle), isTrue);
    expect(c.edition!.guestCodes, hasLength(2));
    // Survives a reload from the database.
    final c2 = FolioController(store: c.store, verifier: verifier);
    await c2.load();
    expect(c2.edition!.sealText, 'Founding Table · No. 047 of 300');
    // A build without a key never accepts codes.
    final keyless = await newController();
    expect(await keyless.enterCode(bundle), isFalse);
  });

  test('no private key or key file in the app', () {
    final bad = RegExp(r'\.(hfkey|pem|p12|jks|keystore)$');
    for (final e in Directory('.').listSync(recursive: true)) {
      if (e.path.contains('.dart_tool') || e.path.contains('/build/')) continue;
      expect(bad.hasMatch(e.path), isFalse, reason: e.path);
    }
    final pubspecEtc = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>();
    for (final f in pubspecEtc) {
      expect(f.readAsStringSync().contains('"seed"'), isFalse, reason: f.path);
    }
  });

  test('testKeyFingerprints mirrors tool/edition_test_keys.txt (QA N1)', () {
    final listed = File('tool/edition_test_keys.txt')
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('#'))
        .toSet();
    expect(AppConfig.testKeyFingerprints, listed);
  });

  test('release mode rejects test keys and listed fingerprints', () async {
    final (s, _) = await EditionSigner.generate();
    final real = await s.publicKey(isTest: false);
    final test = await s.publicKey(isTest: true);
    final realDefine = real.defineValue;
    // Debug accepts a test key; release does not, even if unlisted.
    expect(
      AppConfig.editionKey(define: test.defineValue, releaseMode: false),
      isNotNull,
    );
    expect(
      AppConfig.editionKey(define: test.defineValue, releaseMode: true),
      isNull,
    );
    // A real-prefixed key is accepted in release unless its fingerprint is
    // listed.
    expect(
      AppConfig.editionKey(define: realDefine, releaseMode: true),
      isNotNull,
    );
    expect(
      AppConfig.editionKey(
        define: realDefine,
        releaseMode: true,
        testFingerprints: {real.fingerprint},
      ),
      isNull,
    );
    expect(releaseKeyProblem(realDefine, {real.fingerprint}), isNotNull);
    expect(releaseKeyProblem(realDefine, {}), isNull);
  });
}
