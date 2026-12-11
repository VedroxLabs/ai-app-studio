import 'rewarded_attempt.dart';

/// SDK-free rules for full-screen ads, shared by `GoogleAdsService` and
/// `FakeAdsService` so tests exercise the production logic.
/// Internal: not exported from `studio_core.dart`.
///
/// At most one full-screen ad is in progress at a time:
/// - While a rewarded request is loading or showing, no interstitial may
///   start ([tryBeginInterstitial] returns false) and a second rewarded
///   request is refused.
/// - While an interstitial is showing, [requestRewarded] returns
///   [RewardedResult.unavailable] without loading anything.
/// - [cancelRewarded] cancels an in-flight rewarded request that has not
///   shown yet; a load that completes later is disposed by the caller.
class FullScreenCoordinator {
  FullScreenCoordinator({
    required this.isReady,
    this.rewardedLoadTimeout = RewardedAttempt.defaultLoadTimeout,
  });

  final bool Function() isReady;
  final Duration rewardedLoadTimeout;

  RewardedAttempt? _rewarded;
  bool _interstitialShowing = false;

  /// A rewarded request is loading or its ad is on screen.
  bool get isRewardedInFlight => _rewarded != null;

  /// An interstitial is on screen (from show until dismissed or failed).
  bool get isInterstitialShowing => _interstitialShowing;

  /// Any full-screen ad is loading (rewarded) or showing.
  bool get isBusy => isRewardedInFlight || _interstitialShowing;

  /// Starts a rewarded request unless ads are not ready or another
  /// full-screen ad is in progress (then [RewardedResult.unavailable] with
  /// no load). [load] must start the SDK load and report back through the
  /// given attempt; if it throws the request is unavailable.
  Future<RewardedResult> requestRewarded({
    required void Function() onReward,
    required void Function(RewardedAttempt attempt) load,
  }) {
    if (!isReady() || isBusy) {
      return Future.value(RewardedResult.unavailable);
    }
    late final RewardedAttempt attempt;
    attempt = RewardedAttempt(
      onReward: onReward,
      isReady: isReady,
      loadTimeout: rewardedLoadTimeout,
      onSettled: (_) {
        if (identical(_rewarded, attempt)) _rewarded = null;
      },
    );
    _rewarded = attempt;
    attempt.start();
    try {
      load(attempt);
    } catch (_) {
      attempt.loadFailed();
    }
    return attempt.result;
  }

  /// Cancels the in-flight rewarded request if its ad has not loaded yet.
  /// Returns true if a request was cancelled. Safe to call at any time.
  bool cancelRewarded() => _rewarded?.cancel() ?? false;

  /// Marks an interstitial as showing. Returns false (show nothing) if ads
  /// are not ready or another full-screen ad is in progress.
  bool tryBeginInterstitial() {
    if (!isReady() || isBusy) return false;
    _interstitialShowing = true;
    return true;
  }

  /// The interstitial was dismissed or failed to show.
  void endInterstitial() => _interstitialShowing = false;
}
