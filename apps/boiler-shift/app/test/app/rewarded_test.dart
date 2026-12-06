// AC 7 (rewarded): opt-in only, an offer sheet before any load, "No ad
// right now" when unavailable, no currency and nothing stored.
import 'package:boiler_shift/app/game_context.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/progress/progress_store.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/features/shifts/shift_select_screen.dart';
import 'package:boiler_shift/game/boiler_shift_game.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

ShiftSim simOf(WidgetTester tester) => tester
    .widget<GameWidget<BoilerShiftGame>>(
      find.byType(GameWidget<BoilerShiftGame>),
    )
    .game!
    .sim;

Future<ShiftSim> burstShift(WidgetTester tester, GameContext ctx) async {
  await pumpTitle(tester, ctx);
  await push(tester, PlayScreen.shift(ctx: ctx, id: 2));
  final sim = simOf(tester);
  sim.pressure[0] = 99.99;
  await pumpFor(tester, const Duration(milliseconds: 300));
  expect(sim.state, ShiftState.burst);
  expect(find.byKey(const Key('burst-panel')), findsOneWidget);
  return sim;
}

void main() {
  setUp(freshPrefs);

  group('Spare Gauge', () {
    testWidgets('offer sheet first; Not now loads nothing', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await burstShift(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('spare-gauge')));
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(find.textContaining('Watch a short ad to'), findsOneWidget);
      expect(find.text('Watch ad'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      expect(ads.rewardedRequests, 0, reason: 'nothing loads before consent');
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(find.byKey(const Key('burst-panel')), findsOneWidget);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('Watch ad: continue once with that gauge at 50 %', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      final sim = await burstShift(tester, ctx);
      final keysBefore = (await SharedPreferences.getInstance()).getKeys();
      await tapAndWait(tester, find.byKey(const Key('spare-gauge')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 1);
      expect(ads.rewardedShown, 1);
      expect(find.byKey(const Key('burst-panel')), findsNothing);
      expect(sim.state, ShiftState.running);
      expect(sim.pressure[0], closeTo(50, 1));
      expect(sim.spareUsed, isTrue);
      // No currency, nothing stored.
      expect((await SharedPreferences.getInstance()).getKeys(), keysBefore);
      // The second burst ends the run: no second offer.
      sim.pressure[1] = 99.99;
      await pumpFor(tester, const Duration(milliseconds: 1200));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(ads.rewardedRequests, 1);
      expect(ctx.adBreaks.completedSinceAd, 0, reason: 'a burst run');
    });

    testWidgets('unavailable: "No ad right now", no penalty', (tester) async {
      landscape(tester);
      final ads = FakeAdsService()..rewardedResult = RewardedResult.unavailable;
      final ctx = await makeCtx(ads: ads);
      final sim = await burstShift(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('spare-gauge')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.text('No ad right now'), findsOneWidget);
      expect(find.byKey(const Key('burst-panel')), findsOneWidget);
      expect(sim.spareUsed, isFalse);
      // Clock out still works.
      await tapAndWait(tester, find.byKey(const Key('clock-out')));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(ResultsScreen), findsOneWidget);
    });

    testWidgets('Cancel while loading: no ad, no continue', (tester) async {
      landscape(tester);
      final ads = FakeAdsService()..holdRewardedLoad = true;
      final ctx = await makeCtx(ads: ads);
      final sim = await burstShift(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('spare-gauge')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.byKey(const Key('ad-loading')), findsOneWidget);
      await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
      expect(find.byKey(const Key('ad-loading')), findsNothing);
      ads.completeRewardedLoad();
      await pumpFor(tester, const Duration(milliseconds: 300));
      expect(ads.lateRewardedDiscarded, 1);
      expect(ads.rewardedShown, 0);
      expect(sim.state, ShiftState.burst);
      expect(sim.spareUsed, isFalse);
    });

    testWidgets('ads not ready (no consent): unavailable', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = GameContext(
        services: servicesWith(ads),
        store: await ProgressStore.load(),
        content: (await makeCtx()).content,
      );
      await burstShift(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('spare-gauge')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 0);
      expect(find.text('No ad right now'), findsOneWidget);
    });
  });

  group('Shift preview', () {
    testWidgets('offer, then the gauge order; never stored', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      final keysBefore = (await SharedPreferences.getInstance()).getKeys();
      await pumpTitle(tester, ctx);
      await push(tester, ShiftSelectScreen(ctx: ctx));
      await tapAndWait(tester, find.byKey(const Key('shift-1')));
      expect(find.byKey(const Key('briefing')), findsOneWidget);
      await tapAndWait(tester, find.byKey(const Key('preview')));
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(
        find.textContaining('Watch a short ad to see the gauge order'),
        findsOneWidget,
      );
      expect(ads.rewardedRequests, 0);
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 1);
      expect(find.byKey(const Key('preview-sheet')), findsOneWidget);
      expect(find.textContaining('% a second'), findsNWidgets(3));
      expect((await SharedPreferences.getInstance()).getKeys(), keysBefore);
      await tapAndWait(
        tester,
        find.descendant(
          of: find.byKey(const Key('preview-sheet')),
          matching: find.byKey(const Key('start')),
        ),
      );
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(PlayScreen), findsOneWidget);
    });

    testWidgets('Not now: back to the shift list, no ad', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, ShiftSelectScreen(ctx: ctx));
      await tapAndWait(tester, find.byKey(const Key('shift-1')));
      await tapAndWait(tester, find.byKey(const Key('preview')));
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(ads.rewardedRequests, 0);
      expect(find.byKey(const Key('preview-sheet')), findsNothing);
      expect(find.byType(PlayScreen), findsNothing);
    });
  });
}
