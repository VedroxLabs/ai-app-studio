// QA: rewarded requests that are still loading (FakeAdsService with
// holdRewardedLoad, studio_core's production FullScreenCoordinator). The
// player must never sit through an ad that grants nothing because the game
// moved on while it loaded.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> heldAds() async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    await ads.initialize();
    return ads;
  }

  testWidgets('Spot meter: a second tap while loading makes no new request', (
    tester,
  ) async {
    final ads = await heldAds();
    final ctx = await makeCtx(ads: ads);
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(7)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    await tapAndWait(tester, find.byKey(const Key('spot-meter')));
    await tester.tap(find.byKey(const Key('spot-meter')), warnIfMissed: false);
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedRequests, 1);
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(find.byKey(const Key('spot-reading')), findsOneWidget);
    expect(find.text('1 left this roll'), findsOneWidget);
  });

  testWidgets('Re-shoot: leaving the sheet while loading discards the ad', (
    tester,
  ) async {
    final ads = await heldAds();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1), perfect: true);
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapAndWait(tester, find.byKey(const Key('frame-0')));
    expect(ads.isRewardedLoadPending, isTrue);
    await tapAndWait(
      tester,
      find.byKey(const Key('sheet-home')),
      const Duration(seconds: 1),
    );
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
    expect(s.reshootUsed, 0);
    expect(find.byType(ShootScreen), findsNothing);
  });

  testWidgets('Re-shoot: system back while loading discards the ad', (
    tester,
  ) async {
    final ads = await heldAds();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1), perfect: true);
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapAndWait(tester, find.byKey(const Key('frame-1')));
    await tester.binding.handlePopRoute();
    await pumpFor(tester, const Duration(seconds: 1));
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 0);
    expect(s.reshootUsed, 0);
    expect(find.text('Contact sheet'), findsNothing);
  });

  testWidgets('Re-shoot: other frames cannot start a second request', (
    tester,
  ) async {
    final ads = await heldAds();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1), perfect: true);
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapAndWait(tester, find.byKey(const Key('frame-0')));
    // The sheet is back in "tap for reason" mode; a tap opens the reason.
    await tapAndWait(tester, find.byKey(const Key('frame-2')));
    expect(ads.rewardedRequests, 1);
    expect(
      tester.widget<OutlinedButton>(find.byKey(const Key('reshoot'))).onPressed,
      isNull,
      reason: 'Re-shoot is disabled while the ad loads',
    );
  });

  test('grant after the frame moved on is refused by the session', () {
    final s = finishedSession(content.roll(7), av: apertureIndex('f/8'));
    expect(s.grantSpot(), isFalse, reason: 'roll done');
  });
}
