import '../runway/runway.dart';

/// Wording only: flat pieces have rows, circular pieces have rounds.
enum RowKind { row, round }

/// A saved runway check. All weights are stored in grams.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.colours,
    required this.rowsNeeded,
    this.kind = RowKind.row,
    this.rowsDone,
    this.shaping,
    this.marginPercent = 0,
    this.weighings = 1,
  });

  final String id;
  final String name;
  final RowKind kind;
  final List<YarnColour> colours;
  final int rowsNeeded;

  /// Rows already worked in the piece, if the user told us. Used for the
  /// "start the bind-off by row N" advice.
  final int? rowsDone;
  final Shaping? shaping;
  final double marginPercent;

  /// How many times the yarn has been weighed for the runway (1 = only the
  /// first check).
  final int weighings;

  bool get isStriped => colours.length > 1;

  RunwayInput input({double bindOffRows = defaultBindOffRows}) => RunwayInput(
    colours: colours,
    rowsNeeded: rowsNeeded,
    shaping: shaping,
    marginPercent: marginPercent,
    bindOffRows: bindOffRows,
  );

  /// Null if the stored readings no longer make a valid check.
  RunwayResult? result({double bindOffRows = defaultBindOffRows}) {
    try {
      return computeRunway(input(bindOffRows: bindOffRows));
    } on RunwayException {
      return null;
    }
  }

  Project copyWith({
    String? id,
    String? name,
    List<YarnColour>? colours,
    int? rowsNeeded,
    double? marginPercent,
    Shaping? shaping,
    int? weighings,
    int? rowsDone,
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind,
    colours: colours ?? this.colours,
    rowsNeeded: rowsNeeded ?? this.rowsNeeded,
    rowsDone: rowsDone ?? this.rowsDone,
    shaping: shaping ?? this.shaping,
    marginPercent: marginPercent ?? this.marginPercent,
    weighings: weighings ?? this.weighings,
  );

  /// A new weighing later in the project. Per-row costs stay as measured;
  /// only what is left changes. Rows worked since the last weighing are
  /// added to [rowsDone] when it is known.
  Project reweigh({
    required List<double> remaining,
    required int rowsNeeded,
    int? stitchesNow,
  }) {
    assert(remaining.length == colours.length);
    final done = rowsDone;
    return Project(
      id: id,
      name: name,
      kind: kind,
      colours: [
        for (var c = 0; c < colours.length; c++)
          colours[c].copyWith(remaining: remaining[c]),
      ],
      rowsNeeded: rowsNeeded,
      rowsDone: done == null
          ? null
          : (done + this.rowsNeeded - rowsNeeded).clamp(0, 1 << 30),
      shaping: shaping?.copyWith(stitchesNow: stitchesNow),
      marginPercent: marginPercent,
      weighings: weighings + 1,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'colours': [
      for (final y in colours)
        {
          'name': y.name,
          'before': y.before,
          'after': y.after,
          'sampleRows': y.sampleRows,
          'remaining': y.remaining,
          'stripeRows': y.stripeRows,
        },
    ],
    'rowsNeeded': rowsNeeded,
    'rowsDone': rowsDone,
    'shaping': shaping == null
        ? null
        : {
            'sampleStitches': shaping!.sampleStitches,
            'stitchesNow': shaping!.stitchesNow,
            'change': shaping!.change,
            'every': shaping!.every,
          },
    'marginPercent': marginPercent,
    'weighings': weighings,
  };

  /// Returns null for entries that cannot be read.
  static Project? tryFromJson(Object? json) {
    try {
      final m = (json! as Map).cast<String, Object?>();
      double d(Object? v) => (v! as num).toDouble();
      final s = m['shaping'] as Map?;
      return Project(
        id: m['id']! as String,
        name: m['name']! as String,
        kind: m['kind'] == RowKind.round.name ? RowKind.round : RowKind.row,
        colours: [
          for (final raw in m['colours']! as List)
            () {
              final c = (raw as Map).cast<String, Object?>();
              return YarnColour(
                name: c['name'] as String? ?? '',
                before: d(c['before']),
                after: d(c['after']),
                sampleRows: c['sampleRows']! as int,
                remaining: d(c['remaining']),
                stripeRows: c['stripeRows'] as int? ?? 1,
              );
            }(),
        ],
        rowsNeeded: m['rowsNeeded']! as int,
        rowsDone: m['rowsDone'] as int?,
        shaping: s == null
            ? null
            : Shaping(
                sampleStitches: s['sampleStitches']! as int,
                stitchesNow: s['stitchesNow']! as int,
                change: s['change']! as int,
                every: s['every']! as int,
              ),
        marginPercent: d(m['marginPercent'] ?? 0),
        weighings: m['weighings'] as int? ?? 1,
      );
    } catch (_) {
      return null;
    }
  }
}
