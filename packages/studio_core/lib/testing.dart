/// Fakes for widget and unit tests in apps and games.
///
/// `import 'package:studio_core/testing.dart';`
library;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/ads/full_screen_coordinator.dart';
import 'src/ads/rewarded_attempt.dart';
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

/// Test double for [AdsService]. It runs the same full-screen rules as
/// `GoogleAdsService` (one full-screen ad at a time, rewarded load timeout,
/// cancel, late loads discarded), with the SDK replaced by switches:
/// - [rewardedResult]: how a rewarded load turns out.
/// - [holdRewardedLoad]: keep rewarded loads pending until
///   [completeRewardedLoad]. Never calling it models a load that never
///   completes (the request then ends by timeout or [cancelRewarded]).
/// - [holdInterstitial]: keep an interstitial on screen until
///   [dismissInterstitial].
///
/// Defaults reproduce the old behaviour: rewarded ads complete at once with
/// [RewardedResult.rewarded] and interstitials close at once.
class FakeAdsService implements AdsService {
  FakeAdsService({
    InterstitialPacer? pacer,
    this.rewardedLoadTimeout = RewardedAttempt.defaultLoadTimeout,
  }) : pacer = pacer ?? InterstitialPacer();

  final InterstitialPacer pacer;
  final Duration rewardedLoadTimeout;
  final ValueNotifier<bool> _readiness = ValueNotifier<bool>(false);
  bool get _ready => _readiness.value;
  late final FullScreenCoordinator _fullScreen = FullScreenCoordinator(
    isReady: () => _ready,
    rewardedLoadTimeout: rewardedLoadTimeout,
  );
  RewardedAttempt? _pendingLoad;
  bool _sessionStarted = false;
  int initializeCalls = 0;
  int disableCalls = 0;
  int interstitialsShown = 0;
  int bannersCreated = 0;
  int rewardedRequests = 0;

  /// Rewarded ads that actually appeared (loaded and cleared to show).
  int rewardedShown = 0;

  /// Rewarded loads that completed after timeout, cancel or consent
  /// withdrawal, and were disposed instead of shown.
  int lateRewardedDiscarded = 0;

  /// How a rewarded load turns out once it completes:
  /// - [RewardedResult.rewarded]: shown, reward earned, closed.
  /// - [RewardedResult.notRewarded]: shown, closed early.
  /// - [RewardedResult.unavailable]: load failed (no fill).
  /// - [RewardedResult.cancelled]: as if [cancelRewarded] ran mid-load.
  ///
  /// When ads are not ready or [isFullScreenBusy], [showRewarded] reports
  /// [RewardedResult.unavailable] regardless.
  RewardedResult rewardedResult = RewardedResult.rewarded;

  /// When true, rewarded loads stay pending until [completeRewardedLoad].
  bool holdRewardedLoad = false;

  /// When true, a shown interstitial stays on screen (and
  /// [isFullScreenBusy] stays true) until [dismissInterstitial].
  bool holdInterstitial = false;

  /// A rewarded load is pending (only with [holdRewardedLoad]).
  bool get isRewardedLoadPending => _pendingLoad != null;

  /// A rewarded request is loading or showing.
  bool get isRewardedInFlight => _fullScreen.isRewardedInFlight;

  /// An interstitial is on screen (only with [holdInterstitial]).
  bool get isInterstitialShowing => _fullScreen.isInterstitialShowing;

  /// Completes the pending rewarded load with [rewardedResult]. If the
  /// request already ended (timeout, cancel, consent withdrawn) the ad is
  /// discarded: [lateRewardedDiscarded] goes up and nothing is shown.
  void completeRewardedLoad() {
    final attempt = _pendingLoad;
    if (attempt == null) throw StateError('No rewarded load is pending.');
    _pendingLoad = null;
    _deliverRewarded(attempt);
  }

  /// Closes an interstitial held by [holdInterstitial].
  void dismissInterstitial() => _fullScreen.endInterstitial();

  void _deliverRewarded(RewardedAttempt attempt) {
    switch (rewardedResult) {
      case RewardedResult.unavailable:
        attempt.loadFailed();
      case RewardedResult.cancelled:
        attempt.cancel();
      case RewardedResult.rewarded:
      case RewardedResult.notRewarded:
        if (!attempt.adLoaded()) {
          lateRewardedDiscarded++;
          return;
        }
        rewardedShown++;
        if (rewardedResult == RewardedResult.rewarded) attempt.earned();
        attempt.dismissed();
    }
  }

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
    if (!_ready || _fullScreen.isBusy) return false;
    if (!pacer.canShow(isFirstSession: isFirstSession)) return false;
    if (!_fullScreen.tryBeginInterstitial()) return false;
    pacer.recordShown();
    interstitialsShown++;
    if (!holdInterstitial) _fullScreen.endInterstitial();
    return true;
  }

  @override
  bool get isFullScreenBusy => _fullScreen.isBusy;

  @override
  bool cancelRewarded() => _fullScreen.cancelRewarded();

  @override
  Future<RewardedResult> showRewarded({required void Function() onReward}) {
    rewardedRequests++;
    return _fullScreen.requestRewarded(
      onReward: onReward,
      load: (attempt) {
        if (holdRewardedLoad) {
          _pendingLoad = attempt;
        } else {
          _deliverRewarded(attempt);
        }
      },
    );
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
