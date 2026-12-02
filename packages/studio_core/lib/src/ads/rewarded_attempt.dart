import 'dart:async';

/// What happened to an opt-in rewarded ad request. Returned by
/// `AdsService.showRewarded`.
enum RewardedResult {
  /// An ad was shown and the user earned the reward ([onReward] was called).
  rewarded,

  /// An ad was shown and closed before the reward was earned.
  notRewarded,

  /// No ad was shown: ads not ready, consent withdrawn, no fill, load
  /// error, load timeout, the ad failed to show, or another full-screen ad
  /// (interstitial or rewarded) was already in progress.
  unavailable,

  /// The app cancelled the request (`AdsService.cancelRewarded`) before an ad
  /// was shown, e.g. because the user left the screen. No ad was shown and
  /// none will be: a load that completes later is disposed. Apps normally
  /// show no message for this.
  cancelled;

  /// True if an ad actually appeared on screen.
  bool get wasShown => this == rewarded || this == notRewarded;
}

/// State machine for one rewarded ad request, driven by the Google Mobile
/// Ads load and full-screen callbacks. Kept separate from the SDK types so it
/// can be unit-tested (the SDK's `RewardedAd` cannot be constructed in tests).
/// Internal: not exported from `studio_core.dart` (only [RewardedResult] is).
///
/// Rules:
/// - [result] completes exactly once.
/// - Load failure, load timeout, ads disabled before load, or a show failure
///   complete with [RewardedResult.unavailable].
/// - An ad that loads after the timeout (or after ads were disabled) must not
///   be shown: [adLoaded] returns false and the caller disposes it.
/// - Once an ad is loaded there is no timeout: watching can take any time.
/// - [cancel] before the ad has loaded completes with
///   [RewardedResult.cancelled], and a later load is refused. Once the ad has
///   loaded (and is being shown) cancel is a no-op: a showing ad cannot be
///   retracted, and the user is not interacting with the app meanwhile.
/// - Dismissal completes with [RewardedResult.rewarded] if the reward came
///   first, else [RewardedResult.notRewarded]. On Android the SDK reports the
///   reward before dismissal. A reward reported after completion is still
///   honoured ([onReward] runs) but does not change [result].
class RewardedAttempt {
  RewardedAttempt({
    required this.onReward,
    required this.isReady,
    this.loadTimeout = defaultLoadTimeout,
    this.onSettled,
  });

  /// How long a rewarded ad may take to load before the request is treated
  /// as unavailable.
  static const Duration defaultLoadTimeout = Duration(seconds: 10);

  final void Function() onReward;
  final bool Function() isReady;
  final Duration loadTimeout;

  /// Called synchronously, once, when [result] completes. Used by the
  /// full-screen coordinator to clear its busy state without a microtask gap.
  final void Function(RewardedResult result)? onSettled;

  final Completer<RewardedResult> _done = Completer<RewardedResult>();
  Timer? _loadTimer;
  bool _loadSettled = false;
  bool _earned = false;

  Future<RewardedResult> get result => _done.future;

  bool get isComplete => _done.isCompleted;

  void _finish(RewardedResult r) {
    _loadTimer?.cancel();
    if (_done.isCompleted) return;
    _done.complete(r);
    onSettled?.call(r);
  }

  /// Starts the load timeout. Call right before requesting the ad.
  void start() {
    _loadTimer = Timer(loadTimeout, () {
      if (_loadSettled) return;
      _loadSettled = true;
      _finish(RewardedResult.unavailable);
    });
  }

  /// The ad loaded. Returns true if the caller should show it, false if the
  /// caller must dispose it instead (timed out, cancelled, already settled,
  /// or ads were disabled while loading).
  bool adLoaded() {
    if (_loadSettled || !isReady()) {
      _loadSettled = true;
      _finish(RewardedResult.unavailable);
      return false;
    }
    _loadSettled = true;
    _shown = true;
    _loadTimer?.cancel();
    return true;
  }

  /// True once the ad has loaded and was cleared to show.
  bool get isShowing => _shown;
  bool _shown = false;

  /// Cancels the request if no ad has loaded yet. Returns true if this call
  /// cancelled it; false if it was already settled (loaded and showing,
  /// failed, timed out or cancelled).
  bool cancel() {
    if (_loadSettled) return false;
    _loadSettled = true;
    _finish(RewardedResult.cancelled);
    return true;
  }

  /// The ad failed to load (or the load call threw).
  void loadFailed() {
    _loadSettled = true;
    _finish(RewardedResult.unavailable);
  }

  /// The user earned the reward. [onReward] runs at most once per attempt.
  void earned() {
    if (_earned) return;
    _earned = true;
    onReward();
    _loadTimer?.cancel();
  }

  /// The full-screen ad was closed.
  void dismissed() =>
      _finish(_earned ? RewardedResult.rewarded : RewardedResult.notRewarded);

  /// The ad failed to show (callback or `show()` threw).
  void showFailed() =>
      _finish(_earned ? RewardedResult.rewarded : RewardedResult.unavailable);
}
