// Compliance C24 (accidental clicks): banners keep their distance from
// tappable controls. Measured on a small phone (360 x 640 dp) at 1.0x and
// 1.3x text. In tests the BannerSlot renders empty, so the "banner-area"
// key marks the top of the area where the real banner appears (a divider
// sits at that top edge).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shaping_steps/features/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

final bannerArea = find.byKey(const Key('banner-area'));

/// In a sliver list a zero-height item (the empty test banner) counts as
/// offstage, so look it up on the current route without that filter.
final resultBannerArea = find.byKey(
  const Key('result-banner-area'),
  skipOffstage: false,
);

Finder buttonWithText(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Future<void> pumpApp(
  WidgetTester tester, {
  required double textScale,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  final services = fakeStudioServices();
  await services.ads.initialize();
  await tester.pumpWidget(StudioApp(services: services));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final savedPlan = {
  'shaping_steps.plans': jsonEncode([
    {'id': '1', 'name': 'Sleeve', 'spec': examplePlan.toJson(), 'step': 0},
  ]),
};

void main() {
  for (final scale in [1.0, 1.3]) {
    group('text ${scale}x', () {
      testWidgets('Home: FAB is >= 32 dp above the banner', (tester) async {
        await pumpApp(tester, textScale: scale, prefs: savedPlan);
        final fab = tester.getRect(find.byType(FloatingActionButton));
        final banner = tester.getRect(bannerArea);
        expect(banner.top - fab.bottom, greaterThanOrEqualTo(32));
      });

      testWidgets('Home empty state: New plan is >= 32 dp above the banner', (
        tester,
      ) async {
        await pumpApp(tester, textScale: scale);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        final button = tester.getRect(buttonWithText(Strings.newPlan));
        final banner = tester.getRect(bannerArea);
        expect(banner.top - button.bottom, greaterThanOrEqualTo(32));
      });

      testWidgets('New plan: Make plan is >= 32 dp above the banner', (
        tester,
      ) async {
        await pumpApp(tester, textScale: scale);
        await tap(tester, find.text(Strings.tryExample));
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        final button = tester.getRect(buttonWithText(Strings.calculate));
        final banner = tester.getRect(bannerArea);
        expect(banner.top - button.bottom, greaterThanOrEqualTo(32));
      });

      testWidgets('Plan result: banner scrolls with content, not in the '
          'button bar, >= 24 dp from neighbours', (tester) async {
        await pumpApp(tester, textScale: scale);
        await tap(tester, find.text(Strings.tryExample));
        await tap(tester, find.text(Strings.calculate));

        final actions = find.byKey(const Key('result-actions'));
        // The banner scrolls, so it can reach the bottom edge of the list.
        // Even there it is >= 24 dp from the pinned Save / Start working
        // buttons.
        final list = tester.getRect(find.byType(ListView));
        expect(
          tester.getRect(actions).top - list.bottom,
          greaterThanOrEqualTo(24),
        );
        // Bring the banner and the heading below it into view.
        await tester.scrollUntilVisible(
          find.text(Strings.stepsHeading),
          100,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        // Not inside the pinned, tappable action bar.
        expect(
          find.descendant(of: actions, matching: find.byType(BannerSlot)),
          findsNothing,
        );
        expect(resultBannerArea, findsOneWidget);

        final check = tester.getRect(
          find.ancestor(
            of: find.byKey(const Key('plan-check'), skipOffstage: false),
            matching: find.byType(Card, skipOffstage: false),
          ),
        );
        final banner = tester.getRect(resultBannerArea);
        final heading = tester.getRect(
          find.text(Strings.stepsHeading, skipOffstage: false),
        );
        expect(banner.top - check.bottom, greaterThanOrEqualTo(24));
        expect(heading.top - banner.bottom, greaterThanOrEqualTo(24));
        // A divider sits between the Stitch check card and the banner.
        final dividerRects = [
          for (final e in find.byType(Divider, skipOffstage: false).evaluate())
            if (e.renderObject case final RenderBox box when box.hasSize)
              box.localToGlobal(Offset.zero) & box.size,
        ];
        expect(
          dividerRects.any(
            (r) => r.top >= check.bottom && r.bottom <= banner.top,
          ),
          isTrue,
          reason: 'a Divider between the Stitch check card and the banner',
        );
      });
    });
  }
}
