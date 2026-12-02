import 'dart:async';

import 'package:flame/game.dart';
import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/app/strings.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'helpers.dart';

final catalog = loadCatalogFromDisk();

Future<(FakeAdsService, ProgressStore)> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  bool adsReady = true,
  FakeAdsService? adsService,
}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  final ads = adsService ?? FakeAdsService();
  if (adsReady) await ads.initialize();
  final store = await ProgressStore.load();
  await tester.pumpWidget(
    FloatRuleApp(
      services: StudioServices(
        consent: FakeConsentService(),
        ads: ads,
        analytics: RecordingAnalyticsService(),
        session: FakeSessionTracker(firstSession: true),
        privacyPolicyUrl: 'https://example.com/privacy',
      ),
      store: store,
      catalog: catalog,
    ),
  );
  await tester.pumpAndSettle();
  return (ads, store);
}

/// Lets the game load and lay out (GameWidget never "settles").
Future<void> frames(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

FloatRuleGame currentGame(WidgetTester tester) => tester
    .widget<GameWidget<FloatRuleGame>>(find.byType(GameWidget<FloatRuleGame>))
    .game!;

/// Solves the chart with real taps on the stitches.
Future<void> solveByTaps(WidgetTester tester) async {
  final game = currentGame(tester);
  final origin = tester.getTopLeft(find.byType(GameWidget<FloatRuleGame>));
  final p = game.puzzle;
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] != lockNone) continue;
      var guard = 0;
      while (p.cells[r][c] != p.solution[r][c] && guard++ < 3) {
        final at = game.board.stitchCentre(r, c);
        await tester.tapAt(origin + Offset(at.x, at.y));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Ads are ready but no rewarded ad loads (no fill).
/// Rewarded requests stay pending until the test completes them.
class PendingRewardedAds extends FakeAdsService {
  final pending = <(Completer<RewardedResult>, void Function())>[];

  @override
  Future<RewardedResult> showRewarded({required void Function() onReward}) {
    final c = Completer<RewardedResult>();
    pending.add((c, onReward));
    return c.future;
  }
}

class NoFillAdsService extends FakeAdsService {
  NoFillAdsService() {
    rewardedResult = RewardedResult.unavailable;
  }
}

/// Ads are ready; the rewarded ad shows but is closed before the reward.
class ClosedEarlyAdsService extends FakeAdsService {
  ClosedEarlyAdsService() {
    rewardedResult = RewardedResult.notRewarded;
  }
}

void main() {
  testWidgets('menu boots with Play and three packs', (tester) async {
    await pumpApp(tester);
    expect(find.text(Strings.play), findsOneWidget);
    expect(find.byKey(const Key('pack-1')), findsOneWidget);
    expect(find.text(Strings.packLocked(40)), findsOneWidget);
    expect(find.text(Strings.packLocked(90)), findsOneWidget);
  });

  testWidgets('first 60 seconds: Play → L1 overlay → solve → reveal → L2', (
    tester,
  ) async {
    final (ads, store) = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    expect(find.text(Strings.level(1)), findsOneWidget);
    expect(find.text(Tutorial.byKey['count']!.title), findsOneWidget);
    // L1 has no float badge yet: the limit arrives in L2.
    expect(find.byKey(const Key('float-badge')), findsNothing);
    await tester.tap(find.byKey(const Key('got-it')));
    await frames(tester, 2);
    expect(find.byKey(const Key('tutorial')), findsNothing);

    await solveByTaps(tester);
    expect(currentGame(tester).puzzle.solved, isTrue);
    await frames(tester, 25); // Reveal animation.
    expect(find.byKey(const Key('complete')), findsOneWidget);
    expect(find.text(catalog.byId(1)!.name), findsOneWidget);
    expect(store.starsFor(1), 3);

    await tester.tap(find.byKey(const Key('next')));
    await frames(tester);
    expect(find.text(Strings.level(2)), findsOneWidget);
    expect(find.text(Tutorial.byKey['float']!.title), findsOneWidget);
    expect(find.byKey(const Key('float-badge')), findsOneWidget);
    // No ad of any kind before L3 completes.
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
  });

  testWidgets('undo and hint buttons work; hints are spent', (tester) async {
    final (_, store) = await pumpApp(
      tester,
      prefs: {'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}'},
    );
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    expect(find.text(Strings.level(6)), findsOneWidget);
    final game = currentGame(tester);
    final origin = tester.getTopLeft(find.byType(GameWidget<FloatRuleGame>));
    late (int, int) free;
    for (var r = 0; r < game.puzzle.rows; r++) {
      final c = game.puzzle.locked[r].indexOf(lockNone);
      if (c >= 0) {
        free = (r, c);
        break;
      }
    }
    final at = game.board.stitchCentre(free.$1, free.$2);
    await tester.tapAt(origin + Offset(at.x, at.y));
    await frames(tester, 2);
    expect(game.puzzle.canUndo, isTrue);
    await tester.tap(find.byKey(const Key('undo')));
    await frames(tester, 2);
    expect(game.puzzle.canUndo, isFalse);

    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 2);
    expect(store.hints, 2);
    expect(game.puzzle.hintsUsed, 1);
  });

  testWidgets('out of hints before L3: no ad offered', (tester) async {
    await pumpApp(tester, prefs: {'float_rule.hints': 0});
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('got-it')));
    await frames(tester, 2);
    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 4);
    expect(find.text(Strings.outOfHints), findsOneWidget);
    expect(find.byKey(const Key('watch-ad')), findsNothing);
  });

  testWidgets('out of hints after L3: opt-in rewarded ad gives +1', (
    tester,
  ) async {
    final (_, store) = await pumpApp(
      tester,
      prefs: {
        'float_rule.hints': 0,
        'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
      },
    );
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 4);
    await tester.tap(find.byKey(const Key('watch-ad')));
    await frames(tester, 4);
    expect(store.hints, 1);
  });

  testWidgets('rewarded ad unavailable: SnackBar at once, no hint', (
    tester,
  ) async {
    final (_, store) = await pumpApp(
      tester,
      adsService: NoFillAdsService(),
      prefs: {
        'float_rule.hints': 0,
        'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
      },
    );
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 4);
    await tester.tap(find.byKey(const Key('watch-ad')));
    await frames(tester, 4);
    expect(find.text(Strings.noAdAvailable), findsOneWidget);
    expect(store.hints, 0);
  });

  testWidgets('rewarded ad closed early: no hint, no SnackBar', (tester) async {
    final (_, store) = await pumpApp(
      tester,
      adsService: ClosedEarlyAdsService(),
      prefs: {
        'float_rule.hints': 0,
        'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
      },
    );
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 4);
    await tester.tap(find.byKey(const Key('watch-ad')));
    await frames(tester, 4);
    expect(find.text(Strings.noAdAvailable), findsNothing);
    expect(store.hints, 0);
  });

  for (final result in RewardedResult.values) {
    testWidgets('pending rewarded: Hint shows Loading ad… and is off until '
        '${result.name}', (tester) async {
      final ads = PendingRewardedAds();
      final (_, store) = await pumpApp(
        tester,
        adsService: ads,
        prefs: {
          'float_rule.hints': 0,
          'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
        },
      );
      await tester.tap(find.byKey(const Key('play')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('hint')));
      await frames(tester, 4);
      await tester.tap(find.byKey(const Key('watch-ad')));
      await frames(tester, 4);
      expect(ads.pending, hasLength(1));
      expect(find.text(Strings.loadingAd), findsOneWidget);
      final hint = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('hint')),
      );
      expect(hint.onPressed, isNull);

      final (completer, onReward) = ads.pending.single;
      if (result == RewardedResult.rewarded) onReward();
      completer.complete(result);
      await frames(tester, 4);
      expect(find.text(Strings.loadingAd), findsNothing);
      expect(find.text(Strings.hint), findsOneWidget);
      expect(store.hints, result == RewardedResult.rewarded ? 1 : 0);
      expect(
        find.text(Strings.noAdAvailable),
        result == RewardedResult.unavailable ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('leaving Play while a rewarded ad loads is safe', (tester) async {
    final ads = PendingRewardedAds();
    await pumpApp(
      tester,
      adsService: ads,
      prefs: {
        'float_rule.hints': 0,
        'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
      },
    );
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('hint')));
    await frames(tester, 4);
    await tester.tap(find.byKey(const Key('watch-ad')));
    await frames(tester, 4);
    await tester.pageBack();
    await frames(tester);
    ads.pending.single.$1.complete(RewardedResult.unavailable);
    await frames(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('play')), findsOneWidget);
  });

  testWidgets('pack screen lists levels; settings has the studio tiles', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('pack-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level-1')), findsOneWidget);
    expect(find.byKey(const Key('level-20')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(Strings.settings));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text(Strings.colourBlind), findsOneWidget);
    await tester.tap(find.byKey(const Key('colour-blind')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Strings.credits));
    await tester.pumpAndSettle();
    expect(find.textContaining('Material Icons'), findsOneWidget);
    expect(find.textContaining('CC BY 4.0'), findsOneWidget);
  });

  testWidgets('colour-blind palette reaches the game', (tester) async {
    await pumpApp(tester, prefs: {'float_rule.colour_blind': true});
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    expect(currentGame(tester).palette.markContrast, isTrue);
  });

  testWidgets('work in progress is restored when the level reopens', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('got-it')));
    await frames(tester, 2);
    final game = currentGame(tester);
    game.useHint();
    await frames(tester, 2);
    await tester.pageBack();
    await frames(tester);
    await tester.tap(find.byKey(const Key('play')));
    await frames(tester);
    expect(currentGame(tester).puzzle.hintsUsed, 1);
  });

  for (final size in [const Size(320, 568), const Size(411, 891)]) {
    testWidgets('no overflow at 1.3× text on ${size.width}×${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        prefs: {'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}'},
      );
      await tester.tap(find.byKey(const Key('pack-1')));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('play')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('rules')));
      await frames(tester);
      expect(find.byKey(const Key('tutorial')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('got-it')));
      await frames(tester, 2);
      await tester.tap(find.byKey(const Key('got-it')));
      await frames(tester);
      expect(find.byKey(const Key('tutorial')), findsNothing);
      await solveByTaps(tester);
      await frames(tester, 25);
      expect(find.byKey(const Key('complete')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
