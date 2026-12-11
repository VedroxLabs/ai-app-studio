import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

void main() {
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
    expect(services.ads.isReady, isFalse);
  });

  test('interstitials respect the 90 s cap and the first session', () async {
    var now = DateTime(2026, 12, 2, 10);
    final pacer = InterstitialPacer(clock: () => now);
    final ads = FakeAdsService(pacer: pacer);
    await ads.initialize();

    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    now = now.add(const Duration(seconds: 89));
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
    now = now.add(const Duration(seconds: 2));
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    expect(ads.interstitialsShown, 2);
  });

  test('first session: nothing in the first 90 s', () async {
    var now = DateTime(2026, 12, 2, 10);
    final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
    await ads.initialize();
    expect(await ads.maybeShowInterstitial(isFirstSession: true), isFalse);
    now = now.add(const Duration(seconds: 91));
    expect(await ads.maybeShowInterstitial(isFirstSession: true), isTrue);
  });

  test('Material Icons CC BY 4.0 licence is registered and credited', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerStudioLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    expect(entries.any((e) => e.packages.contains('Material Icons')), isTrue);
    expect(Strings.creditsBody, contains('Material Icons by Google'));
    expect(Strings.creditsBody, contains('CC BY 4.0'));
  });
}
