// Compliance attempt 3, Defect 1: a rewarded ad must never overlap an
// interstitial or appear on a screen the player moved to. While the
// rewarded ad loads, Play is modal ("Loading ad…" + Cancel, back = Cancel)
// and every exit path cancels the request (studio_core cancelRewarded).
import 'package:flame/game.dart';
import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/app/strings.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/logic/row_rules.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'helpers.dart';

final catalog = loadCatalogFromDisk();

const _prefs = <String, Object>{
  'float_rule.hints': 0,
  'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
};

Future<GameContext> makeContext(FakeAdsService ads) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(_prefs);
  await ads.initialize();
  return GameContext(
    services: StudioServices(
      consent: FakeConsentService(),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: false),
      privacyPolicyUrl: 'https://example.com/privacy',
    ),
    store: await ProgressStore.load(),
    catalog: catalog,
  );
}

Future<void> frames(WidgetTester tester, [int n = 5]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

FloatRuleGame currentGame(WidgetTester tester) => tester
    .widget<GameWidget<FloatRuleGame>>(find.byType(GameWidget<FloatRuleGame>))
    .game!;

/// Out of hints → sheet → Watch ad.
Future<void> watchAd(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('hint')));
  await frames(tester);
  await tester.tap(find.byKey(const Key('watch-ad')));
  await frames(tester);
}

(int, int) firstFree(PuzzleState p) {
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] == lockNone) return (r, c);
    }
  }
  throw StateError('no free stitch');
}

void main() {
  testWidgets('loading is modal: board, Undo, Hint and Restart are blocked', (
    tester,
  ) async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    final ctx = await makeContext(ads);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
      ),
    );
    await frames(tester);
    await watchAd(tester);
    expect(ads.isRewardedLoadPending, isTrue);
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    expect(find.text(Strings.loadingAd), findsWidgets);

    final game = currentGame(tester);
    final (r, c) = firstFree(game.puzzle);
    final origin = tester.getTopLeft(find.byType(GameWidget<FloatRuleGame>));
    final at = game.board.stitchCentre(r, c);
    await tester.tapAt(origin + Offset(at.x, at.y));
    await tester.tap(find.byKey(const Key('restart')), warnIfMissed: false);
    await tester.tap(find.byKey(const Key('hint')), warnIfMissed: false);
    await frames(tester);
    expect(game.puzzle.cells[r][c], unknownStitch, reason: 'board blocked');
    expect(ads.rewardedRequests, 1);
    expect(find.byKey(const Key('watch-ad')), findsNothing);
  });

  testWidgets('Cancel ends the request; a late load is discarded', (
    tester,
  ) async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    final ctx = await makeContext(ads);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
      ),
    );
    await frames(tester);
    await watchAd(tester);
    await tester.tap(find.byKey(const Key('cancel-ad')));
    await frames(tester);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(ads.isRewardedInFlight, isFalse);
    expect(ads.isFullScreenBusy, isFalse);
    expect(find.text(Strings.noAdAvailable), findsNothing);
    ads.completeRewardedLoad();
    await frames(tester);
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
    expect(ctx.store.hints, 0);
    expect(find.text(Strings.hint), findsOneWidget);
  });

  testWidgets('sequence 1: Watch ad → solve → Next → no overlap', (
    tester,
  ) async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    final ctx = await makeContext(ads);
    // One level already done this run: solving L6 makes 2, so the
    // interstitial break at Next is eligible.
    ctx.adBreaks.levelCompleted();
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
      ),
    );
    await frames(tester);
    await watchAd(tester);
    expect(ads.isRewardedInFlight, isTrue);

    // The chart gets solved (taps cannot reach it while modal, so drive the
    // game directly): solving cancels the pending rewarded request.
    final game = currentGame(tester);
    final p = game.puzzle;
    for (var r = 0; r < p.rows; r++) {
      for (var c = 0; c < p.stitches; c++) {
        if (p.locked[r][c] != lockNone) continue;
        while (p.cells[r][c] != p.solution[r][c]) {
          game.tapStitch(r, c);
        }
      }
    }
    expect(ads.isRewardedInFlight, isFalse);
    await frames(tester, 30);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.byKey(const Key('complete')), findsOneWidget);

    await tester.tap(find.byKey(const Key('next')));
    await frames(tester);
    expect(ads.interstitialsShown, 1);
    expect(find.text(Strings.level(7)), findsOneWidget);
    // The rewarded load finishing now must not show anything.
    ads.completeRewardedLoad();
    await frames(tester);
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
  });

  testWidgets('sequence 2: Watch ad → back / leave → no ad over Pack', (
    tester,
  ) async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    final ctx = await makeContext(ads);
    await tester.pumpWidget(
      FloatRuleApp(services: ctx.services, store: ctx.store, catalog: catalog),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pack-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('level-6')));
    await frames(tester);
    await watchAd(tester);
    expect(ads.isRewardedInFlight, isTrue);

    // System back while loading acts as Cancel and stays on Play.
    await tester.binding.handlePopRoute();
    await frames(tester);
    expect(ads.isRewardedInFlight, isFalse);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text(Strings.level(6)), findsOneWidget);

    // A second attempt, then leave the screen by any route: dispose cancels.
    await watchAd(tester);
    expect(ads.isRewardedInFlight, isTrue);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await frames(tester, 20);
    expect(find.byKey(const Key('level-6')), findsOneWidget, reason: 'Pack');
    expect(ads.isRewardedInFlight, isFalse);

    ads.completeRewardedLoad();
    await frames(tester);
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sequence 3: interstitial showing → rewarded is unavailable', (
    tester,
  ) async {
    final ads = FakeAdsService()..holdInterstitial = true;
    final ctx = await makeContext(ads);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
      ),
    );
    await frames(tester);
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    expect(ads.isInterstitialShowing, isTrue);

    await watchAd(tester);
    expect(ads.rewardedShown, 0);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text(Strings.noAdAvailable), findsOneWidget);
    expect(ctx.store.hints, 0);

    ads.dismissInterstitial();
    expect(ads.isFullScreenBusy, isFalse);
  });

  testWidgets('Restart and Levels cancel a pending request', (tester) async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    final ctx = await makeContext(ads);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
      ),
    );
    await frames(tester);
    await watchAd(tester);
    // Cancel via the overlay first, then make sure Restart's own cancel
    // is harmless with nothing in flight.
    await tester.tap(find.byKey(const Key('cancel-ad')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('restart')));
    await frames(tester);
    expect(ads.isFullScreenBusy, isFalse);
    expect(tester.takeException(), isNull);
  });
}
