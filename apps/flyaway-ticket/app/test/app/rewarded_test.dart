// AC 9 (rewarded): opt-in only, an offer sheet ("Watch a short ad to …",
// Watch ad / Not now, equal size, >= 32 dp apart) before any load; cancel
// and "No ad right now"; no currency and nothing stored.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/game_context.dart';
import 'package:flyaway_ticket/app/theme.dart';
import 'package:flyaway_ticket/features/play/play_screen.dart';
import 'package:flyaway_ticket/features/results/results_screen.dart';
import 'package:flyaway_ticket/features/title/title_screen.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';
import 'outcomes.dart';

/// Opens chase 3 and lets the ticket escape (Tove stands still).
Future<ChaseSim> escapeChase(WidgetTester tester, GameContext ctx) async {
  await pumpTitle(tester, ctx);
  await push(tester, PlayScreen.chase(ctx: ctx, id: 3));
  final sim = gameOf(tester).sim;
  sim.skipIntro();
  // Jump to just before the escape (time only; the path is fixed).
  while (sim.time < sim.path.escapeTime - 0.5) {
    sim.controls.left = true;
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
  await pumpFor(tester, const Duration(milliseconds: 1800));
  expect(sim.state, ChaseState.escaped);
  expect(find.byKey(const Key('escape-panel')), findsOneWidget);
  return sim;
}

void expectOfferSheet(WidgetTester tester) {
  expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
  expect(find.textContaining('Watch a short ad to'), findsOneWidget);
  expect(find.text('Watch ad'), findsOneWidget);
  expect(find.text('Not now'), findsOneWidget);
  final a = tester.getRect(find.byKey(const Key('watch-ad')));
  final b = tester.getRect(find.byKey(const Key('not-now')));
  expect(a.size, b.size, reason: 'equal size');
  final gap = a.left > b.right ? a.left - b.right : b.left - a.right;
  expect(gap, greaterThanOrEqualTo(32));
}

void main() {
  setUp(freshPrefs);

  group('Second Wind', () {
    testWidgets('offer sheet first; Not now loads nothing', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await escapeChase(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('second-wind')));
      expectOfferSheet(tester);
      expect(ads.rewardedRequests, 0, reason: 'nothing loads before opt-in');
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(find.byKey(const Key('escape-panel')), findsOneWidget);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('back on the escape panel = Let it go: lands on Results', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      final sim = await escapeChase(tester, ctx);
      await tester.binding.handlePopRoute();
      await pumpFor(tester, const Duration(seconds: 1));
      expect(find.byKey(const Key('escape-panel')), findsNothing);
      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(sim.secondWindUsed, isFalse);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('Watch ad: resume 3 s before the escape, once', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      final sim = await escapeChase(tester, ctx);
      final esc = sim.endTime;
      final keysBefore = (await SharedPreferences.getInstance()).getKeys();
      await tapAndWait(tester, find.byKey(const Key('second-wind')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 1);
      expect(ads.rewardedShown, 1);
      expect(find.byKey(const Key('escape-panel')), findsNothing);
      expect(sim.state, ChaseState.running);
      expect(sim.secondWindUsed, isTrue);
      expect(sim.time, inInclusiveRange(esc - 3, esc - 2));
      // No currency, nothing stored.
      expect((await SharedPreferences.getInstance()).getKeys(), keysBefore);
      // The second escape ends the run: no second offer.
      sim.controls.left = true;
      await pumpFor(tester, const Duration(seconds: 5));
      expect(find.byKey(const Key('rewarded-offer')), findsNothing);
      expect(find.byKey(const Key('escape-panel')), findsNothing);
      expect(find.byType(ResultsScreen), findsOneWidget);
    });

    testWidgets('unavailable: "No ad right now", no penalty', (tester) async {
      landscape(tester);
      final ads = FakeAdsService()..rewardedResult = RewardedResult.unavailable;
      final ctx = await makeCtx(ads: ads);
      final sim = await escapeChase(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('second-wind')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.text('No ad right now'), findsOneWidget);
      expect(sim.state, ChaseState.escaped);
      expect(sim.secondWindUsed, isFalse);
      expect(find.byKey(const Key('escape-panel')), findsOneWidget);
    });

    testWidgets('Cancel while loading: no ad, back to the panel', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService()..holdRewardedLoad = true;
      final ctx = await makeCtx(ads: ads);
      final sim = await escapeChase(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('second-wind')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.byKey(const Key('ad-loading')), findsOneWidget);
      await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
      expect(find.byKey(const Key('ad-loading')), findsNothing);
      expect(ads.rewardedShown, 0);
      expect(sim.secondWindUsed, isFalse);
      expect(find.byKey(const Key('escape-panel')), findsOneWidget);
    });

    testWidgets('a slow load times out with "No ad right now"', (tester) async {
      landscape(tester);
      final ads = FakeAdsService(
        rewardedLoadTimeout: const Duration(seconds: 3),
      )..holdRewardedLoad = true;
      final ctx = await makeCtx(ads: ads);
      await escapeChase(tester, ctx);
      await tapAndWait(tester, find.byKey(const Key('second-wind')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      await pumpFor(tester, const Duration(seconds: 4));
      expect(find.byKey(const Key('ad-loading')), findsNothing);
      expect(find.text('No ad right now'), findsOneWidget);
      expect(ads.rewardedShown, 0);
    });
  });

  group('Slow-mo ghost', () {
    Future<void> results(WidgetTester tester, GameContext ctx) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: TitleScreen(ctx: ctx),
        ),
      );
      await push(tester, ResultsScreen(ctx: ctx, outcome: escaped(5)));
      await pumpFor(tester, ResultsScreen.inputDelay);
    }

    testWidgets('the normal gust ghost is free; slow-mo is opt-in', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await results(tester, ctx);
      expect(find.byKey(const Key('ghost')), findsOneWidget);
      expect(find.byKey(const Key('ghost-slow')), findsNothing);
      await tapAndWait(tester, find.byKey(const Key('ghost-replay')));
      expect(ads.rewardedRequests, 0);
      await tapAndWait(tester, find.byKey(const Key('ghost-slow-offer')));
      expectOfferSheet(tester);
      expect(ads.rewardedRequests, 0);
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedShown, 1);
      expect(find.byKey(const Key('ghost-slow')), findsOneWidget);
      await pumpFor(tester, const Duration(seconds: 45));
    });

    testWidgets('caught chases show no ghost and no rewarded offer', (
      tester,
    ) async {
      landscape(tester);
      final ctx = await makeCtx();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: TitleScreen(ctx: ctx),
        ),
      );
      await push(tester, ResultsScreen(ctx: ctx, outcome: caught(5)));
      expect(find.byKey(const Key('ghost')), findsNothing);
      expect(find.byKey(const Key('ghost-slow-offer')), findsNothing);
    });
  });
}
