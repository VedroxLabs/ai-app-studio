import 'tuning.dart';

/// Stars and score (spec "Reward economy").
///
/// - 1 star: reached the whistle (unlocks the next shift),
/// - 2 stars: and peak <= 85 %,
/// - 3 stars: and peak <= 70 %.
int starsFor({required bool reachedWhistle, required double peak}) {
  if (!reachedWhistle) return 0;
  if (peak <= Tuning.threeStarPeak) return 3;
  if (peak <= Tuning.twoStarPeak) return 2;
  return 1;
}

/// Peak pressure as a whole percent, rounded up so a run never scores
/// better than it was.
int peakPercent(double peak) => peak.ceil().clamp(0, 100);

/// Shift score = bleeds x 100 + (100 - peak) x 10.
int shiftScore({required int bleeds, required double peak}) =>
    bleeds * 100 + (100 - peakPercent(peak)) * 10;

/// Overtime score = seconds survived + bleeds x 10.
int overtimeScore({required double seconds, required int bleeds}) =>
    seconds.floor() + bleeds * 10;
