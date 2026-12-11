import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../engine/chase.dart';
import '../engine/chase_sim.dart';
import '../engine/tuning.dart';
import 'sheets.dart';

/// Tile names in a district row (districts.json "tiles"; the last column
/// is the district special).
enum T {
  wall,
  wallAlt,
  windowLit,
  windowDark,
  door,
  ledge,
  awningL,
  awningM,
  awningR,
  roofEdge,
  roofFill,
  chimneyTop,
  street,
  kerb,
  bollardTop,
  bollardBase,
  crate,
  lampTop,
  lampPole,
  special,
}

const _tileKeys = [
  'wall',
  'wall_alt',
  'window_lit',
  'window_dark',
  'door',
  'ledge',
  'awning_l',
  'awning_m',
  'awning_r',
  'roof_edge',
  'roof_fill',
  'chimney_top',
  'street',
  'kerb',
  'bollard_top',
  'bollard_base',
  'crate',
  'lamp_top_scenery',
  'lamp_pole_scenery',
];

const _specialKey = {
  District.market: 'stall',
  District.tram: 'rail',
  District.arcade: 'glass',
  District.dock: 'mooring',
  District.ferry: 'steps',
};

/// Text the painter draws over the field. All constant strings: drawing
/// them allocates nothing.
class Hud {
  Hud({required this.label, this.hint});

  /// "CHASE 07", "DAILY WIND".
  final String label;

  /// Current hint text (upper case), or null.
  String? hint;
}

/// Draws one chase frame in field pixels (320 x 176). All rects are looked
/// up once in the constructor; [paint] only writes numbers into fixed
/// batches, so a frame allocates nothing.
class ChasePainter {
  ChasePainter(this.sheets, this.chase, {this.particles = 24})
    : _tile = [
        for (final k in _tileKeys) sheets.f('tiles/${chase.district.key}/$k'),
        sheets.f('tiles/${chase.district.key}/${_specialKey[chase.district]}'),
      ],
      _river = [
        sheets.f('tiles/river_0'),
        sheets.f('tiles/river_1'),
        sheets.f('tiles/river_2'),
      ],
      _riverLine = sheets.f('tiles/river_line'),
      _laundry = [for (var i = 0; i < 4; i++) sheets.f('tells/laundry_$i')],
      _smoke = [for (var i = 0; i < 4; i++) sheets.f('tells/smoke_$i')],
      _awning = [
        for (var i = 0; i < 3; i++)
          sheets.f(
            'tells/awning_${const ['pink', 'teal', 'plum'][chase.district.index % 3]}_$i',
          ),
      ],
      _leaves = [for (var i = 0; i < 4; i++) sheets.f('tells/leaves_$i')],
      _flip = [for (var i = 0; i < 8; i++) sheets.f('ticket/flip_$i')],
      _float = [sheets.f('ticket/float_0'), sheets.f('ticket/float_1')],
      _splash = [for (var i = 0; i < 3; i++) sheets.f('ticket/splash_$i')],
      _ped = [
        for (var t = 0; t < 6; t++)
          [sheets.f('street/ped_${t}_0'), sheets.f('street/ped_${t}_1')],
      ],
      _pigeon = [for (var i = 0; i < 4; i++) sheets.f('street/pigeon_$i')],
      _tram = sheets.f('street/tram'),
      _cart = [sheets.f('street/cart_0'), sheets.f('street/cart_1')],
      _ring0 = sheets.f('ui/reach_ring_0'),
      _ring1 = sheets.f('ui/reach_ring_1'),
      _pipTove = sheets.f('ui/gap_tove'),
      _pipTicket = sheets.f('ui/gap_ticket'),
      _barFill = sheets.f('ui/bar_fill'),
      _barEmpty = sheets.f('ui/bar_empty'),
      _barRiver = sheets.f('ui/bar_river'),
      _riverIcon = sheets.f('ui/river_icon'),
      _specks = Float32List(particles * 2) {
    final c = sheets.toveCols;
    int col(String n) => c[n]!;
    _idle = [col('idle_0'), col('idle_1')];
    _run = [for (var i = 0; i < 6; i++) col('run_$i')];
    _sprint = [for (var i = 0; i < 6; i++) col('sprint_$i')];
    _jump = [for (var i = 0; i < 3; i++) col('jump_$i')];
    _vault = [for (var i = 0; i < 4; i++) col('vault_$i')];
    _drop = [col('drop_0'), col('drop_1')];
    _lunge = [for (var i = 0; i < 3; i++) col('lunge_$i')];
    _recover = [col('recover_0'), col('recover_1')];
    _stumble = [col('stumble_0'), col('stumble_1')];
    _catch = [col('catch_0'), col('catch_1')];
    final rnd = math.Random(chase.seed);
    for (var i = 0; i < particles; i++) {
      _specks[i * 2] = rnd.nextDouble() * Tuning.fieldWidth;
      _specks[i * 2 + 1] = 20 + rnd.nextDouble() * 130;
    }
  }

  final Sheets sheets;
  final Chase chase;
  final int particles;

  final List<ui.Rect> _tile;
  final List<ui.Rect> _river;
  final ui.Rect _riverLine;
  final List<ui.Rect> _laundry, _smoke, _awning, _leaves;
  final List<ui.Rect> _flip, _float, _splash;
  final List<List<ui.Rect>> _ped;
  final List<ui.Rect> _pigeon;
  final ui.Rect _tram;
  final List<ui.Rect> _cart;
  final ui.Rect _ring0, _ring1, _pipTove, _pipTicket;
  final ui.Rect _barFill, _barEmpty, _barRiver, _riverIcon;
  late final List<int> _idle, _run, _sprint, _jump, _vault, _drop;
  late final List<int> _lunge, _recover, _stumble, _catch;
  final Float32List _specks;

  final Batch _tiles = Batch(900);
  final Batch _tellB = Batch(48);
  final Batch _tellFB = Batch(48);
  final Batch _streetB = Batch(64);
  final Batch _streetFB = Batch(64);
  final Batch _ticketB = Batch(4);
  final Batch _uiB = Batch(48);
  final Batch _whiteB = Batch(96);
  final Batch _fontB = Batch(160);
  final ui.Paint _paint = ui.Paint()..filterQuality = ui.FilterQuality.none;
  final ui.Paint _plain = ui.Paint()..filterQuality = ui.FilterQuality.none;
  final Batch _skyB = Batch(1);
  final Batch _farB = Batch(2);
  final Batch _toveB = Batch(1);

  double _lastTime = 0;

  /// Batches that overflowed (tests assert none do).
  int get overflow =>
      _tiles.overflow +
      _tellB.overflow +
      _tellFB.overflow +
      _streetB.overflow +
      _streetFB.overflow +
      _ticketB.overflow +
      _uiB.overflow +
      _whiteB.overflow +
      _fontB.overflow +
      _toveB.overflow;

  /// Left edge of the view in world pixels.
  double cameraX(ChaseSim sim) {
    final maxCam = math.max(0.0, chase.worldWidth - Tuning.fieldWidth);
    return (sim.x - 96).clamp(0.0, maxCam).floorToDouble();
  }

  void paint(ui.Canvas canvas, ChaseSim sim, Hud hud) {
    final t = sim.time;
    final cam = cameraX(sim);
    final dt = (t - _lastTime).clamp(0.0, 0.1);
    _lastTime = t;

    // Sky and far rooftops (parallax 0.3).
    _skyB
      ..begin()
      ..addRaw(0, 0, Tuning.fieldWidth, Tuning.fieldHeight, 0, 0)
      ..flush(canvas, sheets.sky, _plain);
    final far = sheets.far[chase.district]!;
    final off = -((cam * 0.3) % Tuning.fieldWidth).floorToDouble();
    _farB
      ..begin()
      ..addRaw(0, 0, Tuning.fieldWidth, 72, off, 72)
      ..addRaw(0, 0, Tuning.fieldWidth, 72, off + Tuning.fieldWidth, 72)
      ..flush(canvas, far, _plain);

    _paintTiles(sim, cam, t);
    _tiles.flush(canvas, sheets.tiles, _paint);

    _tellB.begin();
    _tellFB.begin();
    _paintTells(sim, cam, t);
    _tellB.flush(canvas, sheets.tells, _paint);
    _tellFB.flush(canvas, sheets.tellsFlip, _paint);

    _streetB.begin();
    _streetFB.begin();
    _paintObstacles(sim, cam, t);
    _streetB.flush(canvas, sheets.street, _paint);
    _streetFB.flush(canvas, sheets.streetFlip, _paint);

    _paintTove(canvas, sim, cam, t);

    _ticketB.begin();
    _uiB.begin();
    _whiteB.begin();
    _fontB.begin();
    _paintTicket(sim, cam, t);
    _ticketB.flush(canvas, sheets.ticket, _paint);
    _paintSpecks(sim, cam, t, dt);
    _paintHud(sim, hud);
    _whiteB.flush(canvas, sheets.white, _paint);
    _uiB.flush(canvas, sheets.hud, _paint);
    _fontB.flush(canvas, sheets.font, _paint);
  }

  // ---- tiles -------------------------------------------------------------

  static int _hash(int a, int b) {
    var h = (a * 374761393 + b * 668265263) & 0x7FFFFFFF;
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF;
    return h;
  }

  void _put(T tile, double x, double y) => _tiles.add(_tile[tile.index], x, y);

  void _paintTiles(ChaseSim sim, double cam, double t) {
    _tiles.begin();
    final c = chase;
    final firstCol = (cam / 8).floor();
    final riverCol = (c.riverX / 8).floor();
    final riverFrame = _river[((t * 3).floor()) % 3];
    for (var col = firstCol; col <= firstCol + 41; col++) {
      final wx = col * 8.0;
      final sx = wx - cam;
      if (col >= riverCol) {
        for (var row = 19; row <= 21; row++) {
          _tiles.add(riverFrame, sx, row * 8.0);
        }
        if (col == riverCol) {
          for (var row = 17; row <= 21; row++) {
            _tiles.add(_riverLine, sx, row * 8.0);
          }
        }
        continue;
      }
      final mid = wx + 4;
      final roof = c.laneAt(Tuning.roof, mid);
      final awning = c.laneAt(Tuning.awning, mid);
      final h = _hash(col, c.id);
      int top;
      if (roof) {
        top = 8;
        _put(T.roofEdge, sx, 64);
      } else if (awning) {
        top = 10;
        _put(T.roofFill, sx, 80);
      } else {
        top = 16;
      }
      for (var row = top + 1; row <= 19; row++) {
        final y = row * 8.0;
        if (awning && row == 14) {
          final left = !c.laneAt(Tuning.awning, mid - 8);
          final right = !c.laneAt(Tuning.awning, mid + 8);
          _put(left ? T.awningL : (right ? T.awningR : T.awningM), sx, y);
          continue;
        }
        if (top == 16) {
          _put(T.wallAlt, sx, y);
          continue;
        }
        if (row == 19 && h % 7 == 0) {
          _put(T.door, sx, y);
        } else if (row.isOdd && (h >> (row % 8)) % 3 != 0) {
          _put(((h >> row) & 3) == 0 ? T.windowLit : T.windowDark, sx, y);
        } else if (row == top + 1 && roof) {
          _put(T.ledge, sx, y);
        } else {
          _put(T.wall, sx, y);
        }
      }
      if (c.inGallery(mid)) _put(T.special, sx, 64);
      _put(T.kerb, sx, 160);
      _put(T.street, sx, 168);
      if (c.district == District.tram && col.isEven) _put(T.special, sx, 168);
    }
    // Chimneys (updrafts) on the roofs.
    for (final x in c.chimneys) {
      final sx = x - 4 - cam;
      if (sx < -8 || sx > Tuning.fieldWidth) continue;
      _put(T.chimneyTop, sx, 56);
    }
    // Chimney pots under smoke tells; single crates on the street.
    final gusts = sim.plan.gusts;
    for (var i = 0; i < gusts.length; i++) {
      final g = gusts[i];
      if (g.kind != TellKind.smoke) continue;
      final sx = g.tellX - cam;
      if (sx < -8 || sx > Tuning.fieldWidth + 8) continue;
      _put(T.chimneyTop, sx - 4, 56);
    }
    final obs = c.obstacles;
    for (var i = 0; i < obs.length; i++) {
      final o = obs[i];
      if (o.type != ObstacleType.crate) continue;
      final sx = o.x - cam;
      if (sx < -8 || sx > Tuning.fieldWidth + 8) continue;
      _put(T.crate, sx - 4, 152);
    }
    // Lamp posts: scenery only, drawn and never touched.
    for (final x in c.lamps) {
      final sx = x - 4 - cam;
      if (sx < -8 || sx > Tuning.fieldWidth) continue;
      _put(T.lampTop, sx, 120);
      for (var row = 16; row <= 19; row++) {
        _put(T.lampPole, sx, row * 8.0);
      }
    }
    // Vault points: bollards and crate stacks.
    for (final v in c.vaults) {
      final sx = v.x - 4 - cam;
      if (sx < -8 || sx > Tuning.fieldWidth) continue;
      if (v.kind == VaultKind.bollard) {
        _put(T.bollardTop, sx, 144);
        _put(T.bollardBase, sx, 152);
      } else {
        _put(T.crate, sx, 144);
        _put(T.crate, sx, 152);
      }
    }
    // Ferry Steps: steps down to the water.
    if (c.district == District.ferry) {
      for (var k = 1; k <= 4; k++) {
        _put(T.special, c.riverX - k * 8 - cam, 160);
      }
    }
    // Market Row: stalls under some awnings.
    if (c.district == District.market) {
      for (final a in c.awnings) {
        final sx = a.x0 + 40 - cam;
        if (sx < -8 || sx > Tuning.fieldWidth || a.width < 64) continue;
        _put(T.special, sx, 152);
      }
    }
    if (c.district == District.dock) {
      for (var k = 0; k < 3; k++) {
        _put(T.special, c.riverX - 24 - k * 8 - cam, 152);
      }
    }
  }

  // ---- tells -------------------------------------------------------------

  void _paintTells(ChaseSim sim, double cam, double t) {
    final gusts = sim.plan.gusts;
    for (var i = 0; i < gusts.length; i++) {
      final g = gusts[i];
      final sx = g.tellX - cam;
      if (sx < -40 || sx > Tuning.fieldWidth + 40) continue;
      final active = t >= g.tellStart && t <= g.end;
      final flip = g.ax < 0;
      final b = flip ? _tellFB : _tellB;
      final img = flip ? sheets.tellsFlip : sheets.tells;
      ui.Rect r;
      double y;
      switch (g.kind) {
        case TellKind.laundry:
          r = active
              ? _laundry[2 + ((t * 8).floor() & 1)]
              : _laundry[((t * 1.5).floor() & 1)];
          y = 90;
        case TellKind.smoke:
          r = active
              ? _smoke[2 + ((t * 6).floor() & 1)]
              : _smoke[((t * 1).floor() & 1)];
          y = 36;
        case TellKind.awning:
          r = active ? _awning[1 + ((t * 8).floor() & 1)] : _awning[0];
          y = 104;
        case TellKind.leaves:
          final p = ((t - g.tellStart) / g.lead).clamp(0.0, 1.0);
          r = active ? _leaves[(p * 3).floor().clamp(1, 3)] : _leaves[0];
          y = 148 - (active ? p * 10 : 0);
      }
      _addMaybeFlipped(b, r, img, flip, sx - r.width / 2, y);
    }
  }

  // ---- street ------------------------------------------------------------

  void _paintObstacles(ChaseSim sim, double cam, double t) {
    final obs = chase.obstacles;
    for (var i = 0; i < obs.length; i++) {
      final o = obs[i];
      final ox = o.xAt(t);
      final sx = ox - cam;
      if (sx < -60 || sx > Tuning.fieldWidth + 60) continue;
      switch (o.type) {
        case ObstacleType.ped:
          final f = _ped[o.tone % 6][((t * 4).floor()) & 1];
          // Walking direction from the ping-pong phase.
          final ahead = o.xAt(t + 0.05) >= ox;
          if (ahead) {
            _streetB.add(f, sx - 5, 138);
          } else {
            _addMaybeFlipped(
              _streetFB,
              f,
              sheets.streetFlip,
              true,
              sx - 5,
              138,
            );
          }
        case ObstacleType.cart:
          _streetB.add(_cart[((t * 2).floor()) & 1], sx - 13, 142);
        case ObstacleType.crate:
          break; // drawn with the tiles
        case ObstacleType.pigeons:
          final st = sim.scatterTime(i);
          if (st < 0) {
            _streetB.add(_pigeon[((t * 2).floor()) & 1], sx - 6, 152);
            _streetB.add(_pigeon[((t * 2).floor() + 1) & 1], sx + 2, 152);
          } else {
            final a = t - st;
            if (a > 3) continue;
            final f = _pigeon[2 + ((t * 10).floor() & 1)];
            _streetB.add(f, sx - 6 + a * 30, 152 - a * 50);
            _streetB.add(f, sx + 2 + a * 40, 150 - a * 42);
          }
        case ObstacleType.tram:
          _streetB.add(_tram, sx - 28, 132);
      }
    }
  }

  // ---- Tove --------------------------------------------------------------

  int _toveCol(ChaseSim sim, double t) {
    final a = sim.actionT;
    switch (sim.action) {
      case ToveAction.intro:
        return t < 0.5 ? _catch[1] : _idle[((t * 2).floor()) & 1];
      case ToveAction.run:
        if (sim.speed < 4) return _idle[((t * 2).floor()) & 1];
        if (sim.speed > 70) return _sprint[((t * 14).floor()) % 6];
        return _run[((t * 10).floor()) % 6];
      case ToveAction.hop:
        final p = a / Tuning.hopTime;
        return _jump[p < 0.2 ? 0 : (p < 0.6 ? 1 : 2)];
      case ToveAction.vault:
        return _vault[(a * 12).floor().clamp(0, 3)];
      case ToveAction.climb:
        final p = a / Tuning.climbTime;
        return _jump[p < 0.3 ? 0 : (p < 0.7 ? 1 : 2)];
      case ToveAction.drop:
        return _drop[(a * 10).floor().clamp(0, 1)];
      case ToveAction.lunge:
        return _lunge[a < Tuning.lungeFrame1
            ? 0
            : (a < Tuning.lungeFrame2 ? 1 : 2)];
      case ToveAction.recover:
        return _recover[(a * 4).floor().clamp(0, 1)];
      case ToveAction.stumble:
        return _stumble[(a * 5).floor().clamp(0, 1)];
      case ToveAction.caught:
        return _catch[(a * 4).floor().clamp(0, 1)];
    }
  }

  void _paintTove(ui.Canvas canvas, ChaseSim sim, double cam, double t) {
    final col = _toveCol(sim, t);
    final row = sim.windRow + 2;
    const s = Sheets.toveCell;
    final dx = (sim.x - 12 - cam).roundToDouble();
    final dy = (sim.feetY - 31).roundToDouble();
    _toveB
      ..begin()
      ..addRaw(col * s, row * s, s, s, dx, dy)
      ..flush(canvas, sheets.tove, _paint);
  }

  /// Adds [r] from the normal sheet, or its mirror from [flipped].
  static void _addMaybeFlipped(
    Batch b,
    ui.Rect r,
    ui.Image flipped,
    bool flip,
    double x,
    double y,
  ) {
    if (!flip) {
      b.add(r, x, y);
      return;
    }
    b.addRaw(flipped.width - r.right, r.top, r.width, r.height, x, y);
  }

  // ---- ticket, ring, specks ---------------------------------------------

  void _paintTicket(ChaseSim sim, double cam, double t) {
    final tx = sim.ticketX - cam;
    final ty = sim.ticketY;
    if (sim.state == ChaseState.escaped) {
      final a = t - sim.endTime;
      final rx = chase.riverX - cam;
      if (a < 0.3) {
        _ticketB.add(_splash[(a * 10).floor().clamp(0, 2)], rx - 8, 148);
      }
      _ticketB.add(_float[((t * 2).floor()) & 1], rx + 6 + a * 10, 150);
      return;
    }
    final w = sim.plan.windX(sim.ticketX, ty, t).abs();
    final f = sim.caught ? _flip[0] : _flip[((t * (4 + w / 10)).floor()) % 8];
    if (sim.caught) return; // Tove holds it (catch frames).
    if (tx > Tuning.fieldWidth - 6) {
      // Ahead off-screen: a pip on the right edge at its height.
      _ticketB.add(f, Tuning.fieldWidth - 13, ty - 4, 0xAAFFFFFF);
    } else if (tx < 6) {
      _ticketB.add(f, 1, ty - 4, 0xAAFFFFFF);
    } else {
      _ticketB.add(f, (tx - 6).roundToDouble(), (ty - 4).roundToDouble());
    }
    // Reach ring: shown when close; glows when the ticket is inside.
    if (sim.state == ChaseState.running && sim.gapMetres < 4) {
      final r = sim.ringHot ? _ring1 : _ring0;
      _uiB.add(
        r,
        (sim.ringX - cam - 13).roundToDouble(),
        (sim.ringY - 13).roundToDouble(),
      );
    }
  }

  void _paintSpecks(ChaseSim sim, double cam, double t, double dt) {
    for (var i = 0; i < particles; i++) {
      var x = _specks[i * 2];
      var y = _specks[i * 2 + 1];
      final wx = sim.plan.windX(x + cam, y, t);
      final wy = sim.plan.windY(x + cam, y, t);
      x += (wx * 1.4) * dt;
      y += (wy * 0.5 + math.sin(t * 2 + i) * 6) * dt;
      if (x > Tuning.fieldWidth) x -= Tuning.fieldWidth;
      if (x < 0) x += Tuning.fieldWidth;
      if (y < 16) y = 150;
      if (y > 156) y = 20;
      _specks[i * 2] = x;
      _specks[i * 2 + 1] = y;
      _whiteB.block(x.roundToDouble(), y.roundToDouble(), 2, 1, 0x66F4E9D0);
    }
  }

  // ---- HUD ---------------------------------------------------------------

  void _paintHud(ChaseSim sim, Hud hud) {
    // Top strip.
    _whiteB.block(0, 0, Tuning.fieldWidth, 13, 0xAA170F21);
    // Gap meter: Tove pip, true distance, ticket pip.
    _uiB.add(_pipTove, 4, 4);
    final gap = sim.caught ? 0.0 : sim.gapMetres;
    var x = _number(12, 3, gap, 0xFFF4E9D0);
    x = _text(x, 3, 'M', 0xFFF4E9D0);
    _uiB.add(_pipTicket, x + 2, 3.5);

    // River distance bar: segments left until the river.
    const segs = 24;
    const bx = 100.0;
    final left = (sim.riverLeftFraction * segs).ceil();
    for (var i = 0; i < segs; i++) {
      _uiB.add(i < segs - left ? _barEmpty : _barFill, bx + i * 5, 4.5);
    }
    _uiB.add(_barRiver, bx + segs * 5, 4.5);
    _uiB.add(_riverIcon, bx + segs * 5 + 5, 3);

    // Chase label, right.
    _text(
      Tuning.fieldWidth - 4 - hud.label.length * 6,
      3,
      hud.label,
      0xFFF25C8A,
    );

    // Hint (chase 1).
    final h = hud.hint;
    if (h != null) {
      final w = h.length * 6.0 + 8;
      final hx = ((Tuning.fieldWidth - w) / 2).roundToDouble();
      _whiteB.block(hx, 18, w, 12, 0xCC2B2140);
      _text(hx + 4, 20.5, h, 0xFFF4E9D0);
    }
  }

  /// Draws [s] in the Ticket 5x7 font; returns the x after it.
  double _text(double x, double y, String s, int color) {
    for (var i = 0; i < s.length; i++) {
      final g = sheets.glyphs[s.codeUnitAt(i)];
      if (g != null) _fontB.add(g, x, y, color);
      x += 6;
    }
    return x;
  }

  /// Draws [v] with one decimal ("12.3") without building a string.
  double _number(double x, double y, double v, int color) {
    final tenths = (v * 10).round().clamp(0, 99999);
    final whole = tenths ~/ 10;
    var div = 1;
    while (div * 10 <= whole) {
      div *= 10;
    }
    var n = whole;
    while (div >= 1) {
      final d = n ~/ div;
      n -= d * div;
      final g = sheets.glyphs[0x30 + d];
      if (g != null) _fontB.add(g, x, y, color);
      x += 6;
      div ~/= 10;
    }
    final dot = sheets.glyphs[0x2E];
    if (dot != null) _fontB.add(dot, x - 1, y, color);
    x += 4;
    final g = sheets.glyphs[0x30 + tenths % 10];
    if (g != null) _fontB.add(g, x, y, color);
    return x + 6;
  }
}
