// AC 13: name and identity [B1, B6].
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/app_config.dart';
import 'package:pinhole_bench/theme/nh_palette.dart';

import 'support/harness.dart';

void main() {
  test('launcher label and app name are "Needle Hour"', () {
    expect(AppConfig.appName, 'Needle Hour');
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="Needle Hour"'));
    expect(manifest.toLowerCase(), isNot(contains('label="pinhole')));
  });

  test('portrait lock in the manifest', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:screenOrientation="portrait"'));
    expect(
      File('lib/main.dart').readAsStringSync(),
      contains('DeviceOrientation.portraitUp'),
    );
  });

  test('registered palette', () {
    expect(NhPalette.paleSky, const Color(0xFFE3EEF7));
    expect(NhPalette.graphite, const Color(0xFF2E3440));
    expect(NhPalette.sunYellow, const Color(0xFFF4C430));
    final assets = File('../ASSETS.md').readAsStringSync();
    for (final hex in ['#E3EEF7', '#2E3440', '#F4C430']) {
      expect(assets, contains(hex));
    }
  });

  test('adaptive launcher icon from asset-art', () {
    final xml = File(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(xml, contains('@mipmap/ic_launcher_foreground'));
    expect(xml, contains('@mipmap/ic_launcher_background'));
    for (final d in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      for (final n in [
        'ic_launcher',
        'ic_launcher_foreground',
        'ic_launcher_background',
      ]) {
        expect(
          File('android/app/src/main/res/mipmap-$d/$n.png').existsSync(),
          isTrue,
          reason: '$d/$n',
        );
      }
    }
  });

  testWidgets('in-app title is "Needle Hour"; "Pinhole" never starts it', (
    tester,
  ) async {
    clearAssets();
    resetData(cameras: [camera40()]);
    await boot(tester, await readyServices());
    expect(find.text('Needle Hour'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Needle Hour');
    expect(app.title!.toLowerCase().startsWith('pinhole'), isFalse);
    final bg = Theme.of(tester.element(find.text('Needle Hour'))).colorScheme;
    expect(bg.primary, NhPalette.graphite);
    expect(bg.surface, NhPalette.paleSky);
  });
}
