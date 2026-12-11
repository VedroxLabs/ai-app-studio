// AC11: ads. Consent first, nothing in the first session, banners only on
// Batches and Calculator with 32 dp + divider at every 10 dp of scroll,
// interstitial only when leaving Detail after a save, ≥ 90 s apart.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  group('consent and pacing (studio_core)', () {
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
      expect(consent.calls, [
        'gatherConsent',
        'canRequestAds',
        'ads.initialize',
      ]);
    });

    test('ads never initialise without consent', () async {
      final services = fakeStudioServices(allowAds: false);
      await StudioBootstrap(services).run();
      expect(adsOf(services).initializeCalls, 0);
      expect(services.ads.isReady, isFalse);
    });

    test('interstitials respect the 90 s cap', () async {
      var now = DateTime(2026, 12, 5, 10);
      final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads.initialize();
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
      now = now.add(const Duration(seconds: 89));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
      now = now.add(const Duration(seconds: 2));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    });

    test(
      'Material Icons (CC BY 4.0) is credited and on the licences page',
      () async {
        expect(Strings.creditsBody, contains('Material Icons'));
        expect(Strings.creditsBody, contains('CC BY 4.0'));
        registerStudioLicenses();
        final packages = <String>{};
        await for (final l in LicenseRegistry.licenses) {
          packages.addAll(l.packages);
        }
        expect(packages, contains(materialIconsLicensePackage));
      },
    );
  });

  testWidgets('first session: no banner and no interstitial anywhere, even '
      'after saves and 10 minutes', (tester) async {
    var now = DateTime(2026, 12, 5, 10);
    final services = await readyServices(
      firstSession: true,
      pacer: InterstitialPacer(clock: () => now),
    );
    now = now.add(const Duration(minutes: 10));
    await boot(tester, services);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await logRun(tester, {'120': 1});
    await back(tester);
    now = now.add(const Duration(minutes: 5));
    await openBatch(tester, 1);
    await tapKey(tester, 'clip-test');
    await enter(tester, 'clip-typed', '30');
    await tapKey(tester, 'save-clip');
    await back(tester);
    await back(tester);
    await openMenu(tester, 'calculator');
    await back(tester);
    expect(adsOf(services).interstitialsShown, 0);
    expect(adsOf(services).bannersCreated, 0);
  });

  group('returning user', () {
    testWidgets('banners on Batches and Calculator only', (tester) async {
      final services = await readyServices();
      await boot(tester, services);
      expect(adsOf(services).bannersCreated, 1); // Batches
      await tapKey(tester, 'mix-batch');
      expect(find.byType(BannerSlot), findsNothing, reason: 'new batch');
      await back(tester);
      await createBatch(tester, type: 'fixer', label: 'Fix 1');
      await openBatch(tester, 1);
      expect(find.byType(BannerSlot), findsNothing, reason: 'Detail');
      await tapKey(tester, 'log-run');
      expect(find.byType(BannerSlot), findsNothing, reason: 'Log a run');
      await closeSheet(tester);
      await tapKey(tester, 'clip-test');
      expect(find.byType(BannerSlot), findsNothing, reason: 'Clip test');
      await back(tester);
      await tapKey(tester, 'edit-batch');
      expect(find.byType(BannerSlot), findsNothing, reason: 'Editor');
      await back(tester);
      await back(tester);
      await openMenu(tester, 'settings');
      await tester.drag(mainList(), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing, reason: 'Settings');
      await back(tester);
      expect(adsOf(services).bannersCreated, 1);
      await openMenu(tester, 'calculator');
      expect(find.byType(BannerSlot), findsOneWidget);
      expect(adsOf(services).bannersCreated, 2);
    });

    testWidgets('interstitial only when leaving Detail after a save, '
        '≥ 90 s apart', (tester) async {
      var now = DateTime(2026, 12, 5, 10);
      final services = await readyServices(
        pacer: InterstitialPacer(clock: () => now),
      );
      await boot(tester, services);
      await createBatch(tester, type: 'fixer', label: 'Fix 1');
      final ads = adsOf(services);

      await openBatch(tester, 1);
      await back(tester); // nothing saved
      expect(ads.interstitialsShown, 0);

      await openBatch(tester, 1);
      await logRun(tester, {'120': 1});
      expect(ads.interstitialsShown, 0, reason: 'not while on Detail');
      await back(tester);
      expect(ads.interstitialsShown, 1);

      now = now.add(const Duration(seconds: 60));
      await openBatch(tester, 1);
      await logRun(tester, {'120': 1});
      await back(tester);
      expect(ads.interstitialsShown, 1, reason: '< 90 s');

      now = now.add(const Duration(seconds: 31));
      await openBatch(tester, 1);
      await tapKey(tester, 'clip-test');
      await enter(tester, 'clip-typed', '30');
      await tapKey(tester, 'save-clip');
      await back(tester);
      expect(ads.interstitialsShown, 1, reason: 'not leaving Clip test');
      await back(tester);
      expect(ads.interstitialsShown, 2, reason: 'clip test saved');

      now = now.add(const Duration(minutes: 5));
      await openMenu(tester, 'calculator');
      await back(tester);
      await openMenu(tester, 'settings');
      await back(tester);
      await openBatch(tester, 1);
      await tapKey(tester, 'edit-batch');
      await tapKey(tester, 'save-batch');
      await back(tester);
      expect(ads.interstitialsShown, 2, reason: 'edits do not count');
    });

    testWidgets('Batches: banner ≥ 32 dp + divider from every tappable at '
        'every 10 dp of scroll (320 × 640, 1.3×)', (tester) async {
      setPhone(tester, const Size(320, 640));
      seedLedger(
        [
          for (var i = 1; i <= 6; i++)
            devBatch(id: i, label: 'Batch $i', capacityCenti: 1600),
        ]..first.dumpedOn = DateTime(2026, 12, 3),
      );
      final services = await readyServices();
      await boot(tester, services);
      await tapKey(tester, 'dumped-toggle');
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Batches empty state: banner clear of the pinned button', (
      tester,
    ) async {
      setPhone(tester, const Size(320, 640));
      final services = await readyServices();
      await boot(tester, services);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Calculator: banner clear at every 10 dp (320 × 640, 1.3×)', (
      tester,
    ) async {
      setPhone(tester, const Size(320, 640));
      final services = await readyServices();
      await boot(tester, services);
      await openMenu(tester, 'calculator');
      await enter(tester, 'calc-n', '9');
      await enter(tester, 'calc-volume', '500');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await expectBannerClearWhileScrolling(tester);
    });
  });
}
