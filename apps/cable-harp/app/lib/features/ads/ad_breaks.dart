import 'package:studio_core/studio_core.dart';

/// The game's only interstitial placement: leaving the Melody card, after
/// every 2nd completed span, at least 180 s apart, never in the first
/// session, never mid-span, and never on return from the share sheet
/// (spec "Ads").
///
/// The 180 s gap is enforced here and again by the studio_core
/// [InterstitialPacer] that `main.dart` configures with the same interval.
class AdBreaks {
  AdBreaks(this.services, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const Duration minGap = Duration(seconds: 180);
  static const int everyNthSpan = 2;

  final StudioServices services;
  final DateTime Function() _clock;
  int _completedSinceAd = 0;
  DateTime? _lastShown;

  int get completedSinceAd => _completedSinceAd;

  /// Call when a span reaches its tower (or a Long Span run ends).
  void spanCompleted() => _completedSinceAd++;

  /// Call when the player leaves the Melody card. [sharedOnCard]: the share
  /// sheet was opened from this card, so no ad follows it. True if an ad
  /// showed.
  Future<bool> leavingMelodyCard({bool sharedOnCard = false}) async {
    if (sharedOnCard) return false;
    if (services.session.isFirstSession) return false;
    if (_completedSinceAd < everyNthSpan) return false;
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
