import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'helpers.dart';

StudioServices servicesWith(FakeAdsService ads, {bool firstSession = false}) =>
    StudioServices(
      consent: FakeConsentService(),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: firstSession),
      privacyPolicyUrl: 'https://example.com/privacy',
    );

void main() {
  final catalog = loadCatalogFromDisk();

  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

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

  group('interstitial: Complete → Next only', () {
    late DateTime now;
    late FakeAdsService ads;
    late GameContext ctx;

    setUp(() async {
      now = DateTime(2026, 12, 2, 10);
      ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads.initialize();
      ctx = GameContext(
        services: servicesWith(ads),
        store: await ProgressStore.load(),
        catalog: catalog,
      );
    });

    Future<bool> finishAndNext(int id) async {
      await ctx.store.recordResult(id, 3);
      ctx.adBreaks.levelCompleted();
      return ctx.adBreaks.beforeNextLevel();
    }

    test('never before L3 completes, even after a long time', () async {
      now = now.add(const Duration(minutes: 30));
      expect(await finishAndNext(1), isFalse);
      expect(await finishAndNext(2), isFalse);
      expect(ads.interstitialsShown, 0);
      expect(ctx.adBreaks.canOfferRewardedHint, isFalse);
      // L3 done, 3 levels since the session started, time is fine.
      expect(await finishAndNext(3), isTrue);
      expect(ctx.adBreaks.canOfferRewardedHint, isTrue);
    });

    test('≥ 2 levels and ≥ 90 s apart', () async {
      for (var id = 1; id <= 3; id++) {
        await finishAndNext(id);
      }
      expect(ads.interstitialsShown, 1);

      // One level later, long after: still blocked (levels).
      now = now.add(const Duration(minutes: 5));
      expect(await finishAndNext(4), isFalse);
      // Second level, but pretend only 60 s passed since the last ad.
      now = now.subtract(
        const Duration(minutes: 5) - const Duration(seconds: 60),
      );
      expect(await finishAndNext(5), isFalse);
      // 2+ levels and 90 s: allowed.
      now = now.add(const Duration(seconds: 31));
      expect(await finishAndNext(6), isTrue);
      expect(ads.interstitialsShown, 2);
    });

    test('studio rule: never in the first session', () async {
      final session = FakeSessionTracker(firstSession: true);
      final ads1 = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads1.initialize();
      final ctx1 = GameContext(
        services: StudioServices(
          consent: FakeConsentService(),
          ads: ads1,
          analytics: RecordingAnalyticsService(),
          session: session,
          privacyPolicyUrl: 'https://example.com/privacy',
        ),
        store: ctx.store,
        catalog: catalog,
      );
      for (var id = 1; id <= 10; id++) {
        await ctx1.store.recordResult(id, 3);
        ctx1.adBreaks.levelCompleted();
        now = now.add(const Duration(minutes: 10));
        expect(await ctx1.adBreaks.beforeNextLevel(), isFalse, reason: 'L$id');
      }
      expect(ads1.interstitialsShown, 0);
      // The signal is read lazily: from the next session on, allowed.
      session.firstSession = false;
      expect(await ctx1.adBreaks.beforeNextLevel(), isTrue);
    });
  });

  group('banner: Pack screen only, after L3', () {
    Future<(FakeAdsService, ProgressStore)> pumpApp(
      WidgetTester tester, {
      bool l3Done = false,
    }) async {
      final ads = FakeAdsService();
      await ads.initialize();
      final store = await ProgressStore.load();
      if (l3Done) {
        for (var id = 1; id <= 3; id++) {
          await store.recordResult(id, 3);
        }
      }
      await tester.pumpWidget(
        FloatRuleApp(
          services: servicesWith(ads),
          store: store,
          catalog: catalog,
        ),
      );
      await tester.pumpAndSettle();
      return (ads, store);
    }

    testWidgets('no banner on the menu', (tester) async {
      final (ads, _) = await pumpApp(tester, l3Done: true);
      expect(find.byType(BannerSlot), findsNothing);
      expect(ads.bannersCreated, 0);
    });

    testWidgets('pack screen: no banner before L3', (tester) async {
      final (ads, _) = await pumpApp(tester);
      await tester.tap(find.byKey(const Key('pack-1')));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsOneWidget);
      expect(ads.bannersCreated, 0);
      expect(tester.getSize(find.byKey(const Key('banner-gap'))).height, 0);
    });

    testWidgets('pack screen: banner after L3 with a 32 dp gap and divider', (
      tester,
    ) async {
      final (ads, _) = await pumpApp(tester, l3Done: true);
      await tester.tap(find.byKey(const Key('pack-1')));
      await tester.pumpAndSettle();
      expect(ads.bannersCreated, 1);
      expect(tester.getSize(find.byKey(const Key('banner-gap'))).height, 32);
      // The gap sits below the last row of level tiles.
      final gapTop = tester.getTopLeft(find.byKey(const Key('banner-gap'))).dy;
      final grid = tester.getBottomLeft(find.byType(GridView)).dy;
      expect(gapTop, greaterThanOrEqualTo(grid));
    });

    testWidgets('play screen never has a banner', (tester) async {
      final (ads, _) = await pumpApp(tester, l3Done: true);
      await tester.tap(find.byKey(const Key('play')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(BannerSlot), findsNothing);
      expect(ads.bannersCreated, 0);
    });
  });

  test('Material Icons (CC BY 4.0) is credited and licensed', () async {
    registerStudioLicenses();
    final packages = <String>{};
    await for (final l in LicenseRegistry.licenses) {
      packages.addAll(l.packages);
    }
    expect(packages, contains(materialIconsLicensePackage));
  });
}
