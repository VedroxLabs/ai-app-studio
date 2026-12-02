/// Fakes for widget and unit tests in apps and games.
///
/// `import 'package:studio_core/testing.dart';`
library;

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'studio_core.dart';

class FakeConsentService implements ConsentService {
  FakeConsentService({
    this.allowAds = true,
    this.privacyOptionsRequired = false,
  });

  bool allowAds;
  bool privacyOptionsRequired;
  final List<String> calls = [];

  @override
  Future<void> gatherConsent() async => calls.add('gatherConsent');

  @override
  Future<bool> canRequestAds() async {
    calls.add('canRequestAds');
    return allowAds;
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async => privacyOptionsRequired;

  @override
  Future<void> showPrivacyOptions() async => calls.add('showPrivacyOptions');
}

class FakeAdsService implements AdsService {
  FakeAdsService({InterstitialPacer? pacer})
    : pacer = pacer ?? InterstitialPacer();

  final InterstitialPacer pacer;
  bool _ready = false;
  int initializeCalls = 0;
  int interstitialsShown = 0;
  int bannersCreated = 0;

  /// Shared log so tests can assert ordering against [FakeConsentService].
  List<String>? orderLog;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    orderLog?.add('ads.initialize');
    _ready = true;
    pacer.startSession();
  }

  @override
  BannerAd? createBanner({required void Function() onLoaded}) {
    bannersCreated++;
    return null; // No platform views in tests.
  }

  @override
  Future<bool> maybeShowInterstitial({required bool isFirstSession}) async {
    if (!_ready || !pacer.canShow(isFirstSession: isFirstSession)) {
      return false;
    }
    pacer.recordShown();
    interstitialsShown++;
    return true;
  }

  @override
  Future<void> showRewarded({required void Function() onReward}) async {
    if (_ready) onReward();
  }
}

class FakeSessionTracker implements SessionTracker {
  FakeSessionTracker({this.firstSession = false});

  bool firstSession;

  @override
  bool get isFirstSession => firstSession;

  @override
  Future<void> start() async {}
}

class RecordingAnalyticsService implements AnalyticsService {
  final List<String> events = [];

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) =>
      events.add(name);

  @override
  void logScreen(String screenName) => events.add('screen:$screenName');
}

/// Fully faked [StudioServices] for tests.
StudioServices fakeStudioServices({
  bool allowAds = true,
  bool firstSession = false,
}) => StudioServices(
  consent: FakeConsentService(allowAds: allowAds),
  ads: FakeAdsService(),
  analytics: RecordingAnalyticsService(),
  session: FakeSessionTracker(firstSession: firstSession),
  privacyPolicyUrl: 'https://example.com/privacy',
);
