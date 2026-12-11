// AC 9 and the QA checklist ad items: no ad during a span, over the field
// or on the Melody card; interstitials only on leaving the card, every 2nd
// span, >= 180 s apart, never in the first session and never after the
// share sheet; banners keep >= 32 dp clearance; rewarded only from an
// offer sheet, with cancel and "No ad right now", never currency.
import 'package:cable_harp/app/game_context.dart';
import 'package:cable_harp/app/theme.dart';
import 'package:cable_harp/features/ads/rewarded_offer.dart';
import 'package:cable_harp/features/map/bridge_map_screen.dart';
import 'package:cable_harp/features/melodies/melodies_screen.dart';
import 'package:cable_harp/features/melody/melody_card.dart';
import 'package:cable_harp/features/play/play_screen.dart';
import 'package:cable_harp/features/settings/settings_screen.dart';
import 'package:cable_harp/features/title/title_screen.dart';
import 'package:cable_harp/game/cable_harp_game.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:cable_harp/game/engine/tuning.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../support/helpers.dart';

SpanOutcome won(int id) => SpanOutcome(
  span: diskContent.span(id),
  reached: true,
  stars: 3,
  score: 500,
  newBest: true,
  catches: 10,
  clean: 8,
  bestCombo: 5,
  falls: 0,
  melody: sampleMelody(),
);

Future<void> pumpCard(
  WidgetTester tester,
  GameContext ctx,
  SpanOutcome o,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: TitleScreen(ctx: ctx),
    ),
  );
  await push(tester, MelodyCard(ctx: ctx, outcome: o));
  await pumpFor(tester, MelodyCard.inputDelay);
}

Future<void> leaveCard(WidgetTester tester) async {
  await tapAndWait(tester, find.byKey(const Key('card-menu')));
  await pumpFor(tester, const Duration(milliseconds: 600));
}

CableHarpGame gameOf(WidgetTester tester) => tester
    .widget<GameWidget<CableHarpGame>>(find.byType(GameWidget<CableHarpGame>))
    .game!;

/// Drops Halvard three times so the lanyard panel shows.
Future<void> useUpLanyard(WidgetTester tester) async {
  final sim = gameOf(tester).sim;
  for (var f = 0; f < 3; f++) {
    sim
      ..state = SwingState.flying
      ..holding = false
      ..hx = sim.span.cables[0].x + 30
      ..hy = Tuning.fallLine + 1
      ..vx = 0
      ..vy = 10;
    await pumpFor(tester, const Duration(milliseconds: 2800));
  }
  await pumpFor(tester, const Duration(milliseconds: 300));
}

void main() {
  setUp(freshPrefs);

  test('consent completes before the ads SDK initialises', () async {
    final consent = FakeConsentService();
    final ads = FakeAdsService()..orderLog = consent.calls;
    final services = StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    await StudioBootstrap(services).run();
    expect(consent.calls, ['gatherConsent', 'canRequestAds', 'ads.initialize']);
  });

  group('banners', () {
    testWidgets('Title: none in the first session, reserved after', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      await pumpTitle(tester, await makeCtx(ads: ads, firstSession: true));
      expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
      expect(ads.bannersCreated, 0);
      await pumpTitle(tester, await makeCtx());
      expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 50);
    });

    testWidgets('Play screen: no ad widget, no interstitial, no rewarded', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.span(ctx: ctx, id: 3));
      await pumpFor(tester, const Duration(seconds: 3));
      final play = find.byType(PlayScreen);
      expect(
        find.descendant(of: play, matching: find.byType(BannerSlot)),
        findsNothing,
      );
      expect(
        find.descendant(of: play, matching: find.byType(ContentBanner)),
        findsNothing,
      );
      expect(ads.interstitialsShown + ads.rewardedRequests, 0);
    });

    testWidgets('Melody card and Settings: no banner', (tester) async {
      landscape(tester);
      final ctx = await makeCtx();
      await pumpCard(tester, ctx, won(3));
      expect(
        find.descendant(
          of: find.byType(MelodyCard),
          matching: find.byType(ContentBanner),
        ),
        findsNothing,
      );
      await push(tester, SettingsScreen(ctx: ctx));
      expect(
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(ContentBanner),
        ),
        findsNothing,
      );
    });

    // Sweep: >= 32 dp between the banner area and every button.
    for (final size in const [
      Size(914, 411),
      Size(740, 360),
      Size(1280, 600),
    ]) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('banner clearance ${size.width}x${size.height} @$scale', (
          tester,
        ) async {
          landscape(tester, size: size);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          freshPrefs(starsUpTo(12));
          final ctx = await makeCtx();
          await ctx.store.keepMelody(sampleMelody());
          for (final screen in <Widget>[
            TitleScreen(ctx: ctx),
            BridgeMapScreen(ctx: ctx),
            MelodiesScreen(ctx: ctx),
          ]) {
            await tester.pumpWidget(
              MaterialApp(theme: buildTheme(), home: screen),
            );
            await tester.pump();
            final area = find.byKey(ContentBanner.areaKey);
            await tester.scrollUntilVisible(
              area,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            final banner = tester.getRect(area);
            expect(banner.height, closeTo(50, 1));
            final buttons = find.byWidgetPredicate(
              (w) =>
                  w is ButtonStyleButton ||
                  w is IconButton ||
                  w is InkWell ||
                  w is ListTile,
            );
            for (final e in buttons.evaluate()) {
              final box = e.renderObject as RenderBox?;
              if (box == null || !box.attached || !box.hasSize) continue;
              final r = box.localToGlobal(Offset.zero) & box.size;
              if (r.right < banner.left || r.left > banner.right) continue;
              final gap = r.top >= banner.bottom
                  ? r.top - banner.bottom
                  : banner.top - r.bottom;
              expect(
                gap,
                greaterThanOrEqualTo(32 - 0.01),
                reason: '${screen.runtimeType}: ${e.widget.runtimeType}',
              );
            }
          }
        });
      }
    }
  });

  group('interstitial pacing', () {
    testWidgets('every 2nd span, on leaving the card, >= 180 s apart', (
      tester,
    ) async {
      landscape(tester);
      var now = DateTime(2026, 12, 7, 12);
      final ads = FakeAdsService(
        pacer: InterstitialPacer(
          minInterval: const Duration(seconds: 180),
          clock: () => now,
        ),
      );
      final ctx = await makeCtx(ads: ads, clock: () => now);
      ctx.adBreaks.spanCompleted();
      await pumpCard(tester, ctx, won(1));
      expect(ads.interstitialsShown, 0, reason: 'none on the card itself');
      await leaveCard(tester);
      expect(ads.interstitialsShown, 0, reason: 'only after the 2nd span');
      ctx.adBreaks.spanCompleted();
      await pumpCard(tester, ctx, won(2));
      expect(ads.interstitialsShown, 0);
      await leaveCard(tester);
      expect(ads.interstitialsShown, 1);
      now = now.add(const Duration(seconds: 100));
      ctx.adBreaks
        ..spanCompleted()
        ..spanCompleted();
      await pumpCard(tester, ctx, won(3));
      await leaveCard(tester);
      expect(ads.interstitialsShown, 1, reason: '< 180 s since the last');
      now = now.add(const Duration(seconds: 81));
      await pumpCard(tester, ctx, won(4));
      await leaveCard(tester);
      expect(ads.interstitialsShown, 2);
    });

    testWidgets('never in the first session', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads, firstSession: true);
      for (var i = 0; i < 4; i++) {
        ctx.adBreaks.spanCompleted();
      }
      await pumpCard(tester, ctx, won(1));
      await leaveCard(tester);
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('never on return from the share sheet', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final sharer = FakeSharer();
      final ctx = await makeCtx(ads: ads, sharer: sharer);
      ctx.adBreaks
        ..spanCompleted()
        ..spanCompleted();
      await pumpCard(tester, ctx, won(1));
      await tapAndWait(tester, find.byKey(const Key('share')));
      expect(sharer.shared.single.notes, sampleMelody().notes);
      await leaveCard(tester);
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('card input is ignored for the first 600 ms', (tester) async {
      landscape(tester);
      final ctx = await makeCtx();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: TitleScreen(ctx: ctx),
        ),
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => MelodyCard(ctx: ctx, outcome: won(2)),
        ),
      );
      // After the route transition, still inside the 600 ms window.
      await pumpFor(tester, const Duration(milliseconds: 450));
      await tester.tap(find.byKey(const Key('keep')), warnIfMissed: false);
      await tester.pump();
      expect(ctx.store.melodies, isEmpty);
      await pumpFor(tester, const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('keep')));
      await pumpFor(tester, const Duration(milliseconds: 200));
      expect(ctx.store.melodies.length, 1);
    });
  });

  group('rewarded: Safety Line', () {
    testWidgets('offer sheet first; "Not now" loads no ad', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.span(ctx: ctx, id: 2));
      await useUpLanyard(tester);
      expect(find.byKey(const Key('lanyard-panel')), findsOneWidget);
      expect(ads.rewardedRequests, 0);
      await tapAndWait(tester, find.byKey(const Key('safety-line')));
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(find.textContaining('Watch a short ad to'), findsOneWidget);
      final notNow = tester.getRect(find.byKey(const Key('not-now')));
      final watch = tester.getRect(find.byKey(const Key('watch-ad')));
      expect(notNow.size, watch.size, reason: 'equal size');
      expect(watch.left - notNow.right, greaterThanOrEqualTo(offerButtonGap));
      await tapAndWait(tester, find.byKey(const Key('not-now')));
      expect(ads.rewardedRequests, 0);
      expect(find.byKey(const Key('lanyard-panel')), findsOneWidget);
    });

    testWidgets('"Watch ad" -> reward continues from the last cable, once', (
      tester,
    ) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.span(ctx: ctx, id: 2));
      final sim = gameOf(tester).sim;
      await useUpLanyard(tester);
      await tapAndWait(tester, find.byKey(const Key('safety-line')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(ads.rewardedRequests, 1);
      expect(find.byKey(const Key('lanyard-panel')), findsNothing);
      await pumpFor(tester, const Duration(milliseconds: 2500));
      expect(sim.state, isNot(SwingState.outOfLanyard));
      expect(sim.safetyUsed, isTrue);
      // A 4th fall now ends the span with no second offer.
      sim
        ..state = SwingState.flying
        ..holding = false
        ..hx = sim.span.cables[0].x + 30
        ..hy = Tuning.fallLine + 1;
      await pumpFor(tester, const Duration(seconds: 2));
      expect(find.byType(MelodyCard), findsOneWidget);
      expect(find.text('SPAN ENDED'), findsOneWidget);
      expect(ctx.store.stars(2), 0);
    });

    testWidgets('no fill -> "No ad right now", no penalty', (tester) async {
      landscape(tester);
      final ads = FakeAdsService()..rewardedResult = RewardedResult.unavailable;
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.span(ctx: ctx, id: 2));
      await useUpLanyard(tester);
      await tapAndWait(tester, find.byKey(const Key('safety-line')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.text('No ad right now. Nothing is lost.'), findsOneWidget);
      expect(find.byKey(const Key('lanyard-panel')), findsOneWidget);
    });

    testWidgets('Cancel while loading aborts the request', (tester) async {
      landscape(tester);
      final ads = FakeAdsService()..holdRewardedLoad = true;
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.span(ctx: ctx, id: 2));
      await useUpLanyard(tester);
      await tapAndWait(tester, find.byKey(const Key('safety-line')));
      await tapAndWait(tester, find.byKey(const Key('watch-ad')));
      expect(find.byKey(const Key('ad-loading')), findsOneWidget);
      await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
      expect(find.byKey(const Key('ad-loading')), findsNothing);
      expect(ads.isRewardedInFlight, isFalse);
      expect(find.byKey(const Key('lanyard-panel')), findsOneWidget);
    });
  });

  testWidgets('Mode preview: offer sheet, then span 11 once, nothing stored', (
    tester,
  ) async {
    landscape(tester);
    freshPrefs(starsUpTo(3));
    final ads = FakeAdsService();
    final ctx = await makeCtx(ads: ads);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: TitleScreen(ctx: ctx),
      ),
    );
    await push(tester, BridgeMapScreen(ctx: ctx));
    await tapAndWait(tester, find.byKey(const Key('preview-dor')));
    expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
    expect(ads.rewardedRequests, 0);
    await tapAndWait(tester, find.byKey(const Key('watch-ad')));
    expect(ads.rewardedRequests, 1);
    expect(gameOf(tester).span.id, 11);
    expect(ctx.store.unlocked(11), isFalse, reason: 'preview unlocks nothing');
  });
}
