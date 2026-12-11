import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/engine/melody.dart';
import '../../theme/ch_palette.dart';

Future<ui.Image> _decode(AssetBundle bundle, String path) async {
  final data = await bundle.load(path);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}

/// The Harp 5x7 font atlas, loaded once for all [PixelText]s.
class PixelFont {
  PixelFont._(this.image, this.glyphs);

  final ui.Image image;
  final Map<int, Rect> glyphs;

  static const double advance = 6;
  static const double height = 7;

  static Future<PixelFont>? _loading;

  static Future<PixelFont> load([AssetBundle? bundle]) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<PixelFont> _load(AssetBundle bundle) async {
    final j = jsonDecode(
      await bundle.loadString('assets/images/font.json'),
    ) as Map<String, dynamic>;
    final glyphs = <int, Rect>{};
    for (final e in (j['glyphs'] as Map<String, dynamic>).entries) {
      final p = e.value as List;
      glyphs[e.key.codeUnitAt(0)] = Rect.fromLTWH(
        (p[0] as num).toDouble(),
        (p[1] as num).toDouble(),
        5,
        7,
      );
    }
    return PixelFont._(await _decode(bundle, 'assets/images/font.png'), glyphs);
  }
}

/// Text in the Harp 5x7 pixel font at an integer [scale]. Until the atlas
/// has loaded (and in widget tests) it shows the same text in the system
/// font, so the text is always there for screen readers and tests.
class PixelText extends StatefulWidget {
  const PixelText(
    this.text, {
    super.key,
    this.scale = 3,
    this.color = ChPalette.lampWhite,
    this.shadow,
  });

  final String text;
  final double scale;
  final Color color;
  final Color? shadow;

  @override
  State<PixelText> createState() => _PixelTextState();
}

class _PixelTextState extends State<PixelText> {
  PixelFont? _font;

  @override
  void initState() {
    super.initState();
    unawaited(
      PixelFont.load().then((f) {
        if (mounted) setState(() => _font = f);
      }, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final font = _font;
    final s = widget.scale;
    if (font == null) {
      return Text(
        widget.text,
        style: TextStyle(
          color: widget.color,
          fontSize: PixelFont.height * s,
          fontWeight: FontWeight.bold,
          letterSpacing: s,
        ),
      );
    }
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: SizedBox(
        width: widget.text.length * PixelFont.advance * s,
        height: (PixelFont.height + 1) * s,
        child: CustomPaint(
          painter: _PixelTextPainter(
            font,
            widget.text,
            s,
            widget.color,
            widget.shadow,
          ),
        ),
      ),
    );
  }
}

class _PixelTextPainter extends CustomPainter {
  _PixelTextPainter(this.font, this.text, this.scale, this.color, this.shadow);

  final PixelFont font;
  final String text;
  final double scale;
  final Color color;
  final Color? shadow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale, scale);
    void draw(Color c, double dx, double dy) {
      final paint = Paint()
        ..filterQuality = FilterQuality.none
        ..colorFilter = ColorFilter.mode(c, BlendMode.modulate);
      var x = dx;
      for (final rune in text.toUpperCase().runes) {
        final g = font.glyphs[rune];
        if (g != null && rune != 0x20) {
          canvas.drawImageRect(
            font.image,
            g,
            Rect.fromLTWH(x, dy, g.width, g.height),
            paint,
          );
        }
        x += PixelFont.advance;
      }
    }

    final sh = shadow;
    if (sh != null) draw(sh, 1, 1);
    draw(color, 0, 0);
  }

  @override
  bool shouldRepaint(_PixelTextPainter old) =>
      old.text != text || old.color != color || old.font != font;
}

/// The UI atlas (assets/images/ui.png + ui.json), loaded once.
class UiAtlas {
  UiAtlas._(this.image, this.frames);

  final ui.Image image;
  final Map<String, Rect> frames;

  static Future<UiAtlas>? _loading;

  static Future<UiAtlas> load([AssetBundle? bundle]) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<UiAtlas> _load(AssetBundle bundle) async {
    final j = jsonDecode(
      await bundle.loadString('assets/images/ui.json'),
    ) as Map<String, dynamic>;
    final frames = <String, Rect>{};
    for (final e in (j['frames'] as Map<String, dynamic>).entries) {
      final r = e.value as List;
      frames[e.key] = Rect.fromLTWH(
        (r[0] as num).toDouble(),
        (r[1] as num).toDouble(),
        (r[2] as num).toDouble(),
        (r[3] as num).toDouble(),
      );
    }
    return UiAtlas._(await _decode(bundle, 'assets/images/ui.png'), frames);
  }
}

/// One named sprite from the UI atlas at an integer [scale]. Empty space of
/// the same size until the atlas loads.
class UiSprite extends StatefulWidget {
  const UiSprite(
    this.name, {
    super.key,
    this.scale = 3,
    this.width,
    this.height,
  });

  final String name;
  final double scale;

  /// Size in atlas pixels (needed before the atlas loads).
  final double? width;
  final double? height;

  @override
  State<UiSprite> createState() => _UiSpriteState();
}

class _UiSpriteState extends State<UiSprite> {
  UiAtlas? _atlas;

  @override
  void initState() {
    super.initState();
    unawaited(
      UiAtlas.load().then((a) {
        if (mounted) setState(() => _atlas = a);
      }, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _atlas?.frames[widget.name];
    final w = (r?.width ?? widget.width ?? 16) * widget.scale;
    final h = (r?.height ?? widget.height ?? 16) * widget.scale;
    final a = _atlas;
    return ExcludeSemantics(
      child: SizedBox(
        width: w,
        height: h,
        child: a == null || r == null
            ? null
            : CustomPaint(painter: _SpritePainter(a.image, r)),
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.image, this.src);
  final ui.Image image;
  final Rect src;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      src,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(_SpritePainter old) => old.src != src;
}

/// A row of three stars from the UI atlas.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.scale = 2});

  final int stars;
  final double scale;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          UiSprite(
            i < stars ? 'star_full' : 'star_empty',
            scale: scale,
            width: 14,
            height: 12,
          ),
      ],
    ),
  );
}

/// The 16-bar pixel score of a melody: notes on a five-line staff, clean
/// notes in lime with a chord dot, rests for falls. [highlight] marks the
/// note sounding during replay.
class MelodyScore extends StatelessWidget {
  const MelodyScore({
    super.key,
    required this.melody,
    this.highlight = -1,
    this.height = 96,
  });

  final Melody melody;
  final int highlight;
  final double height;

  static const int bars = 16;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${melody.noteCount} note melody',
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _ScorePainter(melody, highlight)),
    ),
  );
}

class _ScorePainter extends CustomPainter {
  _ScorePainter(this.melody, this.highlight);

  final Melody melody;
  final int highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final px = (size.height / 24).floorToDouble().clamp(1.0, 8.0);
    final line = Paint()..color = ChPalette.fogBlue;
    final bar = Paint()..color = ChPalette.duskGrey;
    final top = (size.height - 16 * px) / 2;
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, top + (2 + i * 3) * px, size.width, px),
        line,
      );
    }
    final barW = size.width / MelodyScore.bars;
    for (var b = 0; b <= MelodyScore.bars; b++) {
      canvas.drawRect(
        Rect.fromLTWH(
          (b * barW).floorToDouble().clamp(0, size.width - px),
          top + 2 * px,
          px,
          13 * px,
        ),
        bar,
      );
    }
    final notes = melody.notes;
    if (notes.isEmpty) return;
    final times = melody.playTimes(lead: 0);
    final beats = MelodyScore.bars * 4;
    final total = (times.last / melody.mode.beatSeconds + 1).clamp(
      8.0,
      double.infinity,
    );
    final k = beats / (total > beats ? total : beats.toDouble());
    final n = melody.mode.noteCount;
    for (var i = 0; i < notes.length; i++) {
      final e = notes[i];
      final x =
          (times[i] / melody.mode.beatSeconds) * k * (barW / 4) + barW / 8;
      final hl = i == highlight;
      if (e.rest) {
        canvas.drawRect(
          Rect.fromLTWH(x, top + 7 * px, 2 * px, 3 * px),
          Paint()..color = hl ? ChPalette.lampWhite : ChPalette.greyLight,
        );
        continue;
      }
      final y = top + (14 - e.degree * 13 / (n - 1)) * px;
      final paint = Paint()
        ..color = hl
            ? ChPalette.lampWhite
            : (e.clean ? ChPalette.harnessLime : ChPalette.cableSilver);
      canvas.drawRect(Rect.fromLTWH(x, y - px, 3 * px, 2 * px), paint);
      if (e.clean) {
        canvas.drawRect(
          Rect.fromLTWH(x + px, y - 3 * px, px, px),
          Paint()..color = ChPalette.harnessLime,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.highlight != highlight || old.melody != melody;
}
