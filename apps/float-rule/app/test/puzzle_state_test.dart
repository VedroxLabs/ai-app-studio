import 'dart:convert';
import 'dart:io';

import 'package:float_rule/game/logic/level_data.dart';
import 'package:float_rule/game/logic/row_rules.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:flutter_test/flutter_test.dart';

LevelData loadLevel(int id) => LevelData.fromJson(
  jsonDecode(
    File('assets/levels/level_${id.toString().padLeft(3, '0')}.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>,
);

/// Solves [p] by tapping each free stitch to its solution colour.
void solveByTapping(PuzzleState p) {
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] != lockNone) continue;
      while (p.cells[r][c] != p.solution[r][c]) {
        p.tap(r, c);
      }
    }
  }
}

int firstFreeInRow(PuzzleState p, int r) {
  for (var c = 0; c < p.stitches; c++) {
    if (p.locked[r][c] == lockNone) return c;
  }
  throw StateError('no free stitch in row $r');
}

(int, int) firstFree(PuzzleState p) {
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] == lockNone) return (r, c);
    }
  }
  throw StateError('no free stitch');
}

void main() {
  test('tap cycles empty → main → contrast → empty', () {
    final p = PuzzleState(loadLevel(1));
    final (r, c) = firstFree(p);
    expect(p.cells[r][c], unknownStitch);
    p.tap(r, c);
    expect(p.cells[r][c], mainStitch);
    p.tap(r, c);
    expect(p.cells[r][c], contrastStitch);
    p.tap(r, c);
    expect(p.cells[r][c], unknownStitch);
  });

  test('anchors cannot be changed', () {
    final level = loadLevel(1);
    final p = PuzzleState(level);
    final c = level.anchors[0].indexOf(RegExp('[MC]'));
    final before = p.cells[0][c];
    expect(p.tap(0, c), isFalse);
    expect(p.cells[0][c], before);
  });

  test('undo reverts moves in order', () {
    final p = PuzzleState(loadLevel(2));
    final (r, c) = firstFree(p);
    p.tap(r, c);
    p.tap(r, c);
    expect(p.undo(), isTrue);
    expect(p.cells[r][c], mainStitch);
    expect(p.undo(), isTrue);
    expect(p.cells[r][c], unknownStitch);
    expect(p.undo(), isFalse);
  });

  test('cycling through main on the way to contrast is no mistake', () {
    // Find a free stitch whose first tap (main) turns its row red.
    for (final id in [1, 2, 3, 4, 5, 6]) {
      final p = PuzzleState(loadLevel(id));
      for (var r = 0; r < p.rows; r++) {
        for (var c = 0; c < p.stitches; c++) {
          if (p.locked[r][c] != lockNone) continue;
          p.tap(r, c);
          if (p.rowStates[r] != RowState.broken) {
            p.undo();
            continue;
          }
          p.tap(r, c);
          if (p.rowStates[r] == RowState.broken) continue;
          solveByTapping(p);
          expect(p.mistakes, 0);
          return;
        }
      }
    }
    fail('no stitch found that turns its row red on main');
  });

  test('solving every row by taps earns 3 stars', () {
    final p = PuzzleState(loadLevel(5));
    solveByTapping(p);
    expect(p.solved, isTrue);
    expect(p.rowStates, everyElement(RowState.valid));
    expect(p.stars, 3);
  });

  test('a row that breaks a rule counts one mistake', () {
    final level = loadLevel(2);
    final p = PuzzleState(level);
    // Fill row 0 with the wrong colour everywhere free until it breaks.
    var broke = false;
    for (var c = 0; c < p.stitches && !broke; c++) {
      if (p.locked[0][c] != lockNone) continue;
      final wrong = 1 - p.solution[0][c];
      while (p.cells[0][c] != wrong) {
        p.tap(0, c);
      }
      broke = p.rowStates[0] == RowState.broken;
    }
    expect(broke, isTrue);
    // Not counted while the player is still on that stitch...
    expect(p.mistakes, 0);
    expect(p.mistakesSoFar, 1);
    // ...but counted once they move on with the row still red.
    final other = firstFreeInRow(p, 1);
    p.tap(1, other);
    expect(p.mistakes, 1);
    solveByTapping(p);
    expect(p.solved, isTrue);
    expect(p.mistakes, 1);
    expect(p.stars, 2);
  });

  test('a hint fixes a wrong stitch first, then deduces one', () {
    final p = PuzzleState(loadLevel(6));
    final (r, c) = firstFree(p);
    final wrong = 1 - p.solution[r][c];
    while (p.cells[r][c] != wrong) {
      p.tap(r, c);
    }
    expect(p.hint(), (r, c));
    expect(p.cells[r][c], p.solution[r][c]);
    expect(p.locked[r][c], lockHint);
    final next = p.hint();
    expect(next, isNotNull);
    expect(p.cells[next!.$1][next.$2], p.solution[next.$1][next.$2]);
    expect(p.hintsUsed, 2);
    solveByTapping(p);
    expect(p.stars, p.mistakes == 0 ? 2 : 1);
  });

  test('hints alone can finish any level', () {
    for (final id in [1, 21, 41, 60]) {
      final p = PuzzleState(loadLevel(id));
      var guard = 0;
      while (!p.solved && guard++ < 400) {
        expect(p.hint(), isNotNull);
      }
      expect(p.solved, isTrue, reason: 'L$id');
    }
  });

  test('work in progress survives encode/restore', () {
    final level = loadLevel(7);
    final p = PuzzleState(level);
    final (r, c) = firstFree(p);
    p.tap(r, c);
    p.hint();
    final data = p.encode();
    final q = PuzzleState(level)..restore(data);
    expect(q.cells, p.cells);
    expect(q.locked, p.locked);
    expect(q.hintsUsed, 1);
    expect(PuzzleState(loadLevel(8)).restore(data), isFalse);
    expect(PuzzleState(level).restore('not json'), isFalse);
  });

  test('restart keeps anchors and hints', () {
    final p = PuzzleState(loadLevel(3));
    final (r, c) = firstFree(p);
    p.tap(r, c);
    final hinted = p.hint()!;
    p.restart();
    expect(p.cells[r][c] == unknownStitch || (r, c) == hinted, isTrue);
    expect(p.locked[hinted.$1][hinted.$2], lockHint);
    expect(p.canUndo, isFalse);
  });
}
