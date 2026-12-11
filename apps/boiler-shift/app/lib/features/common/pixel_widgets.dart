import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/bs_palette.dart';

/// The Shift 5x7 font atlas (assets/images/font.png + font.json), loaded
/// once for all [PixelText]s.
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
    final data = await bundle.load('assets/images/font.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return PixelFont._(frame.image, glyphs);
  }
}

/// Text in the Shift 5x7 pixel font at an integer [scale]. Until the font
/// atlas has loaded (and in widget tests) it shows the same text in the
/// system font, so the text is always there for screen readers and tests.
class PixelText extends StatefulWidget {
  const PixelText(
    this.text, {
    super.key,
    this.scale = 3,
    this.color = BsPalette.steamWhite,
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
    final w = widget.text.length * PixelFont.advance * s;
    final h = (PixelFont.height + 1) * s;
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: SizedBox(
        width: w,
        height: h,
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
      for (final rune in text.toUpperCase().codeUnits) {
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

/// One 16 x 16 glyph from asset-art's `assets/images/ui.png`, scaled up
/// without smoothing.
enum UiGlyph { right, left, up, down, jump, crank, starFull, starEmpty }

class UiGlyphIcon extends StatelessWidget {
  const UiGlyphIcon(this.glyph, {super.key, this.size = 32, this.color});

  final UiGlyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    const cells = 8;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxWidth: size * cells,
            minWidth: size * cells,
            maxHeight: size,
            minHeight: size,
            child: Transform.translate(
              offset: Offset(-glyph.index * size, 0),
              child: Image.asset(
                'assets/images/ui.png',
                width: size * cells,
                height: size,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
                color: color,
                colorBlendMode: color == null ? null : BlendMode.modulate,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of three stars.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.size = 32});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          UiGlyphIcon(
            i < stars ? UiGlyph.starFull : UiGlyph.starEmpty,
            size: size,
          ),
      ],
    ),
  );
}
