import 'dart:math';
import 'dart:ui' as ui;

import '../../theme/bs_palette.dart';
import '../engine/room.dart';
import '../engine/shift_sim.dart';
import '../engine/tuning.dart';
import 'sheets.dart';

/// Draws a shift in field pixels (320 x 176). The static room is recorded
/// once into a picture; everything that moves goes through [Batch]es whose
/// buffers are allocated up front, so a frame allocates nothing.
class RoomPainter {
  RoomPainter(this.sheets, this.room)
    : _belt = sheets.f('tiles/belt'),
      _jetV = sheets.f('hazards/jet_v'),
      _jetH = sheets.f('hazards/jet_h'),
      _jetHFlip = _flipAll(sheets.f('hazards/jet_h'), sheets.hazards),
      _spark = sheets.f('hazards/spark'),
      _soot = sheets.f('hazards/soot'),
      _puff = sheets.f('hazards/puff'),
      _valve = sheets.f('tiles/valve'),
      _needle = sheets.f('gauge/needle'),
      _burst = sheets.f('gauge/burst')[0],
      _cracked = sheets.f('gauge/cracked')[0],
      _ventOpen = sheets.f('tiles/vent_floor_open')[0],
      _ventWall = sheets.f('tiles/vent_wall_r')[0],
      _ventWallFlip = Sheets.flipRect(
        sheets.f('tiles/vent_wall_r')[0],
        sheets.tiles,
      ),
      _fuse = [
        sheets.f('tiles/fuse_idle')[0],
        sheets.f('tiles/fuse_telegraph')[0],
        sheets.f('tiles/fuse_spark')[0],
      ],
      _pose = {for (final p in Pose.values) p: sheets.f('ebba/${p.name}')},
      _poseFlip = {
        for (final p in Pose.values)
          p: _flipAll(sheets.f('ebba/${p.name}'), sheets.ebba),
      } {
    _static = _recordStatic();
    _scan = _recordScanlines();
  }

  static List<ui.Rect> _flipAll(List<ui.Rect> l, ui.Image img) => [
    for (final r in l) Sheets.flipRect(r, img),
  ];

  final List<ui.Rect> _belt;
  final List<ui.Rect> _jetV;
  final List<ui.Rect> _jetH;
  final List<ui.Rect> _jetHFlip;
  final List<ui.Rect> _spark;
  final List<ui.Rect> _soot;
  final List<ui.Rect> _puff;
  final List<ui.Rect> _valve;
  final List<ui.Rect> _needle;
  final ui.Rect _burst;
  final ui.Rect _cracked;
  final ui.Rect _ventOpen;
  final ui.Rect _ventWall;
  final ui.Rect _ventWallFlip;
  final List<ui.Rect> _fuse;
  final Map<Pose, List<ui.Rect>> _pose;
  final Map<Pose, List<ui.Rect>> _poseFlip;

  final Sheets sheets;
  final Room room;
  late final ui.Picture _static;
  late final ui.Picture _scan;

  final ui.Paint _paint = ui.Paint()
    ..filterQuality = ui.FilterQuality.none
    ..isAntiAlias = false;

  final Batch _tiles = Batch(256);
  final Batch _tilesFlip = Batch(16);
  final Batch _under = Batch(64);
  final Batch _gauges = Batch(16);
  final Batch _haz = Batch(256);
  final Batch _hazFlip = Batch(128);
  final Batch _ebba = Batch(4);
  final Batch _ebbaFlip = Batch(4);
  final Batch _hud = Batch(16);
  final Batch _text = Batch(160);

  static const double t = Tuning.tile;
  static int _c(ui.Color c) => c.toARGB32();
  static final int _iron = _c(BsPalette.iron);
  static final int _copper = _c(BsPalette.copper);
  static final int _copperDark = _c(BsPalette.copperDark);
  static final int _steam = _c(BsPalette.steamWhite);
  static final int _red = _c(BsPalette.alarmRed);
  static const int _dim = 0x60FFFFFF;
  static const int _hintBack = 0xCC16161D;

  /// Draw the CRT scanline overlay (Settings, on by default).
  bool scanlines = true;

  ui.Picture _recordStatic() {
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    c.drawRect(
      const ui.Rect.fromLTWH(0, 0, Tuning.fieldWidth, Tuning.fieldHeight),
      ui.Paint()..color = BsPalette.iron,
    );
    final p = ui.Paint()..filterQuality = ui.FilterQuality.none;
    void tile(String name, int col, int row, [int frame = 0]) {
      final src = sheets.f('tiles/$name')[frame];
      c.drawImageRect(
        sheets.tiles,
        src,
        ui.Rect.fromLTWH(col * t, row * t, t, t),
        p,
      );
    }

    // Plain wall panels in uneven vertical bands for texture (no rivet
    // pattern: two rivets over a seam can read as a face).
    for (var r = 2; r < Tuning.rows - 1; r++) {
      for (var col = 0; col < Tuning.cols; col++) {
        if (room.at(col, r) == TileChar.air && (col * 5 + room.id) % 9 < 2) {
          tile('wall_plain', col, r);
        }
      }
    }
    for (var r = 0; r < Tuning.rows; r++) {
      for (var col = 0; col < Tuning.cols; col++) {
        final ch = room.at(col, r);
        bool walk(int x) =>
            TileChar.standable(room.at(x, r)) &&
            room.at(x, r) != TileChar.beltLeft &&
            room.at(x, r) != TileChar.beltRight;
        switch (ch) {
          case TileChar.catwalk:
            final l = walk(col - 1) || col == 0;
            final rr = walk(col + 1) || col == Tuning.cols - 1;
            tile(
              l && rr
                  ? 'catwalk_m'
                  : !l
                  ? 'catwalk_l'
                  : 'catwalk_r',
              col,
              r,
            );
            if ((!l || !rr) && r < Tuning.rows - 1) {
              if (room.at(col, r + 1) == TileChar.air) {
                tile('catwalk_post', col, r + 1);
              }
            }
          case TileChar.ladderTop:
            tile('catwalk_m', col, r);
            tile('ladder_top', col, r);
          case TileChar.ladder:
            tile('ladder', col, r);
          case TileChar.hatch:
            tile('chute_hatch', col, r);
            if (room.at(col - 1, r + 1) == TileChar.air) {
              tile('chute_wall', col - 1, r + 1);
            }
          case TileChar.floorVent:
            tile('vent_floor_closed', col, r);
          case TileChar.boiler:
            tile((col + r).isEven ? 'boiler_shell' : 'boiler_rivets', col, r);
        }
      }
    }
    // HUD strip.
    c.drawRect(
      const ui.Rect.fromLTWH(0, 0, Tuning.fieldWidth, 9),
      ui.Paint()..color = BsPalette.soot,
    );
    return rec.endRecording();
  }

  ui.Picture _recordScanlines() {
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    final p = ui.Paint()..color = BsPalette.scanline;
    for (var y = 0; y < Tuning.fieldHeight; y++) {
      c.drawRect(ui.Rect.fromLTWH(0, y + 0.5, Tuning.fieldWidth, 0.5), p);
    }
    return rec.endRecording();
  }

  static int _loop(double time, int frames, double fps) =>
      fps <= 0 ? 0 : (time * fps).floor() % frames;

  void paint(ui.Canvas canvas, ShiftSim sim, {required String label}) {
    _tiles.begin();
    _tilesFlip.begin();
    _under.begin();
    _gauges.begin();
    _haz.begin();
    _hazFlip.begin();
    _ebba.begin();
    _ebbaFlip.begin();
    _hud.begin();
    _text.begin();
    final time = sim.time;

    // Belts (4 frames at 12 fps, in the belt direction).
    final belt = _belt;
    final beltFrame = _loop(time, 4, 12);
    for (var r = 0; r < Tuning.rows; r++) {
      final row = room.tiles[r];
      for (var col = 0; col < Tuning.cols; col++) {
        final ch = row[col];
        if (ch == TileChar.beltRight) {
          _tiles.add(belt[beltFrame], col * t, r * t);
        } else if (ch == TileChar.beltLeft) {
          _tiles.add(belt[3 - beltFrame], col * t, r * t);
        }
      }
    }

    // Vents.
    final jetV = _jetV;
    final jetFrame = _loop(time, 3, 12);
    for (var i = 0; i < room.vents.length; i++) {
      final v = room.vents[i];
      final on = sim.ventOn(i);
      if (v.dir == JetDir.up) {
        if (on) {
          _tiles.add(_ventOpen, v.x * t, v.row * t);
          for (var k = 1; k <= v.len; k++) {
            _haz.add(jetV[(jetFrame + k) % 3], v.x * t, (v.row - k) * t);
          }
        }
      } else {
        if (v.dir == JetDir.right) {
          _tiles.add(_ventWall, v.x * t, (v.row - 1) * t);
        } else {
          _tilesFlip.add(_ventWallFlip, v.x * t, (v.row - 1) * t);
        }
        if (on) _jet(v.x, v.row, v.dir, v.len, jetFrame);
      }
    }

    // Fuse boxes.
    final spark = _spark;
    for (var i = 0; i < room.fuses.length; i++) {
      final f = room.fuses[i];
      final phase = sim.fusePhase(i);
      final y = (f.row - 2) * t;
      _tiles.add(_fuse[phase], f.x * t, y);
      if (phase == 2) {
        final fr = sim.sparkFrame(i);
        _haz.add(spark[fr], (f.x - 1) * t, y);
        _haz.add(spark[(fr + 1) % 3], (f.x + 1) * t, y);
        _haz.add(spark[(fr + 2) % 3], f.x * t, y - t);
      }
    }

    // Gauges, stems, valves, bleed jets.
    final valve = _valve;
    final needle = _needle;
    for (var i = 0; i < room.gauges.length; i++) {
      final g = room.gauges[i];
      final active = i < sim.activeGauges;
      final tint = active ? 0xFFFFFFFF : _dim;
      final gx = g.x * t;
      final gy = g.y * t;
      final vx = g.valveX * t;
      final vy = (g.valveRow - 1) * t;
      // Copper stem from the gauge down to the valve wheel.
      final sx = gx + 8;
      final midY = gy + 16 + 3;
      _under.block(sx - 0.5, gy + 15, 1, midY - gy - 14, _copperDark);
      final vcx = vx + 4;
      final l = min(sx, vcx);
      _under.block(l - 0.5, midY, (sx - vcx).abs() + 1, 1, _copperDark);
      _under.block(vcx - 0.5, midY, 1, vy - midY + 1, _copperDark);
      final p = sim.pressure[i];
      final ui.Rect src;
      if (sim.state == ShiftState.burst && sim.burstGauge == i) {
        src = _burst;
      } else if (active && p >= 90) {
        src = _cracked;
      } else {
        src = needle[(p / 10).round().clamp(0, 10)];
      }
      _gauges.add(src, gx, gy, tint);
      final turning = sim.crankGauge == i;
      _tiles.add(valve[turning ? _loop(sim.poseTime, 4, 8) : 0], vx, vy, tint);
      if (sim.jetLeft[i] > 0) {
        _jet(g.valveX, g.valveRow, g.jetDir, g.jetLen, jetFrame);
      }
    }

    // Soot clouds (faceless, horizontal only).
    final soot = _soot;
    for (var i = 0; i < room.soot.length; i++) {
      _haz.add(
        soot[_loop(time + i * 0.3, 2, 4)],
        sim.sootX[i].roundToDouble(),
        room.soot[i].row * t,
      );
    }

    // Ebba.
    _drawEbba(sim);

    // HUD: label, whistle bar, clock; hint line.
    _drawText(label, 2, 1, _steam);
    const barX = 62.0;
    const barW = 210.0;
    _hud.block(barX, 2, barW, 5, _iron);
    final prog = sim.whistleProgress;
    _hud.block(barX, 2, (barW * prog).roundToDouble(), 5, _copper);
    final secs = room.isOvertime
        ? sim.time.floor()
        : max(0, (room.seconds - sim.time).ceil());
    _drawClock(secs, 286, 1, _steam);
    final hint = sim.hint;
    if (hint != null) {
      final w = hint.length * 6.0 + 4;
      final x = ((Tuning.fieldWidth - w) / 2).roundToDouble();
      _hud.block(x, 10, w, 10, _hintBack);
      _drawText(hint, x + 2, 11.5, _steam);
    }
    if (sim.state == ShiftState.burst) {
      _hud.block(0, 0, Tuning.fieldWidth, 9, _red);
      _drawText('GAUGE BURST', 2, 1, _steam);
    }

    canvas.drawPicture(_static);
    _tiles.flush(canvas, sheets.tiles, _paint);
    _tilesFlip.flush(canvas, sheets.tilesFlip, _paint);
    _under.flush(canvas, sheets.white, _paint);
    _gauges.flush(canvas, sheets.gauge, _paint);
    _haz.flush(canvas, sheets.hazards, _paint);
    _hazFlip.flush(canvas, sheets.hazardsFlip, _paint);
    _ebba.flush(canvas, sheets.ebba, _paint);
    _ebbaFlip.flush(canvas, sheets.ebbaFlip, _paint);
    _hud.flush(canvas, sheets.white, _paint);
    _text.flush(canvas, sheets.font, _paint);
    if (scanlines) canvas.drawPicture(_scan);
  }

  void _jet(int col, int row, JetDir dir, int len, int fr) {
    final y = (row - 1) * t;
    for (var k = 1; k <= len; k++) {
      final i = (fr + k) % 3;
      if (dir == JetDir.right) {
        _haz.add(_jetH[i], (col + k) * t, y);
      } else {
        _hazFlip.add(_jetHFlip[i], (col - k) * t, y);
      }
    }
  }

  void _drawEbba(ShiftSim sim) {
    var frame = 0;
    final pt = sim.poseTime;
    switch (sim.pose) {
      case Pose.idle:
        frame = _loop(pt, 4, 3);
      case Pose.run:
        frame = _loop(pt, 6, 12);
      case Pose.climb:
        frame = sim.climbing ? _loop(sim.time, 4, 8) : 0;
      case Pose.jump:
        frame = sim.vy < 0 ? 0 : 1;
      case Pose.crank:
        frame = _loop(pt, 4, 6);
      case Pose.stagger:
        frame = min(1, (pt * 8).floor());
      case Pose.hop:
        frame = min(1, (pt * 10).floor());
    }
    final x = (sim.x - 8).roundToDouble();
    final y = (sim.y - Sheets.ebbaH).roundToDouble();
    if (sim.facing >= 0 || sim.pose == Pose.climb) {
      _ebba.add(_pose[sim.pose]![frame], x, y);
    } else {
      _ebbaFlip.add(_poseFlip[sim.pose]![frame], x, y);
    }
    if (sim.stagger > 0) {
      _haz.add(_puff[_loop(pt, 2, 6)], x + 4, y - 6);
    }
  }

  void _drawText(String s, double x, double y, int color) {
    var cx = x;
    for (var i = 0; i < s.length; i++) {
      var c = s.codeUnitAt(i);
      if (c >= 0x61 && c <= 0x7A) c -= 32;
      final g = sheets.glyphs[c];
      if (g != null && c != 0x20) _text.add(g, cx, y, color);
      cx += 6;
    }
  }

  void _drawClock(int seconds, double x, double y, int color) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    _glyph(0x30 + (m % 10), x, y, color);
    _glyph(0x3A, x + 6, y, color);
    _glyph(0x30 + s ~/ 10, x + 12, y, color);
    _glyph(0x30 + s % 10, x + 18, y, color);
  }

  void _glyph(int code, double x, double y, int color) {
    final g = sheets.glyphs[code];
    if (g != null) _text.add(g, x, y, color);
  }

  void dispose() {
    _static.dispose();
    _scan.dispose();
  }
}
