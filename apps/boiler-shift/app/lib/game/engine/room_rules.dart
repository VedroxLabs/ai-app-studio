import 'dart:collection';

import 'room.dart';
import 'tuning.dart';

/// Room rules [C4] from spec.md, as code. `tool/gen_rooms.py` uses the same
/// metrics; the content test runs these over every shipped room.
///
/// Tile match is a Jaccard score over occupied cells: each cell is
/// (column, row, kind), kinds are the tile characters plus "G" for gauge
/// cells and "V" for the valve tile. Air never counts, so empty space
/// cannot make two rooms look alike.
abstract final class RoomRules {
  static const double mirrorMax = 0.60;
  static const double pairMax = 0.80;

  static const int _gauge = 0x47; // G
  static const int _valve = 0x56; // V

  static int _key(int x, int y, int kind) => (kind << 16) | (y << 8) | x;

  static Set<int> cells(Room room) {
    final out = <int>{};
    for (var y = 0; y < Tuning.rows; y++) {
      for (var x = 0; x < Tuning.cols; x++) {
        final c = room.tiles[y][x];
        if (c != TileChar.air) out.add(_key(x, y, c));
      }
    }
    for (final g in room.gauges) {
      for (var dx = 0; dx < 2; dx++) {
        for (var dy = 0; dy < 2; dy++) {
          out.add(_key(g.x + dx, g.y + dy, _gauge));
        }
      }
      out.add(_key(g.valveX, g.valveRow - 1, _valve));
    }
    return out;
  }

  static Set<int> mirrored(Set<int> cells) => {
    for (final k in cells)
      _key(Tuning.cols - 1 - (k & 0xFF), (k >> 8) & 0xFF, switch (k >> 16) {
        TileChar.beltLeft => TileChar.beltRight,
        TileChar.beltRight => TileChar.beltLeft,
        final c => c,
      }),
  };

  static double jaccard(Set<int> a, Set<int> b) {
    final union = a.union(b).length;
    return union == 0 ? 0 : a.intersection(b).length / union;
  }

  /// Left-right mirror tile match (must be < 60 %).
  static double mirrorMatch(Room room) {
    final c = cells(room);
    return jaccard(c, mirrored(c));
  }

  /// Match between two rooms, the mirror image included (must be < 80 %).
  static double pairMatch(Room a, Room b) {
    final ca = cells(a);
    final cb = cells(b);
    final direct = jaccard(ca, cb);
    final flipped = jaccard(ca, mirrored(cb));
    return direct > flipped ? direct : flipped;
  }

  /// A gauge spans columns x and x + 1. "None within 1 tile of the vertical
  /// centre line" (x = 160 px, so columns 19 and 20): it must end at
  /// column 18 or earlier, or start at column 21 or later.
  static bool gaugeOffAxis(GaugeSpec g) => g.x + 1 <= 18 || g.x >= 21;

  /// No goal-like gauge in the top centre of the room.
  static bool topCentre(GaugeSpec g) => g.y < 6 && g.x >= 13 && g.x <= 25;

  /// Four floors, each spanning >= 70 % of the width (the banned
  /// four-tier symmetric layout).
  static bool fourTierSymmetric(Room room) {
    final rows = room.catwalkRows;
    if (rows.length != 4) return false;
    return rows.every(
      (r) =>
          room.tiles[r].where(TileChar.standable).length >= 0.7 * Tuning.cols,
    );
  }

  /// Every rule except pairwise similarity. Returns a list of problems.
  static List<String> check(Room room) {
    final p = <String>[];
    final name = room.isOvertime ? 'overtime' : 'shift ${room.id}';
    for (var y = 0; y < Tuning.rows; y++) {
      for (final c in room.tiles[y]) {
        if (!TileChar.allowed.codeUnits.contains(c)) {
          p.add('$name: tile "${String.fromCharCode(c)}" in row $y');
        }
      }
    }
    if (room.tiles[Tuning.rows - 1].any((c) => !TileChar.standable(c))) {
      p.add('$name: the bottom floor must be complete');
    }
    for (final r in room.catwalkRows) {
      if (r < 5) p.add('$name: catwalk in HUD rows ($r)');
    }
    if (room.gauges.length < 3) p.add('$name: fewer than 3 gauges');
    for (final (i, g) in room.gauges.indexed) {
      if (!gaugeOffAxis(g)) p.add('$name: gauge $i on the centre line');
      if (topCentre(g)) p.add('$name: gauge $i is a top-centre goal');
      if (g.y < 2) p.add('$name: gauge $i in the HUD rows');
      for (var dx = 0; dx < 2; dx++) {
        for (var dy = 0; dy < 2; dy++) {
          final c = room.at(g.x + dx, g.y + dy);
          if (c != TileChar.air) p.add('$name: gauge $i overlaps a tile');
        }
      }
      if (room.at(g.valveX, g.valveRow) != TileChar.catwalk) {
        p.add('$name: valve $i does not sit on a plain catwalk');
      }
      if (room.at(g.valveX, g.valveRow - 1) != TileChar.air) {
        p.add('$name: valve $i is blocked');
      }
      if (g.rate <= 0 || g.start < 0 || g.start >= 100) {
        p.add('$name: gauge $i rate/start out of range');
      }
      if (g.jetLen < 1 || g.jetDir == JetDir.up) {
        p.add('$name: valve-head jet $i must be horizontal');
      }
    }
    for (final (i, v) in room.vents.indexed) {
      if (v.dir == JetDir.up && room.at(v.x, v.row) != TileChar.floorVent) {
        p.add('$name: floor vent $i has no vent tile');
      }
      if (v.on <= 0 || v.on >= v.period) p.add('$name: vent $i timing');
    }
    for (final (i, s) in room.soot.indexed) {
      if (s.x1 <= s.x0 || s.speed <= 0) p.add('$name: soot lane $i');
    }
    if (fourTierSymmetric(room)) p.add('$name: four-tier symmetric floors');
    final m = mirrorMatch(room);
    if (m >= mirrorMax) {
      p.add('$name: mirror match ${(m * 100).toStringAsFixed(1)} %');
    }
    final spawnOk = room.standableAt(room.spawnX, room.spawnRow);
    if (!spawnOk) p.add('$name: spawn is not on a catwalk');
    final reach = reachable(room);
    for (final (i, g) in room.gauges.indexed) {
      if (!reach.contains(_node(g.valveX, g.valveRow))) {
        p.add('$name: valve $i is not reachable from spawn');
      }
    }
    return p;
  }

  static int _node(int col, int row) => row * 64 + col;

  /// Stand positions (col, catwalk row) reachable from spawn with every jet
  /// off: walk, walk off an edge, climb, drop through a hatch, or jump.
  ///
  /// The jump model is deliberately short of the physics (2.5-tile jump,
  /// 48 px/s run): across a gap of up to 2 tiles on one level, up 1-2 rows
  /// within 2 columns, and down any distance within 3 columns.
  static Set<int> reachable(Room room) {
    final seen = <int>{};
    final queue = Queue<int>();
    void visit(int col, int row) {
      if (col < 0 || col >= Tuning.cols) return;
      if (!room.standableAt(col, row)) return;
      if (seen.add(_node(col, row))) queue.add(_node(col, row));
    }

    int? landingBelow(int col, int row) {
      for (var r = row + 1; r < Tuning.rows; r++) {
        if (room.standableAt(col, r)) return r;
      }
      return null;
    }

    visit(room.spawnX, room.spawnRow);
    while (queue.isNotEmpty) {
      final n = queue.removeFirst();
      final col = n % 64;
      final row = n ~/ 64;
      for (final d in const [-1, 1]) {
        final c = col + d;
        if (c < 0 || c >= Tuning.cols) continue;
        if (room.standableAt(c, row)) {
          visit(c, row);
        } else {
          final r = landingBelow(c, row);
          if (r != null) visit(c, r);
        }
      }
      // Ladders: down from a T, up from the catwalk at a ladder's foot.
      if (room.at(col, row) == TileChar.ladderTop) {
        final r = landingBelow(col, row);
        if (r != null) visit(col, r);
      }
      if (room.at(col, row - 1) == TileChar.ladder) {
        var r = row - 1;
        while (r > 0 && room.at(col, r) != TileChar.ladderTop) {
          r--;
        }
        visit(col, r);
      }
      if (room.at(col, row) == TileChar.hatch) {
        final r = landingBelow(col, row);
        if (r != null) visit(col, r);
      }
      for (var dx = -3; dx <= 3; dx++) {
        final c = col + dx;
        if (c < 0 || c >= Tuning.cols) continue;
        visit(c, row);
        if (dx.abs() <= 2) {
          visit(c, row - 1);
          visit(c, row - 2);
        }
        if (!room.standableAt(c, row)) {
          final r = landingBelow(c, row);
          if (r != null) visit(c, r);
        }
      }
    }
    return seen;
  }
}
