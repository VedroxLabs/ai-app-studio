// QA gate (float-rule, attempt 3): the "Out of hints" bottom sheet.
//
// The sheet is the opt-in rewarded-ad prompt, so both "Not now"/"Close"
// and "Watch ad" must stay fully visible, with no overflow, at 1.0x and
// 1.3x text on 320 x 568 and 360 x 640 phones, with and without a 48 dp
// three-button navigation bar. Roboto (the Android system font) is loaded
// so text metrics match a device instead of the square test font.
import 'dart:io';

import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/app/strings.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

/// Finds the Flutter SDK's bundled Roboto, or fails loudly (never skips).
/// Tries FLUTTER_ROOT (set by `flutter test` and by subosito/flutter-action),
/// the SDK that owns the running flutter_tester
/// (`<root>/bin/cache/artifacts/engine/<platform>/flutter_tester`), and every
/// `flutter` on PATH.
String _fontsDir() {
  const rel = 'bin/cache/artifacts/material_fonts';
  final roots = <String>[];
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) roots.add(env);
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    roots.add(dir.path);
    dir = dir.parent;
  }
  final sep = Platform.isWindows ? ';' : ':';
  for (final p in (Platform.environment['PATH'] ?? '').split(sep)) {
    if (p.isEmpty) continue;
    if (File('$p/flutter').existsSync() ||
        File('$p/flutter.bat').existsSync()) {
      roots.add(Directory(p).parent.path);
    }
  }
  for (final root in roots) {
    if (File('$root/$rel/Roboto-Regular.ttf').existsSync()) {
      return '$root/$rel';
    }
  }
  throw StateError(
    'Roboto not found under any Flutter SDK. Tried:\n'
    '${roots.map((r) => '  $r/$rel').join('\n')}\n'
    'Run `flutter precache` or set FLUTTER_ROOT.',
  );
}

void main() {
  final catalog = loadCatalogFromDisk();

  setUpAll(() async {
    final loader = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold']) {
      final bytes = File('${_fontsDir()}/Roboto-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  for (final inset in [0.0, 48.0]) {
    for (final size in [const Size(320, 568), const Size(360, 640)]) {
      for (final scale in [1.0, 1.3]) {
        for (final offer in [false, true]) {
          testWidgets('sheet fits: $size x$scale nav=$inset offer=$offer', (
            tester,
          ) async {
            tester.view.physicalSize = size * 3;
            tester.view.devicePixelRatio = 3;
            tester.view.padding = FakeViewPadding(bottom: inset * 3);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            // ignore: invalid_use_of_visible_for_testing_member
            SharedPreferences.resetStatic();
            SharedPreferences.setMockInitialValues({
              'float_rule.hints': 0,
              'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
            });
            final ads = FakeAdsService();
            if (offer) await ads.initialize();
            final ctx = GameContext(
              services: StudioServices(
                consent: FakeConsentService(),
                ads: ads,
                analytics: RecordingAnalyticsService(),
                session: FakeSessionTracker(firstSession: false),
                privacyPolicyUrl: 'https://example.com/privacy',
              ),
              store: await ProgressStore.load(),
              catalog: catalog,
            );
            await tester.pumpWidget(
              MaterialApp(
                theme: ThemeData(fontFamily: 'Roboto'),
                home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
              ),
            );
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            await tester.tap(find.byKey(const Key('hint')));
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            expect(find.text(Strings.outOfHints), findsOneWidget);
            expect(tester.takeException(), isNull, reason: 'overflow');
            final visibleBottom = size.height - inset;
            final buttons = [
              find.byType(TextButton),
              if (offer) find.byKey(const Key('watch-ad')),
            ];
            for (final b in buttons) {
              final r = tester.getRect(b);
              expect(r.bottom, lessThanOrEqualTo(visibleBottom));
              expect(r.right, lessThanOrEqualTo(size.width));
            }
          });
        }
      }
    }
  }
}
