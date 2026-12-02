import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/features/plan/plan_models.dart';
import 'package:shaping_steps/features/plan/plan_text.dart';

const maxSpecs = <PlanSpec>[
  // Largest over-rows plan: 1999 shaping rows over 2000 rows.
  PlanSpec(
    kind: PlanKind.overRows,
    start: PlanLimits.maxStitches,
    target: 1,
    rows: PlanLimits.maxRows,
    placement: Placement.oneEdge,
  ),
  PlanSpec(
    kind: PlanKind.overRows,
    fabric: Fabric.round,
    start: PlanLimits.maxStitches,
    target: 1000,
    rows: PlanLimits.maxRows,
    placement: Placement.evenly,
    perRow: 1,
  ),
  PlanSpec(
    kind: PlanKind.overRows,
    start: 2,
    target: PlanLimits.maxStitches,
    rows: PlanLimits.maxRows,
    placement: Placement.eachEnd,
  ),
  PlanSpec(kind: PlanKind.inRow, start: PlanLimits.maxStitches, target: 1000),
  PlanSpec(
    kind: PlanKind.buttonholes,
    start: PlanLimits.maxStitches,
    holes: PlanLimits.maxHoles,
    holeSts: 10,
  ),
];

String messageFor(PlanSpec spec) {
  try {
    computePlan(spec);
  } on PlanException catch (e) {
    return errorMessage(e);
  }
  fail('expected a PlanException for ${spec.toJson()}');
}

void main() {
  test('every max-limit plan computes in well under 100 ms', () {
    for (final spec in maxSpecs) {
      computePlan(spec); // warm up the JIT
      final sw = Stopwatch()..start();
      final plan = computePlan(spec);
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(100), reason: '${spec.toJson()}');
      expect(planStepCount(spec), plan.steps.length);
    }
  });

  test('even a cold max-limit plan computes in under 200 ms', () {
    final sw = Stopwatch()..start();
    computePlan(
      const PlanSpec(
        kind: PlanKind.overRows,
        craft: Craft.crochet,
        start: PlanLimits.maxStitches - 1,
        target: 2,
        rows: PlanLimits.maxRows,
        placement: Placement.oneEdge,
      ),
    );
    expect(sw.elapsedMilliseconds, lessThan(200));
  });

  test('too many stitches is a clear error in every calculator', () {
    const over = PlanLimits.maxStitches + 1;
    final msg = Strings.errStitchesOverLimit(PlanLimits.maxStitches);
    expect(
      messageFor(
        const PlanSpec(kind: PlanKind.inRow, start: over, target: 1000),
      ),
      msg,
    );
    expect(
      messageFor(
        const PlanSpec(kind: PlanKind.inRow, start: 1000, target: over),
      ),
      msg,
    );
    expect(
      messageFor(
        const PlanSpec(
          kind: PlanKind.overRows,
          start: 99999,
          target: 1,
          rows: 99999,
          placement: Placement.oneEdge,
        ),
      ),
      msg,
    );
    expect(
      messageFor(
        const PlanSpec(kind: PlanKind.buttonholes, start: over, holes: 5),
      ),
      msg,
    );
  });

  test('too many rows is a clear error', () {
    expect(
      messageFor(
        const PlanSpec(
          kind: PlanKind.overRows,
          start: 60,
          target: 48,
          rows: PlanLimits.maxRows + 1,
        ),
      ),
      Strings.errRowsOverLimit(PlanLimits.maxRows),
    );
  });

  test('too many or too large buttonholes are clear errors', () {
    expect(
      messageFor(
        const PlanSpec(
          kind: PlanKind.buttonholes,
          start: 2000,
          holes: PlanLimits.maxHoles + 1,
          holeSts: 1,
        ),
      ),
      Strings.errHolesOverLimit(PlanLimits.maxHoles),
    );
    expect(
      messageFor(
        const PlanSpec(
          kind: PlanKind.buttonholes,
          start: 2000,
          holes: 3,
          holeSts: PlanLimits.maxHoleSts + 1,
        ),
      ),
      Strings.errHoleSizeOverLimit(PlanLimits.maxHoleSts),
    );
  });

  test('exactly at the limits is allowed', () {
    expect(
      computePlan(
        const PlanSpec(
          kind: PlanKind.overRows,
          start: PlanLimits.maxStitches,
          target: PlanLimits.maxStitches - 2,
          rows: PlanLimits.maxRows,
        ),
      ).steps,
      hasLength(PlanLimits.maxRows),
    );
  });
}
