import 'dart:convert';

import 'logic/level_data.dart';
import 'logic/line_solver.dart';
import 'logic/row_rules.dart';

/// Why a stitch cannot be changed.
const int lockNone = 0;
const int lockAnchor = 1;
const int lockHint = 2;

/// The player's work on one level. Pure Dart, no Flutter or Flame.
class PuzzleState {
  PuzzleState(this.level)
    : specs = [for (var r = 0; r < level.rows; r++) level.rowSpec(r)],
      solution = [for (var r = 0; r < level.rows; r++) level.solutionRow(r)],
      cells = [for (var r = 0; r < level.rows; r++) level.anchorRow(r)],
      locked = [
        for (var r = 0; r < level.rows; r++)
          [
            for (var c = 0; c < level.stitches; c++)
              level.anchors[r][c] == noAnchorLetter ? lockNone : lockAnchor,
          ],
      ],
      rowStates = List<RowState>.filled(level.rows, RowState.open) {
    for (var r = 0; r < rows; r++) {
      rowStates[r] = checkRow(cells[r], specs[r]);
    }
  }

  final LevelData level;
  final List<RowSpec> specs;
  final List<List<int>> solution;
  final List<List<int>> cells;
  final List<List<int>> locked;
  final List<RowState> rowStates;

  /// Encoded moves: (row * 64 + col) * 4 + (previous value + 1).
  final List<int> _undo = [];

  /// Times the player left a row breaking a rule. A row that turns red
  /// while the player is still cycling the same stitch (empty → main →
  /// contrast passes through main) only counts once they move on.
  int mistakes = 0;

  /// The stitch whose tap turned its row red, not yet counted.
  (int, int)? _pending;
  int hintsUsed = 0;

  int get rows => level.rows;
  int get stitches => level.stitches;
  bool get canUndo => _undo.isNotEmpty && !solved;

  bool get solved {
    for (final s in rowStates) {
      if (s != RowState.valid) return false;
    }
    return true;
  }

  /// Stars earned: 1 for finishing, +1 without hints, +1 without mistakes.
  int get stars => 1 + (hintsUsed == 0 ? 1 : 0) + (mistakes == 0 ? 1 : 0);

  /// Mistakes including a red row the player has not moved away from yet.
  int get mistakesSoFar {
    final pending = _pending;
    final open = pending != null && rowStates[pending.$1] == RowState.broken;
    return mistakes + (open ? 1 : 0);
  }

  bool canTap(int r, int c) =>
      !solved &&
      r >= 0 &&
      r < rows &&
      c >= 0 &&
      c < stitches &&
      locked[r][c] == lockNone;

  /// Cycles empty → main → contrast → empty. Returns true if it changed.
  bool tap(int r, int c) {
    if (!canTap(r, c)) return false;
    if (_pending != null && _pending != (r, c)) _commitPending();
    final before = cells[r][c];
    cells[r][c] = switch (before) {
      unknownStitch => mainStitch,
      mainStitch => contrastStitch,
      _ => unknownStitch,
    };
    _undo.add(((r * 64 + c) << 2) | (before + 1));
    _refresh(r, countMistake: true);
    return true;
  }

  /// Reverts the last move. Returns true if something changed.
  bool undo() {
    while (_undo.isNotEmpty && !solved) {
      final code = _undo.removeLast();
      final before = (code & 3) - 1;
      final pos = code >> 2;
      final r = pos ~/ 64;
      final c = pos % 64;
      if (locked[r][c] != lockNone) continue; // A hint fixed it since.
      cells[r][c] = before;
      _refresh(r, countMistake: false);
      _dropPendingIfFixed();
      return true;
    }
    return false;
  }

  /// Clears every stitch the player placed. Anchors and hinted stitches
  /// stay; mistakes and hints already used still count for stars.
  void restart() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < stitches; c++) {
        if (locked[r][c] == lockNone) cells[r][c] = unknownStitch;
      }
      _refresh(r, countMistake: false);
    }
    _undo.clear();
    _dropPendingIfFixed();
  }

  /// Reveals one stitch and pins it. First fixes a wrong stitch if there is
  /// one, otherwise places the next stitch line logic can deduce. Returns
  /// the stitch as (row, col), or null if there is nothing to reveal.
  (int, int)? hint() {
    if (solved) return null;
    _commitPending();
    (int, int)? target;
    // A wrong stitch, preferring rows that already break a rule.
    for (final brokenFirst in const [true, false]) {
      for (var r = 0; r < rows && target == null; r++) {
        if (brokenFirst && rowStates[r] != RowState.broken) continue;
        for (var c = 0; c < stitches; c++) {
          final v = cells[r][c];
          if (v != unknownStitch && v != solution[r][c]) {
            target = (r, c);
            break;
          }
        }
      }
      if (target != null) break;
    }
    // Otherwise the next deduction, on the row closest to done.
    if (target == null) {
      var bestOpen = 1 << 20;
      for (var r = 0; r < rows; r++) {
        if (rowStates[r] == RowState.valid) continue;
        final next = nextDeduction(cells[r], specs[r]);
        if (next == null) continue;
        final open = cells[r].where((v) => v == unknownStitch).length;
        if (open < bestOpen) {
          bestOpen = open;
          target = (r, next.$1);
        }
      }
    }
    // Fallback: any empty stitch.
    for (var r = 0; r < rows && target == null; r++) {
      for (var c = 0; c < stitches; c++) {
        if (cells[r][c] == unknownStitch) {
          target = (r, c);
          break;
        }
      }
    }
    if (target == null) return null;
    final (r, c) = target;
    cells[r][c] = solution[r][c];
    locked[r][c] = lockHint;
    hintsUsed++;
    _refresh(r, countMistake: false);
    return target;
  }

  void _refresh(int r, {required bool countMistake}) {
    final before = rowStates[r];
    final after = checkRow(cells[r], specs[r]);
    rowStates[r] = after;
    if (!countMistake) return;
    final pending = _pending;
    if (after == RowState.broken && before != RowState.broken) {
      _pending = _lastTapped;
    } else if (pending != null && pending.$1 == r && after != RowState.broken) {
      _pending = null;
    }
  }

  (int, int) get _lastTapped {
    final pos = _undo.last >> 2;
    return (pos ~/ 64, pos % 64);
  }

  void _commitPending() {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    if (rowStates[pending.$1] == RowState.broken) mistakes++;
  }

  void _dropPendingIfFixed() {
    final pending = _pending;
    if (pending != null && rowStates[pending.$1] != RowState.broken) {
      _pending = null;
    }
  }

  /// Saves work in progress (local storage only).
  String encode() => jsonEncode({
    'id': level.id,
    'cells': [for (final row in cells) row.map(stitchToLetter).join()],
    'hints': [
      for (final row in locked)
        row.map((l) => l == lockHint ? 'H' : '-').join(),
    ],
    'mistakes': mistakes,
    'hintsUsed': hintsUsed,
  });

  /// Restores [encode]d work for the same level. Ignores anything that does
  /// not fit (another level, other size, corrupt data).
  bool restore(String? data) {
    if (data == null) return false;
    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      if (json['id'] != level.id) return false;
      final saved = [for (final s in json['cells'] as List) s as String];
      final hints = [for (final s in json['hints'] as List) s as String];
      if (saved.length != rows || hints.length != rows) return false;
      for (var r = 0; r < rows; r++) {
        if (saved[r].length != stitches || hints[r].length != stitches) {
          return false;
        }
      }
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < stitches; c++) {
          if (locked[r][c] == lockAnchor) continue;
          if (hints[r][c] == 'H') {
            cells[r][c] = solution[r][c];
            locked[r][c] = lockHint;
          } else {
            cells[r][c] = letterToStitch(saved[r][c]);
          }
        }
        rowStates[r] = checkRow(cells[r], specs[r]);
      }
      mistakes = json['mistakes'] as int? ?? 0;
      hintsUsed = json['hintsUsed'] as int? ?? 0;
      return true;
    } catch (_) {
      return false;
    }
  }
}
