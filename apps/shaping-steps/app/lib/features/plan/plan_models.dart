/// Plain data types shared by the three shaping calculators.
///
/// Pure Dart: no Flutter imports, so everything here is unit-testable.
library;

/// Which calculator a plan uses.
enum PlanKind { inRow, overRows, buttonholes }

/// Knitting or crochet. Changes the stitch arithmetic for increases and the
/// wording of every instruction.
enum Craft { knit, crochet }

/// Worked flat (rows) or in the round (rounds).
enum Fabric { flat, round }

/// Where the shaping goes on an over-rows shaping row.
enum Placement { eachEnd, oneEdge, evenly }

/// US or UK pattern terminology.
enum Terminology { us, uk }

/// Why a calculator refused to make a plan.
enum PlanErrorCode {
  startTooSmall,
  targetTooSmall,
  noChange,
  tooManyInRow,
  rowsTooSmall,
  tooFewRows,
  notDivisible,
  perRowTooSmall,
  holesTooFew,
  holeSizeInvalid,
  bandTooNarrow,
  stitchesOverLimit,
  rowsOverLimit,
  holesOverLimit,
  holeSizeOverLimit,
}

/// Input limits. Well beyond any real knitting or crochet piece, and small
/// enough that every plan computes in a few milliseconds on the UI thread.
class PlanLimits {
  static const int maxStitches = 2000;
  static const int maxRows = 2000;
  static const int maxHoles = 100;
  static const int maxHoleSts = 20;
}

/// Throws [PlanErrorCode.stitchesOverLimit] if any count is too large.
void checkStitchLimit(Iterable<int> counts) {
  if (counts.any((c) => c > PlanLimits.maxStitches)) {
    throw const PlanException(PlanErrorCode.stitchesOverLimit, {
      'max': PlanLimits.maxStitches,
    });
  }
}

/// A user-input problem. The UI turns [code] and [values] into a message.
class PlanException implements Exception {
  const PlanException(this.code, [this.values = const {}]);

  final PlanErrorCode code;
  final Map<String, int> values;

  @override
  String toString() => 'PlanException($code, $values)';
}

/// Thrown when a computed plan fails its own stitch-count check. This is a
/// bug, never a user error, and must never reach a user as a plan.
class StitchCountError extends StateError {
  StitchCountError(super.message);
}

/// The user's instruction, as entered on the New plan screen.
class PlanSpec {
  const PlanSpec({
    required this.kind,
    this.craft = Craft.knit,
    this.fabric = Fabric.flat,
    this.start = 0,
    this.target = 0,
    this.rows = 0,
    this.placement = Placement.eachEnd,
    this.perRow = 2,
    this.holes = 0,
    this.holeSts = 2,
  });

  final PlanKind kind;
  final Craft craft;
  final Fabric fabric;

  /// Stitches at the start (band stitches for buttonholes).
  final int start;

  /// Stitches wanted at the end (unused for buttonholes).
  final int target;

  /// Rows (or rounds) to spread the shaping over. Over-rows only.
  final int rows;

  /// Over-rows only.
  final Placement placement;

  /// Stitches changed per shaping row when [placement] is
  /// [Placement.evenly]. Each end is always 2, one edge always 1.
  final int perRow;

  /// Number of buttonholes. Buttonholes only.
  final int holes;

  /// Stitches each buttonhole uses. Buttonholes only.
  final int holeSts;

  /// Stitches changed on each shaping row of an over-rows plan.
  int get changesPerShapingRow => switch (placement) {
    Placement.eachEnd => 2,
    Placement.oneEdge => 1,
    Placement.evenly => perRow,
  };

  PlanSpec copyWith({
    PlanKind? kind,
    Craft? craft,
    Fabric? fabric,
    int? start,
    int? target,
    int? rows,
    Placement? placement,
    int? perRow,
    int? holes,
    int? holeSts,
  }) => PlanSpec(
    kind: kind ?? this.kind,
    craft: craft ?? this.craft,
    fabric: fabric ?? this.fabric,
    start: start ?? this.start,
    target: target ?? this.target,
    rows: rows ?? this.rows,
    placement: placement ?? this.placement,
    perRow: perRow ?? this.perRow,
    holes: holes ?? this.holes,
    holeSts: holeSts ?? this.holeSts,
  );

  Map<String, Object> toJson() => {
    'kind': kind.name,
    'craft': craft.name,
    'fabric': fabric.name,
    'start': start,
    'target': target,
    'rows': rows,
    'placement': placement.name,
    'perRow': perRow,
    'holes': holes,
    'holeSts': holeSts,
  };

  factory PlanSpec.fromJson(Map<String, Object?> json) => PlanSpec(
    kind: PlanKind.values.byName(json['kind']! as String),
    craft: Craft.values.byName(json['craft']! as String),
    fabric: Fabric.values.byName(json['fabric']! as String),
    start: json['start']! as int,
    target: json['target']! as int,
    rows: json['rows']! as int,
    placement: Placement.values.byName(json['placement']! as String),
    perRow: json['perRow']! as int,
    holes: json['holes']! as int,
    holeSts: json['holeSts']! as int,
  );
}

/// Splits [total] into [parts] whole numbers that differ by at most 1,
/// smaller ones first (the balanced remainder method).
List<int> balancedSplit(int total, int parts) {
  if (parts <= 0) return const [];
  final q = total ~/ parts;
  final r = total % parts;
  return [
    for (var i = 0; i < parts - r; i++) q,
    for (var i = 0; i < r; i++) q + 1,
  ];
}

int sumOf(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);
