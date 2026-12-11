// Added by qa (gate attempt 5): with a 24 dp bottom system inset, the Home and
// New plan banners use the bottom-bar layout (inset added below a full-size
// ad) and the Plan result banner uses the inline layout (no inset, MediaQuery
// padding removed). Fake ads never load, so this checks the layout mode and
// the inset each BannerSlot sees; studio_core tests check the frame geometry.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shaping_steps/features/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

BuildContext _slot(WidgetTester tester) =>
    tester.element(find.byType(BannerSlot, skipOffstage: false).last);

void main() {
  testWidgets('24 dp inset: bottom-bar banners on Home/New plan, inline on '
      'Plan result', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(bottom: 72); // 24 dp
    tester.view.viewPadding = const FakeViewPadding(bottom: 72);
    addTearDown(tester.view.reset);
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'shaping_steps.plans': jsonEncode([
        {'id': '1', 'name': 'Sleeve', 'spec': examplePlan.toJson(), 'step': 0},
      ]),
    });
    final services = fakeStudioServices(firstSession: false);
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();

    // Home: bottom bar, sees the 24 dp inset (added below the ad).
    var ctx = _slot(tester);
    expect(BannerSlotFrame.resolveInline(ctx, null), isFalse);
    expect(MediaQuery.paddingOf(ctx).bottom, 24);

    // New plan: bottom bar too.
    await _tap(tester, find.text(Strings.newPlan));
    ctx = _slot(tester);
    expect(BannerSlotFrame.resolveInline(ctx, null), isFalse);
    expect(MediaQuery.paddingOf(ctx).bottom, 24);

    // Plan result: inline in the scrolling list.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Sleeve'));
    expect(
      find.byKey(const Key('result-banner-area'), skipOffstage: false),
      findsOneWidget,
    );
    ctx = _slot(tester);
    expect(BannerSlotFrame.resolveInline(ctx, null), isTrue);
    expect(find.byType(BannerSlot, skipOffstage: false), findsWidgets);

    // A full 320x50 frame in each context keeps the whole ad box.
    for (final inline in [true, false]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: 24)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: BannerSlotFrame(
                size: const Size(320, 50),
                inline: inline,
                child: const SizedBox.expand(key: Key('ad')),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const Key('ad'))), const Size(320, 50));
      expect(
        tester.getSize(find.byType(BannerSlotFrame)).height,
        inline ? 50 : 74,
      );
    }
  });
}
