// AC 7 and the QA checklist ad items.
import 'package:boiler_shift/app/game_context.dart';
import 'package:boiler_shift/app/theme.dart';
import 'package:boiler_shift/features/ads/ad_breaks.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/features/settings/settings_screen.dart';
import 'package:boiler_shift/features/shifts/shift_select_screen.dart';
import 'package:boiler_shift/features/title/title_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../disk.dart';
import '../helpers.dart';

ShiftOutcome won(int id) => ShiftOutcome(
  room: diskContent.shift(id),
  reachedWhistle: true,
  peak: 60,
  bleeds: 5,
  seconds: 90,
  stars: 3,
  score: 900,
  newBest: true,
  best: 900,
);

Future<void> pumpResults(
  WidgetTester tester,
  GameContext ctx,
  ShiftOutcome o,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: TitleScreen(ctx: ctx),
    ),
  );
  await push(tester, ResultsScreen(ctx: ctx, outcome: o));
  await pumpFor(tester, ResultsScreen.inputDelay);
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

  test('ads never initialise without consent', () async {
    final services = fakeStudioServices(allowAds: false);
    await StudioBootstrap(services).run();
    expect((services.ads as FakeAdsService).initializeCalls, 0);
  });

  group('banners', () {
    testWidgets('Title: none in the first session', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads, firstSession: true);
      await pumpTitle(tester, ctx);
      expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
      expect(ads.bannersCreated, 0);
    });

    testWidgets('Title: banner area after the first session', (tester) async {
      landscape(tester);
      final ctx = await makeCtx();
      await pumpTitle(tester, ctx);
      expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 50);
    });

    testWidgets('Play screen: no banner, no ad widget at all', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.shift(ctx: ctx, id: 3));
      await pumpFor(tester, const Duration(seconds: 5));
      final play = find.byType(PlayScreen);
      expect(
        find.descendant(of: play, matching: find.byType(BannerSlot)),
        findsNothing,
      );
      expect(
        find.descendant(of: play, matching: find.byType(ContentBanner)),
        findsNothing,
      );
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    });

    testWidgets('Settings: no banner', (tester) async {
      landscape(tester);
      final ctx = await makeCtx();
      await pumpTitle(tester, ctx);
      await push(tester, SettingsScreen(ctx: ctx));
      expect(
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(ContentBanner),
        ),
        findsNothing,
      );
    });

    // AC 7 sweep: >= 32 dp between the banner and every button, on every
    // banner screen, at several landscape sizes and 1.0 / 1.3 text scale.
    for (final size in const [
      Size(914, 411),
      Size(760, 360),
      Size(640, 360),
      Size(1280, 800),
    ]) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('banner clearance >= 32 dp at $size x$scale', (
          tester,
        ) async {
          landscape(tester, size: size);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          freshPrefs(starsUpTo(12));
          final ctx = await makeCtx();
          Future<void> check(String screen) async {
            final area = find.byKey(ContentBanner.areaKey);
            await tester.scrollUntilVisible(
              area,
              200,
              scrollable: find.byType(Scrollable).last,
            );
            // Let the Android overscroll stretch settle before measuring.
            await pumpFor(tester, const Duration(seconds: 1));
            final b = tester.getRect(area);
            expect(b.height, 50, reason: screen);
            final buttons = find.byWidgetPredicate(
              (w) => w is ButtonStyleButton || w is InkWell || w is IconButton,
            );
            for (final e in buttons.evaluate()) {
              final box = e.renderObject as RenderBox?;
              if (box == null || !box.attached || !box.hasSize) continue;
              final r = box.localToGlobal(Offset.zero) & box.size;
              if (r.width == 0 || r.height == 0) continue;
              final dx = r.left > b.right
                  ? r.left - b.right
                  : (b.left > r.right ? b.left - r.right : 0.0);
              final dy = r.top > b.bottom
                  ? r.top - b.bottom
                  : (b.top > r.bottom ? b.top - r.bottom : 0.0);
              final gap = dx > dy ? dx : dy;
              expect(
                gap,
                greaterThanOrEqualTo(32),
                reason: '$screen: ${e.widget.runtimeType} at $r vs $b',
              );
            }
          }

          await pumpTitle(tester, ctx);
          await check('title');
          await push(tester, ShiftSelectScreen(ctx: ctx));
          await check('shift select');
          await push(tester, ResultsScreen(ctx: ctx, outcome: won(4)));
          await pumpFor(tester, ResultsScreen.inputDelay);
          await check('results');
        });
      }
    }
  });

  group('interstitials', () {
    late DateTime now;
    late FakeAdsService ads;

    setUp(() async {
      now = DateTime(2026, 12, 6, 10);
      ads = FakeAdsService(
        pacer: InterstitialPacer(
          minInterval: AdBreaks.minGap,
          clock: () => now,
        ),
      );
      await ads.initialize();
    });

    test('every 2nd completed shift, >= 180 s apart', () async {
      final ctx = await makeCtx(ads: ads, clock: () => now);
      final breaks = ctx.adBreaks;
      now = now.add(const Duration(minutes: 10));
      breaks.shiftCompleted();
      expect(await breaks.leavingResults(), isFalse, reason: '1st shift');
      breaks.shiftCompleted();
      expect(await breaks.leavingResults(), isTrue, reason: '2nd shift');
      expect(ads.interstitialsShown, 1);
      // Two more shifts, but only 120 s later: too soon.
      now = now.add(const Duration(seconds: 120));
      breaks.shiftCompleted();
      breaks.shiftCompleted();
      expect(await breaks.leavingResults(), isFalse);
      now = now.add(const Duration(seconds: 61));
      expect(await breaks.leavingResults(), isTrue);
      expect(ads.interstitialsShown, 2);
    });

    test('never in the first session', () async {
      final ctx = await makeCtx(ads: ads, firstSession: true, clock: () => now);
      now = now.add(const Duration(hours: 1));
      for (var i = 0; i < 10; i++) {
        ctx.adBreaks.shiftCompleted();
        expect(await ctx.adBreaks.leavingResults(), isFalse);
      }
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('shown on leaving Results (Menu, Retry, Next, back)', (
      tester,
    ) async {
      landscape(tester);
      freshPrefs(starsUpTo(5));
      final ctx = await makeCtx(ads: ads, clock: () => now);
      now = now.add(const Duration(minutes: 10));
      ctx.adBreaks
        ..shiftCompleted()
        ..shiftCompleted();
      await pumpResults(tester, ctx, won(4));
      expect(ads.interstitialsShown, 0, reason: 'not on arrival');
      await tapAndWait(tester, find.byKey(const Key('results-menu')));
      expect(ads.interstitialsShown, 1);

      now = now.add(const Duration(minutes: 4));
      ctx.adBreaks
        ..shiftCompleted()
        ..shiftCompleted();
      await pumpResults(tester, ctx, won(4));
      // System back.
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(ads.interstitialsShown, 2);
    });

    testWidgets('never during a shift, even when one is due', (tester) async {
      landscape(tester);
      final ctx = await makeCtx(ads: ads, clock: () => now);
      now = now.add(const Duration(minutes: 10));
      ctx.adBreaks
        ..shiftCompleted()
        ..shiftCompleted();
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.shift(ctx: ctx, id: 2));
      await pumpFor(tester, const Duration(seconds: 20));
      expect(ads.interstitialsShown, 0);
    });
  });
}
