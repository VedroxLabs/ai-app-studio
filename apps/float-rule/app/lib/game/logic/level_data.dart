/// Level and pack data, as stored in `assets/levels/*.json`.
///
/// Pure Dart so `tool/gen_levels.dart` reads and writes the same schema.
library;

import 'row_rules.dart';

/// Stitch letters used in the JSON files.
const String mainLetter = 'M';
const String contrastLetter = 'C';
const String noAnchorLetter = '-';

int letterToStitch(String letter) => switch (letter) {
  mainLetter => mainStitch,
  contrastLetter => contrastStitch,
  _ => unknownStitch,
};

String stitchToLetter(int stitch) => switch (stitch) {
  mainStitch => mainLetter,
  contrastStitch => contrastLetter,
  _ => noAnchorLetter,
};

/// One puzzle. Rows are independent; each row has one solution.
class LevelData {
  LevelData({
    required this.id,
    required this.pack,
    required this.name,
    required this.rows,
    required this.stitches,
    required this.floatLimit,
    required this.round,
    required this.clues,
    required this.anchors,
    required this.solution,
    this.tutorial,
  });

  factory LevelData.fromJson(Map<String, dynamic> json) => LevelData(
    id: json['id'] as int,
    pack: json['pack'] as int,
    name: json['name'] as String,
    rows: json['rows'] as int,
    stitches: json['stitches'] as int,
    floatLimit: json['floatLimit'] as int,
    round: json['round'] as bool,
    clues: [for (final c in json['clues'] as List) c as int],
    anchors: [for (final a in json['anchors'] as List) a as String],
    solution: [for (final s in json['solution'] as List) s as String],
    tutorial: json['tutorial'] as String?,
  );

  final int id;
  final int pack;

  /// Motif name, shown on the Complete screen.
  final String name;
  final int rows;
  final int stitches;
  final int floatLimit;
  final bool round;

  /// Contrast stitches per row.
  final List<int> clues;

  /// Per row: `M`/`C` for an anchor stitch, `-` for an empty one.
  final List<String> anchors;

  /// Per row: `M`/`C`. The finished motif.
  final List<String> solution;

  /// Tutorial overlay key, or null.
  final String? tutorial;

  /// True when the float limit can never bite (level 1 only).
  bool get floatLimitShown => floatLimit < stitches;

  RowSpec rowSpec(int row) => RowSpec(
    width: stitches,
    contrast: clues[row],
    floatLimit: floatLimit,
    round: round,
  );

  List<int> anchorRow(int row) => [
    for (var i = 0; i < stitches; i++) letterToStitch(anchors[row][i]),
  ];

  List<int> solutionRow(int row) => [
    for (var i = 0; i < stitches; i++) letterToStitch(solution[row][i]),
  ];

  int get anchorCount {
    var n = 0;
    for (final row in anchors) {
      for (var i = 0; i < row.length; i++) {
        if (row[i] != noAnchorLetter) n++;
      }
    }
    return n;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'pack': pack,
    'name': name,
    'rows': rows,
    'stitches': stitches,
    'floatLimit': floatLimit,
    'round': round,
    'clues': clues,
    'anchors': anchors,
    'solution': solution,
    if (tutorial != null) 'tutorial': tutorial,
  };
}

/// A pack of levels, from `assets/levels/index.json`.
class PackInfo {
  const PackInfo({
    required this.id,
    required this.name,
    required this.unlockStars,
    required this.levelFiles,
  });

  factory PackInfo.fromJson(Map<String, dynamic> json) => PackInfo(
    id: json['id'] as int,
    name: json['name'] as String,
    unlockStars: json['unlockStars'] as int,
    levelFiles: [for (final f in json['levels'] as List) f as String],
  );

  final int id;
  final String name;

  /// Total stars needed to open the pack (spec reward economy).
  final int unlockStars;
  final List<String> levelFiles;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'unlockStars': unlockStars,
    'levels': levelFiles,
  };
}

List<PackInfo> packsFromIndexJson(Map<String, dynamic> json) => [
  for (final p in json['packs'] as List)
    PackInfo.fromJson(p as Map<String, dynamic>),
];
