/// (c) Space buttonholes evenly along a band with equal edge margins.
library;

import 'plan_models.dart';

class ButtonholePlan {
  ButtonholePlan._({
    required this.bandSts,
    required this.holes,
    required this.holeSts,
    required this.spaces,
  });

  final int bandSts;
  final int holes;
  final int holeSts;

  /// Plain stitches: `[edge margin, gap, gap, ..., edge margin]`, length
  /// `holes + 1`.
  final List<int> spaces;

  int get leftMargin => spaces.first;
  int get rightMargin => spaces.last;
  List<int> get gaps => spaces.sublist(1, spaces.length - 1);

  int get stitchesWorked => sumOf(spaces) + holes * holeSts;

  bool get isConsistent {
    if (spaces.length != holes + 1) return false;
    if (stitchesWorked != bandSts) return false;
    if (spaces.any((s) => s < 1)) return false;
    if ((leftMargin - rightMargin).abs() > 1) return false;
    final g = gaps;
    if (g.isNotEmpty) {
      final hi = g.reduce((a, b) => a > b ? a : b);
      final lo = g.reduce((a, b) => a < b ? a : b);
      if (hi - lo > 1) return false;
    }
    return true;
  }
}

/// Places [holes] buttonholes of [holeSts] stitches each on a band of
/// [bandSts] stitches. Plain stitches are split into `holes + 1` spaces
/// (two edge margins plus the gaps between holes) that differ by at most 1.
/// Extra stitches go to the gaps first, spread evenly, and any last one to
/// the closing margin, so the margins differ by at most 1.
ButtonholePlan spaceButtonholes({
  required int bandSts,
  required int holes,
  int holeSts = 2,
}) {
  if (bandSts < 1) throw const PlanException(PlanErrorCode.startTooSmall);
  if (holes < 1) throw const PlanException(PlanErrorCode.holesTooFew);
  if (holeSts < 1) throw const PlanException(PlanErrorCode.holeSizeInvalid);
  checkStitchLimit([bandSts]);
  if (holes > PlanLimits.maxHoles) {
    throw const PlanException(PlanErrorCode.holesOverLimit, {
      'max': PlanLimits.maxHoles,
    });
  }
  if (holeSts > PlanLimits.maxHoleSts) {
    throw const PlanException(PlanErrorCode.holeSizeOverLimit, {
      'max': PlanLimits.maxHoleSts,
    });
  }

  final minBand = holes * holeSts + holes + 1;
  if (bandSts < minBand) {
    throw PlanException(PlanErrorCode.bandTooNarrow, {'min': minBand});
  }

  final plain = bandSts - holes * holeSts;
  final spaceCount = holes + 1;
  final q = plain ~/ spaceCount;
  final r = plain % spaceCount;
  final gapCount = holes - 1;
  final gapExtras = r < gapCount ? r : gapCount;
  final marginExtra = r - gapExtras; // 0 or 1

  final gaps = <int>[
    for (var i = 0; i < gapCount; i++)
      q + ((i + 1) * gapExtras ~/ gapCount - i * gapExtras ~/ gapCount),
  ];
  final plan = ButtonholePlan._(
    bandSts: bandSts,
    holes: holes,
    holeSts: holeSts,
    spaces: List.unmodifiable([q, ...gaps, q + marginExtra]),
  );
  if (!plan.isConsistent) {
    throw StitchCountError('Buttonhole plan $holes on $bandSts failed');
  }
  return plan;
}
