/// Yarn runway maths. Pure Dart: no Flutter imports, so it is unit-tested
/// directly.
///
/// The engine is unit-agnostic: pass every weight in the same unit (grams or
/// ounces) and the verdict is identical, because only ratios of weights are
/// used.
///
/// Spec acceptance criterion 1:
///   rows left = floor((remaining − bind-off) / per-row cost),
///   bind-off  = 1.5 × per-row cost (the allowance is a setting),
///   spare     = rows left − rows needed,
///   spare ≥ 2 → Makes it, 0–1 → Tight, < 0 → Short.
library;

import 'dart:math' as math;

enum Verdict { makesIt, tight, short }

Verdict verdictForSpare(int spare) {
  if (spare >= 2) return Verdict.makesIt;
  if (spare >= 0) return Verdict.tight;
  return Verdict.short;
}

const double defaultBindOffRows = 1.5;
const List<double> bindOffChoices = [1, 1.5, 2, 3];
const double maxMarginPercent = 15;
const int maxRowsNeeded = 99999;

/// Simulation stops after this many rows and reports "at least" this many.
const int simulationCap = 100000;

const double _eps = 1e-9;

/// floor() that ignores floating-point noise (e.g. 17.999999999 → 18).
int floorEps(double x) => (x + _eps).floor();

/// One ball of yarn (one colour) and its two weighings.
class YarnColour {
  const YarnColour({
    required this.before,
    required this.after,
    this.sampleRows = 1,
    double? remaining,
    this.stripeRows = 1,
    this.name = '',
  }) : remaining = remaining ?? after;

  /// Weight before working the sample rows.
  final double before;

  /// Weight right after working [sampleRows] rows.
  final double after;

  /// Rows (or rounds) worked between the two weighings.
  final int sampleRows;

  /// Weight now. Equals [after] until the ball is weighed again.
  final double remaining;

  /// Rows of this colour in each stripe repeat. Ignored for one colour.
  final int stripeRows;

  final String name;

  /// Measured cost of one row at the sample's stitch count.
  double get perRow => (before - after) / sampleRows;

  YarnColour copyWith({double? remaining, String? name}) => YarnColour(
    before: before,
    after: after,
    sampleRows: sampleRows,
    remaining: remaining ?? this.remaining,
    stripeRows: stripeRows,
    name: name ?? this.name,
  );
}

/// Rows that get longer or shorter: "[change] sts every [every] rows".
///
/// The first shaping row is [every] rows after the current row, then every
/// [every] rows after that. Cost scales linearly with the stitch count.
class Shaping {
  const Shaping({
    required this.sampleStitches,
    required this.change,
    required this.every,
    int? stitchesNow,
  }) : stitchesNow = stitchesNow ?? sampleStitches;

  /// Stitches in the row that was weighed.
  final int sampleStitches;

  /// Stitches on the needle now (changes after a re-weigh).
  final int stitchesNow;

  /// Stitches added (+) or removed (−) on each shaping row.
  final int change;

  /// Rows between shaping rows.
  final int every;

  /// Raw stitch count on future row [i] (1 = the next row). May be < 1.
  int rawStitchesOnRow(int i) => stitchesNow + change * (i ~/ every);

  int stitchesOnRow(int i) => math.max(1, rawStitchesOnRow(i));

  /// Row cost multiplier relative to the weighed row.
  double factorOnRow(int i) => stitchesOnRow(i) / sampleStitches;

  Shaping copyWith({int? stitchesNow}) => Shaping(
    sampleStitches: sampleStitches,
    change: change,
    every: every,
    stitchesNow: stitchesNow ?? this.stitchesNow,
  );
}

class RunwayInput {
  const RunwayInput({
    required this.colours,
    required this.rowsNeeded,
    this.shaping,
    this.marginPercent = 0,
    this.bindOffRows = defaultBindOffRows,
  });

  /// One entry for a single ball; two or more for stripes, in the order
  /// they are worked starting from the next row.
  final List<YarnColour> colours;

  /// Rows still to work before the bind-off.
  final int rowsNeeded;

  final Shaping? shaping;

  /// "Play it safe": every row is assumed to use this much more yarn.
  final double marginPercent;

  /// Bind-off allowance, in rows' worth of yarn.
  final double bindOffRows;

  bool get isStriped => colours.length > 1;
}

enum RunwayProblem {
  noColours,
  beforeNotPositive,
  afterNegative,
  afterNotLess,
  sampleRowsTooFew,
  remainingNegative,
  stripeRowsTooFew,
  rowsNeededNegative,
  rowsNeededTooMany,
  marginOutOfRange,
  bindOffOutOfRange,
  stitchesTooFew,
  everyTooFew,
  shapingRunsOut,
}

class RunwayIssue {
  const RunwayIssue(this.problem, [this.colour]);

  final RunwayProblem problem;

  /// Index of the colour the problem belongs to, if any.
  final int? colour;

  @override
  bool operator ==(Object other) =>
      other is RunwayIssue &&
      other.problem == problem &&
      other.colour == colour;

  @override
  int get hashCode => Object.hash(problem, colour);

  @override
  String toString() => 'RunwayIssue($problem, $colour)';
}

class RunwayException implements Exception {
  const RunwayException(this.issues);

  final List<RunwayIssue> issues;

  @override
  String toString() => 'RunwayException($issues)';
}

/// All input problems. Empty means [computeRunway] will succeed.
List<RunwayIssue> validateRunway(RunwayInput input) {
  final issues = <RunwayIssue>[];
  if (input.colours.isEmpty) {
    issues.add(const RunwayIssue(RunwayProblem.noColours));
  }
  for (var c = 0; c < input.colours.length; c++) {
    final y = input.colours[c];
    if (!(y.before > 0)) {
      issues.add(RunwayIssue(RunwayProblem.beforeNotPositive, c));
    }
    if (!(y.after >= 0)) {
      issues.add(RunwayIssue(RunwayProblem.afterNegative, c));
    } else if (!(y.after < y.before)) {
      issues.add(RunwayIssue(RunwayProblem.afterNotLess, c));
    }
    if (y.sampleRows < 1) {
      issues.add(RunwayIssue(RunwayProblem.sampleRowsTooFew, c));
    }
    if (!(y.remaining >= 0)) {
      issues.add(RunwayIssue(RunwayProblem.remainingNegative, c));
    }
    if (input.isStriped && y.stripeRows < 1) {
      issues.add(RunwayIssue(RunwayProblem.stripeRowsTooFew, c));
    }
  }
  if (input.rowsNeeded < 0) {
    issues.add(const RunwayIssue(RunwayProblem.rowsNeededNegative));
  } else if (input.rowsNeeded > maxRowsNeeded) {
    issues.add(const RunwayIssue(RunwayProblem.rowsNeededTooMany));
  }
  if (!(input.marginPercent >= 0 && input.marginPercent <= maxMarginPercent)) {
    issues.add(const RunwayIssue(RunwayProblem.marginOutOfRange));
  }
  if (!(input.bindOffRows >= 0 && input.bindOffRows <= 10)) {
    issues.add(const RunwayIssue(RunwayProblem.bindOffOutOfRange));
  }
  final s = input.shaping;
  if (s != null) {
    if (s.sampleStitches < 1 || s.stitchesNow < 1) {
      issues.add(const RunwayIssue(RunwayProblem.stitchesTooFew));
    }
    if (s.every < 1) {
      issues.add(const RunwayIssue(RunwayProblem.everyTooFew));
    }
    if (s.stitchesNow >= 1 &&
        s.every >= 1 &&
        input.rowsNeeded >= 0 &&
        s.rawStitchesOnRow(math.max(input.rowsNeeded, 1)) < 1) {
      issues.add(const RunwayIssue(RunwayProblem.shapingRunsOut));
    }
  }
  return issues;
}

/// What one colour (ball) has to cover.
class ColourOutcome {
  const ColourOutcome({
    required this.rowsInPiece,
    required this.needed,
    required this.remaining,
    required this.nextRowCost,
    required this.isBindOff,
  });

  /// How many of the rows still needed are worked in this colour.
  final int rowsInPiece;

  /// Yarn those rows (plus the bind-off, if [isBindOff]) use.
  final double needed;

  final double remaining;

  /// Cost of the next row worked in this colour (margin included).
  final double nextRowCost;

  /// True if the bind-off is worked in this colour.
  final bool isBindOff;

  /// Extra yarn needed to finish as planned. 0 if there is enough.
  double get shortfall => math.max(0, needed - remaining);
}

class RunwayResult {
  const RunwayResult({
    required this.rowsLeft,
    required this.rowsNeeded,
    required this.capped,
    required this.bindOffGrams,
    required this.bindOffColour,
    required this.limitingColour,
    required this.colours,
    required this.lastRowCost,
  });

  /// Whole rows the remaining yarn covers before the bind-off. Negative
  /// when there is not even enough for the bind-off itself.
  final int rowsLeft;
  final int rowsNeeded;

  /// True if [rowsLeft] hit [simulationCap] (the real value is higher).
  final bool capped;

  /// Yarn kept back for the bind-off (same unit as the input weights).
  final double bindOffGrams;
  final int bindOffColour;

  /// The colour that runs out first, or null if the cap was hit.
  final int? limitingColour;

  final List<ColourOutcome> colours;

  /// Cost of the last needed row (the bind-off row's stitch count).
  final double lastRowCost;

  int get spare => rowsLeft - rowsNeeded;
  Verdict get verdict => verdictForSpare(spare);

  /// Total extra yarn needed (all colours) to finish as planned.
  double get shortfall => colours.fold(0, (sum, c) => sum + c.shortfall);
}

/// Index of the colour worked on future row [i] (1 = next row).
int colourOnRow(List<YarnColour> colours, int i) {
  if (colours.length <= 1) return 0;
  final repeat = colours.fold<int>(0, (sum, c) => sum + c.stripeRows);
  var pos = (i - 1) % repeat;
  for (var c = 0; c < colours.length; c++) {
    if (pos < colours[c].stripeRows) return c;
    pos -= colours[c].stripeRows;
  }
  return colours.length - 1;
}

/// Cost of future row [i] in colour [c], margin and shaping included.
double rowCost(RunwayInput input, int c, int i) {
  final base = input.colours[c].perRow * (1 + input.marginPercent / 100);
  final s = input.shaping;
  return s == null ? base : base * s.factorOnRow(i);
}

/// Throws [RunwayException] when [validateRunway] finds problems.
RunwayResult computeRunway(RunwayInput input) {
  final issues = validateRunway(input);
  if (issues.isNotEmpty) throw RunwayException(issues);

  final colours = input.colours;
  final needed = input.rowsNeeded;
  final bindOffRow = math.max(needed, 1);
  final boc = colourOnRow(colours, bindOffRow);
  final lastRowCost = rowCost(input, boc, bindOffRow);
  final reserve = input.bindOffRows * lastRowCost;

  int rowsLeft;
  var capped = false;
  int? limiting;

  if (!input.isStriped && input.shaping == null) {
    // Closed form, exactly as acceptance criterion 1.
    rowsLeft = floorEps((colours[0].remaining - reserve) / lastRowCost);
    limiting = 0;
  } else {
    final avail = [for (final y in colours) y.remaining];
    avail[boc] -= reserve;
    if (avail[boc] < -_eps) {
      // Not even the bind-off fits: same negative count as the formula.
      rowsLeft = floorEps(avail[boc] / lastRowCost);
      limiting = boc;
    } else {
      rowsLeft = 0;
      capped = true;
      for (var i = 1; i <= simulationCap; i++) {
        final c = colourOnRow(colours, i);
        final cost = rowCost(input, c, i);
        if (cost > avail[c] + _eps) {
          limiting = c;
          capped = false;
          break;
        }
        avail[c] -= cost;
        rowsLeft = i;
      }
    }
  }

  final usage = List<double>.filled(colours.length, 0);
  final rowsIn = List<int>.filled(colours.length, 0);
  for (var i = 1; i <= needed; i++) {
    final c = colourOnRow(colours, i);
    usage[c] += rowCost(input, c, i);
    rowsIn[c]++;
  }
  usage[boc] += reserve;

  return RunwayResult(
    rowsLeft: rowsLeft,
    rowsNeeded: needed,
    capped: capped,
    bindOffGrams: reserve,
    bindOffColour: boc,
    limitingColour: limiting,
    lastRowCost: lastRowCost,
    colours: [
      for (var c = 0; c < colours.length; c++)
        ColourOutcome(
          rowsInPiece: rowsIn[c],
          needed: usage[c],
          remaining: colours[c].remaining,
          nextRowCost: rowCost(input, c, _firstRowOf(colours, c)),
          isBindOff: c == boc,
        ),
    ],
  );
}

int _firstRowOf(List<YarnColour> colours, int c) {
  var row = 1;
  for (var k = 0; k < c; k++) {
    row += colours[k].stripeRows;
  }
  return colours.length <= 1 ? 1 : row;
}
