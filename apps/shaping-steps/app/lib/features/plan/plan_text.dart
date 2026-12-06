/// Turns calculator results into the wording users see: summary line,
/// stitch check and the numbered step list. Pure Dart.
library;

import '../../app/strings.dart';
import 'buttonholes.dart';
import 'in_row.dart';
import 'over_rows.dart';
import 'plan_models.dart';

/// One row, round or step the user works in Work mode.
class PlanStep {
  const PlanStep({
    required this.number,
    required this.instruction,
    this.isShaping = false,
    this.stitchesAfter,
  });

  /// 1-based.
  final int number;
  final String instruction;
  final bool isShaping;
  final int? stitchesAfter;
}

/// A computed, worded plan ready to show.
class ComputedPlan {
  const ComputedPlan({
    required this.spec,
    required this.unit,
    required this.summary,
    required this.check,
    required this.steps,
  });

  final PlanSpec spec;

  /// "Row", "Round" or "Step".
  final String unit;
  final String summary;
  final String check;
  final List<PlanStep> steps;

  /// Whether this plan has shaping rows to preview (over-rows plans).
  bool get hasShapingPreview => spec.kind == PlanKind.overRows;

  /// Index of the first shaping step at or after [index], or null.
  int? nextShapingIndex(int index) {
    for (var i = index; i < steps.length; i++) {
      if (steps[i].isShaping) return i;
    }
    return null;
  }
}

/// Pattern vocabulary for one craft and terminology.
class Wording {
  const Wording(this.craft, this.terminology);

  final Craft craft;
  final Terminology terminology;

  bool get _uk => terminology == Terminology.uk;
  String get _st => Strings.crochetStitch(uk: _uk);

  String plain(int n) =>
      craft == Craft.knit ? Strings.knitPlain(n) : Strings.crochetPlain(_st, n);

  String change({required bool increase}) {
    if (craft == Craft.knit) {
      return increase ? Strings.knitInc : Strings.knitDec;
    }
    return increase ? Strings.crochetInc(_st) : Strings.crochetDec(_st);
  }

  String segment(int plainSts, {required bool increase}) {
    final c = change(increase: increase);
    return plainSts > 0 ? '${plain(plainSts)}, $c' : c;
  }

  String buttonhole(int w) => craft == Craft.knit
      ? Strings.knitButtonhole(w, uk: _uk)
      : Strings.crochetButtonhole(w, uk: _uk);

  String buttonholeReturn(int w) => craft == Craft.knit
      ? Strings.knitButtonholeReturn(w, uk: _uk)
      : Strings.crochetButtonholeReturn(w, _st);

  String shapingRow(
    Placement placement, {
    required bool increase,
    required Fabric fabric,
  }) {
    final round = fabric == Fabric.round;
    switch (placement) {
      case Placement.eachEnd:
        return craft == Craft.knit
            ? Strings.knitShapeEachEnd(inc: increase, round: round)
            : Strings.crochetShapeEachEnd(_st, inc: increase, round: round);
      case Placement.oneEdge:
        return craft == Craft.knit
            ? Strings.knitShapeOneEdge(inc: increase)
            : Strings.crochetShapeOneEdge(_st, inc: increase);
      case Placement.evenly:
        throw ArgumentError('evenly rows are worded with their spread');
    }
  }

  /// "*K4, M1; rep from * 8 times, *K5, M1; rep from * 4 times".
  String inRowSummary(InRowPlan plan) {
    final parts = <String>[];
    final before = plan.beforeChanges;
    var i = 0;
    while (i < before.length) {
      var j = i;
      while (j < before.length && before[j] == before[i]) {
        j++;
      }
      final body = segment(before[i], increase: plan.isIncrease);
      final count = j - i;
      parts.add(count == 1 ? body : Strings.repeat(body, count));
      i = j;
    }
    if (plan.trailing > 0) parts.add(plain(plan.trailing));
    return parts.join(', ');
  }
}

String unitFor(PlanSpec spec) => switch (spec.kind) {
  PlanKind.overRows =>
    spec.fabric == Fabric.round ? Strings.unitRound : Strings.unitRow,
  _ => Strings.unitStep,
};

/// Runs the right calculator and words the result. Throws [PlanException]
/// for impossible input.
ComputedPlan computePlan(
  PlanSpec spec, {
  Terminology terminology = Terminology.us,
}) {
  final w = Wording(spec.craft, terminology);
  switch (spec.kind) {
    case PlanKind.inRow:
      final p = spaceInRow(
        start: spec.start,
        target: spec.target,
        craft: spec.craft,
        fabric: spec.fabric,
      );
      final steps = <PlanStep>[
        for (final (i, s) in p.beforeChanges.indexed)
          PlanStep(
            number: i + 1,
            instruction: w.segment(s, increase: p.isIncrease),
            isShaping: true,
          ),
        if (p.trailing > 0)
          PlanStep(number: p.changes + 1, instruction: w.plain(p.trailing)),
      ];
      return ComputedPlan(
        spec: spec,
        unit: unitFor(spec),
        summary: w.inRowSummary(p),
        check: Strings.checkStitches(p.stitchesWorked, p.stitchesAfter),
        steps: List.unmodifiable(steps),
      );

    case PlanKind.overRows:
      final p = shapeOverRows(
        start: spec.start,
        target: spec.target,
        rows: spec.rows,
        perRow: spec.changesPerShapingRow,
        placement: spec.placement,
        craft: spec.craft,
        fabric: spec.fabric,
      );
      final unit = unitFor(spec);
      final inc = p.isIncrease;
      String shapingText(int row) {
        if (spec.placement != Placement.evenly) {
          return w.shapingRow(
            spec.placement,
            increase: inc,
            fabric: spec.fabric,
          );
        }
        final before = p.countBeforeRow(row);
        final spread = spaceInRow(
          start: before,
          target: inc ? before + p.perRow : before - p.perRow,
          craft: spec.craft,
          fabric: spec.fabric,
        );
        return Strings.shapeEvenly(p.perRow, w.inRowSummary(spread), inc: inc);
      }

      final steps = <PlanStep>[
        for (var row = 1; row <= p.rows; row++)
          PlanStep(
            number: row,
            instruction: p.isShapingRow(row)
                ? shapingText(row)
                : Strings.workEven,
            isShaping: p.isShapingRow(row),
            stitchesAfter: p.countsAfterRow[row - 1],
          ),
      ];
      final shaping = spec.placement == Placement.evenly
          ? Strings.shapeEvenlyShort(p.perRow, inc: inc)
          : w.shapingRow(spec.placement, increase: inc, fabric: spec.fabric);
      final runs = [
        for (final r in p.runs)
          Strings.runTimes(Strings.every(r.every, unit), r.times),
      ];
      return ComputedPlan(
        spec: spec,
        unit: unit,
        summary: Strings.summaryOverRows(shaping, runs),
        check:
            '${Strings.checkStitches(p.start, p.countsAfterRow.last)} '
            '${Strings.checkRows(p.shapingRows.length, p.shapingRows.last, p.rows)}',
        steps: List.unmodifiable(steps),
      );

    case PlanKind.buttonholes:
      final p = spaceButtonholes(
        bandSts: spec.start,
        holes: spec.holes,
        holeSts: spec.holeSts,
      );
      final steps = <PlanStep>[
        for (var i = 0; i < p.holes; i++)
          PlanStep(
            number: i + 1,
            instruction:
                '${w.plain(p.spaces[i])}, ${w.buttonhole(p.holeSts)} '
                '${Strings.buttonholeLabel(i + 1, p.holes)}',
            isShaping: true,
          ),
        PlanStep(number: p.holes + 1, instruction: w.plain(p.rightMargin)),
        PlanStep(
          number: p.holes + 2,
          instruction: w.buttonholeReturn(p.holeSts),
        ),
      ];
      final gaps = p.gaps;
      final summaryParts = <String>[
        w.plain(p.leftMargin),
        w.buttonhole(p.holeSts),
      ];
      var i = 0;
      while (i < gaps.length) {
        var j = i;
        while (j < gaps.length && gaps[j] == gaps[i]) {
          j++;
        }
        final body = '${w.plain(gaps[i])}, ${w.buttonhole(p.holeSts)}';
        summaryParts.add(j - i == 1 ? body : Strings.repeat(body, j - i));
        i = j;
      }
      summaryParts.add(w.plain(p.rightMargin));
      return ComputedPlan(
        spec: spec,
        unit: unitFor(spec),
        summary: summaryParts.join(', '),
        check: Strings.checkButtonholes(
          p.holes,
          p.holeSts,
          sumOf(p.spaces),
          p.stitchesWorked,
        ),
        steps: List.unmodifiable(steps),
      );
  }
}

/// Number of steps in [spec]'s plan. Runs (and so validates) the calculator
/// but builds no text, so loading saved plans stays cheap. Throws
/// [PlanException] like [computePlan].
int planStepCount(PlanSpec spec) {
  switch (spec.kind) {
    case PlanKind.inRow:
      final p = spaceInRow(
        start: spec.start,
        target: spec.target,
        craft: spec.craft,
        fabric: spec.fabric,
      );
      return p.changes + (p.trailing > 0 ? 1 : 0);
    case PlanKind.overRows:
      return shapeOverRows(
        start: spec.start,
        target: spec.target,
        rows: spec.rows,
        perRow: spec.changesPerShapingRow,
        placement: spec.placement,
        craft: spec.craft,
        fabric: spec.fabric,
      ).rows;
    case PlanKind.buttonholes:
      return spaceButtonholes(
            bandSts: spec.start,
            holes: spec.holes,
            holeSts: spec.holeSts,
          ).holes +
          2;
  }
}

/// A user-facing message for a calculator error.
String errorMessage(PlanException e) {
  final v = e.values;
  return switch (e.code) {
    PlanErrorCode.startTooSmall => Strings.errStartTooSmall,
    PlanErrorCode.targetTooSmall => Strings.errTargetTooSmall,
    PlanErrorCode.noChange => Strings.errNoChange,
    PlanErrorCode.tooManyInRow => Strings.errTooManyInRow(
      v['changes'] ?? 0,
      v['max'] ?? 0,
    ),
    PlanErrorCode.rowsTooSmall => Strings.errRowsTooSmall,
    PlanErrorCode.tooFewRows => Strings.errTooFewRows(
      v['change'] ?? 0,
      v['needed'] ?? 0,
      v['rows'] ?? 0,
    ),
    PlanErrorCode.notDivisible => Strings.errNotDivisible(
      v['change'] ?? 0,
      v['perRow'] ?? 0,
    ),
    PlanErrorCode.perRowTooSmall => Strings.errPerRowTooSmall,
    PlanErrorCode.holesTooFew => Strings.errHolesTooFew,
    PlanErrorCode.holeSizeInvalid => Strings.errHoleSizeInvalid,
    PlanErrorCode.bandTooNarrow => Strings.errBandTooNarrow(v['min'] ?? 0),
    PlanErrorCode.stitchesOverLimit => Strings.errStitchesOverLimit(
      v['max'] ?? PlanLimits.maxStitches,
    ),
    PlanErrorCode.rowsOverLimit => Strings.errRowsOverLimit(
      v['max'] ?? PlanLimits.maxRows,
    ),
    PlanErrorCode.holesOverLimit => Strings.errHolesOverLimit(
      v['max'] ?? PlanLimits.maxHoles,
    ),
    PlanErrorCode.holeSizeOverLimit => Strings.errHoleSizeOverLimit(
      v['max'] ?? PlanLimits.maxHoleSts,
    ),
  };
}

/// Name used when the user leaves the name field empty.
String defaultPlanName(PlanSpec spec) => switch (spec.kind) {
  PlanKind.inRow => Strings.defaultNameInRow(spec.start, spec.target),
  PlanKind.overRows => Strings.defaultNameOverRows(
    spec.start,
    spec.target,
    spec.rows,
    unitFor(spec),
  ),
  PlanKind.buttonholes => Strings.defaultNameButtonholes(
    spec.holes,
    spec.start,
  ),
};
