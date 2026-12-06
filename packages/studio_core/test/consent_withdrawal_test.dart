import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// Banner that counts dispose calls without touching the platform channel.
class CountingBanner extends BannerAd {
  CountingBanner()
    : super(
        adUnitId: 'test',
        size: AdSize.banner,
        request: const AdRequest(),
        listener: const BannerAdListener(),
      );

  int disposeCount = 0;

  @override
  Future<void> dispose() async => disposeCount++;
}

/// Fake that hands out real (counting) banners and exposes their callbacks.
class BannerFakeAds extends FakeAdsService {
  final List<CountingBanner> banners = [];
  void Function()? lastOnFailed;
  bool lastPassedOnFailed = false;

  @override
  BannerAd? createBanner({
    required void Function() onLoaded,
    void Function()? onFailed,
  }) {
    super.createBanner(onLoaded: onLoaded, onFailed: onFailed);
    if (!isReady) return null;
    lastOnFailed = onFailed;
    lastPassedOnFailed = onFailed != null;
    final banner = CountingBanner();
    banners.add(banner);
    return banner;
  }
}

class _LoadError extends LoadAdError {
  _LoadError() : super(3, 'test', 'no fill', null);
}

StudioServices _services(FakeConsentService consent, FakeAdsService ads) =>
    StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );

Widget _slot(AdsService ads) => Directionality(
  textDirection: TextDirection.ltr,
  child: BannerSlot(ads: ads),
);

void main() {
  group('consent withdrawn via privacy options', () {
    testWidgets('stops ads: readiness false, banner freed, no interstitials', (
      tester,
    ) async {
      final consent = FakeConsentService(allowAds: true);
      final ads = BannerFakeAds();
      final services = _services(consent, ads);
      await StudioBootstrap(services).run();

      await tester.pumpWidget(_slot(ads));
      expect(ads.banners, hasLength(1));

      consent.allowAds = false; // User withdraws in the UMP form.
      await StudioBootstrap(services).showPrivacyOptions();
      await tester.pump();

      expect(consent.calls, contains('showPrivacyOptions'));
      expect(ads.isReady, isFalse);
      expect(ads.readiness.value, isFalse);
      expect(ads.disableCalls, 1);
      expect(ads.banners.single.disposeCount, 1);
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
      var rewarded = false;
      expect(
        await ads.showRewarded(onReward: () => rewarded = true),
        RewardedResult.unavailable,
      );
      expect(rewarded, isFalse);

      // Rebuilds do not bring a banner back.
      await tester.pumpWidget(_slot(ads));
      expect(ads.banners, hasLength(1));
      expect(ads.banners.single.disposeCount, 1);
    });

    testWidgets('re-granting consent re-enables ads in the same session', (
      tester,
    ) async {
      final consent = FakeConsentService(allowAds: true);
      final ads = BannerFakeAds();
      final services = _services(consent, ads);
      await StudioBootstrap(services).run();
      await tester.pumpWidget(_slot(ads));

      consent.allowAds = false;
      await StudioBootstrap(services).showPrivacyOptions();
      await tester.pump();
      consent.allowAds = true;
      await StudioBootstrap(services).showPrivacyOptions();
      await tester.pump();

      expect(ads.isReady, isTrue);
      expect(ads.banners, hasLength(2));
    });

    testWidgets('the settings "Privacy options" tile applies the choice', (
      tester,
    ) async {
      final consent = FakeConsentService(
        allowAds: true,
        privacyOptionsRequired: true,
      );
      final ads = FakeAdsService();
      final services = _services(consent, ads);
      await StudioBootstrap(services).run();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudioSettingsTiles(services: services, appName: 'Test'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      consent.allowAds = false;
      await tester.tap(find.text('Privacy options'));
      await tester.pumpAndSettle();

      expect(consent.calls, contains('showPrivacyOptions'));
      expect(ads.isReady, isFalse);
    });

    test('a failing consent check disables ads (any doubt: off)', () async {
      final ads = FakeAdsService();
      final services = _services(_ThrowingConsent(), ads);
      await ads.initialize();
      await StudioBootstrap(services).applyConsent();
      expect(ads.isReady, isFalse);
    });
  });

  group('failed banner ownership', () {
    testWidgets('BannerSlot disposes a failed banner exactly once', (
      tester,
    ) async {
      final ads = BannerFakeAds();
      await ads.initialize();
      await tester.pumpWidget(_slot(ads));
      expect(ads.lastPassedOnFailed, isTrue);

      ads.lastOnFailed!();
      await tester.pump();
      expect(ads.banners.single.disposeCount, 1);

      // No retry loop on parent rebuilds, and no second dispose later.
      await tester.pumpWidget(_slot(ads));
      ads.lastOnFailed!(); // Late duplicate callback is ignored.
      await tester.pumpWidget(const SizedBox());
      await ads.disable();
      expect(ads.banners, hasLength(1));
      expect(ads.banners.single.disposeCount, 1);
    });

    test(
      'service does not dispose a failed banner when the caller owns it',
      () {
        var failed = 0;
        final banner = CountingBanner();
        GoogleAdsService.bannerListener(
          onLoaded: () {},
          onFailed: () => failed++,
        ).onAdFailedToLoad!(banner, _LoadError());
        expect(failed, 1);
        expect(banner.disposeCount, 0);
      },
    );

    test('legacy createBanner callers without onFailed: service disposes', () {
      final banner = CountingBanner();
      GoogleAdsService.bannerListener(onLoaded: () {})
          .onAdFailedToLoad!(banner, _LoadError());
      expect(banner.disposeCount, 1);
    });
  });
}

class _ThrowingConsent extends FakeConsentService {
  @override
  Future<bool> canRequestAds() => Future.error(StateError('UMP down'));
}
