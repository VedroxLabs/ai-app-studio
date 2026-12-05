/// Line-logic solver for one Float Rule row.
///
/// It only uses deductions a player can make from the row itself, applied
/// one after another until nothing changes (no guessing, no backtracking
/// over the whole row):
///
/// 1. **Count** (rule 2): once a row has all its contrast stitches, the rest
///    are main, and the other way round.
/// 2. **Float** (rules 3 and 5): a stitch that would make a run longer than
///    the float limit must be the other colour.
/// 3. **Gaps**: each gap of empty stitches between placed ones can hold only
///    so many contrast stitches without breaking the float limit next to its
///    neighbours. Summing the gaps' capacities against the row's count fixes
///    how many go in each gap; a stitch that is the same in every way of
///    filling a short gap (at most [SolverConfig.maxGap] stitches) is placed.
///
/// Every rule is sound: it only places a stitch that every valid completion
/// shares. So if the solver fills a row, that completion is the row's only
/// solution. `countCompletions` checks uniqueness independently by brute
/// force.
library;

import 'row_rules.dart';

/// Which deductions the solver may use. Easier levels use fewer.
class SolverConfig {
  const SolverConfig({
    this.useFloat = true,
    this.useGaps = true,
    this.maxGap = 6,
  });

  /// Count rule only (level 1).
  static const SolverConfig countOnly = SolverConfig(
    useFloat: false,
    useGaps: false,
    maxGap: 0,
  );

  /// Count and float rules (levels 2 and 3).
  static const SolverConfig countAndFloat = SolverConfig(useGaps: false);

  /// The rule set every shipped level is verified with.
  static const SolverConfig standard = SolverConfig();

  final bool useFloat;
  final bool useGaps;

  /// Longest gap whose stitches the gap rule may place.
  final int maxGap;
}

/// The deductions, easiest first.
enum LogicRule { count, float, gap }

/// Outcome of [solveRow].
class LineResult {
  const LineResult({
    required this.solved,
    required this.contradiction,
    required this.hardest,
  });

  /// Every stitch was placed.
  final bool solved;

  /// The row (with its anchors) breaks a rule or cannot be completed.
  final bool contradiction;

  /// Hardest rule the solver needed, or null if none was needed.
  final LogicRule? hardest;
}

const int _contradiction = -1;

/// Solves [cells] in place as far as line logic allows.
LineResult solveRow(
  List<int> cells,
  RowSpec spec, [
  SolverConfig config = SolverConfig.standard,
]) {
  if (checkRow(cells, spec) == RowState.broken) {
    return const LineResult(solved: false, contradiction: true, hardest: null);
  }
  LogicRule? hardest;
  while (true) {
    final rule = _applyOne(cells, spec, config);
    if (rule == null) break;
    if (rule.$2 == _contradiction) {
      return LineResult(solved: false, contradiction: true, hardest: hardest);
    }
    if (hardest == null || rule.$1.index > hardest.index) hardest = rule.$1;
  }
  final solved = !cells.contains(unknownStitch);
  return LineResult(
    solved: solved,
    contradiction: solved && checkRow(cells, spec) != RowState.valid,
    hardest: hardest,
  );
}

/// Applies the easiest rule that places at least one stitch. Returns the
/// rule and the number of stitches placed (or [_contradiction]), or null
/// when no rule applies.
(LogicRule, int)? _applyOne(
  List<int> cells,
  RowSpec spec,
  SolverConfig config,
) {
  final count = applyCountRule(cells, spec);
  if (count != 0) return (LogicRule.count, count);
  if (config.useFloat) {
    final float = applyFloatRule(cells, spec);
    if (float != 0) return (LogicRule.float, float);
  }
  if (config.useGaps) {
    final gaps = applyGapRule(cells, spec, config.maxGap);
    if (gaps != 0) return (LogicRule.gap, gaps);
  }
  return null;
}

/// The next stitch line logic can place in [cells] (which is not changed),
/// as (index, colour, rule), or null if none.
(int, int, LogicRule)? nextDeduction(
  List<int> cells,
  RowSpec spec, [
  SolverConfig config = SolverConfig.standard,
]) {
  final work = List<int>.of(cells);
  final applied = _applyOne(work, spec, config);
  if (applied == null || applied.$2 == _contradiction) return null;
  for (var i = 0; i < spec.width; i++) {
    if (cells[i] == unknownStitch && work[i] != unknownStitch) {
      return (i, work[i], applied.$1);
    }
  }
  return null;
}

/// Rule 2. Returns stitches placed, or -1 on a contradiction.
int applyCountRule(List<int> cells, RowSpec spec) {
  var c = 0;
  var m = 0;
  for (var i = 0; i < spec.width; i++) {
    if (cells[i] == contrastStitch) c++;
    if (cells[i] == mainStitch) m++;
  }
  if (c > spec.contrast || m > spec.main) return _contradiction;
  final unknown = spec.width - c - m;
  if (unknown == 0) return 0;
  final int fill;
  if (c == spec.contrast) {
    fill = mainStitch;
  } else if (m == spec.main) {
    fill = contrastStitch;
  } else {
    return 0;
  }
  for (var i = 0; i < spec.width; i++) {
    if (cells[i] == unknownStitch) cells[i] = fill;
  }
  return unknown;
}

/// Rules 3 and 5. Returns stitches placed, or -1 on a contradiction.
int applyFloatRule(List<int> cells, RowSpec spec) {
  var placed = 0;
  for (var i = 0; i < spec.width; i++) {
    if (cells[i] != unknownStitch) continue;
    final mainTooLong =
        runThrough(cells, i, mainStitch, spec) > spec.floatLimit;
    final contrastTooLong =
        runThrough(cells, i, contrastStitch, spec) > spec.floatLimit;
    if (mainTooLong && contrastTooLong) return _contradiction;
    if (mainTooLong || contrastTooLong) {
      cells[i] = mainTooLong ? contrastStitch : mainStitch;
      placed++;
    }
  }
  return placed;
}

/// Maximal gaps of empty stitches, as index lists (wrapping in the round).
List<List<int>> findGaps(List<int> cells, RowSpec spec) {
  final w = spec.width;
  final gaps = <List<int>>[];
  var start = 0;
  if (spec.round) {
    start = -1;
    for (var i = 0; i < w; i++) {
      if (cells[i] != unknownStitch) {
        start = i;
        break;
      }
    }
    if (start < 0) return [List<int>.generate(w, (i) => i)];
  }
  List<int>? current;
  for (var k = 0; k < w; k++) {
    final i = (start + k) % w;
    if (cells[i] == unknownStitch) {
      (current ??= <int>[]).add(i);
    } else if (current != null) {
      gaps.add(current);
      current = null;
    }
  }
  if (current != null) gaps.add(current);
  return gaps;
}

/// Every way to fill [gap] that keeps runs within the float limit, looking
/// only at the gap and the placed stitches next to it. Calls [onFill] with
/// a bit mask (bit j set = contrast at `gap[j]`) and the contrast count.
void enumerateGap(
  List<int> cells,
  List<int> gap,
  RowSpec spec,
  int maxContrast,
  int maxMain,
  void Function(int mask, int contrast) onFill,
) {
  void place(int j, int mask, int c, int m) {
    if (j == gap.length) {
      onFill(mask, c);
      return;
    }
    final p = gap[j];
    if (m < maxMain) {
      cells[p] = mainStitch;
      if (runThrough(cells, p, mainStitch, spec) <= spec.floatLimit) {
        place(j + 1, mask, c, m + 1);
      }
    }
    if (c < maxContrast) {
      cells[p] = contrastStitch;
      if (runThrough(cells, p, contrastStitch, spec) <= spec.floatLimit) {
        place(j + 1, mask | (1 << j), c + 1, m);
      }
    }
    cells[p] = unknownStitch;
  }

  place(0, 0, 0, 0);
}

/// The gap rule. Returns stitches placed, or -1 on a contradiction.
int applyGapRule(List<int> cells, RowSpec spec, int maxGap) {
  var c = 0;
  var m = 0;
  for (var i = 0; i < spec.width; i++) {
    if (cells[i] == contrastStitch) c++;
    if (cells[i] == mainStitch) m++;
  }
  final needC = spec.contrast - c;
  final needM = spec.main - m;
  if (needC < 0 || needM < 0) return _contradiction;
  final gaps = findGaps(cells, spec);
  if (gaps.isEmpty) return 0;
  final masks = <List<int>>[];
  final counts = <List<int>>[];
  final minC = <int>[];
  final maxC = <int>[];
  for (final gap in gaps) {
    final gm = <int>[];
    final gc = <int>[];
    enumerateGap(cells, gap, spec, needC, needM, (mask, cc) {
      gm.add(mask);
      gc.add(cc);
    });
    if (gm.isEmpty) return _contradiction;
    var lo = gc.first;
    var hi = gc.first;
    for (final v in gc) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    masks.add(gm);
    counts.add(gc);
    minC.add(lo);
    maxC.add(hi);
  }
  var sumMin = 0;
  var sumMax = 0;
  for (var s = 0; s < gaps.length; s++) {
    sumMin += minC[s];
    sumMax += maxC[s];
  }
  if (needC < sumMin || needC > sumMax) return _contradiction;

  final updates = <int, int>{};
  for (var s = 0; s < gaps.length; s++) {
    final gap = gaps[s];
    if (gap.length > maxGap) continue;
    final lo = _max(minC[s], needC - (sumMax - maxC[s]));
    final hi = _min(maxC[s], needC - (sumMin - minC[s]));
    final full = (1 << gap.length) - 1;
    var always = full;
    var ever = 0;
    var any = false;
    for (var f = 0; f < masks[s].length; f++) {
      final cc = counts[s][f];
      if (cc < lo || cc > hi) continue;
      any = true;
      always &= masks[s][f];
      ever |= masks[s][f];
    }
    if (!any) return _contradiction;
    for (var j = 0; j < gap.length; j++) {
      final bit = 1 << j;
      if (always & bit != 0) {
        updates[gap[j]] = contrastStitch;
      } else if (ever & bit == 0) {
        updates[gap[j]] = mainStitch;
      }
    }
  }
  updates.forEach((i, v) => cells[i] = v);
  return updates.length;
}

/// Brute-force count of valid completions of [cells], stopping at [limit].
/// Independent of the logic rules: used to prove uniqueness.
int countCompletions(List<int> cells, RowSpec spec, {int limit = 2}) {
  if (checkRow(cells, spec) == RowState.broken) return 0;
  final work = List<int>.of(cells);
  final gap = <int>[
    for (var i = 0; i < spec.width; i++)
      if (work[i] == unknownStitch) i,
  ];
  var c = 0;
  for (final v in work) {
    if (v == contrastStitch) c++;
  }
  final needC = spec.contrast - c;
  final needM = gap.length - needC;
  if (needC < 0 || needM < 0) return 0;
  var found = 0;
  void place(int j, int cc, int mm) {
    if (found >= limit) return;
    if (j == gap.length) {
      found++;
      return;
    }
    final p = gap[j];
    if (mm < needM) {
      work[p] = mainStitch;
      if (runThrough(work, p, mainStitch, spec) <= spec.floatLimit) {
        place(j + 1, cc, mm + 1);
      }
    }
    if (cc < needC) {
      work[p] = contrastStitch;
      if (runThrough(work, p, contrastStitch, spec) <= spec.floatLimit) {
        place(j + 1, cc + 1, mm);
      }
    }
    work[p] = unknownStitch;
  }

  place(0, 0, 0);
  return found;
}

int _max(int a, int b) => a > b ? a : b;
int _min(int a, int b) => a < b ? a : b;
