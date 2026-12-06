import 'dart:convert';

import 'tuning.dart';

/// Tile characters in `assets/levels/*.json` (see `tool/gen_rooms.py`).
abstract final class TileChar {
  static const int air = 0x2E; // .
  static const int catwalk = 0x3D; // =
  static const int ladderTop = 0x54; // T: catwalk with a ladder below
  static const int ladder = 0x48; // H
  static const int beltLeft = 0x3C; // <
  static const int beltRight = 0x3E; // >
  static const int hatch = 0x76; // v: drop-chute hatch
  static const int floorVent = 0x6F; // o
  static const int boiler = 0x42; // B: backdrop only

  static const String allowed = '.=THBv<>o';

  /// One-way floors: land from above, pass from below.
  static bool standable(int c) =>
      c == catwalk ||
      c == ladderTop ||
      c == beltLeft ||
      c == beltRight ||
      c == hatch ||
      c == floorVent;

  static bool climbable(int c) => c == ladder || c == ladderTop;
}

enum JetDir { left, right, up }

JetDir _dir(String s) => switch (s) {
  'left' => JetDir.left,
  'right' => JetDir.right,
  'up' => JetDir.up,
  _ => throw FormatException('Jet direction "$s" is not allowed'),
};

/// A gauge (2 x 2 tiles at [x], [y]) and its valve. Ebba stands on catwalk
/// row [valveRow] at column [valveX] to crank it. A bleed fires a
/// horizontal jet from the valve head along the catwalk.
class GaugeSpec {
  const GaugeSpec({
    required this.x,
    required this.y,
    required this.valveX,
    required this.valveRow,
    required this.start,
    required this.rate,
    required this.jetDir,
    required this.jetLen,
  });

  factory GaugeSpec.fromJson(Map<String, dynamic> j) {
    final valve = j['valve'] as Map<String, dynamic>;
    final jet = j['jet'] as Map<String, dynamic>;
    return GaugeSpec(
      x: j['x'] as int,
      y: j['y'] as int,
      valveX: valve['x'] as int,
      valveRow: valve['row'] as int,
      start: (j['start'] as num).toDouble(),
      rate: (j['rate'] as num).toDouble(),
      jetDir: _dir(jet['dir'] as String),
      jetLen: jet['len'] as int,
    );
  }

  final int x;
  final int y;
  final int valveX;
  final int valveRow;

  /// Pressure at the start, in %.
  final double start;

  /// Rise in % per second.
  final double rate;
  final JetDir jetDir;
  final int jetLen;

  /// Seconds until this gauge bursts if nobody bleeds it.
  double get secondsToBurst => (Tuning.burstAt - start) / rate;
}

/// A periodic vent. Floor vents ([JetDir.up]) sit in a catwalk tile at
/// ([x], [row]) and fire upward [len] tiles. Wall vents sit at body height
/// on catwalk [row] and fire horizontally [len] tiles.
class VentSpec {
  const VentSpec({
    required this.x,
    required this.row,
    required this.dir,
    required this.len,
    required this.period,
    required this.on,
    required this.phase,
  });

  factory VentSpec.fromJson(Map<String, dynamic> j) => VentSpec(
    x: j['x'] as int,
    row: j['row'] as int,
    dir: _dir(j['dir'] as String),
    len: j['len'] as int,
    period: (j['period'] as num).toDouble(),
    on: (j['on'] as num).toDouble(),
    phase: (j['phase'] as num).toDouble(),
  );

  final int x;
  final int row;
  final JetDir dir;
  final int len;
  final double period;
  final double on;
  final double phase;
}

/// A soot cloud (16 x 8 px) drifting back and forth on tile row [row]
/// between columns [x0] and [x1]. It only ever moves horizontally.
class SootSpec {
  const SootSpec({
    required this.row,
    required this.x0,
    required this.x1,
    required this.speed,
    required this.phase,
  });

  factory SootSpec.fromJson(Map<String, dynamic> j) => SootSpec(
    row: j['row'] as int,
    x0: j['x0'] as int,
    x1: j['x1'] as int,
    speed: (j['speed'] as num).toDouble(),
    phase: (j['phase'] as num).toDouble(),
  );

  final int row;
  final int x0;
  final int x1;

  /// Horizontal speed in px/s.
  final double speed;

  /// Start position as a fraction of the lane.
  final double phase;
}

/// A fuse box on the wall 2 tiles above catwalk [row]: idle, 0.5 s
/// telegraph, then sparks.
class FuseSpec {
  const FuseSpec({
    required this.x,
    required this.row,
    required this.period,
    required this.phase,
  });

  factory FuseSpec.fromJson(Map<String, dynamic> j) => FuseSpec(
    x: j['x'] as int,
    row: j['row'] as int,
    period: (j['period'] as num).toDouble(),
    phase: (j['phase'] as num).toDouble(),
  );

  final int x;
  final int row;
  final double period;
  final double phase;
}

/// An on-screen hint: shown from [at] to [until] seconds, or for [forSeconds]
/// after each bleed when [onBleed].
class Hint {
  const Hint({
    required this.text,
    this.at = 0,
    this.until = 0,
    this.onBleed = false,
    this.forSeconds = 0,
  });

  factory Hint.fromJson(Map<String, dynamic> j) => j['on'] == 'bleed'
      ? Hint(
          text: j['text'] as String,
          onBleed: true,
          forSeconds: (j['for'] as num).toDouble(),
        )
      : Hint(
          text: j['text'] as String,
          at: (j['at'] as num).toDouble(),
          until: (j['until'] as num).toDouble(),
        );

  final String text;
  final double at;
  final double until;
  final bool onBleed;
  final double forSeconds;
}

enum RoomKind { shift, overtime }

/// One room (a shift or the Overtime room), parsed from JSON.
class Room {
  Room({
    required this.id,
    required this.kind,
    required this.seconds,
    required this.spawnX,
    required this.spawnRow,
    required this.tiles,
    required this.gauges,
    required this.vents,
    required this.soot,
    required this.fuses,
    required this.hints,
  });

  factory Room.fromJson(Map<String, dynamic> j) {
    final rows = (j['tiles'] as List).cast<String>();
    if (rows.length != Tuning.rows ||
        rows.any((r) => r.length != Tuning.cols)) {
      throw const FormatException('A room must be 40 x 22 tiles');
    }
    final spawn = j['spawn'] as Map<String, dynamic>;
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) => [
      for (final e in (j[key] as List? ?? const []))
        f(e as Map<String, dynamic>),
    ];
    return Room(
      id: j['id'] as int,
      kind: j['kind'] == 'overtime' ? RoomKind.overtime : RoomKind.shift,
      seconds: (j['seconds'] as num).toDouble(),
      spawnX: spawn['x'] as int,
      spawnRow: spawn['row'] as int,
      tiles: [for (final r in rows) r.codeUnits],
      gauges: list('gauges', GaugeSpec.fromJson),
      vents: list('vents', VentSpec.fromJson),
      soot: list('soot', SootSpec.fromJson),
      fuses: list('fuses', FuseSpec.fromJson),
      hints: list('hints', Hint.fromJson),
    );
  }

  factory Room.parse(String source) =>
      Room.fromJson(jsonDecode(source) as Map<String, dynamic>);

  final int id;
  final RoomKind kind;

  /// Shift length to the whistle. 0 for Overtime (endless).
  final double seconds;
  final int spawnX;
  final int spawnRow;

  /// Character codes, [row][col].
  final List<List<int>> tiles;
  final List<GaugeSpec> gauges;
  final List<VentSpec> vents;
  final List<SootSpec> soot;
  final List<FuseSpec> fuses;
  final List<Hint> hints;

  bool get isOvertime => kind == RoomKind.overtime;

  int at(int col, int row) {
    if (col < 0 || col >= Tuning.cols || row < 0 || row >= Tuning.rows) {
      return TileChar.air;
    }
    return tiles[row][col];
  }

  bool standableAt(int col, int row) => TileChar.standable(at(col, row));

  /// Tile rows that hold at least one catwalk tile.
  List<int> get catwalkRows => [
    for (var r = 0; r < Tuning.rows; r++)
      if (tiles[r].any(TileChar.standable)) r,
  ];
}
