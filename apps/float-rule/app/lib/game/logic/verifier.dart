/// Checks shipped levels: rules, clues, anchors, a unique solution and
/// solvability by line logic alone. Used by `tool/gen_levels.dart --verify`
/// and by `test/levels_test.dart`.
library;

import 'level_data.dart';
import 'line_solver.dart';
import 'row_rules.dart';

/// Problems with [level], empty if it is good.
List<String> verifyLevel(
  LevelData level, {
  SolverConfig config = SolverConfig.standard,
}) {
  final problems = <String>[];
  void fail(String msg) => problems.add('level ${level.id}: $msg');

  if (level.clues.length != level.rows ||
      level.anchors.length != level.rows ||
      level.solution.length != level.rows) {
    fail('row count does not match clues/anchors/solution');
    return problems;
  }
  for (var r = 0; r < level.rows; r++) {
    if (level.anchors[r].length != level.stitches ||
        level.solution[r].length != level.stitches) {
      fail('row $r has the wrong width');
      continue;
    }
    final spec = level.rowSpec(r);
    final solution = level.solutionRow(r);
    if (solution.contains(unknownStitch)) {
      fail('row $r solution has an unknown stitch');
      continue;
    }
    final contrast = solution.where((v) => v == contrastStitch).length;
    if (contrast != level.clues[r]) {
      fail('row $r clue ${level.clues[r]} != solution count $contrast');
    }
    if (checkRow(solution, spec) != RowState.valid) {
      fail('row $r solution breaks the float rule');
    }
    final anchors = level.anchorRow(r);
    for (var i = 0; i < level.stitches; i++) {
      if (anchors[i] != unknownStitch && anchors[i] != solution[i]) {
        fail('row $r anchor $i does not match the solution');
      }
    }
    final completions = countCompletions(anchors, spec);
    if (completions != 1) {
      fail('row $r has ${completions == 0 ? 'no' : 'more than one'} solution');
    }
    final work = List<int>.of(anchors);
    final result = solveRow(work, spec, config);
    if (!result.solved || result.contradiction) {
      fail('row $r is not solvable by line logic alone');
    } else {
      for (var i = 0; i < level.stitches; i++) {
        if (work[i] != solution[i]) {
          fail('row $r line logic reached a different solution');
          break;
        }
      }
    }
  }
  return problems;
}

/// Problems across the whole catalogue: per-level checks plus ids, packs,
/// duplicate motifs and the spec's content quota.
List<String> verifyCatalogue(
  List<PackInfo> packs,
  Map<String, LevelData> levelsByFile, {
  int expectedLevels = 60,
}) {
  final problems = <String>[];
  final seenMotifs = <String, int>{};
  var expectedId = 1;
  for (final pack in packs) {
    for (final file in pack.levelFiles) {
      final level = levelsByFile[file];
      if (level == null) {
        problems.add('$file listed in index.json but missing');
        continue;
      }
      if (level.id != expectedId) {
        problems.add('$file has id ${level.id}, expected $expectedId');
      }
      expectedId++;
      if (level.pack != pack.id) {
        problems.add('$file is in pack ${pack.id} but says ${level.pack}');
      }
      problems.addAll(verifyLevel(level));
      final key = level.solution.join('/');
      final other = seenMotifs[key];
      if (other != null) {
        problems.add('level ${level.id} repeats the motif of level $other');
      }
      seenMotifs[key] = level.id;
    }
  }
  if (expectedId - 1 != expectedLevels) {
    problems.add('${expectedId - 1} levels, expected $expectedLevels');
  }
  return problems;
}
