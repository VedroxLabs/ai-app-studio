import 'package:studio_core/studio_core.dart';

export 'package:studio_core/studio_core.dart' show RewardedResult;

/// Requests an opt-in rewarded ad for a hint and reports what happened.
///
/// Thin wrapper over `AdsService.showRewarded`, which reports the outcome
/// from the SDK's load and full-screen callbacks (no lifecycle heuristics):
/// - [RewardedResult.rewarded]: ad shown, [onReward] was called.
/// - [RewardedResult.notRewarded]: ad shown and closed early; no message.
/// - [RewardedResult.unavailable]: no ad showed (not ready, no fill, load
///   error or timeout, show failure). `studio_core` disposes any ad that
///   loads after its timeout, so a late ad can never appear. Also returned
///   at once while another full-screen ad (an interstitial) is in progress.
/// - [RewardedResult.cancelled]: `AdsService.cancelRewarded` was called
///   before the ad loaded (e.g. the user left the screen); no message.
///
/// Never throws: an unexpected error is reported as unavailable.
Future<RewardedResult> requestRewarded(
  AdsService ads, {
  required void Function() onReward,
}) async {
  if (!ads.isReady) return RewardedResult.unavailable;
  try {
    return await ads.showRewarded(onReward: onReward);
  } catch (_) {
    return RewardedResult.unavailable;
  }
}
