import 'package:studio_core/studio_core.dart';

/// The game's only interstitial placement: leaving the Results card, after
/// every 2nd completed shift, at least 180 s apart, never in the first
/// session and never mid-shift (spec "Ads").
///
/// The 180 s gap is enforced here and again by the studio_core
/// [InterstitialPacer] that `main.dart` configures with the same interval.
class AdBreaks {
  AdBreaks(this.services, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const Duration minGap = Duration(seconds: 180);
  static const int everyNthShift = 2;

  final StudioServices services;
  final DateTime Function() _clock;
  int _completedSinceAd = 0;
  DateTime? _lastShown;

  int get completedSinceAd => _completedSinceAd;

  /// Call when a shift reaches the whistle (or an Overtime run ends).
  void shiftCompleted() => _completedSinceAd++;

  /// Call when the player leaves the Results card. True if an ad showed.
  Future<bool> leavingResults() async {
    if (services.session.isFirstSession) return false;
    if (_completedSinceAd < everyNthShift) return false;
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
