import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:yarn_runway/features/runway/runway.dart';
import 'package:yarn_runway/features/units/units.dart';

RunwayResult shaped(
  double before,
  double after,
  int needed,
  Shaping? shaping, {
  double? remaining,
  double margin = 0,
}) => computeRunway(
  RunwayInput(
    colours: [YarnColour(before: before, after: after, remaining: remaining)],
    rowsNeeded: needed,
    shaping: shaping,
    marginPercent: margin,
  ),
);

void main() {
  test('AC2: "+2 sts every 4 rows" lowers rows left', () {
    const s = Shaping(sampleStitches: 100, change: 2, every: 4);
    final plain = shaped(50, 47.6, 18, null);
    final withShaping = shaped(50, 47.6, 18, s);
    expect(withShaping.lastRowCost, greaterThan(plain.lastRowCost));
    expect(withShaping.rowsLeft, lessThan(plain.rowsLeft));
    // Row 18 has 108 sts: bind-off 1.5 × 2.592 g; rows 1–17 fit.
    expect(withShaping.rowsLeft, 17);
  });

  test('stitch count steps up on every n-th row', () {
    const s = Shaping(sampleStitches: 100, change: 2, every: 4);
    expect(
      [for (var i = 1; i <= 9; i++) s.stitchesOnRow(i)],
      [100, 100, 100, 102, 102, 102, 102, 104, 104],
    );
    expect(s.factorOnRow(4), closeTo(1.02, 1e-12));
  });

  test('hand-worked case: +10 sts every row', () {
    // 10 sts weigh 1 g; row i has 10 + 10i sts → (1 + i) g.
    const s = Shaping(sampleStitches: 10, change: 10, every: 1);
    final r = shaped(11, 10, 3, s, remaining: 20);
    // Bind-off on row 3's 40 sts: 1.5 × 4 g = 6 g. 14 g covers 2+3+4+5.
    expect(r.bindOffGrams, closeTo(6, 1e-9));
    expect(r.lastRowCost, closeTo(4, 1e-9));
    expect(r.rowsLeft, 4);
    expect(r.verdict, Verdict.tight);
    expect(r.colours.single.needed, closeTo(2 + 3 + 4 + 6, 1e-9));
  });

  test('decreases make rows cheaper, so more rows are left', () {
    const s = Shaping(sampleStitches: 100, change: -2, every: 2);
    expect(
      shaped(50, 47.6, 18, s).rowsLeft,
      greaterThan(shaped(50, 47.6, 18, null).rowsLeft),
    );
  });

  test('change 0 matches the plain formula on 1000 random checks', () {
    final rnd = math.Random(3);
    for (var k = 0; k < 1000; k++) {
      final before = 5 + rnd.nextDouble() * 100;
      final after = before - (0.2 + rnd.nextDouble() * 3);
      if (after <= 0) continue;
      final needed = rnd.nextInt(60);
      final s = Shaping(
        sampleStitches: 1 + rnd.nextInt(200),
        change: 0,
        every: 1 + rnd.nextInt(8),
      );
      expect(
        shaped(before, after, needed, s).rowsLeft,
        shaped(before, after, needed, null).rowsLeft,
      );
    }
  });

  test('more shaping → never more rows left', () {
    var previous = 1 << 30;
    for (var change = 0; change <= 10; change++) {
      final left = shaped(
        80,
        77,
        10,
        Shaping(sampleStitches: 60, change: change, every: 2),
      ).rowsLeft;
      expect(left, lessThanOrEqualTo(previous));
      previous = left;
    }
  });

  test('decreases that use up every stitch before the finish are an error', () {
    const s = Shaping(sampleStitches: 10, change: -2, every: 2);
    List<RunwayProblem> problems(int needed) => [
      for (final i in validateRunway(
        RunwayInput(
          colours: const [YarnColour(before: 10, after: 9)],
          rowsNeeded: needed,
          shaping: s,
        ),
      ))
        i.problem,
    ];
    expect(problems(10), [RunwayProblem.shapingRunsOut]);
    expect(problems(9), isEmpty);
  });

  test('beyond the finish line, stitch counts never drop below 1', () {
    const s = Shaping(sampleStitches: 10, change: -2, every: 2);
    expect(s.stitchesOnRow(40), 1);
    final r = shaped(10, 9, 8, s);
    expect(r.rowsLeft, greaterThan(8));
    expect(r.capped, isFalse);
  });

  test('bad shaping numbers are reported', () {
    final issues = validateRunway(
      const RunwayInput(
        colours: [YarnColour(before: 10, after: 9)],
        rowsNeeded: 5,
        shaping: Shaping(sampleStitches: 0, change: 1, every: 0),
      ),
    );
    expect([
      for (final i in issues) i.problem,
    ], containsAll([RunwayProblem.stitchesTooFew, RunwayProblem.everyTooFew]));
  });

  test('after a re-weigh, cost follows the stitches now on the needle', () {
    const s = Shaping(
      sampleStitches: 100,
      change: 0,
      every: 4,
      stitchesNow: 120,
    );
    final r = shaped(50, 47.6, 5, s);
    expect(r.lastRowCost, closeTo(2.88, 1e-9));
  });

  test('margin and shaping combine', () {
    const s = Shaping(sampleStitches: 100, change: 2, every: 4);
    final r = shaped(50, 47.6, 8, s, margin: 10);
    // Row 8 has 104 sts: 2.4 × 1.04 × 1.1.
    expect(r.lastRowCost, closeTo(2.4 * 1.04 * 1.1, 1e-9));
    expect(r.rowsLeft, lessThan(shaped(50, 47.6, 8, s).rowsLeft));
  });

  test('g ↔ oz gives the same shaped verdict', () {
    const s = Shaping(sampleStitches: 90, change: 3, every: 3);
    final g = shaped(64, 61.3, 14, s);
    final oz = shaped(
      fromGrams(64, WeightUnit.ounces),
      fromGrams(61.3, WeightUnit.ounces),
      14,
      s,
    );
    expect(oz.rowsLeft, g.rowsLeft);
    expect(oz.verdict, g.verdict);
  });

  test('not even enough for the bind-off → negative, like the formula', () {
    const s = Shaping(sampleStitches: 10, change: 0, every: 1);
    final r = shaped(11, 10, 0, s, remaining: 0.4);
    expect(r.rowsLeft, floorEps((0.4 - 1.5) / 1));
    expect(r.verdict, Verdict.short);
  });

  test('a near-endless runway is capped, not looped forever', () {
    const s = Shaping(sampleStitches: 100, change: -1, every: 1);
    final r = shaped(100, 99.999, 5, s, remaining: 1000);
    expect(r.capped, isTrue);
    expect(r.rowsLeft, simulationCap);
    expect(r.verdict, Verdict.makesIt);
  });
}
