/// Canonical Float Rule row rules (spec "Rules (canonical)").
///
/// Pure Dart: shared by the game, the hint system and
/// `tool/gen_levels.dart`. Never import Flutter here.
library;

/// Cell values. A row is a list of these.
const int unknownStitch = -1;
const int mainStitch = 0;
const int contrastStitch = 1;

/// The constraints of one row.
class RowSpec {
  const RowSpec({
    required this.width,
    required this.contrast,
    required this.floatLimit,
    required this.round,
  });

  /// Stitches in the row.
  final int width;

  /// Rule 2: number of contrast (C) stitches in the row.
  final int contrast;

  /// Rule 3: no run of one colour longer than this.
  final int floatLimit;

  /// Rule 5: runs wrap from the last stitch to the first.
  final bool round;

  /// Number of main (M) stitches in the row.
  int get main => width - contrast;

  int need(int colour) => colour == contrastStitch ? contrast : main;
}

/// Length of the run of [colour] that contains [i], treating `cells[i]` as
/// [colour] whatever it holds. Unknown cells break runs. Wraps in the round.
int runThrough(List<int> cells, int i, int colour, RowSpec spec) {
  final w = spec.width;
  var len = 1;
  var j = i;
  while (len < w) {
    j--;
    if (j < 0) {
      if (!spec.round) break;
      j = w - 1;
    }
    if (cells[j] != colour) break;
    len++;
  }
  j = i;
  while (len < w) {
    j++;
    if (j >= w) {
      if (!spec.round) break;
      j = 0;
    }
    if (cells[j] != colour) break;
    len++;
  }
  return len;
}

/// True if any run of placed stitches is longer than the float limit.
bool hasLongFloat(List<int> cells, RowSpec spec) {
  for (var i = 0; i < spec.width; i++) {
    final v = cells[i];
    if (v == unknownStitch) continue;
    if (runThrough(cells, i, v, spec) > spec.floatLimit) return true;
  }
  return false;
}

/// State of a row while the player works on it.
enum RowState {
  /// Some stitches are still empty and nothing breaks a rule yet.
  open,

  /// Every stitch is placed and every rule holds.
  valid,

  /// A rule is already broken (too many of a colour, or a float too long).
  broken,
}

/// Checks a (possibly partial) row against rules 2, 3 and 5.
RowState checkRow(List<int> cells, RowSpec spec) {
  var c = 0;
  var m = 0;
  for (var i = 0; i < spec.width; i++) {
    final v = cells[i];
    if (v == contrastStitch) {
      c++;
    } else if (v == mainStitch) {
      m++;
    }
  }
  if (c > spec.contrast || m > spec.main) return RowState.broken;
  if (hasLongFloat(cells, spec)) return RowState.broken;
  return c + m == spec.width ? RowState.valid : RowState.open;
}
