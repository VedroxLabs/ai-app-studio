import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _literals(String path) =>
    RegExp(r"'((?:[^'\\]|\\.)*)'")
        .allMatches(File(path).readAsStringSync())
        .map((m) => m.group(1)!)
        .join()
        .toLowerCase();

void main() {
  test('pubspec.lock: no ads, IAP, Firebase or consent SDK (HF-1)', () {
    final lock = File('pubspec.lock').readAsStringSync();
    for (final name in [
      'google_mobile_ads',
      'user_messaging_platform',
      'in_app_purchase',
      'firebase_core',
      'firebase_analytics',
      'firebase_crashlytics',
      'studio_core',
      'google_fonts',
      'webview_flutter',
    ]) {
      expect(
        RegExp('^  $name:', multiLine: true).hasMatch(lock),
        isFalse,
        reason: name,
      );
    }
  });

  test(
    'main manifest strips network permissions and excludes cloud backup',
    () {
      final m = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      for (final p in ['INTERNET', 'ACCESS_NETWORK_STATE', 'AD_ID']) {
        expect(
          RegExp('$p" tools:node="remove"').hasMatch(m),
          isTrue,
          reason: p,
        );
      }
      expect(
        RegExp(r'<uses-permission(?![^>]*tools:node="remove")').hasMatch(m),
        isFalse,
      );
      expect(
        m,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
      expect(m, contains('android:fullBackupContent="@xml/backup_rules"'));
      final rules = File(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      ).readAsStringSync();
      expect(rules, contains('<cloud-backup>'));
      expect(rules, contains('<exclude domain="database" path="." />'));
      final legacy = File('android/app/src/main/res/xml/backup_rules.xml')
          .readAsStringSync();
      expect(legacy, contains('<exclude domain="database" path="." />'));
    },
  );

  test('no scope creep, getting-a-code, counter or group wording (U3, HF-6, HF-8, HF-10)', () {
    final s = _literals('lib/app/strings.dart');
    for (final w in [
      'invitation',
      'invite',
      'rsvp',
      'to-do',
      'todo',
      'budget',
      'vendor',
      'recipe',
      'shopping',
      'pairing',
      'wine',
      'cocktail',
      'buy',
      'bought',
      'purchase',
      'request',
      'waitlist',
      'claimed',
      'members',
      'club',
      'exclusive club',
      'premium',
      'price',
      'allerg',
      'medical',
      'safe',
    ]) {
      expect(s.contains(w), isFalse, reason: w);
    }
    expect(RegExp(r'\bleft\b').hasMatch(s), isFalse);
    expect(
      s,
      contains(
        'host folio is complete without a code. codes add a decorative seal to your cards.',
      ),
    );
    expect(s, contains('e.g. not fond of coriander, prefers tea after dinner'));
  });

  test('guest data has only the allowed fields (HF-3)', () {
    final models = File('lib/features/data/models.dart').readAsStringSync();
    final guest = models.substring(
      models.indexOf('class Guest'),
      models.indexOf('class Dish'),
    );
    final fields = RegExp(r'final (?:[\w<>?]+) (\w+);')
        .allMatches(guest)
        .map((m) => m.group(1))
        .toSet();
    expect(fields, {'id', 'name', 'likes', 'avoids', 'notes', 'sample'});
    final all = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .expand((f) => f.readAsLinesSync())
        .where((l) => !l.trim().startsWith('//'))
        .join('\n')
        .toLowerCase();
    for (final w in [
      'contacts',
      'image_picker',
      'camera',
      'birthday',
      'phone_number',
      'phonenumber',
      'email',
      'address',
    ]) {
      expect(all.contains(w), isFalse, reason: w);
    }
  });

  test('analytics stays local: no network code in lib', () {
    final all = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.readAsStringSync())
        .join();
    for (final w in ['dart:io\'', 'package:http/', 'HttpClient', 'Socket']) {
      expect(all.contains(w), isFalse, reason: w);
    }
  });
}
