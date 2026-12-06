import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

/// Sprite sheets from asset-art (`assets/images/*.png` + their JSON
/// atlases). Mirrored copies are rendered once at load, so drawing a
/// left-facing sprite needs no per-frame transform.
class Sheets {
  Sheets._({
    required this.ebba,
    required this.ebbaFlip,
    required this.tiles,
    required this.tilesFlip,
    required this.gauge,
    required this.hazards,
    required this.hazardsFlip,
    required this.font,
    required this.white,
    required this.frames,
    required this.glyphs,
    required this.ebbaAnims,
  });

  final ui.Image ebba;
  final ui.Image ebbaFlip;
  final ui.Image tiles;
  final ui.Image tilesFlip;
  final ui.Image gauge;
  final ui.Image hazards;
  final ui.Image hazardsFlip;
  final ui.Image font;

  /// A plain white block for bars and fills (tinted at draw time).
  final ui.Image white;

  /// "sheet/name" -> frame rects, e.g. "tiles/valve", "hazards/jet_h".
  final Map<String, List<ui.Rect>> frames;

  /// Character code -> glyph rect in [font].
  final Map<int, ui.Rect> glyphs;

  /// Ebba animation name -> (row, frames, fps).
  final Map<String, (int, int, double)> ebbaAnims;

  static const int ebbaW = 16;
  static const int ebbaH = 24;

  List<ui.Rect> f(String key) => frames[key]!;

  /// Mirrors a rect of [image] into its flipped copy.
  static ui.Rect flipRect(ui.Rect r, ui.Image image) =>
      ui.Rect.fromLTWH(image.width - r.right, r.top, r.width, r.height);

  static Future<Sheets> load(Images images, AssetBundle bundle) async {
    Future<Map<String, dynamic>> json(String name) async =>
        jsonDecode(await bundle.loadString('assets/images/$name.json'))
            as Map<String, dynamic>;

    final ebba = await images.load('ebba.png');
    final tiles = await images.load('tiles.png');
    final gauge = await images.load('gauge.png');
    final hazards = await images.load('hazards.png');
    final font = await images.load('font.png');

    final frames = <String, List<ui.Rect>>{};
    void framesOf(String sheet, Map<String, dynamic> j) {
      final fr = j['frames'] as Map<String, dynamic>;
      for (final e in fr.entries) {
        final list = e.value as List;
        frames['$sheet/${e.key}'] = [
          for (final r in list)
            ui.Rect.fromLTWH(
              ((r as List)[0] as num).toDouble(),
              (r[1] as num).toDouble(),
              (r[2] as num).toDouble(),
              (r[3] as num).toDouble(),
            ),
        ];
      }
    }

    framesOf('tiles', await json('tiles'));
    framesOf('hazards', await json('hazards'));
    framesOf('gauge', await json('gauge'));

    final ebbaJson = await json('ebba');
    final anims = <String, (int, int, double)>{};
    for (final e in (ebbaJson['animations'] as Map<String, dynamic>).entries) {
      final a = e.value as Map<String, dynamic>;
      anims[e.key] = (
        a['row'] as int,
        a['frames'] as int,
        (a['fps'] as num).toDouble(),
      );
      frames['ebba/${e.key}'] = [
        for (var i = 0; i < (a['frames'] as int); i++)
          ui.Rect.fromLTWH(
            i * ebbaW.toDouble(),
            (a['row'] as int) * ebbaH.toDouble(),
            ebbaW.toDouble(),
            ebbaH.toDouble(),
          ),
      ];
    }

    final fontJson = await json('font');
    final glyph = fontJson['glyph'] as List;
    final gw = (glyph[0] as num).toDouble();
    final gh = (glyph[1] as num).toDouble();
    final glyphs = <int, ui.Rect>{};
    for (final e in (fontJson['glyphs'] as Map<String, dynamic>).entries) {
      final p = e.value as List;
      glyphs[e.key.codeUnitAt(0)] = ui.Rect.fromLTWH(
        (p[0] as num).toDouble(),
        (p[1] as num).toDouble(),
        gw,
        gh,
      );
    }

    return Sheets._(
      ebba: ebba,
      ebbaFlip: await _mirror(ebba),
      tiles: tiles,
      tilesFlip: await _mirror(tiles),
      gauge: gauge,
      hazards: hazards,
      hazardsFlip: await _mirror(hazards),
      font: font,
      white: await _white(),
      frames: frames,
      glyphs: glyphs,
      ebbaAnims: anims,
    );
  }

  static Future<ui.Image> _mirror(ui.Image src) {
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    c.translate(src.width.toDouble(), 0);
    c.scale(-1, 1);
    c.drawImage(src, ui.Offset.zero, ui.Paint());
    final pic = rec.endRecording();
    return pic.toImage(src.width, src.height);
  }

  static const double whiteW = 320;
  static const double whiteH = 176;

  static Future<ui.Image> _white() {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawRect(
      const ui.Rect.fromLTWH(0, 0, whiteW, whiteH),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    return rec.endRecording().toImage(whiteW.toInt(), whiteH.toInt());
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
    if (count >= capacity) return;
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
    // Slots used last frame but not this one become empty rects.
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
