// AC 9 and the QA checklist ad items: no ad during a chase or over the
// play field; interstitials only on leaving Results, every 3rd chase,
// >= 180 s apart, never in the first session; banners keep >= 32 dp.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/game_context.dart';
import 'package:flyaway_ticket/app/theme.dart';
import 'package:flyaway_ticket/features/ads/ad_breaks.dart';
import 'package:flyaway_ticket/features/map/district_map_screen.dart';
import 'package:flyaway_ticket/features/play/play_screen.dart';
import 'package:flyaway_ticket/features/results/results_screen.dart';
import 'package:flyaway_ticket/features/settings/settings_screen.dart';
import 'package:flyaway_ticket/features/title/title_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';
import 'outcomes.dart';

Future<void> pumpResults(
  WidgetTester tester,
  GameContext ctx,
  ChaseOutcome o,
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

    testWidgets('chase screen: no banner, no ad widget at all', (tester) async {
      landscape(tester);
      final ads = FakeAdsService();
      final ctx = await makeCtx(ads: ads);
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.chase(ctx: ctx, id: 3));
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

    testWidgets('controls sit in the gutters, never over the play field', (
      tester,
    ) async {
      for (final size in const [Size(914, 411), Size(640, 360)]) {
        landscape(tester, size: size);
        final ctx = await makeCtx();
        await pumpTitle(tester, ctx);
        await push(tester, PlayScreen.chase(ctx: ctx, id: 2));
        final field = tester.getRect(find.byKey(const Key('play-field')));
        for (final k in [
          'btn-sprint',
          'btn-ease',
          'btn-up',
          'btn-down',
          'btn-lunge',
          'btn-pause',
        ]) {
          final r = tester.getRect(find.byKey(Key(k)));
          expect(r.overlaps(field), isFalse, reason: '$k at $size');
          expect(r.width, greaterThanOrEqualTo(56), reason: k);
          expect(r.height, greaterThanOrEqualTo(56), reason: k);
        }
        await tester.pumpWidget(const SizedBox());
      }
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

    // Sweep: >= 32 dp between the banner and every button, on every banner
    // screen, at several landscape sizes and 1.0 / 1.3 text scale.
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
            await pumpFor(tester, const Duration(seconds: 1));
            final b = tester.getRect(area);
            expect(b.height, 50, reason: screen);
            final buttons = find.byWidgetPredicate(
              (w) =>
                  w is ButtonStyleButton ||
                  w is InkWell ||
                  w is IconButton ||
                  w is ListTile,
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
          await push(tester, DistrictMapScreen(ctx: ctx));
          await check('district map');
          await push(tester, ResultsScreen(ctx: ctx, outcome: caught(4)));
          await pumpFor(tester, ResultsScreen.inputDelay);
          await check('results (caught)');
          await push(tester, ResultsScreen(ctx: ctx, outcome: escaped(4)));
          await pumpFor(tester, const Duration(seconds: 1));
          await check('results (escaped)');
        });
      }
    }
  });

  group('interstitials', () {
    late DateTime now;
    late FakeAdsService ads;

    setUp(() async {
      now = DateTime(2026, 12, 7, 10);
      ads = FakeAdsService(
        pacer: InterstitialPacer(
          minInterval: AdBreaks.minGap,
          clock: () => now,
        ),
      );
      await ads.initialize();
    });

    test('every 3rd completed chase, >= 180 s apart', () async {
      final ctx = await makeCtx(ads: ads, clock: () => now);
      final breaks = ctx.adBreaks;
      now = now.add(const Duration(minutes: 10));
      breaks.chaseCompleted();
      expect(await breaks.leavingResults(), isFalse, reason: '1st');
      breaks.chaseCompleted();
      expect(await breaks.leavingResults(), isFalse, reason: '2nd');
      breaks.chaseCompleted();
      expect(await breaks.leavingResults(), isTrue, reason: '3rd');
      expect(ads.interstitialsShown, 1);
      // Three more chases, but only 120 s later: too soon.
      now = now.add(const Duration(seconds: 120));
      for (var i = 0; i < 3; i++) {
        breaks.chaseCompleted();
      }
      expect(await breaks.leavingResults(), isFalse);
      now = now.add(const Duration(seconds: 61));
      expect(await breaks.leavingResults(), isTrue);
      expect(ads.interstitialsShown, 2);
    });

    test('never in the first session', () async {
      final ctx = await makeCtx(ads: ads, firstSession: true, clock: () => now);
      now = now.add(const Duration(hours: 1));
      for (var i = 0; i < 12; i++) {
        ctx.adBreaks.chaseCompleted();
        expect(await ctx.adBreaks.leavingResults(), isFalse);
      }
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('shown on leaving Results (Menu, back), not on arrival', (
      tester,
    ) async {
      landscape(tester);
      freshPrefs(starsUpTo(5));
      final ctx = await makeCtx(ads: ads, clock: () => now);
      now = now.add(const Duration(minutes: 10));
      for (var i = 0; i < 3; i++) {
        ctx.adBreaks.chaseCompleted();
      }
      await pumpResults(tester, ctx, caught(4));
      expect(ads.interstitialsShown, 0, reason: 'not on arrival');
      await tapAndWait(tester, find.byKey(const Key('results-menu')));
      expect(ads.interstitialsShown, 1);

      now = now.add(const Duration(minutes: 4));
      for (var i = 0; i < 3; i++) {
        ctx.adBreaks.chaseCompleted();
      }
      await pumpResults(tester, ctx, caught(4));
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(ads.interstitialsShown, 2);
    });

    testWidgets('never during a chase, even when one is due', (tester) async {
      landscape(tester);
      final ctx = await makeCtx(ads: ads, clock: () => now);
      now = now.add(const Duration(minutes: 10));
      for (var i = 0; i < 3; i++) {
        ctx.adBreaks.chaseCompleted();
      }
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.chase(ctx: ctx, id: 2));
      await pumpFor(tester, const Duration(seconds: 20));
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('Results ignores input for the first 600 ms', (tester) async {
      landscape(tester);
      final ctx = await makeCtx(ads: ads, clock: () => now);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: TitleScreen(ctx: ctx),
        ),
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => ResultsScreen(ctx: ctx, outcome: caught(2)),
        ),
      );
      await pumpFor(tester, const Duration(milliseconds: 400));
      final gate = tester.widget<IgnorePointer>(
        find.byKey(const Key('results-input-gate')),
      );
      expect(gate.ignoring, isTrue);
      await pumpFor(tester, const Duration(milliseconds: 300));
      expect(
        tester
            .widget<IgnorePointer>(find.byKey(const Key('results-input-gate')))
            .ignoring,
        isFalse,
      );
    });
  });
}
