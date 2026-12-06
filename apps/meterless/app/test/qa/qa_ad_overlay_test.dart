// QA attempt 2: the "Loading ad…" overlay added for defects 1 and 5.
// Layout on small phones with large text and a nav bar, retry after
// Cancel, no-fill and load timeout. The overlay must never get stuck.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> ads0({
    bool hold = true,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final ads = FakeAdsService(rewardedLoadTimeout: timeout)
      ..holdRewardedLoad = hold;
    await ads.initialize();
    return ads;
  }

  Future<void> startR7(WidgetTester tester, FakeAdsService ads) async {
    final ctx = await makeCtx(ads: ads);
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(7)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
  }

  for (final size in [const Size(320, 568), const Size(360, 640)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('overlay fits: $size @ ${scale}x with a 48 dp nav bar', (
        tester,
      ) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        tester.view.padding = const FakeViewPadding(bottom: 96);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final ads = await ads0();
        await startR7(tester, ads);
        await tapRewarded(tester, find.byKey(const Key('spot-meter')));
        expect(tester.takeException(), isNull, reason: 'Shoot overlay');
        final cancel = tester.getRect(find.byKey(const Key('cancel-ad')));
        expect(cancel.bottom, lessThanOrEqualTo(size.height - 48));
        expect(cancel.height, greaterThanOrEqualTo(48));
        expect(find.text('Loading ad…'), findsOneWidget);
        await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
        expect(find.byKey(const Key('ad-loading')), findsNothing);

        // Same on the sheet (Re-shoot).
        final ctx = await makeCtx(ads: ads);
        await pumpSheet(tester, ctx, finishedSession(content.roll(1)));
        await tester.scrollUntilVisible(find.byKey(const Key('reshoot')), 200);
        await tapAndWait(tester, find.byKey(const Key('reshoot')));
        await tester.scrollUntilVisible(find.byKey(const Key('frame-0')), -200);
        await tapRewarded(tester, find.byKey(const Key('frame-0')));
        expect(find.byKey(const Key('ad-loading')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Sheet overlay');
        final c2 = tester.getRect(find.byKey(const Key('cancel-ad')));
        expect(c2.bottom, lessThanOrEqualTo(size.height - 48));
      });
    }
  }

  testWidgets('Spot: Cancel, then retry: the second ad grants the reading', (
    tester,
  ) async {
    final ads = await ads0();
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(ads.rewardedRequests, 2);
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 1);
    expect(find.byKey(const Key('spot-reading')), findsOneWidget);
    expect(find.text('1 left this roll'), findsOneWidget);
  });

  testWidgets('Spot: no fill clears the overlay and shows the message', (
    tester,
  ) async {
    final ads = await ads0()
      ..rewardedResult = RewardedResult.unavailable;
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text('No ad right now. Nothing was used.'), findsOneWidget);
    expect(find.text('2 left this roll'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(find.text('2 / 12'), findsOneWidget);
  });

  testWidgets('Spot: a load that never completes times out; overlay clears', (
    tester,
  ) async {
    final ads = await ads0(timeout: const Duration(seconds: 2));
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    await pumpFor(tester, const Duration(seconds: 3));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text('No ad right now. Nothing was used.'), findsOneWidget);
    ads.completeRewardedLoad(); // Too late: discarded.
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 0);
    expect(find.text('2 left this roll'), findsOneWidget);
  });

  testWidgets('Re-shoot: Cancel, then retry grants the re-shoot', (
    tester,
  ) async {
    final ads = await ads0();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1));
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(s.reshootUsed, 0);
    expect(find.byKey(const Key('reshoot')), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(s.reshootUsed, 1);
    expect(find.text('Re-shoot frame 1'), findsOneWidget);
  });
}
