/// (a) Increase or decrease evenly across a single row or round.
library;

import 'plan_models.dart';

/// A balanced spread of increases or decreases across one row.
///
/// The row is worked as: `segments[0]` plain stitches, one change,
/// `segments[1]` plain stitches, one change, ... When worked flat there is
/// one more segment than changes (the stitches after the last change).
class InRowPlan {
  InRowPlan._({
    required this.start,
    required this.target,
    required this.craft,
    required this.fabric,
    required this.segments,
  });

  final int start;
  final int target;
  final Craft craft;
  final Fabric fabric;
  final List<int> segments;

  bool get isIncrease => target > start;
  int get changes => (target - start).abs();

  /// Stitches of the old row each change uses up.
  int get consumedPerChange => stitchesConsumed(craft, increase: isIncrease);

  /// Stitches each change leaves on the needle or hook.
  int get producedPerChange => stitchesProduced(craft, increase: isIncrease);

  /// Plain stitches before each change (one entry per change).
  List<int> get beforeChanges => segments.sublist(0, changes);

  /// Plain stitches after the last change (always 0 in the round).
  int get trailing => segments.length > changes ? segments.last : 0;

  /// Old stitches this plan works through. Must equal [start].
  int get stitchesWorked => sumOf(segments) + changes * consumedPerChange;

  /// Stitches left after working this plan. Must equal [target].
  int get stitchesAfter => sumOf(segments) + changes * producedPerChange;

  /// Whether the plan passes the stitch-count check.
  bool get isConsistent =>
      stitchesWorked == start &&
      stitchesAfter == target &&
      segments.length == (fabric == Fabric.round ? changes : changes + 1) &&
      segments.every((s) => s >= 0) &&
      (segments.reduce((a, b) => a > b ? a : b) -
              segments.reduce((a, b) => a < b ? a : b)) <=
          1;
}

/// Old stitches used by one change. Knit M1 is made between stitches (0);
/// crochet "2 sts in next st" uses 1; any decrease works 2 together.
int stitchesConsumed(Craft craft, {required bool increase}) {
  if (!increase) return 2;
  return craft == Craft.knit ? 0 : 1;
}

/// Stitches produced by one change.
int stitchesProduced(Craft craft, {required bool increase}) {
  if (!increase) return 1;
  return craft == Craft.knit ? 1 : 2;
}

/// The most changes [start] stitches can take in one row.
int maxChangesInRow(
  int start,
  Craft craft,
  Fabric fabric, {
  required bool increase,
}) {
  if (!increase) return start ~/ 2;
  if (craft == Craft.crochet) return start;
  // Knit M1 needs at least one stitch in every gap.
  return fabric == Fabric.round ? start : start - 1;
}

/// Spreads `|target - start|` changes as evenly as possible across one row.
///
/// Throws [PlanException] for impossible input. Every returned plan has
/// passed the stitch-count check.
InRowPlan spaceInRow({
  required int start,
  required int target,
  Craft craft = Craft.knit,
  Fabric fabric = Fabric.round,
}) {
  if (start < 1) throw const PlanException(PlanErrorCode.startTooSmall);
  if (target < 1) throw const PlanException(PlanErrorCode.targetTooSmall);
  if (start == target) throw const PlanException(PlanErrorCode.noChange);
  checkStitchLimit([start, target]);

  final increase = target > start;
  final changes = (target - start).abs();
  final max = maxChangesInRow(start, craft, fabric, increase: increase);
  if (changes > max) {
    throw PlanException(PlanErrorCode.tooManyInRow, {
      'max': max,
      'changes': changes,
    });
  }

  final gaps = fabric == Fabric.round ? changes : changes + 1;
  final plain = start - changes * stitchesConsumed(craft, increase: increase);
  final plan = InRowPlan._(
    start: start,
    target: target,
    craft: craft,
    fabric: fabric,
    segments: List.unmodifiable(balancedSplit(plain, gaps)),
  );
  if (!plan.isConsistent) {
    throw StitchCountError(
      'In-row plan $start -> $target failed: worked ${plan.stitchesWorked}, '
      'after ${plan.stitchesAfter}',
    );
  }
  return plan;
}
