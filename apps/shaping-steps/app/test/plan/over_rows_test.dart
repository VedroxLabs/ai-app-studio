import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/features/plan/over_rows.dart';
import 'package:shaping_steps/features/plan/plan_models.dart';

Matcher planError(PlanErrorCode code) =>
    throwsA(isA<PlanException>().having((e) => e.code, 'code', code));

void main() {
  group('shapeOverRows', () {
    test('AC2: 60 -> 48 each end over 40 rows', () {
      final p = shapeOverRows(start: 60, target: 48, rows: 40, perRow: 2);
      expect(p.shapingRows, hasLength(6));
      expect(p.shapingRows.every((r) => r <= 40), isTrue);
      expect(p.shapingRows.last, 40);
      expect(p.countsAfterRow.last, 48);
      expect(p.runs, const [IntervalRun(7, 4), IntervalRun(6, 2)]);
      expect(p.shapingRows, [7, 14, 21, 28, 34, 40]);
      expect(p.isConsistent, isTrue);
    });

    test('AC3: 30 decreases at each end over 10 rows is an error', () {
      expect(
        () => shapeOverRows(start: 80, target: 50, rows: 10, perRow: 2),
        throwsA(
          isA<PlanException>()
              .having((e) => e.code, 'code', PlanErrorCode.tooFewRows)
              .having((e) => e.values['needed'], 'needed', 15)
              .having((e) => e.values['rows'], 'rows', 10),
        ),
      );
    });

    test('increase 48 -> 60 each end over 36 rows: every 6th row x6', () {
      final p = shapeOverRows(start: 48, target: 60, rows: 36, perRow: 2);
      expect(p.runs, const [IntervalRun(6, 6)]);
      expect(p.shapingRows, [6, 12, 18, 24, 30, 36]);
      expect(p.countsAfterRow.last, 60);
    });

    test('one edge 20 -> 10 over 25 rows uses intervals 3 and 2', () {
      final p = shapeOverRows(
        start: 20,
        target: 10,
        rows: 25,
        perRow: 1,
        placement: Placement.oneEdge,
      );
      expect(p.runs, const [IntervalRun(3, 5), IntervalRun(2, 5)]);
      expect(p.shapingRows.last, 25);
      expect(p.countsAfterRow.last, 10);
    });

    test('evenly 96 -> 64, 8 per round over 20 rounds', () {
      final p = shapeOverRows(
        start: 96,
        target: 64,
        rows: 20,
        perRow: 8,
        placement: Placement.evenly,
        fabric: Fabric.round,
      );
      expect(p.shapingRows, [5, 10, 15, 20]);
      expect(
        [for (final r in p.shapingRows) p.countsAfterRow[r - 1]],
        [88, 80, 72, 64],
      );
    });

    test('shaping every row when rows equal shaping rows', () {
      final p = shapeOverRows(start: 20, target: 10, rows: 10, perRow: 1);
      expect(p.runs, const [IntervalRun(1, 10)]);
      expect(p.shapingRows, List.generate(10, (i) => i + 1));
    });

    test('a change that does not split into pairs is an error', () {
      expect(
        () => shapeOverRows(start: 60, target: 49, rows: 40, perRow: 2),
        planError(PlanErrorCode.notDivisible),
      );
    });

    test('zero rows, zero per row, no change are errors', () {
      expect(
        () => shapeOverRows(start: 60, target: 48, rows: 0, perRow: 2),
        planError(PlanErrorCode.rowsTooSmall),
      );
      expect(
        () => shapeOverRows(start: 60, target: 48, rows: 10, perRow: 0),
        planError(PlanErrorCode.perRowTooSmall),
      );
      expect(
        () => shapeOverRows(start: 60, target: 60, rows: 10, perRow: 2),
        planError(PlanErrorCode.noChange),
      );
    });

    test('evenly with more decreases than one row can take is an error', () {
      expect(
        () => shapeOverRows(
          start: 10,
          target: 2,
          rows: 4,
          perRow: 8,
          placement: Placement.evenly,
        ),
        planError(PlanErrorCode.tooManyInRow),
      );
    });

    test('count before row and next shaping row lookups', () {
      final p = shapeOverRows(start: 60, target: 48, rows: 40, perRow: 2);
      expect(p.countBeforeRow(1), 60);
      expect(p.countBeforeRow(8), 58);
      expect(p.nextShapingRowFrom(8), 14);
      expect(p.nextShapingRowFrom(41), isNull);
    });

    test('random inputs: last shaping row is the last row, count matches', () {
      final rnd = Random(42);
      var made = 0;
      for (var i = 0; i < 3000; i++) {
        final start = 1 + rnd.nextInt(200);
        final target = 1 + rnd.nextInt(200);
        final rows = 1 + rnd.nextInt(120);
        final perRow = 1 + rnd.nextInt(2);
        try {
          final p = shapeOverRows(
            start: start,
            target: target,
            rows: rows,
            perRow: perRow,
          );
          expect(p.isConsistent, isTrue);
          expect(p.shapingRows.last, rows);
          expect(p.countsAfterRow.last, target);
          final gaps = [
            p.shapingRows.first,
            for (var j = 1; j < p.shapingRows.length; j++)
              p.shapingRows[j] - p.shapingRows[j - 1],
          ];
          expect(gaps.reduce(max) - gaps.reduce(min), lessThanOrEqualTo(1));
          made++;
        } on PlanException catch (e) {
          expect(
            e.code,
            isIn(const [
              PlanErrorCode.noChange,
              PlanErrorCode.notDivisible,
              PlanErrorCode.tooFewRows,
            ]),
          );
        }
      }
      expect(made, greaterThan(500));
    });
  });
}
