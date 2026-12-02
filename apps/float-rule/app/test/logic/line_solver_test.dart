import 'package:float_rule/game/logic/line_solver.dart';
import 'package:float_rule/game/logic/row_rules.dart';
import 'package:flutter_test/flutter_test.dart';

const int M = mainStitch;
const int C = contrastStitch;
const int u = unknownStitch;

RowSpec spec(int width, int contrast, int limit, {bool round = false}) =>
    RowSpec(width: width, contrast: contrast, floatLimit: limit, round: round);

void main() {
  test('count rule fills the rest once all contrast stitches are placed', () {
    final row = [C, u, u, C, u, u];
    expect(applyCountRule(row, spec(6, 2, 6)), 4);
    expect(row, [C, M, M, C, M, M]);
  });

  test('count rule fills contrast once all main stitches are placed', () {
    final row = [M, u, M, u];
    expect(applyCountRule(row, spec(4, 2, 4)), 2);
    expect(row, [M, C, M, C]);
  });

  test('float rule caps a run at the limit', () {
    final row = [M, M, M, u, u, u];
    expect(applyFloatRule(row, spec(6, 3, 3)), 1);
    expect(row[3], C);
  });

  test('float rule fills a one-stitch gap that would join two runs', () {
    final row = [C, C, u, C, u, u];
    applyFloatRule(row, spec(6, 3, 3));
    expect(row[2], M);
  });

  test('float rule wraps in the round', () {
    final row = [M, u, u, u, M, M];
    applyFloatRule(row, spec(6, 3, 2, round: true));
    expect(row[1], C);
  });

  test('gap rule solves rows that count and float alone cannot', () {
    var found = 0;
    for (var mask = 0; mask < 1 << 8; mask++) {
      final solution = [for (var i = 0; i < 8; i++) (mask >> i) & 1];
      final k = solution.where((v) => v == C).length;
      final s = spec(8, k, 3);
      if (checkRow(solution, s) != RowState.valid) continue;
      for (var am = 0; am < 1 << 8; am++) {
        final anchors = [
          for (var i = 0; i < 8; i++) (am >> i) & 1 == 1 ? solution[i] : u,
        ];
        final easy = List<int>.of(anchors);
        if (solveRow(easy, s, SolverConfig.countAndFloat).solved) continue;
        final full = List<int>.of(anchors);
        final r = solveRow(full, s);
        if (r.solved) {
          found++;
          expect(r.hardest, LogicRule.gap);
          expect(full, solution);
        }
      }
    }
    expect(found, greaterThan(0));
  });

  test('solver output always matches the unique brute-force solution', () {
    // Exhaustive over small rows: whenever line logic solves a row, the
    // row has exactly one solution and the solver found it.
    var solvedRows = 0;
    for (final round in [false, true]) {
      for (var n = 2; n <= 3; n++) {
        for (var mask = 0; mask < 1 << 7; mask++) {
          final solution = [for (var i = 0; i < 7; i++) (mask >> i) & 1];
          final k = solution.where((v) => v == C).length;
          final s = spec(7, k, n, round: round);
          if (checkRow(solution, s) != RowState.valid) continue;
          for (var am = 0; am < 1 << 7; am += 3) {
            final anchors = [
              for (var i = 0; i < 7; i++) (am >> i) & 1 == 1 ? solution[i] : u,
            ];
            final work = List<int>.of(anchors);
            final r = solveRow(work, s);
            expect(r.contradiction, isFalse);
            if (r.solved) {
              solvedRows++;
              expect(work, solution);
              expect(countCompletions(anchors, s), 1);
            }
          }
        }
      }
    }
    expect(solvedRows, greaterThan(100));
  });

  test('countCompletions finds several solutions without anchors', () {
    expect(countCompletions(List.filled(6, u), spec(6, 3, 3)), 2);
    expect(
      countCompletions(List.filled(6, u), spec(6, 3, 3), limit: 99),
      greaterThan(2),
    );
  });

  test('nextDeduction proposes a sound stitch without changing the row', () {
    final row = [M, M, M, u, u, u];
    final next = nextDeduction(row, spec(6, 2, 3));
    expect(next, isNotNull);
    expect(next!.$1, 3);
    expect(next.$2, C);
    expect(row[3], u);
  });

  test('restricted configs use fewer rules', () {
    final row = [M, M, M, u, u, u];
    final work = List<int>.of(row);
    final r = solveRow(work, spec(6, 2, 3), SolverConfig.countOnly);
    expect(r.solved, isFalse);
    expect(r.hardest, isNull);
  });
}
