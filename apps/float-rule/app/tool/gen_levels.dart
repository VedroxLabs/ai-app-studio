// Float Rule level generator and verifier.
//
//   dart run tool/gen_levels.dart            # regenerate assets/levels/
//   dart run tool/gen_levels.dart --verify   # check the shipped levels
//
// Generation is deterministic (seeded). For every level it stacks original
// peerie motif bands (tool/motifs.dart) into a chart that obeys the pack's
// float rule, then adds anchor stitches one at a time until the line-logic
// solver in lib/game/logic/line_solver.dart (the same code the game uses
// for hints) fills every row, removes anchors the solver does not need, and
// keeps the level only if it needs the rule the difficulty curve asks for.
// --verify re-checks every shipped level: rules, clues, anchors, exactly
// one solution per row (brute force) and a full line-logic solve.
//
// The spec names this tool tools/gen_levels.py. It is Dart so the solver is
// shared with the game rather than duplicated.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:float_rule/game/logic/level_data.dart';
import 'package:float_rule/game/logic/line_solver.dart';
import 'package:float_rule/game/logic/row_rules.dart';
import 'package:float_rule/game/logic/verifier.dart';

import 'motifs.dart';

class Plan {
  const Plan({
    required this.id,
    required this.pack,
    required this.width,
    required this.rows,
    required this.floatLimit,
    required this.round,
    required this.config,
    required this.extraFraction,
    required this.targetAnchors,
    this.needs,
    this.tutorial,
  });

  final int id;
  final int pack;
  final int width;
  final int rows;
  final int floatLimit;
  final bool round;
  final SolverConfig config;

  /// Extra anchors on top of the minimum, as a fraction of all stitches.
  final double extraFraction;

  /// Among candidate charts, the generator keeps the one whose share of
  /// anchor stitches is closest to this. Falls along the curve.
  final double targetAnchors;

  /// The level must need at least this rule in some row.
  final LogicRule? needs;
  final String? tutorial;
}

const packs = [
  (id: 1, name: 'Flat · max 3', unlockStars: 0),
  (id: 2, name: 'Flat · max 2', unlockStars: 40),
  (id: 3, name: 'In the round', unlockStars: 90),
];

/// The spec's difficulty curve.
List<Plan> buildPlan() {
  final plans = <Plan>[
    // L1-5 tutorial: 6-8 stitches, 4-6 rows, one rule per level.
    const Plan(
      id: 1,
      pack: 1,
      targetAnchors: 0.5,
      width: 6,
      rows: 4,
      floatLimit: 6, // Float limit not in play yet (introduced in L2).
      round: false,
      config: SolverConfig.countOnly,
      extraFraction: 0.12,
      tutorial: 'count',
    ),
    const Plan(
      id: 2,
      pack: 1,
      targetAnchors: 0.45,
      width: 6,
      rows: 4,
      floatLimit: 3,
      round: false,
      config: SolverConfig.countAndFloat,
      extraFraction: 0.08,
      needs: LogicRule.float,
      tutorial: 'float',
    ),
    const Plan(
      id: 3,
      pack: 1,
      targetAnchors: 0.45,
      width: 7,
      rows: 5,
      floatLimit: 3,
      round: false,
      config: SolverConfig.countAndFloat,
      extraFraction: 0.08,
      needs: LogicRule.float,
      tutorial: 'anchor',
    ),
    const Plan(
      id: 4,
      pack: 1,
      targetAnchors: 0.4,
      width: 8,
      rows: 5,
      floatLimit: 3,
      round: false,
      config: SolverConfig(maxGap: 3),
      extraFraction: 0.06,
      needs: LogicRule.gap,
      tutorial: 'gap',
    ),
    const Plan(
      id: 5,
      pack: 1,
      targetAnchors: 0.4,
      width: 8,
      rows: 6,
      floatLimit: 3,
      round: false,
      config: SolverConfig(maxGap: 4),
      extraFraction: 0.05,
      needs: LogicRule.gap,
      tutorial: 'stars',
    ),
  ];
  // L6-20: 8-10 stitches, anchors thin out.
  for (var i = 0; i < 15; i++) {
    plans.add(
      Plan(
        id: 6 + i,
        pack: 1,
        width: i < 5 ? 8 : (i < 10 ? 9 : 10),
        rows: 6 + i ~/ 3,
        floatLimit: 3,
        round: false,
        config: const SolverConfig(maxGap: 4),
        extraFraction: 0.06 - 0.004 * i,
        targetAnchors: 0.40 - 0.10 * i / 14,
        needs: LogicRule.gap,
      ),
    );
  }
  // L21-40: 12 stitches, tighter float (max 2), minimal anchors.
  for (var i = 0; i < 20; i++) {
    plans.add(
      Plan(
        id: 21 + i,
        pack: 2,
        width: 12,
        rows: 8 + i ~/ 7,
        floatLimit: 2,
        round: false,
        config: const SolverConfig(maxGap: 5),
        extraFraction: 0,
        targetAnchors: 0.32 - 0.10 * i / 19,
        needs: LogicRule.gap,
        tutorial: i == 0 ? 'tight' : null,
      ),
    );
  }
  // L41-60: in the round, 12 stitches, minimal anchors.
  for (var i = 0; i < 20; i++) {
    plans.add(
      Plan(
        id: 41 + i,
        pack: 3,
        // 12 stitches throughout so stitches stay >= 24 dp on a 320 dp
        // phone; L51-60 grow taller instead of wider.
        width: 12,
        rows: i < 10 ? 8 + i ~/ 4 : 10 + (i - 10) ~/ 4,
        floatLimit: 3,
        round: true,
        config: const SolverConfig(),
        extraFraction: 0,
        targetAnchors: 0.30 - 0.10 * i / 19,
        needs: LogicRule.gap,
        tutorial: i == 0 ? 'round' : null,
      ),
    );
  }
  return plans;
}

typedef Motif = ({List<String> rows, List<String> names});

/// Stacks tile bands into a [Plan.rows] × [Plan.width] chart.
Motif composeMotif(Random rng, Plan plan) {
  final limit = min(plan.floatLimit, 3);
  final usable = [
    for (final t in tiles)
      if (t.longestFloat <= limit && (!plan.round || plan.width % t.width == 0))
        t,
  ];
  final rows = <String>[];
  final names = <String>[];
  while (rows.length < plan.rows) {
    final remaining = plan.rows - rows.length;
    var candidates = [
      for (final t in usable)
        if (t.height <= remaining && (rows.isNotEmpty || t.height >= 3)) t,
    ];
    if (candidates.isEmpty) {
      candidates = [
        for (final t in usable)
          if (t.height <= remaining) t,
      ];
    }
    final tile = candidates[rng.nextInt(candidates.length)];
    final invert = rng.nextBool();
    final mirror = rng.nextBool();
    final offset = rng.nextInt(tile.width);
    for (final tileRow in tile.rows) {
      final buf = StringBuffer();
      for (var x = 0; x < plan.width; x++) {
        var i = (x + offset) % tile.width;
        if (mirror) i = tile.width - 1 - i;
        final contrast = (tileRow[i] == '#') != invert;
        buf.write(contrast ? contrastLetter : mainLetter);
      }
      rows.add(buf.toString());
    }
    if (tile.height > 1) names.add(tile.name);
  }
  return (rows: rows, names: names);
}

bool _solves(List<int> anchors, RowSpec spec, SolverConfig config) {
  final work = List<int>.of(anchors);
  final r = solveRow(work, spec, config);
  return r.solved && !r.contradiction;
}

/// Fewest anchors found in a few randomised tries.
List<int> fewestAnchors(
  Random rng,
  List<int> solution,
  RowSpec spec,
  SolverConfig config,
) {
  List<int>? best;
  var bestCount = 1 << 30;
  for (var t = 0; t < 6; t++) {
    final a = minimalAnchors(rng, solution, spec, config);
    final n = a.where((v) => v != unknownStitch).length;
    if (n < bestCount) {
      best = a;
      bestCount = n;
    }
  }
  return best!;
}

/// Locally minimal anchors that let line logic fill the row.
List<int> minimalAnchors(
  Random rng,
  List<int> solution,
  RowSpec spec,
  SolverConfig config,
) {
  final anchors = List<int>.filled(spec.width, unknownStitch);
  while (true) {
    final work = List<int>.of(anchors);
    final r = solveRow(work, spec, config);
    if (r.solved && !r.contradiction) break;
    final open = [
      for (var i = 0; i < spec.width; i++)
        if (work[i] == unknownStitch) i,
    ];
    final pick = open[rng.nextInt(open.length)];
    anchors[pick] = solution[pick];
  }
  final placed = [
    for (var i = 0; i < spec.width; i++)
      if (anchors[i] != unknownStitch) i,
  ]..shuffle(rng);
  for (final i in placed) {
    final saved = anchors[i];
    anchors[i] = unknownStitch;
    if (!_solves(anchors, spec, config)) anchors[i] = saved;
  }
  return anchors;
}

LevelData? tryLevel(Plan plan, Random rng, Set<String> usedMotifs) {
  final motif = composeMotif(rng, plan);
  final key = motif.rows.join('/');
  if (usedMotifs.contains(key)) return null;
  final clues = [
    for (final row in motif.rows) contrastLetter.allMatches(row).length,
  ];
  final specs = [
    for (final c in clues)
      RowSpec(
        width: plan.width,
        contrast: c,
        floatLimit: plan.floatLimit,
        round: plan.round,
      ),
  ];
  final solutions = [
    for (final row in motif.rows)
      [for (var i = 0; i < plan.width; i++) letterToStitch(row[i])],
  ];
  for (var r = 0; r < plan.rows; r++) {
    if (checkRow(solutions[r], specs[r]) != RowState.valid) return null;
  }
  final anchors = [
    for (var r = 0; r < plan.rows; r++)
      fewestAnchors(rng, solutions[r], specs[r], plan.config),
  ];
  // Extra anchors for the gentle early levels, never filling a row.
  var extra = (plan.extraFraction * plan.width * plan.rows).round();
  var guard = 0;
  while (extra > 0 && guard++ < 1000) {
    final r = rng.nextInt(plan.rows);
    final open = [
      for (var i = 0; i < plan.width; i++)
        if (anchors[r][i] == unknownStitch) i,
    ];
    if (open.length < 3) continue;
    final i = open[rng.nextInt(open.length)];
    anchors[r][i] = solutions[r][i];
    extra--;
  }
  LogicRule? hardest;
  for (var r = 0; r < plan.rows; r++) {
    final work = List<int>.of(anchors[r]);
    final res = solveRow(work, specs[r], plan.config);
    if (!res.solved || res.contradiction) return null;
    final h = res.hardest;
    if (h != null && (hardest == null || h.index > hardest.index)) hardest = h;
  }
  if (plan.needs != null &&
      (hardest == null || hardest.index < plan.needs!.index)) {
    return null;
  }
  return LevelData(
    id: plan.id,
    pack: plan.pack,
    name: _name(motif.names),
    rows: plan.rows,
    stitches: plan.width,
    floatLimit: plan.floatLimit,
    round: plan.round,
    clues: clues,
    anchors: [for (final row in anchors) row.map(stitchToLetter).join()],
    solution: motif.rows,
    tutorial: plan.tutorial,
  );
}

String _name(List<String> names) {
  final distinct = <String>[];
  for (final n in names) {
    if (!distinct.contains(n)) distinct.add(n);
  }
  if (distinct.isEmpty) return 'Border';
  if (distinct.length == 1) return distinct.first;
  return '${distinct[0]} & ${distinct[1]}';
}

String levelFile(int id) => 'level_${id.toString().padLeft(3, '0')}.json';

String encodeLevel(LevelData level) {
  String list(List<String> xs) =>
      '[\n${xs.map((x) => '    ${jsonEncode(x)}').join(',\n')}\n  ]';
  final lines = <String>[
    '  "id": ${level.id}',
    '  "pack": ${level.pack}',
    '  "name": ${jsonEncode(level.name)}',
    '  "rows": ${level.rows}',
    '  "stitches": ${level.stitches}',
    '  "floatLimit": ${level.floatLimit}',
    '  "round": ${level.round}',
    '  "clues": ${jsonEncode(level.clues)}',
    '  "anchors": ${list(level.anchors)}',
    '  "solution": ${list(level.solution)}',
    if (level.tutorial != null) '  "tutorial": ${jsonEncode(level.tutorial)}',
  ];
  return '{\n${lines.join(',\n')}\n}\n';
}

Directory levelsDir() {
  final script = File.fromUri(Platform.script);
  return Directory('${script.parent.parent.path}/assets/levels');
}

void generate(Directory dir) {
  final used = <String>{};
  final names = <String, int>{};
  final tileUse = <String, int>{};
  final levels = <LevelData>[];
  for (final plan in buildPlan()) {
    LevelData? level;
    var bestDistance = double.infinity;
    var found = 0;
    for (var attempt = 0; found < 24 && attempt < 5000; attempt++) {
      final candidate = tryLevel(
        plan,
        Random(plan.id * 100003 + attempt),
        used,
      );
      if (candidate == null) continue;
      // Reject charts that repeat more than half of an earlier level.
      if (levels.any((l) => tooSimilar(candidate.solution, l.solution))) {
        continue;
      }
      found++;
      final share =
          candidate.anchorCount / (candidate.rows * candidate.stitches);
      // Stay near the curve's anchor share, and spread motifs around.
      var repeats = 0;
      for (final part in candidate.name.split(' & ')) {
        repeats += tileUse[part] ?? 0;
      }
      final distance = (share - plan.targetAnchors).abs() + 0.012 * repeats;
      if (distance < bestDistance) {
        bestDistance = distance;
        level = candidate;
      }
    }
    if (level == null) {
      throw StateError('no level found for plan ${plan.id}');
    }
    used.add(level.solution.join('/'));
    for (final part in level.name.split(' & ')) {
      tileUse[part] = (tileUse[part] ?? 0) + 1;
    }
    final seen = names[level.name] = (names[level.name] ?? 0) + 1;
    if (seen > 1) {
      level = LevelData(
        id: level.id,
        pack: level.pack,
        name: '${level.name} ${_roman(seen)}',
        rows: level.rows,
        stitches: level.stitches,
        floatLimit: level.floatLimit,
        round: level.round,
        clues: level.clues,
        anchors: level.anchors,
        solution: level.solution,
        tutorial: level.tutorial,
      );
    }
    levels.add(level);
  }
  dir.createSync(recursive: true);
  for (final f in dir.listSync()) {
    if (f is File && f.path.endsWith('.json')) f.deleteSync();
  }
  for (final level in levels) {
    File('${dir.path}/${levelFile(level.id)}')
        .writeAsStringSync(encodeLevel(level));
  }
  final index = {
    'packs': [
      for (final p in packs)
        PackInfo(
          id: p.id,
          name: p.name,
          unlockStars: p.unlockStars,
          levelFiles: [
            for (final l in levels)
              if (l.pack == p.id) levelFile(l.id),
          ],
        ).toJson(),
    ],
  };
  File(
    '${dir.path}/index.json',
  ).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(index)}\n');
  stdout.writeln('Wrote ${levels.length} levels to ${dir.path}');
}

String _roman(int n) => const ['', 'I', 'II', 'III', 'IV', 'V', 'VI'][n];

int verify(Directory dir) {
  final index = jsonDecode(
    File('${dir.path}/index.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final packList = packsFromIndexJson(index);
  final byFile = <String, LevelData>{};
  for (final pack in packList) {
    for (final file in pack.levelFiles) {
      final raw = File('${dir.path}/$file').readAsStringSync();
      byFile[file] = LevelData.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    }
  }
  final problems = verifyCatalogue(packList, byFile);
  for (final pack in packList) {
    stdout.writeln(
      'Pack ${pack.id} "${pack.name}" '
      '(unlock at ${pack.unlockStars} stars): ${pack.levelFiles.length} levels',
    );
    for (final file in pack.levelFiles) {
      final l = byFile[file]!;
      LogicRule? hardest;
      for (var r = 0; r < l.rows; r++) {
        final res = solveRow(l.anchorRow(r), l.rowSpec(r));
        final h = res.hardest;
        if (h != null && (hardest == null || h.index > hardest.index)) {
          hardest = h;
        }
      }
      final pct = (100 * l.anchorCount / (l.rows * l.stitches)).round();
      stdout.writeln(
        '  L${l.id.toString().padLeft(2)} ${l.stitches}x${l.rows} '
        'max ${l.floatLimit}${l.round ? ' round' : ''} '
        'anchors $pct% hardest ${hardest?.name ?? '-'} "${l.name}"',
      );
    }
  }
  if (problems.isEmpty) {
    stdout.writeln(
      'OK: ${byFile.length} levels, every row has exactly one solution and '
      'line logic alone solves it.',
    );
    return 0;
  }
  problems.forEach(stderr.writeln);
  stderr.writeln('FAILED: ${problems.length} problem(s).');
  return 1;
}

/// Tile pairs that look the same: equal (repeated to a common width) up to
/// a cyclic sideways shift, a mirror and a colour swap.
List<String> duplicateTiles() {
  int gcd(int a, int b) => b == 0 ? a : gcd(b, a % b);
  List<String> forms(Tile t, int width) {
    final out = <String>[];
    for (final swap in const [false, true]) {
      for (final mirror in const [false, true]) {
        for (var shift = 0; shift < width; shift++) {
          out.add(
            [
              for (final row in t.rows)
                List.generate(width, (x) {
                  var i = (x + shift) % row.length;
                  if (mirror) i = row.length - 1 - i;
                  return (row[i] == '#') != swap ? '#' : '.';
                }).join(),
            ].join('/'),
          );
        }
      }
    }
    return out;
  }

  final problems = <String>[];
  for (var i = 0; i < tiles.length; i++) {
    for (var j = i + 1; j < tiles.length; j++) {
      final a = tiles[i];
      final b = tiles[j];
      if (a.height != b.height) continue;
      final width = a.width * b.width ~/ gcd(a.width, b.width);
      final fa = forms(a, width).first;
      if (forms(b, width).contains(fa)) {
        problems.add('tile ${b.name} is ${a.name} shifted/mirrored/swapped');
      }
    }
  }
  return problems;
}

void main(List<String> args) {
  final tileProblems = duplicateTiles();
  if (tileProblems.isNotEmpty) {
    tileProblems.forEach(stderr.writeln);
    exitCode = 1;
    return;
  }
  final dir = levelsDir();
  if (args.contains('--verify')) {
    exitCode = verify(dir);
    return;
  }
  generate(dir);
  exitCode = verify(dir);
}
