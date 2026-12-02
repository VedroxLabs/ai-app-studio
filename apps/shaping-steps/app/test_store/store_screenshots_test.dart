// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate with:
//   flutter test test_store/store_screenshots_test.dart --update-goldens
// Output: apps/shaping-steps/store/screenshots/*.png (1080x1920) and
// apps/shaping-steps/store/feature-graphic.png (1024x500).
//
// Real Roboto + Material Icons fonts are loaded from the Flutter SDK so the
// text renders as glyphs, not test boxes. Ads are never initialised, so no
// ad slot appears in the screenshots.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shaping_steps/app/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

const _shots = '../../store/screenshots';

String get _fontDir {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  return '$root/bin/cache/artifacts/material_fonts';
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$_fontDir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Back out until the Plans screen (the only one with a Settings button).
Future<void> _home(WidgetTester tester) async {
  for (
    var i = 0;
    i < 5 && find.byTooltip(Strings.settingsTitle).evaluate().isEmpty;
    i++
  ) {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }
}

/// Names the plan. Custom names also keep the default "60 → 48" names (whose
/// arrow glyph is missing from the SDK's Roboto) out of the shots.
Future<void> _name(WidgetTester tester, String name) async {
  await tester.enterText(
    find.widgetWithText(TextField, Strings.fieldName),
    name,
  );
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name) async {
  FocusManager.instance.primaryFocus?.unfocus();
  // Let any "Plan saved" snackbar time out so it is not in the shot.
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(StudioApp),
    matchesGoldenFile('$_shots/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await _loadFont('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Light.ttf',
    ]);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('phone screenshots', (tester) async {
    _phone(tester);
    // Touch devices show no keyboard focus rings.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    // flutter_test draws elevation shadows as solid black outlines by
    // default; draw real shadows for store art, restored at the end.
    debugDisableShadows = false;
    // Ads service is never initialised: no banner in any shot.
    final services = fakeStudioServices(firstSession: false);
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();

    // Over-rows example -> result.
    await _tap(tester, find.text(Strings.tryExample));
    await _name(tester, 'Sleeve decreases');
    await _shot(tester, '02-new-plan');
    await _tap(tester, find.text(Strings.calculate));
    await _shot(tester, '03-plan-result');

    // Work mode on the first shaping row (row 7).
    await _tap(tester, find.text(Strings.startWorking));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const Key('work-tap-area')));
      await tester.pumpAndSettle();
    }
    await _shot(tester, '04-work-mode');
    await _home(tester);

    // Second plan: even increases across one round (64 -> 72).
    await _tap(tester, find.text(Strings.newPlan));
    await _tap(tester, find.text(Strings.modeInRow));
    await tester.enterText(find.byKey(const Key('field-start')), '64');
    await tester.enterText(find.byKey(const Key('field-target')), '72');
    await _tap(tester, find.text(Strings.fabricRound));
    await _name(tester, 'Yoke increase round');
    await _tap(tester, find.text(Strings.calculate));
    await _shot(tester, '05-across-a-row');
    final save = find.text(Strings.savePlan);
    if (save.evaluate().isNotEmpty) await _tap(tester, save);
    await _home(tester);

    // Third plan: buttonholes.
    await _tap(tester, find.text(Strings.newPlan));
    await _tap(tester, find.text(Strings.modeButtonholes));
    await tester.enterText(find.byKey(const Key('field-band')), '100');
    await tester.enterText(find.byKey(const Key('field-holes')), '7');
    await tester.enterText(find.byKey(const Key('field-hole-sts')), '2');
    await _name(tester, 'Cardigan button band');
    await _tap(tester, find.text(Strings.calculate));
    await _shot(tester, '06-buttonholes');
    if (save.evaluate().isNotEmpty) await _tap(tester, save);
    await _home(tester);

    // Home with saved plans and progress.
    await _shot(tester, '01-plans');
    debugDisableShadows = true;
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final iconBytes = File('../store/icon-512.png').readAsBytesSync();
    final icon = MemoryImage(iconBytes);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Material(
            color: AppTheme.oatmeal,
            child: Container(
              color: AppTheme.oatmeal,
              padding: const EdgeInsets.symmetric(horizontal: 64),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(48),
                    child: Image(image: icon, width: 300, height: 300),
                  ),
                  const SizedBox(width: 56),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shaping Steps',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.bold,
                            fontSize: 64,
                            color: AppTheme.teal,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Increases and decreases,\nplanned row by row.',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 36,
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                            color: AppTheme.terracotta,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final element = tester.element(find.byType(Image));
      await precacheImage(icon, element);
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('../../store/feature-graphic.png'),
    );
  });
}
