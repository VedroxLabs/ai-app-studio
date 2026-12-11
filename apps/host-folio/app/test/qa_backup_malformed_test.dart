import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/backup/backup_crypto.dart';

Uint8List _file(Object header) => Uint8List.fromList([
  ...utf8.encode(backupMagic),
  ...utf8.encode(jsonEncode(header)),
  10,
  ...List.filled(40, 1),
]);

void main() {
  final nonce = base64Encode(List.filled(12, 0));
  final salt = base64Encode(List.filled(16, 0));
  final cases = <String, Object>{
    'missing salt': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'cipher': 'aes-256-gcm',
      'nonce': nonce,
    },
    'bad salt base64': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'salt': '***',
      'cipher': 'aes-256-gcm',
      'nonce': nonce,
    },
    'short nonce': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'salt': salt,
      'cipher': 'aes-256-gcm',
      'nonce': base64Encode(List.filled(3, 0)),
    },
    'header is a list': ['x'],
  };
  for (final e in cases.entries) {
    test('QA: malformed backup (${e.key}) fails as BackupException', () async {
      await expectLater(
        decryptBackup(_file(e.value), 'passphrase'),
        throwsA(isA<BackupException>()),
      );
    });
  }
}
