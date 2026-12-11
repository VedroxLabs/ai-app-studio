// Compliance C25/E47: every rewarded ad is preceded by an offer sheet that
// discloses the reward, with explicit "Watch ad" / "Not now".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> readyAds() async {
    final ads = FakeAdsService();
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

  group('Spot meter offer', () {
    testWidgets('one tap shows the offer, never an ad', (tester) async {
      final ads = await readyAds();
      await startR7(tester, ads);
      await tapAndWait(tester, find.byKey(const Key('spot-meter')));
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(find.text('Spot meter'), findsWidgets);
      expect(
        find.textContaining('Watch a short ad to see a spot reading'),
        findsOneWidget,
      );
      expect(find.textContaining('2 left this roll.'), findsOneWidget);
      expect(find.byKey(const Key('watch-ad')), findsOneWidget);
      expect(find.byKey(const Key('not-now')), findsOneWidget);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('Not now: no ad, nothing spent', (tester) async {
      final ads = await readyAds();
      await startR7(tester, ads);
      await tapAndWait(tester, find.byKey(const Key('spot-meter')));
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(ads.rewardedRequests, 0);
      expect(find.byKey(const Key('spot-reading')), findsNothing);
      expect(find.text('2 left this roll'), findsOneWidget);
      // The game goes on normally.
      await tapAndWait(tester, find.byKey(const Key('shutter-button')));
      expect(find.text('2 / 12'), findsOneWidget);
    });

    testWidgets('back dismisses the offer: no ad, nothing spent', (
      tester,
    ) async {
      final ads = await readyAds();
      await startR7(tester, ads);
      await tapAndWait(tester, find.byKey(const Key('spot-meter')));
      await tester.binding.handlePopRoute();
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(find.byType(ShootScreen), findsOneWidget);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('Watch ad: one request, reading granted', (tester) async {
      final ads = await readyAds();
      await startR7(tester, ads);
      await tapAndWait(tester, find.byKey(const Key('spot-meter')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 1);
      expect(find.byKey(const Key('spot-reading')), findsOneWidget);
    });
  });

  group('Re-shoot offer', () {
    testWidgets('picking a frame shows the offer; Not now spends nothing', (
      tester,
    ) async {
      final ads = await readyAds();
      final ctx = await makeCtx(ads: ads);
      final s = finishedSession(content.roll(1));
      await pumpSheet(tester, ctx, s);
      await tapAndWait(tester, find.byKey(const Key('reshoot')));
      await tapAndWait(tester, find.byKey(const Key('frame-2')));
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(
        find.textContaining('Watch a short ad to shoot frame 3 again'),
        findsOneWidget,
      );
      expect(ads.rewardedRequests, 0);
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(ads.rewardedRequests, 0);
      expect(s.reshootUsed, 0);
      expect(find.byType(ShootScreen), findsNothing);
      expect(find.byKey(const Key('reshoot')), findsOneWidget);
    });

    testWidgets('Watch ad leads to the re-shoot', (tester) async {
      final ads = await readyAds();
      final ctx = await makeCtx(ads: ads);
      await pumpSheet(tester, ctx, finishedSession(content.roll(1)));
      await tapAndWait(tester, find.byKey(const Key('reshoot')));
      await tapAndWait(tester, find.byKey(const Key('frame-0')));
      await tapAndWait(
        tester,
        find.byKey(const Key('watch-ad')),
        const Duration(seconds: 1),
      );
      expect(ads.rewardedRequests, 1);
      expect(find.text('Re-shoot frame 1'), findsOneWidget);
    });
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('offer fits 320 × 640 at ${scale}x; buttons >= 48 dp', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640) * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final ads = await readyAds();
      await startR7(tester, ads);
      await tapAndWait(tester, find.byKey(const Key('spot-meter')));
      expect(tester.takeException(), isNull);
      for (final k in ['watch-ad', 'not-now']) {
        expect(
          tester.getSize(find.byKey(Key(k))).height,
          greaterThanOrEqualTo(48),
        );
      }
    });
  }
}
