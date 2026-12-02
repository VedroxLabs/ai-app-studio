import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:yarn_runway/app/strings.dart';
import 'package:yarn_runway/features/runway/runway.dart';
import 'package:yarn_runway/features/units/units.dart';

RunwayResult run(
  double before,
  double after,
  int needed, {
  int sampleRows = 1,
  double? remaining,
  double margin = 0,
  double bindOff = defaultBindOffRows,
}) => computeRunway(
  RunwayInput(
    colours: [
      YarnColour(
        before: before,
        after: after,
        sampleRows: sampleRows,
        remaining: remaining,
      ),
    ],
    rowsNeeded: needed,
    marginPercent: margin,
    bindOffRows: bindOff,
  ),
);

void main() {
  group('AC1 worked example: 50 g → 47.6 g after one row', () {
    test('18 rows needed → 18 rows left, Tight with 0 spare', () {
      final r = run(50, 47.6, 18);
      expect(r.rowsLeft, 18);
      expect(r.spare, 0);
      expect(r.verdict, Verdict.tight);
      expect(r.bindOffGrams, closeTo(3.6, 1e-9));
      expect(
        Strings.headline(r.verdict, r.spare, false),
        'Tight: no rows spare',
      );
    });

    test('20 rows needed → Short by ~2 rows', () {
      final r = run(50, 47.6, 20);
      expect(r.rowsLeft, 18);
      expect(r.verdict, Verdict.short);
      expect(Strings.headline(r.verdict, r.spare, false), 'Short by ~2 rows');
      // 20 rows + bind-off = 21.5 × 2.4 g = 51.6 g; 47.6 g left.
      expect(r.shortfall, closeTo(4.0, 1e-9));
    });

    test('16 rows needed → Makes it with ~2 rows spare', () {
      final r = run(50, 47.6, 16);
      expect(r.verdict, Verdict.makesIt);
      expect(
        Strings.headline(r.verdict, r.spare, false),
        'Makes it with ~2 rows spare',
      );
    });

    test('17 rows needed → Tight with 1 spare', () {
      final r = run(50, 47.6, 17);
      expect(r.spare, 1);
      expect(r.verdict, Verdict.tight);
      expect(
        Strings.headline(r.verdict, r.spare, true),
        'Tight: ~1 round spare',
      );
    });
  });

  test('verdict thresholds: ≥2 Makes it, 0–1 Tight, <0 Short', () {
    expect(verdictForSpare(100), Verdict.makesIt);
    expect(verdictForSpare(2), Verdict.makesIt);
    expect(verdictForSpare(1), Verdict.tight);
    expect(verdictForSpare(0), Verdict.tight);
    expect(verdictForSpare(-1), Verdict.short);
    expect(verdictForSpare(-50), Verdict.short);
  });

  test('matches floor((remaining − 1.5·g) / g) on 2000 random checks', () {
    final rnd = math.Random(7);
    for (var k = 0; k < 2000; k++) {
      final before = 5 + rnd.nextDouble() * 200;
      final g = 0.05 + rnd.nextDouble() * 5;
      final after = math.max(0.0, before - g);
      final needed = rnd.nextInt(200);
      final r = run(before, after, needed);
      final perRow = before - after;
      final expected = ((after - 1.5 * perRow) / perRow + 1e-9).floor();
      expect(r.rowsLeft, expected);
      expect(r.verdict, verdictForSpare(expected - needed));
    }
  });

  test('several rows between weighings: cost is divided by rows worked', () {
    final r = run(50, 40.4, 10, sampleRows: 4);
    // 9.6 g / 4 rows = 2.4 g per row; (40.4 − 3.6) / 2.4 = 15.33.
    expect(r.lastRowCost, closeTo(2.4, 1e-9));
    expect(r.rowsLeft, 15);
  });

  test('safety margin makes each row cost more', () {
    final r = run(50, 47.6, 10, margin: 10);
    // 2.64 g per row; (47.6 − 3.96) / 2.64 = 16.53.
    expect(r.lastRowCost, closeTo(2.64, 1e-9));
    expect(r.rowsLeft, 16);
    var previous = 1 << 30;
    for (var m = 0; m <= 15; m++) {
      final left = run(50, 47.6, 10, margin: m.toDouble()).rowsLeft;
      expect(left, lessThanOrEqualTo(previous));
      previous = left;
    }
  });

  test('bind-off allowance is a setting', () {
    expect(run(50, 47.6, 10, bindOff: 3).rowsLeft, 16);
    expect(run(50, 47.6, 10, bindOff: 1).rowsLeft, 18);
  });

  test('not enough for the bind-off → negative rows left, Short', () {
    final r = run(50, 47.6, 0, remaining: 2);
    expect(r.rowsLeft, -1);
    expect(r.verdict, Verdict.short);
  });

  test('nothing left to knit and plenty of yarn → Makes it', () {
    final r = run(50, 47.6, 0);
    expect(r.verdict, Verdict.makesIt);
  });

  test('floating-point noise does not lose a row', () {
    // 0.3 − 0.2 is 0.09999999999999998 in binary; (0.95 − 0.15) / 0.1 = 8.
    final r = run(0.3, 0.2, 0, remaining: 0.95);
    expect(r.rowsLeft, 8);
  });

  test('AC3: g ↔ oz gives the same verdict (500 random checks)', () {
    final rnd = math.Random(11);
    for (var k = 0; k < 500; k++) {
      final before = 10 + rnd.nextDouble() * 150;
      final after = before - (0.1 + rnd.nextDouble() * 4);
      if (after <= 0) continue;
      final needed = rnd.nextInt(80);
      final margin = rnd.nextInt(16).toDouble();
      final g = run(before, after, needed, margin: margin);
      final oz = run(
        fromGrams(before, WeightUnit.ounces),
        fromGrams(after, WeightUnit.ounces),
        needed,
        margin: margin,
      );
      expect(oz.rowsLeft, g.rowsLeft);
      expect(oz.verdict, g.verdict);
    }
  });

  group('AC4: invalid input', () {
    List<RunwayProblem> problems(RunwayInput i) => [
      for (final x in validateRunway(i)) x.problem,
    ];

    test('second weight equal to or above the first', () {
      for (final after in [50.0, 51.0]) {
        expect(
          problems(
            RunwayInput(
              colours: [YarnColour(before: 50, after: after)],
              rowsNeeded: 10,
            ),
          ),
          [RunwayProblem.afterNotLess],
        );
      }
      expect(() => run(50, 50, 10), throwsA(isA<RunwayException>()));
    });

    test('other bad numbers are reported', () {
      expect(
        problems(
          const RunwayInput(
            colours: [YarnColour(before: 0, after: -1, sampleRows: 0)],
            rowsNeeded: -1,
            marginPercent: 16,
          ),
        ),
        containsAll([
          RunwayProblem.beforeNotPositive,
          RunwayProblem.afterNegative,
          RunwayProblem.sampleRowsTooFew,
          RunwayProblem.rowsNeededNegative,
          RunwayProblem.marginOutOfRange,
        ]),
      );
      expect(problems(const RunwayInput(colours: [], rowsNeeded: 1)), [
        RunwayProblem.noColours,
      ]);
      expect(
        problems(
          const RunwayInput(
            colours: [YarnColour(before: 5, after: 4, remaining: -1)],
            rowsNeeded: maxRowsNeeded + 1,
          ),
        ),
        [RunwayProblem.remainingNegative, RunwayProblem.rowsNeededTooMany],
      );
    });
  });
}
