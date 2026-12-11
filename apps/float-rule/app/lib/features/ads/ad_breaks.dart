import 'package:studio_core/studio_core.dart';

import '../progress/progress_store.dart';

/// The game's only interstitial placement: Complete → Next.
///
/// On top of the shared [InterstitialPacer] (≥ 90 s apart) the spec adds:
/// never before level 3 is finished, and at least [minLevelsApart] levels
/// between interstitials. Studio rule (same as our other apps): no
/// interstitial at all in the user's first session, read lazily from the
/// studio_core [SessionTracker].
class AdBreaks {
  AdBreaks({required this.services, required this.store});

  static const int minLevelsApart = 2;

  final StudioServices services;
  final ProgressStore store;
  int _levelsSinceLast = 0;

  /// Call when a level is finished.
  void levelCompleted() => _levelsSinceLast++;

  /// Call when the player taps Next. Returns true if an ad was shown.
  Future<bool> beforeNextLevel() async {
    if (!store.adsAllowed) return false;
    if (services.session.isFirstSession) return false;
    if (_levelsSinceLast < minLevelsApart) return false;
    final shown = await services.ads.maybeShowInterstitial(
      isFirstSession: services.session.isFirstSession,
    );
    if (shown) _levelsSinceLast = 0;
    return shown;
  }

  /// Opt-in rewarded ads for hints: only after level 3, when ads are ready
  /// and the player can hold another hint.
  bool get canOfferRewardedHint =>
      store.adsAllowed && services.ads.isReady && store.canEarnHint;
}
