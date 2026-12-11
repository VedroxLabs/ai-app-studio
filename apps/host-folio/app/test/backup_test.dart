import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/backup/backup_crypto.dart';

import 'support.dart';

void main() {
  test('PBKDF2 matches the cryptography package', () async {
    final mine = pbkdf2Sha256(utf8.encode('pass'), List.filled(16, 7), 1000);
    final ref = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 1000,
      bits: 256,
    ).deriveKeyFromPassword(password: 'pass', nonce: List.filled(16, 7));
    expect(mine, await ref.extractBytes());
    expect(backupIterations, greaterThanOrEqualTo(600000));
  });

  test(
    'encrypted round trip restores everything; wrong passphrase fails cleanly',
    () async {
      final c = await sampleController();
      await c.setTheme('dark');
      final payload = c.backupPayload();
      final progress = <double>[];
      final file = await encryptBackup(
        payload,
        'correct horse',
        iterations: 2000,
        onProgress: progress.add,
      );
      expect(progress, isNotEmpty);
      expect(progress.last, 1.0);
      // No plaintext inside the file.
      expect(
        utf8.decode(file, allowMalformed: true).contains('Priya'),
        isFalse,
      );
      expect(utf8.decode(file.sublist(0, 6)), 'HFBK1\n');

      await expectLater(
        decryptBackup(file, 'wrong horse'),
        throwsA(
          isA<BackupException>().having(
            (e) => e.reason,
            'reason',
            'wrongPassphrase',
          ),
        ),
      );
      await expectLater(
        decryptBackup(
          Uint8List.fromList(utf8.encode('not a backup at all, really')),
          'x',
        ),
        throwsA(
          isA<BackupException>().having(
            (e) => e.reason,
            'reason',
            'notABackup',
          ),
        ),
      );
      // Tampered ciphertext is rejected too.
      final bad = Uint8List.fromList(file)..[file.length - 20] ^= 1;
      await expectLater(
        decryptBackup(bad, 'correct horse'),
        throwsA(isA<BackupException>()),
      );

      final plain = await decryptBackup(file, 'correct horse');
      final fresh = await newController();
      await fresh.restorePayload(plain);
      expect(fresh.folio.guests.length, 6);
      expect(fresh.folio.dinners.length, 3);
      expect(fresh.folio.dishes.length, c.folio.dishes.length);
      expect(fresh.themeMode, 'dark');
      expect(fresh.initials, 'EV');
      expect(
        (await fresh.store.rowCounts())['menu_dishes'],
        (await c.store.rowCounts())['menu_dishes'],
      );
    },
  );
}
