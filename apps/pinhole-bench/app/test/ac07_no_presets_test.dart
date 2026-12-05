// AC 7: no presets, no camera [B4].
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';

import 'support/harness.dart';

/// Film brands and stock names that must never ship.
const brands = [
  'kodak', 'ilford', 'fuji', 'foma', 'agfa', 'rollei', 'kentmere', 'adox', //
  'lomography', 'cinestill', 'ektar', 'portra', 'tri-x', 'trix', 'hp5',
  'fp4', 'delta 100', 'delta 400', 'delta 3200', 'velvia', 'provia',
  'acros', 't-max', 'tmax', 'ektachrome', 'harman', 'bergger', 'polaroid',
  'ortho', 'pan f', 'xp2', 'superia', 'ultramax', 'gold 200', 'retropan',
];

Iterable<File> textFiles(String dir) =>
    Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => !f.path.endsWith('.png'));

void main() {
  setUp(clearAssets);

  testWidgets('Films is empty on first run', (tester) async {
    resetData();
    await boot(tester, await readyServices(firstSession: true));
    await back(tester); // Designer → Cameras
    await tester.tap(find.byTooltip(Strings.filmsTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('films-empty')), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });

  test('no film brand is bundled (string scan of lib/ and assets/)', () {
    for (final f in [...textFiles('lib'), ...textFiles('assets')]) {
      final text = f.readAsStringSync().toLowerCase();
      for (final b in brands) {
        expect(
          RegExp('\\b${RegExp.escape(b)}\\b').hasMatch(text),
          isFalse,
          reason: '"$b" in ${f.path}',
        );
      }
    }
  });

  test('no datasheet values: no reciprocity model is built from literals '
      'in app code, and assets hold only formats, drills and images', () {
    final literalModel = RegExp(
      r'(Reciprocity\.power\(\s*[0-9]|TablePoint\(\s*[0-9])',
    );
    for (final f in textFiles('lib')) {
      expect(
        literalModel.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
    final assets = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.path.replaceAll('\\', '/'))
        .toList();
    for (final a in assets) {
      expect(
        a == 'assets/drill_sizes.json' ||
            a == 'assets/formats.json' ||
            a.startsWith('assets/images/') ||
            a.startsWith('assets/icon/'),
        isTrue,
        reason: a,
      );
    }
  });

  test('manifests: app-added permissions are only those in spec Data; no '
      'camera, audio, location or exact alarm anywhere', () {
    final main = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final perms = RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(main)
        .map((m) => m.group(1))
        .toList();
    const allowed = {
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.RECEIVE_BOOT_COMPLETED',
      'android.permission.VIBRATE',
    };
    // App-added entries are exactly those in spec "Data".
    expect(perms.toSet(), allowed);
    for (final path in [
      'android/app/src/main/AndroidManifest.xml',
      'android/app/src/debug/AndroidManifest.xml',
      'android/app/src/profile/AndroidManifest.xml',
    ]) {
      final m = File(path).readAsStringSync();
      for (final bad in [
        'permission.CAMERA',
        'RECORD_AUDIO',
        'ACCESS_FINE_LOCATION',
        'ACCESS_COARSE_LOCATION',
        'ACCESS_BACKGROUND_LOCATION',
        'SCHEDULE_EXACT_ALARM',
        'USE_EXACT_ALARM',
        'WAKE_LOCK',
      ]) {
        expect(m, isNot(contains(bad)), reason: '$bad in $path');
      }
    }
  });

  test('pubspec pulls in no camera, location or notification plugin', () {
    final pub = File('pubspec.yaml').readAsStringSync();
    for (final p in [
      'camera',
      'geolocator',
      'location',
      'wakelock',
      'vibration',
      'permission_handler',
    ]) {
      expect(RegExp('^\\s+$p:', multiLine: true).hasMatch(pub), isFalse);
    }
  });
}
