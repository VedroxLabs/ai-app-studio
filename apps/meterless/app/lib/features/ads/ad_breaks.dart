import 'package:studio_core/studio_core.dart';

/// The game's only interstitial placement: leaving the Contact sheet (to
/// Home or the next roll). Never during a roll. Spacing (>= 90 s) comes from
/// the studio_core InterstitialPacer; no interstitial at all in the first
/// session (studio_core SessionTracker, read lazily).
class AdBreaks {
  AdBreaks(this.services);

  final StudioServices services;

  /// Call when the player leaves the Contact sheet. True if an ad showed.
  Future<bool> leavingContactSheet() async {
    if (services.session.isFirstSession) return false;
    try {
      return await services.ads.maybeShowInterstitial(isFirstSession: false);
    } catch (_) {
      return false; // Ads must never break the game.
    }
  }
}

/// Opt-in rewarded request. Never throws; any error reads as unavailable.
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
