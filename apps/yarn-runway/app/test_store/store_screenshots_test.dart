// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate with:
//   flutter test test_store/store_screenshots_test.dart --update-goldens
// Output: apps/yarn-runway/store/screenshots/*.png (1080x1920) and
// apps/yarn-runway/store/feature-graphic.png (1024x500).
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
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';
import 'package:yarn_runway/app/strings.dart';
import 'package:yarn_runway/app/studio_app.dart';
import 'package:yarn_runway/app/theme.dart';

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

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(Key(key));
  await _reveal(tester, finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

/// Scrolls the first scrollable back to the top.
Future<void> _top(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// Back out until Projects (the only screen with a Settings button).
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

Future<void> _shot(WidgetTester tester, String name) async {
  FocusManager.instance.primaryFocus?.unfocus();
  // Let any "Saved" snackbar time out so it is not in the shot.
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
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    // Draw real elevation shadows for store art, restored at the end.
    debugDisableShadows = false;
    // Ads service is never initialised: no banner in any shot.
    final services = fakeStudioServices(firstSession: false);
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();

    // 1. One ball that makes it: the filled-in check, then its verdict.
    await _tap(tester, find.text(Strings.newCheck));
    await _enter(tester, 'field-name', 'Raglan sleeve');
    await _enter(tester, 'field-before', '50');
    await _enter(tester, 'field-after', '47.6');
    await _enter(tester, 'field-rows-needed', '14');
    await _enter(tester, 'field-rows-done', '62');
    await _top(tester);
    await _shot(tester, '02-runway-check');
    await _tap(tester, find.byKey(const Key('see-verdict')));
    await _shot(tester, '03-verdict-makes-it');
    await _home(tester);

    // 2. A ball that falls short, with the bind-off advice.
    await _tap(tester, find.text(Strings.newCheck));
    await _enter(tester, 'field-name', 'Harbour scarf');
    await _enter(tester, 'field-before', '50');
    await _enter(tester, 'field-after', '47.6');
    await _enter(tester, 'field-rows-needed', '20');
    await _enter(tester, 'field-rows-done', '30');
    await _tap(tester, find.byKey(const Key('see-verdict')));
    await _shot(tester, '04-verdict-short');
    await _home(tester);

    // 3. Stripes: two colours, each weighed around one stripe.
    await _tap(tester, find.text(Strings.newCheck));
    await _enter(tester, 'field-name', 'Striped blanket');
    await _tap(tester, find.text(Strings.modeStripes));
    await _enter(tester, 'field-c0-name', 'Mustard');
    await _enter(tester, 'field-c0-rows', '2');
    await _enter(tester, 'field-c0-before', '20');
    await _enter(tester, 'field-c0-after', '18');
    await _enter(tester, 'field-c1-name', 'Slate');
    await _enter(tester, 'field-c1-rows', '2');
    await _enter(tester, 'field-c1-before', '30');
    await _enter(tester, 'field-c1-after', '26');
    await _enter(tester, 'field-rows-needed', '22');
    await _tap(tester, find.byKey(const Key('see-verdict')));
    await _top(tester);
    expect(find.text(Strings.coloursTitle), findsOneWidget);
    await _shot(tester, '05-stripes');
    await _home(tester);

    // 4. Buy estimate from a weighed swatch.
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    await _enter(tester, 'buy-swatch-w', '10');
    await _enter(tester, 'buy-swatch-h', '10');
    await _enter(tester, 'buy-swatch-weight', '5');
    await _enter(tester, 'buy-p0-w', '50');
    await _enter(tester, 'buy-p0-h', '60');
    await _enter(tester, 'buy-p0-count', '2');
    await _top(tester);
    await _shot(tester, '06-buy-estimate');
    await _home(tester);

    // Projects with three saved checks and their verdict chips.
    await _shot(tester, '01-projects');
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
            color: AppTheme.charcoal,
            child: Container(
              color: AppTheme.charcoal,
              padding: const EdgeInsets.symmetric(horizontal: 64),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yarn Runway',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.bold,
                            fontSize: 68,
                            color: AppTheme.sunflower,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Weigh the ball, work a row,\nweigh again. Will it last?',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 34,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                            color: AppTheme.sky,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(56),
                    child: Image(image: icon, width: 320, height: 320),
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
