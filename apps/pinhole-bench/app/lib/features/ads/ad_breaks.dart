import 'package:studio_core/studio_core.dart';

/// The only interstitial placement in Needle Hour: leaving Countdown after
/// at least one frame has completed since the last break (spec "Ads").
///
/// - Never at the moment a frame ends: completing a frame only counts it.
/// - Never while a frame is still running (the shutter is open).
/// - Never in the first session (the shared pacer alone would allow one
///   90 s in), and ≥ 90 s apart (InterstitialPacer).
class AdBreaks {
  AdBreaks(this.services);

  final StudioServices services;
  int _completedSinceBreak = 0;

  int get completedSinceBreak => _completedSinceBreak;

  void recordCompletedFrame() => _completedSinceBreak++;

  Future<bool> leftCountdown({required bool frameRunning}) async {
    if (frameRunning) return false;
    if (_completedSinceBreak < 1) return false;
    if (services.session.isFirstSession) return false;
    final shown = await services.ads.maybeShowInterstitial(
      isFirstSession: false,
    );
    if (shown) _completedSinceBreak = 0;
    return shown;
  }
}
