// AC 7: opt-in rewarded only from Spot meter and Re-shoot; per-roll caps;
// unavailable changes nothing; no currency.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> readyAds() async {
    final ads = FakeAdsService();
    await ads.initialize();
    return ads;
  }

  Future<void> startRoll(WidgetTester tester, ctx, int id) async {
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(id)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
  }

  testWidgets('Spot meter: ≤ 2 per roll, base EV100 only', (tester) async {
    final ads = await readyAds();
    final ctx = await makeCtx(ads: ads);
    await startRoll(tester, ctx, 7);
    final frames = content.framesFor(content.roll(7));
    expect(find.byKey(const Key('spot-reading')), findsNothing);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(ads.rewardedRequests, 1);
    expect(
      find.text(
        'Spot meter: EV ${frames[0].archetype.ev100} at ISO 100, before light direction',
      ),
      findsOneWidget,
    );
    expect(find.text('1 left this roll'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(
      find.byKey(const Key('spot-reading')),
      findsNothing,
      reason: 'per frame',
    );
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(ads.rewardedRequests, 2);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(find.text('0 left this roll'), findsOneWidget);
    final btn = tester.widget<OutlinedButton>(
      find.byKey(const Key('spot-meter')),
    );
    expect(btn.onPressed, isNull);
    await tester.tap(find.byKey(const Key('spot-meter')), warnIfMissed: false);
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedRequests, 2);
  });

  testWidgets('Spot meter unavailable: message, nothing changes', (
    tester,
  ) async {
    final ads = await readyAds();
    ads.rewardedResult = RewardedResult.unavailable;
    final ctx = await makeCtx(ads: ads);
    await startRoll(tester, ctx, 7);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(find.text('No ad right now. Nothing was used.'), findsOneWidget);
    expect(find.byKey(const Key('spot-reading')), findsNothing);
    expect(find.text('2 left this roll'), findsOneWidget);
  });

  testWidgets('Spot meter closed early: no reading, use kept', (tester) async {
    final ads = await readyAds();
    ads.rewardedResult = RewardedResult.notRewarded;
    final ctx = await makeCtx(ads: ads);
    await startRoll(tester, ctx, 7);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(find.byKey(const Key('spot-reading')), findsNothing);
    expect(find.text('2 left this roll'), findsOneWidget);
  });

  testWidgets('Re-shoot: pick a frame, rewarded, shoot again, tagged', (
    tester,
  ) async {
    final ads = await readyAds();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(
      content.roll(1),
      av: apertureIndex('f/16'),
      tv: shutterIndex('1/500'),
    );
    // Make frame 3 a miss first.
    s.grantReshoot(2);
    s.setDials(apertureIndex('f/2'), shutterIndex('1/60'));
    s.applyReshoot(2);
    s.reshootUsed = 0;
    await pumpSheet(tester, ctx, s);
    expect(find.text('3 of 4 keepers'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    expect(find.text('Tap the frame to re-shoot.'), findsOneWidget);
    expect(ads.rewardedRequests, 0, reason: 'no ad until a frame is picked');
    await tapRewarded(
      tester,
      find.byKey(const Key('frame-2')),
      const Duration(seconds: 1),
    );
    expect(ads.rewardedRequests, 1);
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(find.text('Re-shoot frame 3'), findsOneWidget);
    expect(find.byKey(const Key('spot-meter')), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tapAndWait(
        tester,
        find.byKey(const Key('aperture-plus')),
        const Duration(milliseconds: 100),
      );
    }
    for (var i = 0; i < 3; i++) {
      await tapAndWait(
        tester,
        find.byKey(const Key('shutter-plus')),
        const Duration(milliseconds: 100),
      );
    }
    expect(find.text('f/8'), findsOneWidget);
    expect(find.text('1/500'), findsOneWidget);
    await tapAndWait(
      tester,
      find.byKey(const Key('shutter-button')),
      const Duration(seconds: 1),
    );
    expect(find.text('Contact sheet'), findsOneWidget);
    expect(find.byKey(const Key('reshot-2')), findsOneWidget);
    expect(find.text('4 of 4 keepers'), findsOneWidget);
    expect(
      find.byKey(const Key('reshoot')),
      findsNothing,
      reason: '≤ 1 per roll',
    );
    expect(ctx.store.starsFor(1), 3);
  });

  testWidgets('Re-shoot unavailable: message, nothing changes', (tester) async {
    final ads = await readyAds();
    ads.rewardedResult = RewardedResult.unavailable;
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1));
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    expect(find.text('No ad right now. Nothing was used.'), findsOneWidget);
    expect(s.reshootUsed, 0);
    expect(find.byKey(const Key('reshot-0')), findsNothing);
    expect(find.byKey(const Key('reshoot')), findsOneWidget);
  });

  testWidgets('no Re-shoot on daily rolls', (tester) async {
    final ads = await readyAds();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.daily(DateTime(2026, 12, 5)));
    await pumpSheet(tester, ctx, s);
    expect(find.byKey(const Key('reshoot')), findsNothing);
    expect(
      find.text('Come back tomorrow for a new daily roll.'),
      findsOneWidget,
    );
  });

  testWidgets('unused uses do not carry to the next roll', (tester) async {
    final ads = await readyAds();
    final ctx = await makeCtx(ads: ads);
    await ctx.store.recordRoll(1, 3);
    final s = finishedSession(content.roll(1), perfect: true);
    await pumpSheet(tester, ctx, s);
    await tapAndWait(
      tester,
      find.byKey(const Key('next-roll')),
      const Duration(seconds: 1),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    expect(find.text('2 left this roll'), findsOneWidget);
    expect(ads.rewardedRequests, 0);
  });
}
