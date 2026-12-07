import 'dart:math' as math;
import 'dart:ui' as ui;

import '../engine/span.dart';
import '../engine/swing_sim.dart';
import '../engine/tuning.dart';
import 'sheets.dart';

/// Draws one frame of a span in field pixels (320 x 176): sky, far shore,
/// towers, main cable and hangers, deck, cradles, Halvard, fog, and the HUD
/// staff strip. Every buffer is allocated here, once; painting a frame
/// writes numbers into them and allocates nothing.
class SpanPainter {
  SpanPainter(this.sheets) {
    _tower = sheets.f('bridge/tower');
    _anchorage = sheets.f('bridge/anchorage');
    _lamp = sheets.f('bridge/deck_lamp');
    _deckTop = sheets.f('bridge/deck_top');
    _truss = [sheets.f('bridge/deck_truss_0'), sheets.f('bridge/deck_truss_1')];
    _rail = sheets.f('bridge/deck_rail');
    _water = [
      sheets.f('bridge/water_0'),
      sheets.f('bridge/water_1'),
      sheets.f('bridge/water_2'),
    ];
    _clamp = sheets.f('bridge/clamp');
    _foot = sheets.f('bridge/hanger_foot');
    _pluck = [
      sheets.f('bridge/pluck_0'),
      sheets.f('bridge/pluck_1'),
      sheets.f('bridge/pluck_2'),
    ];
    _gull = [
      sheets.f('props/gull_0'),
      sheets.f('props/gull_1'),
      sheets.f('props/gull_2'),
    ];
    _cradle = [sheets.f('props/cradle_0'), sheets.f('props/cradle_1')];
    _pennant = [
      sheets.f('props/pennant_0'),
      sheets.f('props/pennant_1'),
      sheets.f('props/pennant_2'),
    ];
    _wisp = [
      sheets.f('props/wisp_0'),
      sheets.f('props/wisp_1'),
      sheets.f('props/wisp_2'),
    ];
    _hook = sheets.f('props/lanyard_hook');
    _fog = [
      sheets.f('props/fog_0'),
      sheets.f('props/fog_1'),
      sheets.f('props/fog_2'),
    ];
    _staff = sheets.f('ui/staff');
    _note = sheets.f('ui/note');
    _noteClean = sheets.f('ui/note_clean');
    _chordDot = sheets.f('ui/chord_dot');
    _rest = sheets.f('ui/rest');
    _fogTick = sheets.f('ui/fog_tick');
    _beat = [
      sheets.f('ui/beat_0'),
      sheets.f('ui/beat_1'),
      sheets.f('ui/beat_2'),
    ];
    final h = sheets.hero;
    _idle = [h['idle_0']!, h['idle_1']!];
    _reach = h['reach_1']!;
    _swing = [
      h['swing_m36']!,
      h['swing_m18']!,
      h['swing_p00']!,
      h['swing_p18']!,
      h['swing_p36']!,
    ];
    _release = [h['release_0']!, h['release_1']!];
    _tuck = [h['tuck_0']!, h['tuck_1']!, h['tuck_2']!, h['tuck_3']!];
    _catch = [h['catch_0']!, h['catch_1']!];
    _fall = [h['fall_0']!, h['fall_1']!];
    _reel = [h['reel_0']!, h['reel_1']!];
  }

  final Sheets sheets;

  late final ui.Rect _tower, _anchorage, _lamp, _deckTop, _rail, _clamp;
  late final ui.Rect _foot, _hook, _staff, _note, _noteClean, _chordDot;
  late final ui.Rect _rest, _fogTick;
  late final List<ui.Rect> _truss, _water, _pluck, _gull, _cradle;
  late final List<ui.Rect> _pennant, _wisp, _fog, _beat;
  late final List<HeroFrame> _idle, _swing, _release, _tuck, _catch, _fall;
  late final List<HeroFrame> _reel;
  late final HeroFrame _reach;

  final Batch _bg = Batch(8);
  final Batch _bridgeBack = Batch(24);
  final Batch _bridgeFront = Batch(320);
  final Batch _propsMid = Batch(24);
  final Batch _hero = Batch(2);
  final Batch _propsFront = Batch(64);
  final Batch _hudBlocks = Batch(16);
  final Batch _hudUi = Batch(160);
  final Batch _text = Batch(160);

  final LineBuffer _mainInk = LineBuffer(96);
  final LineBuffer _main = LineBuffer(96);
  final LineBuffer _hangers = LineBuffer(160);
  final LineBuffer _lanyard = LineBuffer(4);

  final ui.Paint _sprite = ui.Paint()..filterQuality = ui.FilterQuality.none;
  final ui.Paint _inkPaint = ui.Paint()
    ..color = const ui.Color(0xFF07090F)
    ..strokeWidth = 2
    ..isAntiAlias = false
    ..strokeCap = ui.StrokeCap.butt;
  final ui.Paint _mainPaint = ui.Paint()
    ..color = const ui.Color(0xFFC9D1D9)
    ..strokeWidth = 2
    ..isAntiAlias = false
    ..strokeCap = ui.StrokeCap.butt;
  final ui.Paint _hangerPaint = ui.Paint()
    ..color = const ui.Color(0xFFC9D1D9)
    ..strokeWidth = 1
    ..isAntiAlias = false
    ..strokeCap = ui.StrokeCap.butt;

  static const int _navy = 0xFF101A2E;
  static const int _lime = 0xFFA8D13B;
  static const int _warm = 0xFFF3E6C4;
  static const int _silver = 0xFFC9D1D9;

  /// Hint text currently shown (set by the game from [SwingSim.hint]).
  String? hint;

  /// Long Span read-out, e.g. "123M" (null for authored spans).
  String? distance;

  /// Draws the frame. [camX] is the world x at the field's left edge.
  void paint(ui.Canvas canvas, SwingSim sim, double camX) {
    final span = sim.span;
    final t = sim.time;
    final left = camX - 48;
    final right = camX + Tuning.fieldWidth + 48;

    // Far shore (parallax), two copies.
    _bg.begin();
    final bgW = sheets.bgFar.width.toDouble();
    final bx = -((camX * 0.2) % bgW);
    _bg.addRaw(0, 0, bgW, 96, bx, 64);
    _bg.addRaw(0, 0, bgW, 96, bx + bgW, 64);
    _bg.flush(canvas, sheets.bgFar, _sprite);

    // Faceless gulls far off, drifting slowly.
    _propsMid.begin();
    for (var g = 0; g < 3; g++) {
      final gx = (g * 137 + t * (6 + g * 2) - camX * 0.3) % 400 - 40;
      final gy = 34.0 + g * 11;
      final frame = ((t * 3 + g) % 3).floor();
      _propsMid.add(_gull[frame], gx, gy);
    }

    // Towers (every support in view) and the anchorage.
    _bridgeBack.begin();
    for (var i = 0; i <= span.bays.length; i++) {
      final x = i == 0 ? span.bays.first.xL : span.bays[i - 1].xR;
      if (x < left || x > right) continue;
      _bridgeBack.add(_tower, (x - camX - 20).roundToDouble(), Tuning.towerTop);
    }
    if (span.end == SpanEnd.anchorage) {
      final ax = span.endX + Tuning.anchorageGap;
      if (ax > left && ax < right) {
        _bridgeBack.add(
          _anchorage,
          (ax - camX - 24).roundToDouble(),
          Tuning.anchorageTop,
        );
      }
    }
    _bridgeBack.flush(canvas, sheets.bridge, _sprite);

    // Main cable (sampled every 6 px across the view) with an ink shadow.
    _main.begin();
    _mainInk.begin();
    final x0 = math.max(camX - 6, span.startX);
    final x1 = math.min(camX + Tuning.fieldWidth + 6, span.endX);
    for (var x = x0; x <= x1 + 0.01; x += 6) {
      final xx = math.min(x, x1);
      final y = span.mainY(xx);
      _main.point(xx - camX, y);
      _mainInk.point(xx - camX, y + 1);
    }
    if (span.end == SpanEnd.anchorage) {
      // Backstay from the end tower down to the anchorage.
      final ax = span.endX + Tuning.anchorageGap;
      _main.begin();
      _mainInk.begin();
      for (var x = x0; x <= x1 + 0.01; x += 6) {
        final xx = math.min(x, x1);
        _main.point(xx - camX, span.mainY(xx));
        _mainInk.point(xx - camX, span.mainY(xx) + 1);
      }
      _main.point(ax - camX, Tuning.anchorageTop + 2);
      _mainInk.point(ax - camX, Tuning.anchorageTop + 3);
    }
    _mainInk.draw(canvas, ui.PointMode.polygon, _inkPaint);
    _main.draw(canvas, ui.PointMode.polygon, _mainPaint);

    // Hangers, clamps, feet, pluck overlay.
    _hangers.begin();
    _bridgeFront.begin();
    final cables = span.cables;
    final held = sim.state == SwingState.hanging ? sim.cable : -1;
    for (var i = 0; i < cables.length; i++) {
      final c = cables[i];
      if (c.x < left) continue;
      if (c.x > right) break;
      final cx = c.x - camX;
      final sway = sim.swayOf(c);
      if (i == held) {
        final hx = sim.hx - camX;
        final rest = c.len - sim.radius;
        _hangers.segment(cx, c.top, hx, sim.hy);
        if (rest > 1) _hangers.segment(hx, sim.hy, hx + sway, sim.hy + rest);
        if (rest > 1) {
          _bridgeFront.add(
            _foot,
            (hx + sway - 2).roundToDouble(),
            (sim.hy + rest).roundToDouble(),
          );
        }
      } else {
        _hangers.segment(cx, c.top, cx + sway, c.foot);
        _bridgeFront.add(
          _foot,
          (cx + sway - 2).roundToDouble(),
          c.foot.roundToDouble(),
        );
      }
      _bridgeFront.add(
        _clamp,
        (cx - 2).roundToDouble(),
        (c.top - 2).roundToDouble(),
      );
      if (i == sim.lastCatchCable && t - sim.lastCatchAt < 0.3 && i != held) {
        final fr = _pluck[((t - sim.lastCatchAt) * 10).floor() % 3];
        for (var y = c.top; y < c.foot; y += 32) {
          _bridgeFront.add(fr, (cx - 2).roundToDouble(), y.roundToDouble());
        }
      }
    }
    _hangers.draw(canvas, ui.PointMode.lines, _hangerPaint);

    // Deck: lamps, rail, road, truss, water.
    final off = -(camX % 8);
    final water = _water[(t * 3).floor() % 3];
    for (var k = 0; k < 42; k++) {
      final x = off + k * 8;
      _bridgeFront.add(_rail, x, Tuning.deckRailY);
      _bridgeFront.add(_deckTop, x, Tuning.deckTopY);
      _bridgeFront.add(
        _truss[(k + (camX / 8).floor()) & 1],
        x,
        Tuning.deckTrussY,
      );
      _bridgeFront.add(water, x, Tuning.waterY);
    }
    final lampOff = -(camX % 96);
    for (var k = 0; k < 5; k++) {
      _bridgeFront.add(_lamp, lampOff + k * 96 + 40, Tuning.deckRailY - 24);
    }
    _bridgeFront.flush(canvas, sheets.bridge, _sprite);

    // Cradles (lamp blinks at 2 fps).
    final blink = (t * 2).floor() & 1;
    for (final c in span.cradles) {
      final x = c.xAt(t);
      if (x < left || x > right) continue;
      _propsMid.add(
        _cradle[blink],
        (x - camX - 10).roundToDouble(),
        (span.mainY(x) - 1).roundToDouble(),
      );
    }
    _propsMid.flush(canvas, sheets.props, _sprite);

    // Lanyard while falling or reeling.
    _lanyard.begin();
    _propsFront.begin();
    if (sim.state == SwingState.falling ||
        sim.state == SwingState.reeling ||
        sim.state == SwingState.outOfLanyard) {
      double ax, ay;
      if (sim.lastCable >= 0) {
        final c = cables[sim.lastCable];
        ax = c.x;
        ay = c.top + math.max(Tuning.minRadius, c.len * Tuning.slideTo);
      } else {
        ax = span.ladderX;
        ay = Tuning.ladderY;
      }
      _lanyard.segment(sim.hx - 2 - camX, sim.hy + 9, ax - camX, ay);
      _propsFront.add(
        _hook,
        (ax - camX - 2).roundToDouble(),
        ay.roundToDouble(),
      );
    }
    _lanyard.draw(canvas, ui.PointMode.lines, _hangerPaint);

    // Halvard.
    _hero.begin();
    final f = _heroFrame(sim);
    _hero.add(
      f.src,
      (sim.hx - camX + f.dx).roundToDouble(),
      (sim.hy + f.dy).roundToDouble(),
    );
    _hero.flush(canvas, sheets.halvard, _sprite);

    // Fog banks over far cables, gust wisps, tower pennants.
    final fogFrame = _fog[(t * 2).floor() % 3];
    for (final fb in span.fog) {
      if (fb.x1 < left || fb.x0 > right) continue;
      for (var x = fb.x0 - 16; x < fb.x1 - 16; x += 48) {
        _propsFront.add(fogFrame, (x - camX).roundToDouble(), 36);
        _propsFront.add(fogFrame, (x - camX + 20).roundToDouble(), 72);
      }
    }
    final w = span.wind;
    var pennant = 0;
    if (w != null) {
      final c = w.cycle(t);
      if (w.warning(t) || w.gusting(t)) {
        pennant = 2;
      } else if (c > w.period - 1) {
        pennant = 1;
      }
      if (w.warning(t) || w.gusting(t)) {
        final wf = _wisp[(t * 6).floor() % 3];
        final dir = w.gustIndex(t).isEven ? 1 : -1;
        for (var k = 0; k < 4; k++) {
          final wx = (k * 83 + dir * c * 90) % 340 - 10;
          _propsFront.add(wf, wx.roundToDouble(), 28.0 + k * 19);
        }
      }
    }
    for (var i = 0; i <= span.bays.length; i++) {
      final x = i == 0 ? span.bays.first.xL : span.bays[i - 1].xR;
      if (x < left || x > right) continue;
      _propsFront.add(
        _pennant[pennant],
        (x - camX - 1).roundToDouble(),
        Tuning.towerTop - 10,
      );
    }
    _propsFront.flush(canvas, sheets.props, _sprite);

    _paintHud(canvas, sim);
  }

  HeroFrame _heroFrame(SwingSim sim) {
    final a = sim.stateAge;
    switch (sim.state) {
      case SwingState.ladder:
        return _idle[(sim.time * 2).floor() & 1];
      case SwingState.hanging:
        if (a < 0.16) return _catch[(a * 12).floor().clamp(0, 1)];
        final deg = sim.theta * 180 / math.pi;
        final k = ((deg + 36) / 18).round().clamp(0, 4);
        return _swing[k];
      case SwingState.flying:
        if (sim.tuckLeft > 0) {
          final p = 1 - sim.tuckLeft / Tuning.tuckSeconds;
          return _tuck[(p * 4).floor().clamp(0, 3)];
        }
        if (sim.releaseAge < 0.16) {
          return _release[(sim.releaseAge * 12).floor().clamp(0, 1)];
        }
        return sim.holding ? _reach : _release[1];
      case SwingState.falling:
      case SwingState.outOfLanyard:
        return _fall[(sim.time * 8).floor() & 1];
      case SwingState.reeling:
        return _reel[(sim.time * 4).floor() & 1];
      case SwingState.done:
        return _swing[2];
    }
  }

  // ------------------------------------------------------------------ HUD

  void _paintHud(ui.Canvas canvas, SwingSim sim) {
    _hudBlocks.begin();
    _hudUi.begin();
    _text.begin();
    _hudBlocks.block(0, 0, 64, Tuning.hudStaffHeight, _navy);
    for (var k = 1; k < 5; k++) {
      _hudBlocks.block(k * 64.0, 0, 64, Tuning.hudStaffHeight, _navy);
    }
    final hint = this.hint;
    if (hint != null) {
      _hudBlocks.block(
        0,
        Tuning.hudStaffHeight,
        64,
        Tuning.hudHintHeight,
        _navy,
      );
      for (var k = 1; k < 5; k++) {
        _hudBlocks.block(
          k * 64.0,
          Tuning.hudStaffHeight,
          64,
          Tuning.hudHintHeight,
          _navy,
        );
      }
    }
    _hudBlocks.flush(canvas, sheets.white, _sprite);

    for (var x = 0.0; x < Tuning.fieldWidth; x += 8) {
      _hudUi.add(_staff, x, 0);
    }
    // Caught notes, newest at the right end of the note area.
    const noteArea = 236.0;
    const step = 7.0;
    final mel = sim.melody;
    final maxNotes = (noteArea / step).floor() - 4;
    final first = math.max(0, mel.length - maxNotes);
    final n = sim.span.mode.noteCount;
    var x = 4.0;
    for (var i = first; i < mel.length; i++) {
      final e = mel[i];
      if (e.rest) {
        _hudUi.add(_rest, x, 3);
      } else {
        final y = (9 - e.degree * 9 / (n - 1)).roundToDouble();
        _hudUi.add(e.clean ? _noteClean : _note, x, y);
        if (e.clean) _hudUi.add(_chordDot, x + 1, y - 3 < 0 ? y + 4 : y - 3);
      }
      x += step;
    }
    // Fog ticks: pitches of the next hidden cables ahead.
    var ticks = 0;
    final cables = sim.span.cables;
    for (
      var i = math.max(0, sim.lastCable + 1);
      i < cables.length && ticks < 4;
      i++
    ) {
      final c = cables[i];
      if (c.x - sim.hx > 200) break;
      if (!sim.span.inFog(c.x)) continue;
      final y = (10 - c.degree * 9 / (n - 1)).roundToDouble();
      _hudUi.add(_fogTick, x + 1, y);
      x += step;
      ticks++;
    }
    // Beat pulse ring (0.2 s after each beat).
    final since = sim.time - sim.lastBeatAt;
    if (sim.drumsStarted && since < 0.2) {
      _hudUi.add(_beat[(since / 0.2 * 3).floor().clamp(0, 2)], 302, 0);
    }
    _hudUi.flush(canvas, sheets.hud, _sprite);

    // Combo, lanyards left (or Long Span distance), hint.
    if (sim.combo > 1) _drawCombo(sim.combo, 244, 4, _lime);
    final d = distance;
    if (d != null) {
      _drawText(d, 272, 4, _warm);
    } else {
      for (var k = 0; k < sim.fallsLeft; k++) {
        _drawText('▼', 272.0 + k * 7, 4, _silver);
      }
    }
    if (hint != null) {
      final w = hint.length * Sheets.glyphAdvance;
      _drawText(
        hint,
        ((Tuning.fieldWidth - w) / 2).roundToDouble(),
        Tuning.hudStaffHeight + 1,
        _lime,
      );
    }
    _text.flush(canvas, sheets.font, _sprite);
  }

  /// Draws "×" and [n] without building a string.
  void _drawCombo(int n, double x, double y, int color) {
    final times = sheets.glyphs[0xD7];
    if (times != null) _text.add(times, x, y, color);
    var digits = 1;
    for (var v = n; v >= 10; v ~/= 10) {
      digits++;
    }
    var v = n;
    for (var k = digits; k >= 1; k--) {
      final g = sheets.glyphs[0x30 + v % 10];
      if (g != null) _text.add(g, x + k * Sheets.glyphAdvance, y, color);
      v ~/= 10;
    }
  }

  void _drawText(String s, double x, double y, int color) {
    var cx = x;
    for (var i = 0; i < s.length; i++) {
      var c = s.codeUnitAt(i);
      if (c >= 0x61 && c <= 0x7A) c -= 32; // upper case
      final g = sheets.glyphs[c];
      if (g != null && c != 0x20) _text.add(g, cx, y, color);
      cx += Sheets.glyphAdvance;
    }
  }

  /// Sprites or points dropped because a fixed buffer was full.
  int get overflow =>
      _bg.overflow +
      _bridgeBack.overflow +
      _bridgeFront.overflow +
      _propsMid.overflow +
      _hero.overflow +
      _propsFront.overflow +
      _hudBlocks.overflow +
      _hudUi.overflow +
      _text.overflow +
      _main.overflow +
      _mainInk.overflow +
      _hangers.overflow +
      _lanyard.overflow;
}
