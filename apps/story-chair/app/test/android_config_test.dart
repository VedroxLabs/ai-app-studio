import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static checks of the Android project against compliance-prebuild SC-1,
/// SC-3, SC-7 and SC-9. The merged release manifest itself is inspected in
/// CI (app-ci release_inspect) and at the compliance gate.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final permission = RegExp(r'uses-permission\s+android:name="([^"]+)"');

  const forbidden = [
    'FOREGROUND_SERVICE',
    'WAKE_LOCK',
    'READ_MEDIA_AUDIO',
    'READ_EXTERNAL_STORAGE',
    'WRITE_EXTERNAL_STORAGE',
    'MANAGE_EXTERNAL_STORAGE',
    'MODIFY_AUDIO_SETTINGS',
    'BLUETOOTH',
    'READ_PHONE_STATE',
    'READ_CONTACTS',
    'CAMERA',
    'LOCATION',
    'SCHEDULE_EXACT_ALARM',
    'USE_EXACT_ALARM',
    'SYSTEM_ALERT_WINDOW',
    'VIBRATE',
  ];

  test(
    'app manifest declares exactly the three approved permissions [SC-1]',
    () {
      final declared = permission
          .allMatches(manifest)
          .map((m) => m.group(1)!.split('.').last)
          .toSet();
      expect(declared, {
        'RECORD_AUDIO',
        'POST_NOTIFICATIONS',
        'RECEIVE_BOOT_COMPLETED',
      });
    },
  );

  test('no plugin manifest merges a forbidden permission [SC-1]', () {
    final deps = File('.flutter-plugins-dependencies');
    if (!deps.existsSync()) return; // Created by `flutter pub get`.
    final plugins =
        ((jsonDecode(deps.readAsStringSync()) as Map)['plugins']
                as Map)['android']
            as List;
    for (final p in plugins.cast<Map>()) {
      final dir = Directory('${p['path']}android/src/main');
      final f = File('${dir.path}/AndroidManifest.xml');
      if (!f.existsSync()) continue;
      for (final m in permission.allMatches(f.readAsStringSync())) {
        final name = m.group(1)!;
        for (final bad in forbidden) {
          expect(name, isNot(contains(bad)), reason: '${p['name']}: $name');
        }
      }
    }
  });

  test(
    'no foreground service, exact alarm or service in the app [SC-3, SC-9]',
    () {
      expect(manifest, isNot(contains('<service')));
      expect(manifest, isNot(contains('foregroundServiceType')));
      final kotlin = Directory('android/app/src/main/kotlin')
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.readAsStringSync())
          .join('\n');
      expect(kotlin, contains('setInexactRepeating'));
      expect(kotlin, isNot(contains('setExact')));
      expect(kotlin, isNot(contains('setAlarmClock')));
      expect(kotlin, isNot(contains('WakeLock')));
    },
  );

  test('portrait only, boot receiver restores the reminder', () {
    expect(manifest, contains('android:screenOrientation="portrait"'));
    expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
  });

  test('recordings, cards and cache are excluded from cloud backup [SC-7]', () {
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    final cloud = rules.substring(
      rules.indexOf('<cloud-backup>'),
      rules.indexOf('</cloud-backup>'),
    );
    for (final path in ['recordings/', 'cards/', 'cache/']) {
      expect(cloud, contains('path="$path"'));
    }
    expect(rules, contains('<device-transfer>'));
    final legacy = File('android/app/src/main/res/xml/backup_rules.xml')
        .readAsStringSync();
    for (final path in ['recordings/', 'cards/', 'cache/']) {
      expect(legacy, contains('<exclude domain="'));
      expect(legacy, contains('path="$path"'));
    }
  });

  test('only Google Mobile Ads + UMP as third-party SDKs [SC-10]', () {
    final lock = File('pubspec.lock').readAsStringSync();
    for (final sdk in [
      'firebase',
      'sentry',
      'facebook',
      'appsflyer',
      'adjust',
      'mixpanel',
      'amplitude_flutter',
      'speech_to_text',
    ]) {
      expect(lock, isNot(contains(sdk)), reason: sdk);
    }
  });

  test('application ID is set in exactly one place', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final ids = RegExp(r'val studioApplicationId = "([a-z_.]+)"')
        .allMatches(gradle)
        .toList();
    expect(ids, hasLength(1));
    expect(ids.single.group(1), startsWith('com.vedroxlabs.'));
    expect(gradle, contains('applicationId = studioApplicationId'));
    expect(RegExp('applicationId = "').hasMatch(gradle), isFalse);
  });
}
