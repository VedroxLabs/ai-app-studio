import 'package:studio_core/studio_core.dart';

/// The game's only interstitial placement: leaving the Results card, after
/// every 3rd completed chase (caught or escaped), at least 180 s apart,
/// never in the first session and never mid-chase (spec "Ads").
///
/// The 180 s gap is enforced here and again by the studio_core
/// [InterstitialPacer] that `main.dart` configures with the same interval.
class AdBreaks {
  AdBreaks(this.services, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const Duration minGap = Duration(seconds: 180);
  static const int everyNthChase = 3;

  final StudioServices services;
  final DateTime Function() _clock;
  int _completedSinceAd = 0;
  DateTime? _lastShown;

  int get completedSinceAd => _completedSinceAd;

  /// Call when a chase ends and the Results card shows.
  void chaseCompleted() => _completedSinceAd++;

  /// Call when the player leaves the Results card. True if an ad showed.
  Future<bool> leavingResults() async {
    if (services.session.isFirstSession) return false;
    if (_completedSinceAd < everyNthChase) return false;
    final now = _clock();
    final last = _lastShown;
    if (last != null && now.difference(last) < minGap) return false;
    bool shown;
    try {
      shown = await services.ads.maybeShowInterstitial(isFirstSession: false);
    } catch (_) {
      shown = false; // Ads must never break the game.
    }
    if (shown) {
      _lastShown = now;
      _completedSinceAd = 0;
    }
    return shown;
  }
}
