import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

import '../engine/chase.dart';

/// Sprite sheets from asset-art (`assets/images/*.png` + their JSON
/// atlases). Mirrored copies are rendered once at load, so drawing a
/// flipped sprite needs no per-frame transform.
class Sheets {
  Sheets._({
    required this.tove,
    required this.tiles,
    required this.ticket,
    required this.tells,
    required this.tellsFlip,
    required this.street,
    required this.streetFlip,
    required this.hud,
    required this.font,
    required this.sky,
    required this.far,
    required this.white,
    required this.frames,
    required this.glyphs,
    required this.toveCols,
  });

  final ui.Image tove;
  final ui.Image tiles;
  final ui.Image ticket;
  final ui.Image tells;
  final ui.Image tellsFlip;
  final ui.Image street;
  final ui.Image streetFlip;
  final ui.Image hud;
  final ui.Image font;
  final ui.Image sky;

  /// Far rooftops per district.
  final Map<District, ui.Image> far;

  /// A plain white block for bars and specks (tinted at draw time).
  final ui.Image white;

  /// "sheet/name" -> rect, e.g. "tiles/market/awning_m", "tells/laundry_2".
  final Map<String, ui.Rect> frames;

  /// Character code -> glyph rect in [font].
  final Map<int, ui.Rect> glyphs;

  /// Tove frame name -> column.
  final Map<String, int> toveCols;

  static const double toveCell = 32;

  ui.Rect f(String key) => frames[key]!;

  /// Mirrors a rect of [image] into its flipped copy.
  static ui.Rect flipRect(ui.Rect r, ui.Image image) =>
      ui.Rect.fromLTWH(image.width - r.right, r.top, r.width, r.height);

  static Future<Sheets> load(Images images, AssetBundle bundle) async {
    Future<Map<String, dynamic>> json(String name) async =>
        jsonDecode(await bundle.loadString('assets/images/$name.json'))
            as Map<String, dynamic>;

    final frames = <String, ui.Rect>{};
    void framesOf(String sheet, Map<String, dynamic> j) {
      for (final e in (j['frames'] as Map<String, dynamic>).entries) {
        final r = e.value as List;
        frames['$sheet/${e.key}'] = ui.Rect.fromLTWH(
          (r[0] as num).toDouble(),
          (r[1] as num).toDouble(),
          (r[2] as num).toDouble(),
          (r[3] as num).toDouble(),
        );
      }
    }

    framesOf('tiles', await json('districts'));
    framesOf('ticket', await json('ticket'));
    framesOf('tells', await json('tells'));
    framesOf('street', await json('street'));
    framesOf('ui', await json('ui'));

    final toveJson = await json('tove');
    final cols = <String, int>{};
    final columns = toveJson['columns'] as List;
    for (var i = 0; i < columns.length; i++) {
      cols[columns[i] as String] = i;
    }

    final fontJson = await json('font');
    final glyphs = <int, ui.Rect>{};
    for (final e in (fontJson['glyphs'] as Map<String, dynamic>).entries) {
      final p = e.value as List;
      glyphs[e.key.codeUnitAt(0)] = ui.Rect.fromLTWH(
        (p[0] as num).toDouble(),
        (p[1] as num).toDouble(),
        (p[2] as num).toDouble(),
        (p[3] as num).toDouble(),
      );
    }

    final tells = await images.load('tells.png');
    final street = await images.load('street.png');
    final far = <District, ui.Image>{};
    for (final d in District.values) {
      far[d] = await images.load('bg_far_${d.key}.png');
    }
    return Sheets._(
      tove: await images.load('tove.png'),
      tiles: await images.load('districts.png'),
      ticket: await images.load('ticket.png'),
      tells: tells,
      tellsFlip: await _mirror(tells),
      street: street,
      streetFlip: await _mirror(street),
      hud: await images.load('ui.png'),
      font: await images.load('font.png'),
      sky: await images.load('bg_sky.png'),
      far: far,
      white: await _white(),
      frames: frames,
      glyphs: glyphs,
      toveCols: cols,
    );
  }

  static Future<ui.Image> _mirror(ui.Image src) {
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    c.translate(src.width.toDouble(), 0);
    c.scale(-1, 1);
    c.drawImage(src, ui.Offset.zero, ui.Paint());
    return rec.endRecording().toImage(src.width, src.height);
  }

  static Future<ui.Image> _white() {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawRect(
      const ui.Rect.fromLTWH(0, 0, 320, 176),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    return rec.endRecording().toImage(320, 176);
  }
}

/// A fixed-capacity sprite batch over one image, drawn with
/// `drawRawAtlas`. Its buffers are allocated once; per frame it only
/// writes numbers, so drawing never allocates.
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

  /// Sprites dropped because the batch was full (tests assert 0).
  int overflow = 0;

  void begin() => count = 0;

  void add(ui.Rect src, double dx, double dy, [int color = 0xFFFFFFFF]) =>
      addRaw(src.left, src.top, src.width, src.height, dx, dy, color);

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

  /// A solid block (needs the white sheet as the image).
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
