import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

/// One Halvard frame: its rect in halvard.png and where its top-left goes
/// relative to his hands (the physics point).
class HeroFrame {
  const HeroFrame(this.src, this.dx, this.dy);
  final ui.Rect src;
  final double dx;
  final double dy;
}

/// Sprite sheets from asset-art (`assets/images/*.png` + JSON atlases).
class Sheets {
  Sheets._({
    required this.halvard,
    required this.bridge,
    required this.props,
    required this.hud,
    required this.font,
    required this.bgFar,
    required this.white,
    required this.frames,
    required this.hero,
    required this.glyphs,
  });

  final ui.Image halvard;
  final ui.Image bridge;
  final ui.Image props;

  /// ui.png (HUD staff, notes, buttons).
  final ui.Image hud;
  final ui.Image font;
  final ui.Image bgFar;

  /// A plain white block for fills (tinted at draw time).
  final ui.Image white;

  /// "sheet/name" -> rect, e.g. "bridge/tower", "props/fog_1", "ui/note".
  final Map<String, ui.Rect> frames;

  /// Halvard frame name -> frame with its hands offset.
  final Map<String, HeroFrame> hero;

  /// Character code -> glyph rect in [font].
  final Map<int, ui.Rect> glyphs;

  static const double glyphAdvance = 6;

  /// Where each anchor sits relative to the hands (field px): the grip is
  /// the hands; feet hang 28 px below; the tuck centre 13 px; the harness
  /// lanyard ring 9 px below and 2 px behind.
  static const Map<String, (double, double)> anchorFromHands = {
    'grip': (0, 0),
    'feet': (0, 28),
    'centre': (0, 13),
    'lanyard': (-2, 9),
  };

  ui.Rect f(String key) => frames[key]!;

  static Future<Sheets> load(Images images, AssetBundle bundle) async {
    Future<Map<String, dynamic>> json(String name) async =>
        jsonDecode(await bundle.loadString('assets/images/$name.json'))
            as Map<String, dynamic>;

    ui.Rect rect(List<dynamic> r) => ui.Rect.fromLTWH(
      (r[0] as num).toDouble(),
      (r[1] as num).toDouble(),
      (r[2] as num).toDouble(),
      (r[3] as num).toDouble(),
    );

    final frames = <String, ui.Rect>{};
    for (final sheet in ['bridge', 'props', 'ui']) {
      final j = await json(sheet);
      for (final e in (j['frames'] as Map<String, dynamic>).entries) {
        frames['$sheet/${e.key}'] = rect(e.value as List);
      }
    }

    final hero = <String, HeroFrame>{};
    final hj = await json('halvard');
    for (final e in (hj['frames'] as Map<String, dynamic>).entries) {
      final fr = e.value as Map<String, dynamic>;
      final anchor = fr['anchor'] as String;
      final a = fr[anchor] as List;
      final off = anchorFromHands[anchor] ?? (0.0, 0.0);
      hero[e.key] = HeroFrame(
        rect(fr['rect'] as List),
        off.$1 - (a[0] as num).toDouble(),
        off.$2 - (a[1] as num).toDouble(),
      );
    }

    final fj = await json('font');
    final cell = fj['cell'] as List;
    final glyphs = <int, ui.Rect>{};
    for (final e in (fj['glyphs'] as Map<String, dynamic>).entries) {
      final p = e.value as List;
      glyphs[e.key.codeUnitAt(0)] = ui.Rect.fromLTWH(
        (p[0] as num).toDouble(),
        (p[1] as num).toDouble(),
        (cell[0] as num).toDouble(),
        (cell[1] as num).toDouble(),
      );
    }

    return Sheets._(
      halvard: await images.load('halvard.png'),
      bridge: await images.load('bridge.png'),
      props: await images.load('props.png'),
      hud: await images.load('ui.png'),
      font: await images.load('font.png'),
      bgFar: await images.load('bg_far.png'),
      white: await _white(),
      frames: frames,
      hero: hero,
      glyphs: glyphs,
    );
  }

  static const double whiteSize = 64;

  static Future<ui.Image> _white() {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawRect(
      const ui.Rect.fromLTWH(0, 0, whiteSize, whiteSize),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    return rec.endRecording().toImage(whiteSize.toInt(), whiteSize.toInt());
  }
}

/// A fixed-capacity sprite batch over one image, drawn with
/// `drawRawAtlas`. Buffers are allocated once; a frame only writes numbers.
class Batch {
  Batch(this.capacity)
    : _xf = Float32List(capacity * 4),
      _rc = Float32List(capacity * 4),
      _colors = Int32List(capacity);

  final int capacity;
  final Float32List _xf;
  final Float32List _rc;
  final Int32List _colors;
  int count = 0;
  int _lastCount = 0;

  /// Sprites dropped because the batch was full (tests check it stays 0).
  int overflow = 0;

  void begin() => count = 0;

  void add(ui.Rect src, double dx, double dy, [int color = 0xFFFFFFFF]) =>
      addRaw(src.left, src.top, src.width, src.height, dx, dy, color);

  /// [src] scaled by [scale] (used for whole-pixel blocks).
  void addScaled(ui.Rect src, double dx, double dy, double scale, int color) {
    if (count >= capacity) {
      overflow++;
      return;
    }
    final i = count * 4;
    _xf[i] = scale;
    _xf[i + 1] = 0;
    _xf[i + 2] = dx;
    _xf[i + 3] = dy;
    _rc[i] = src.left;
    _rc[i + 1] = src.top;
    _rc[i + 2] = src.right;
    _rc[i + 3] = src.bottom;
    _colors[count] = color;
    count++;
  }

  void addRaw(
    double sx,
    double sy,
    double w,
    double h,
    double dx,
    double dy, [
    int color = 0xFFFFFFFF,
  ]) {
    if (count >= capacity) {
      overflow++;
      return;
    }
    final i = count * 4;
    _xf[i] = 1;
    _xf[i + 1] = 0;
    _xf[i + 2] = dx;
    _xf[i + 3] = dy;
    _rc[i] = sx;
    _rc[i + 1] = sy;
    _rc[i + 2] = sx + w;
    _rc[i + 3] = sy + h;
    _colors[count] = color;
    count++;
  }

  /// A solid block (needs [Sheets.white] as the image).
  void block(double x, double y, double w, double h, int color) =>
      addRaw(0, 0, w, h, x, y, color);

  void flush(ui.Canvas canvas, ui.Image image, ui.Paint paint) {
    for (var j = count; j < _lastCount; j++) {
      final i = j * 4;
      _rc[i + 2] = _rc[i];
      _rc[i + 3] = _rc[i + 1];
      _colors[j] = 0;
    }
    final drawn = count > _lastCount ? count : _lastCount;
    _lastCount = count;
    if (drawn == 0) return;
    canvas.drawRawAtlas(
      image,
      _xf,
      _rc,
      _colors,
      ui.BlendMode.modulate,
      null,
      paint,
    );
  }
}

/// Fixed buffer of line points for `drawRawPoints`.
class LineBuffer {
  LineBuffer(int maxPoints) : _pts = Float32List(maxPoints * 2);

  final Float32List _pts;
  int count = 0;
  int overflow = 0;

  void begin() => count = 0;

  void point(double x, double y) {
    if (count * 2 + 1 >= _pts.length) {
      overflow++;
      return;
    }
    _pts[count * 2] = x;
    _pts[count * 2 + 1] = y;
    count++;
  }

  void segment(double x0, double y0, double x1, double y1) {
    point(x0, y0);
    point(x1, y1);
  }

  void draw(ui.Canvas canvas, ui.PointMode mode, ui.Paint paint) {
    if (count < 2) return;
    // Unused slots repeat the last point (zero-length, invisible with butt
    // caps), so the whole fixed buffer can be drawn without a view.
    final lx = _pts[count * 2 - 2];
    final ly = _pts[count * 2 - 1];
    for (var i = count * 2; i + 1 < _pts.length; i += 2) {
      _pts[i] = lx;
      _pts[i + 1] = ly;
    }
    canvas.drawRawPoints(mode, _pts, paint);
  }
}
