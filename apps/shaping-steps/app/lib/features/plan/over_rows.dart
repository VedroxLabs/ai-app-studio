/// (b) Spread increases or decreases over many rows (two-interval method).
library;

import 'in_row.dart';
import 'plan_models.dart';

/// "Every [every]th row, [times] times".
class IntervalRun {
  const IntervalRun(this.every, this.times);

  final int every;
  final int times;

  @override
  bool operator ==(Object other) =>
      other is IntervalRun && other.every == every && other.times == times;

  @override
  int get hashCode => Object.hash(every, times);

  @override
  String toString() => 'every $every x$times';
}

class OverRowsPlan {
  OverRowsPlan._({
    required this.start,
    required this.target,
    required this.rows,
    required this.perRow,
    required this.runs,
    required this.shapingRows,
    required this.countsAfterRow,
  }) : _shapingSet = shapingRows.toSet();

  final int start;
  final int target;
  final int rows;

  /// Stitches changed on each shaping row.
  final int perRow;

  /// The two-interval summary, longer interval first.
  final List<IntervalRun> runs;

  /// 1-based row numbers that carry shaping, ascending.
  final List<int> shapingRows;

  /// Stitch count after each row; `countsAfterRow[i]` is after row `i + 1`.
  final List<int> countsAfterRow;

  final Set<int> _shapingSet;

  bool get isIncrease => target > start;

  /// O(1) lookup, so building a plan stays O(rows).
  bool isShapingRow(int row) => _shapingSet.contains(row);

  /// Stitch count before working [row] (1-based).
  int countBeforeRow(int row) => row <= 1 ? start : countsAfterRow[row - 2];

  /// The first shaping row at or after [row], or null.
  int? nextShapingRowFrom(int row) {
    for (final r in shapingRows) {
      if (r >= row) return r;
    }
    return null;
  }

  bool get isConsistent {
    if (shapingRows.isEmpty || countsAfterRow.length != rows) return false;
    for (var i = 1; i < shapingRows.length; i++) {
      if (shapingRows[i] <= shapingRows[i - 1]) return false;
    }
    if (shapingRows.first < 1 || shapingRows.last > rows) return false;
    final delta = isIncrease ? perRow : -perRow;
    var count = start;
    for (var row = 1; row <= rows; row++) {
      if (isShapingRow(row)) count += delta;
      if (count < 1 || countsAfterRow[row - 1] != count) return false;
    }
    final runRows = sumOf(runs.map((r) => r.every * r.times));
    final runTimes = sumOf(runs.map((r) => r.times));
    return count == target &&
        runTimes == shapingRows.length &&
        runRows == shapingRows.last &&
        shapingRows.length * perRow == (target - start).abs();
  }
}

/// Plans `|target - start|` changes over [rows] rows, [perRow] stitches per
/// shaping row, using intervals `a` and `a + 1` so the last shaping row is
/// exactly row [rows] and none falls after it.
///
/// For [Placement.evenly] every shaping row must also be workable as an
/// in-row spread; that is checked with [spaceInRow].
OverRowsPlan shapeOverRows({
  required int start,
  required int target,
  required int rows,
  required int perRow,
  Placement placement = Placement.eachEnd,
  Craft craft = Craft.knit,
  Fabric fabric = Fabric.flat,
}) {
  if (start < 1) throw const PlanException(PlanErrorCode.startTooSmall);
  if (target < 1) throw const PlanException(PlanErrorCode.targetTooSmall);
  if (start == target) throw const PlanException(PlanErrorCode.noChange);
  if (rows < 1) throw const PlanException(PlanErrorCode.rowsTooSmall);
  checkStitchLimit([start, target]);
  if (rows > PlanLimits.maxRows) {
    throw const PlanException(PlanErrorCode.rowsOverLimit, {
      'max': PlanLimits.maxRows,
    });
  }
  if (perRow < 1) throw const PlanException(PlanErrorCode.perRowTooSmall);

  final change = (target - start).abs();
  if (change % perRow != 0) {
    throw PlanException(PlanErrorCode.notDivisible, {
      'change': change,
      'perRow': perRow,
    });
  }
  final n = change ~/ perRow;
  if (n > rows) {
    throw PlanException(PlanErrorCode.tooFewRows, {
      'needed': n,
      'rows': rows,
      'change': change,
    });
  }

  final a = rows ~/ n;
  final longer = rows - n * a; // intervals of a + 1
  final shorter = n - longer; // intervals of a
  final runs = [
    if (longer > 0) IntervalRun(a + 1, longer),
    if (shorter > 0) IntervalRun(a, shorter),
  ];

  final shapingRows = <int>[];
  var row = 0;
  for (final run in runs) {
    for (var i = 0; i < run.times; i++) {
      row += run.every;
      shapingRows.add(row);
    }
  }

  final increase = target > start;
  final shapingSet = shapingRows.toSet();
  final counts = <int>[];
  var count = start;
  for (var r = 1; r <= rows; r++) {
    if (shapingSet.contains(r)) {
      if (placement == Placement.evenly) {
        // Throws tooManyInRow if this row can't take the spread.
        spaceInRow(
          start: count,
          target: increase ? count + perRow : count - perRow,
          craft: craft,
          fabric: fabric,
        );
      }
      count += increase ? perRow : -perRow;
    }
    counts.add(count);
  }

  final plan = OverRowsPlan._(
    start: start,
    target: target,
    rows: rows,
    perRow: perRow,
    runs: List.unmodifiable(runs),
    shapingRows: List.unmodifiable(shapingRows),
    countsAfterRow: List.unmodifiable(counts),
  );
  if (!plan.isConsistent) {
    throw StitchCountError('Over-rows plan $start -> $target / $rows failed');
  }
  return plan;
}
