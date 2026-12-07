/// Encrypted backup file (compliance-prebuild HF-5).
///
/// File layout: `HFBK1\n` + JSON header + `\n` + AES-256-GCM ciphertext with
/// its 16-byte tag. The key comes from the passphrase through
/// PBKDF2-HMAC-SHA256 with [backupIterations] iterations, run in an isolate
/// with progress. The passphrase is never stored. There is no plain export.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

const backupMagic = 'HFBK1\n';
const backupIterations = 600000;

/// Upper bound accepted when restoring, so a crafted header cannot pin the
/// progress dialog for hours.
const maxBackupIterations = 10000000;
const backupMimeType = 'application/octet-stream';
const backupExtension = 'hfbackup';

class BackupException implements Exception {
  const BackupException(this.reason);

  /// One of: wrongPassphrase, notABackup.
  final String reason;

  @override
  String toString() => 'BackupException($reason)';
}

/// PBKDF2-HMAC-SHA256, one 32-byte block, reporting progress (0..1).
Uint8List pbkdf2Sha256(
  List<int> password,
  List<int> salt,
  int iterations, {
  void Function(double)? onProgress,
}) {
  final mac = hash.Hmac(hash.sha256, password);
  var u = mac.convert([...salt, 0, 0, 0, 1]).bytes;
  final t = Uint8List.fromList(u);
  final step = max(1, iterations ~/ 50);
  for (var i = 1; i < iterations; i++) {
    u = mac.convert(u).bytes;
    for (var j = 0; j < 32; j++) {
      t[j] ^= u[j];
    }
    if (onProgress != null && i % step == 0) onProgress(i / iterations);
  }
  onProgress?.call(1);
  return t;
}

List<int> _random(int n) {
  final r = Random.secure();
  return List<int>.generate(n, (_) => r.nextInt(256));
}

Future<Uint8List> _encrypt(
  Uint8List plain,
  String passphrase,
  int iterations,
  void Function(double) onProgress,
) async {
  final salt = _random(16);
  final key = pbkdf2Sha256(
    utf8.encode(passphrase),
    salt,
    iterations,
    onProgress: (p) => onProgress(p * 0.95),
  );
  final aes = AesGcm.with256bits();
  final nonce = aes.newNonce();
  final header = jsonEncode({
    'kdf': 'pbkdf2-hmac-sha256',
    'iterations': iterations,
    'salt': base64Encode(salt),
    'cipher': 'aes-256-gcm',
    'nonce': base64Encode(nonce),
  });
  final box = await aes.encrypt(
    plain,
    secretKey: SecretKey(key),
    nonce: nonce,
    aad: utf8.encode(header),
  );
  onProgress(1);
  return Uint8List.fromList([
    ...utf8.encode(backupMagic),
    ...utf8.encode(header),
    10,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

Future<Uint8List> _decrypt(
  Uint8List file,
  String passphrase,
  void Function(double) onProgress,
) async {
  final magic = utf8.encode(backupMagic);
  if (file.length < magic.length + 20) {
    throw const BackupException('notABackup');
  }
  for (var i = 0; i < magic.length; i++) {
    if (file[i] != magic[i]) throw const BackupException('notABackup');
  }
  final nl = file.indexOf(10, magic.length);
  if (nl < 0) throw const BackupException('notABackup');
  final String headerText;
  final int iterations;
  final List<int> salt;
  final List<int> nonce;
  try {
    headerText = utf8.decode(file.sublist(magic.length, nl));
    final header = jsonDecode(headerText);
    if (header is! Map<String, dynamic>) throw const FormatException();
    final it = header['iterations'];
    final s = header['salt'];
    final n = header['nonce'];
    if (header['kdf'] != 'pbkdf2-hmac-sha256' ||
        header['cipher'] != 'aes-256-gcm' ||
        it is! int ||
        it < 1 ||
        it > maxBackupIterations ||
        s is! String ||
        n is! String) {
      throw const FormatException();
    }
    iterations = it;
    salt = base64Decode(s);
    nonce = base64Decode(n);
    if (salt.length != 16 || nonce.length != 12) {
      throw const FormatException();
    }
  } on Object {
    // Any malformed or foreign header (bad JSON, types, base64, sizes).
    throw const BackupException('notABackup');
  }
  final key = pbkdf2Sha256(
    utf8.encode(passphrase),
    salt,
    iterations,
    onProgress: (p) => onProgress(p * 0.95),
  );
  final body = file.sublist(nl + 1);
  if (body.length < 16) throw const BackupException('notABackup');
  final aes = AesGcm.with256bits();
  try {
    final plain = await aes.decrypt(
      SecretBox(
        body.sublist(0, body.length - 16),
        nonce: nonce,
        mac: Mac(body.sublist(body.length - 16)),
      ),
      secretKey: SecretKey(key),
      aad: utf8.encode(headerText),
    );
    onProgress(1);
    return Uint8List.fromList(plain);
  } on SecretBoxAuthenticationError {
    throw const BackupException('wrongPassphrase');
  }
}

/// Isolate entry: (send port, encrypt?, bytes, passphrase, iterations).
Future<void> _worker((SendPort, bool, Uint8List, String, int) msg) async {
  final (out, encrypt, bytes, passphrase, iterations) = msg;
  try {
    final result = encrypt
        ? await _encrypt(bytes, passphrase, iterations, out.send)
        : await _decrypt(bytes, passphrase, out.send);
    out.send(TransferableTypedData.fromList([result]));
  } on BackupException catch (e) {
    out.send(e.reason);
  } on Object {
    out.send('notABackup');
  }
}

/// Runs the work in a background isolate, forwarding progress.
Future<Uint8List> _inIsolate(
  bool encrypt,
  Uint8List bytes,
  String passphrase,
  int iterations,
  void Function(double)? onProgress,
) async {
  final port = ReceivePort();
  final done = Completer<Uint8List>();
  port.listen((message) {
    if (message is double) {
      onProgress?.call(message);
    } else if (message is TransferableTypedData) {
      done.complete(message.materialize().asUint8List());
    } else if (message is String) {
      done.completeError(BackupException(message));
    } else if (message is List) {
      done.completeError(StateError(message.join('\n')));
    }
  });
  await Isolate.spawn(_worker, (
    port.sendPort,
    encrypt,
    bytes,
    passphrase,
    iterations,
  ), onError: port.sendPort);
  try {
    return await done.future;
  } finally {
    port.close();
  }
}

/// Encrypts [plain] into a backup file in an isolate.
Future<Uint8List> encryptBackup(
  Uint8List plain,
  String passphrase, {
  int iterations = backupIterations,
  void Function(double)? onProgress,
}) => _inIsolate(true, plain, passphrase, iterations, onProgress);

/// Decrypts a backup file in an isolate. Throws [BackupException] with
/// `wrongPassphrase` or `notABackup`.
Future<Uint8List> decryptBackup(
  Uint8List file,
  String passphrase, {
  void Function(double)? onProgress,
}) => _inIsolate(false, file, passphrase, 0, onProgress);
