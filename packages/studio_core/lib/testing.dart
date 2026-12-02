/// Fakes for widget and unit tests in apps and games.
///
/// `import 'package:studio_core/testing.dart';`
library;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final ValueNotifier<bool> _readiness = ValueNotifier<bool>(false);
  bool get _ready => _readiness.value;
  bool _sessionStarted = false;
  int initializeCalls = 0;
  int disableCalls = 0;
  int interstitialsShown = 0;
  int bannersCreated = 0;
  int rewardedRequests = 0;

  /// What [showRewarded] reports while ads are ready. [onReward] is called
  /// only for [RewardedResult.rewarded]. When ads are not ready it always
  /// reports [RewardedResult.unavailable].
  RewardedResult rewardedResult = RewardedResult.rewarded;

  /// Shared log so tests can assert ordering against [FakeConsentService].
  List<String>? orderLog;

  @override
  bool get isReady => _ready;

  @override
  ValueListenable<bool> get readiness => _readiness;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    orderLog?.add('ads.initialize');
    if (!_sessionStarted) {
      _sessionStarted = true;
      pacer.startSession();
    }
    _readiness.value = true;
  }

  @override
  Future<void> disable() async {
    disableCalls++;
    orderLog?.add('ads.disable');
    _readiness.value = false;
  }

  @override
  BannerAd? createBanner({
    required void Function() onLoaded,
    void Function()? onFailed,
  }) {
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
  Future<RewardedResult> showRewarded({
    required void Function() onReward,
  }) async {
    rewardedRequests++;
    if (!_ready) return RewardedResult.unavailable;
    if (rewardedResult == RewardedResult.rewarded) onReward();
    return rewardedResult;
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

/// Mocks the storage behind the real [PrefsSessionTracker], so tests can use
/// the production tracker (which reports "first session" until `start()`)
/// without depending on `shared_preferences` themselves. 0 means a fresh
/// install.
@visibleForTesting
void mockPreviousSessions(int previousSessions) {
  // This library is test-only support (never imported by app code).
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    if (previousSessions > 0) 'studio.session_count': previousSessions,
  });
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
