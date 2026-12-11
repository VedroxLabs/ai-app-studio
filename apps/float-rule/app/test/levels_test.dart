import 'dart:convert';
import 'dart:io';

import 'package:float_rule/game/logic/level_data.dart';
import 'package:float_rule/game/logic/line_solver.dart';
import 'package:float_rule/game/logic/verifier.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reads the shipped levels straight from assets/levels (same files the
/// app bundles), like `dart run tool/gen_levels.dart --verify`.
({List<PackInfo> packs, Map<String, LevelData> byFile}) _load() {
  final dir = Directory('assets/levels');
  final index = jsonDecode(
    File('${dir.path}/index.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final packs = packsFromIndexJson(index);
  final byFile = <String, LevelData>{};
  for (final p in packs) {
    for (final f in p.levelFiles) {
      byFile[f] = LevelData.fromJson(
        jsonDecode(File('${dir.path}/$f').readAsStringSync())
            as Map<String, dynamic>,
      );
    }
  }
  return (packs: packs, byFile: byFile);
}

void main() {
  final data = _load();
  final levels = [
    for (final p in data.packs)
      for (final f in p.levelFiles) data.byFile[f]!,
  ];
  LevelData level(int id) => levels.firstWhere((l) => l.id == id);

  test('verifier: all 60 levels unique and solvable by line logic alone', () {
    final problems = verifyCatalogue(data.packs, data.byFile);
    expect(problems, isEmpty, reason: problems.join('\n'));
    expect(levels.length, 60);
  });

  test('no stray level files outside index.json', () {
    final files = Directory('assets/levels')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n != 'index.json')
        .toSet();
    expect(files, data.byFile.keys.toSet());
  });

  test('3 packs of 20 with the spec unlock thresholds', () {
    expect(data.packs.map((p) => p.levelFiles.length), [20, 20, 20]);
    expect(data.packs.map((p) => p.unlockStars), [0, 40, 90]);
  });

  test('difficulty curve follows the spec', () {
    for (final l in levels) {
      final id = l.id;
      if (id <= 5) {
        expect(l.stitches, inInclusiveRange(6, 8), reason: 'L$id width');
        expect(l.rows, inInclusiveRange(4, 6), reason: 'L$id rows');
        expect(l.tutorial, isNotNull, reason: 'L$id tutorial');
      } else if (id <= 20) {
        expect(l.stitches, inInclusiveRange(8, 10), reason: 'L$id width');
        expect(l.floatLimit, 3);
      } else if (id <= 40) {
        expect(l.stitches, 12, reason: 'L$id width');
        expect(l.floatLimit, 2, reason: 'pack 2 is max 2');
        expect(l.round, isFalse);
      } else {
        // Spec 12-16; 12 so stitches stay >= 24 dp on a 320 dp phone.
        expect(l.stitches, 12, reason: 'L$id width');
        expect(l.round, isTrue, reason: 'pack 3 is in the round');
      }
    }
    // First 60 seconds: L1 is a 6 × 4 grid.
    expect((level(1).stitches, level(1).rows), (6, 4));
  });

  test('fewer anchors in pack 2 than in the tutorial levels', () {
    double share(LevelData l) => l.anchorCount / (l.rows * l.stitches);
    final tutorial = levels.where((l) => l.id <= 5).map(share);
    final pack2 = levels.where((l) => l.pack == 2).map(share);
    double avg(Iterable<double> xs) => xs.reduce((a, b) => a + b) / xs.length;
    expect(avg(pack2), lessThan(avg(tutorial)));
  });

  test('L1 needs only rule 2, L2 introduces the float limit', () {
    final l1 = level(1);
    expect(l1.floatLimitShown, isFalse);
    for (var r = 0; r < l1.rows; r++) {
      final res = solveRow(
        l1.anchorRow(r),
        l1.rowSpec(r),
        SolverConfig.countOnly,
      );
      expect(res.solved, isTrue, reason: 'L1 row $r');
    }
    final l2 = level(2);
    expect(l2.floatLimitShown, isTrue);
    var needsFloat = false;
    for (var r = 0; r < l2.rows; r++) {
      final res = solveRow(
        l2.anchorRow(r),
        l2.rowSpec(r),
        SolverConfig.countAndFloat,
      );
      expect(res.solved, isTrue, reason: 'L2 row $r');
      if (res.hardest == LogicRule.float) needsFloat = true;
    }
    expect(needsFloat, isTrue);
  });

  test('tutorial overlays: L1-5, L21 (max 2) and L41 (round)', () {
    expect(
      {
        for (final l in levels)
          if (l.tutorial != null) l.id: l.tutorial,
      },
      {
        1: 'count',
        2: 'float',
        3: 'anchor',
        4: 'gap',
        5: 'stars',
        21: 'tight',
        41: 'round',
      },
    );
  });
}
