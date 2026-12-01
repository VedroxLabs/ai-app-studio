import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

void main() {
  test('consent is gathered before the ads SDK initialises', () async {
    final log = <String>[];
    final consent = _LoggingConsent(log, allowAds: true);
    final ads = FakeAdsService()..orderLog = log;
    final services = StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );

    await StudioBootstrap(services).run();

    expect(log, ['gatherConsent', 'canRequestAds', 'ads.initialize']);
    expect(ads.isReady, isTrue);
  });

  test('ads stay off when consent does not allow them', () async {
    final ads = FakeAdsService();
    final services = StudioServices(
      consent: FakeConsentService(allowAds: false),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );

    await StudioBootstrap(services).run();

    expect(ads.initializeCalls, 0);
    expect(ads.isReady, isFalse);
  });

  test('ad test IDs are the defaults', () {
    expect(AdUnitIds.fromEnvironment.usesTestIds, isTrue);
  });
}

class _LoggingConsent extends FakeConsentService {
  _LoggingConsent(this.log, {super.allowAds});

  final List<String> log;

  @override
  Future<void> gatherConsent() async => log.add('gatherConsent');

  @override
  Future<bool> canRequestAds() async {
    log.add('canRequestAds');
    return allowAds;
  }
}
