// AC 9 and the QA checklist ad items.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/notes/field_notes_screen.dart';
import 'package:meterless/features/rolls/roll_select_screen.dart';
import 'package:meterless/features/settings/settings_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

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

  group('interstitial: only on leaving the Contact sheet', () {
    late DateTime now;
    late FakeAdsService ads;

    setUp(() async {
      now = DateTime(2026, 12, 5, 10);
      ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads.initialize();
    });

    testWidgets('shown leaving the sheet, then >= 90 s apart', (tester) async {
      final ctx = await makeCtx(ads: ads);
      now = now.add(const Duration(minutes: 5));
      await pumpSheet(
        tester,
        ctx,
        finishedSession(content.roll(1), perfect: true),
      );
      await tapAndWait(tester, find.byKey(const Key('sheet-home')));
      expect(ads.interstitialsShown, 1);

      // 60 s later: too soon.
      now = now.add(const Duration(seconds: 60));
      await pumpSheet(
        tester,
        ctx,
        finishedSession(content.roll(1), perfect: true),
      );
      await tapAndWait(tester, find.byKey(const Key('next-roll')));
      expect(ads.interstitialsShown, 1);

      // 91 s after the first: allowed again (system back also counts).
      now = now.add(const Duration(seconds: 31));
      await pumpSheet(
        tester,
        ctx,
        finishedSession(content.roll(1), perfect: true),
      );
      await tester.pageBack();
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(ads.interstitialsShown, 2);
    });

    testWidgets('never in the first session', (tester) async {
      final ctx = await makeCtx(ads: ads, firstSession: true);
      now = now.add(const Duration(minutes: 30));
      await pumpSheet(
        tester,
        ctx,
        finishedSession(content.roll(1), perfect: true),
      );
      await tapAndWait(tester, find.byKey(const Key('sheet-home')));
      expect(ads.interstitialsShown, 0);
    });

    testWidgets('never mid-roll: shooting and leaving a roll show nothing', (
      tester,
    ) async {
      final ctx = await makeCtx(ads: ads);
      now = now.add(const Duration(minutes: 30));
      await pumpOverHome(
        tester,
        ctx,
        ShootScreen(ctx: ctx, roll: content.roll(6)),
      );
      await pumpFor(tester, ShootScreen.filmCardTime);
      for (var i = 0; i < 5; i++) {
        await tapAndWait(tester, find.byKey(const Key('shutter-button')));
      }
      expect(find.byType(ContentBanner), findsNothing);
      expect(find.byType(BannerSlot), findsNothing);
      // Leave mid-roll through the confirm dialog.
      await tester.pageBack();
      await pumpFor(tester, const Duration(milliseconds: 1000));
      expect(find.text('Leave this roll?'), findsOneWidget);
      await tapAndWait(tester, find.text('Leave'));
      expect(find.byKey(const Key('load-film')), findsOneWidget);
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    });
  });

  testWidgets('no banner on Shoot or Contact sheet', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads);
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(1)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    expect(find.byType(ContentBanner), findsNothing);
    expect(find.byType(BannerSlot), findsNothing);
    await pumpSheet(tester, ctx, finishedSession(content.roll(46)));
    expect(find.byType(ContentBanner), findsNothing);
    expect(find.byType(BannerSlot), findsNothing);
  });

  testWidgets('no ad widget on the first screen of the first session', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads, firstSession: true);
    await pumpHome(tester, ctx);
    for (final s in [RollSelectScreen(ctx: ctx), FieldNotesScreen(ctx: ctx)]) {
      await push(tester, s);
      await tester.scrollUntilVisible(find.byKey(ContentBanner.areaKey), 300);
      expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
      await tester.pageBack();
      await pumpFor(tester, const Duration(milliseconds: 1000));
    }
    expect(ads.bannersCreated, 0);
  });

  // Sweep: on every banner screen, at 1.0× and 1.3×, on a small and a
  // normal phone, the banner keeps >= 32 dp plus the divider from every
  // tappable widget.
  for (final size in [const Size(320, 640), const Size(411, 891)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('banner spacing sweep $size @ ${scale}x', (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        freshPrefs(starsUpTo(12));
        final ads = FakeAdsService();
        await ads.initialize();
        final ctx = await makeCtx(ads: ads);
        for (final note in content.notes) {
          await ctx.store.unlockNote(note.id);
        }
        await pumpHome(tester, ctx);
        final screens = <String, Widget?>{
          'home': null,
          'rolls': RollSelectScreen(ctx: ctx),
          'notes': FieldNotesScreen(ctx: ctx),
        };
        for (final e in screens.entries) {
          if (e.value != null) await push(tester, e.value!);
          final area = find.byKey(ContentBanner.areaKey);
          await tester.scrollUntilVisible(area, 200);
          await pumpFor(tester, const Duration(seconds: 1)); // stretch settles
          final banner = tester.getRect(area);
          expect(banner.height, 50, reason: '${e.key} $banner');
          expect(banner.width, 320, reason: '${e.key}: full 320 dp ad');
          final tappables = find.byWidgetPredicate(
            (w) => w is InkResponse || w is ButtonStyleButton,
          );
          for (final el in tappables.evaluate()) {
            final box = el.renderObject as RenderBox?;
            if (box == null || !box.attached || !box.hasSize) continue;
            final r = box.localToGlobal(Offset.zero) & box.size;
            if (r.bottom <= 0 || r.top >= size.height) continue; // off-screen
            final gap = r.bottom <= banner.top
                ? banner.top - r.bottom
                : r.top - banner.bottom;
            expect(
              gap,
              greaterThanOrEqualTo(ContentBanner.gap + 1),
              reason: '${e.key}: $r vs banner $banner',
            );
          }
          if (e.value != null) {
            await tester.pageBack();
            await pumpFor(tester, const Duration(milliseconds: 1000));
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Settings has no ad', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads);
    await pumpOverHome(tester, ctx, SettingsScreen(ctx: ctx));
    expect(find.byType(ContentBanner), findsNothing);
  });
}
