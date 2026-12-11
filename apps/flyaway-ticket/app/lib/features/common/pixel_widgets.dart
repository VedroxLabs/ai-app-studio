import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/ft_palette.dart';

/// An image atlas (png + json "frames"), decoded once and shared.
class Atlas {
  Atlas._(this.image, this.frames);

  final ui.Image image;
  final Map<String, Rect> frames;

  static final Map<String, Future<Atlas>> _cache = {};

  /// [name] is the file stem under assets/images (ui, ticket, font).
  static Future<Atlas> load(String name, [AssetBundle? bundle]) =>
      _cache[name] ??= _load(name, bundle ?? rootBundle);

  static Future<Atlas> _load(String name, AssetBundle bundle) async {
    final j = jsonDecode(
      await bundle.loadString('assets/images/$name.json'),
    ) as Map<String, dynamic>;
    final frames = <String, Rect>{};
    final src = (j['frames'] ?? j['glyphs']) as Map<String, dynamic>;
    for (final e in src.entries) {
      final r = e.value as List;
      frames[e.key] = Rect.fromLTWH(
        (r[0] as num).toDouble(),
        (r[1] as num).toDouble(),
        (r[2] as num).toDouble(),
        (r[3] as num).toDouble(),
      );
    }
    return Atlas._(await decode(bundle, 'assets/images/$name.png'), frames);
  }

  static Future<ui.Image> decode(AssetBundle bundle, String path) async {
    final data = await bundle.load(path);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }
}

/// Loads [future] once and rebuilds when it is in; [fallback] until then
/// (and in widget tests, where images never decode).
class _Loaded<T> extends StatefulWidget {
  const _Loaded({required this.future, required this.builder, this.fallback});

  final Future<T> future;
  final Widget Function(T value) builder;
  final Widget? fallback;

  @override
  State<_Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<_Loaded<T>> {
  T? _value;

  @override
  void initState() {
    super.initState();
    unawaited(
      widget.future.then((v) {
        if (mounted) setState(() => _value = v);
      }, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = _value;
    if (v == null) return widget.fallback ?? const SizedBox.shrink();
    return widget.builder(v);
  }
}

/// Text in the Ticket 5x7 pixel font at an integer [scale]. Until the font
/// atlas has loaded (and in widget tests) it shows the same text in the
/// system font, so the text is always there for screen readers and tests.
class PixelText extends StatelessWidget {
  const PixelText(
    this.text, {
    super.key,
    this.scale = 3,
    this.color = FtPalette.lampCream,
    this.shadow,
  });

  final String text;
  final double scale;
  final Color color;
  final Color? shadow;

  @override
  Widget build(BuildContext context) {
    final fallback = Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: 7 * scale,
        fontWeight: FontWeight.bold,
        letterSpacing: scale,
      ),
    );
    return _Loaded<Atlas>(
      future: Atlas.load('font'),
      fallback: fallback,
      builder: (font) {
        final upper = text.toUpperCase();
        return Semantics(
          label: text,
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: upper.length * 6 * scale,
              height: 8 * scale,
              child: CustomPaint(
                painter: _PixelTextPainter(font, upper, scale, color, shadow),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PixelTextPainter extends CustomPainter {
  _PixelTextPainter(this.font, this.text, this.scale, this.color, this.shadow);

  final Atlas font;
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
      for (final ch in text.characters) {
        final g = font.frames[ch];
        if (g != null && ch != ' ') {
          canvas.drawImageRect(
            font.image,
            g,
            Rect.fromLTWH(x, dy, g.width, g.height),
            paint,
          );
        }
        x += 6;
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

/// One frame of an atlas, scaled up without smoothing.
class AtlasSprite extends StatelessWidget {
  const AtlasSprite(
    this.atlas,
    this.frame, {
    super.key,
    this.scale = 2,
    this.fallback,
    this.overlay,
  });

  final String atlas;
  final String frame;
  final double scale;
  final Widget? fallback;

  /// Optional full image drawn over the frame at the same origin (the
  /// ticket card's separate text layer).
  final String? overlay;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: _Loaded<(Atlas, ui.Image?)>(
        future: _both(),
        fallback: fallback,
        builder: (v) {
          final r = v.$1.frames[frame];
          if (r == null) return fallback ?? const SizedBox.shrink();
          return SizedBox(
            width: r.width * scale,
            height: r.height * scale,
            child: CustomPaint(painter: _SpritePainter(v.$1.image, r, v.$2)),
          );
        },
      ),
    );
  }

  static final Map<String, Future<ui.Image>> _overlays = {};

  Future<(Atlas, ui.Image?)> _both() async {
    final a = await Atlas.load(atlas);
    final o = overlay;
    if (o == null) return (a, null);
    final img = await (_overlays[o] ??= Atlas.decode(rootBundle, o));
    return (a, img);
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.image, this.src, this.overlay);

  final ui.Image image;
  final Rect src;
  final ui.Image? overlay;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.none;
    canvas.drawImageRect(image, src, Offset.zero & size, paint);
    final o = overlay;
    if (o != null) {
      canvas.drawImageRect(
        o,
        Rect.fromLTWH(0, 0, o.width.toDouble(), o.height.toDouble()),
        Offset.zero & size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.image != image || old.src != src || old.overlay != overlay;
}

/// The pink-and-cream ticket card with its separate band-name text layer
/// (assets/images/ticket_card_text.png, generated from kTicketBand).
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, this.scale = 3});

  final double scale;

  @override
  Widget build(BuildContext context) => AtlasSprite(
    'ticket',
    'card',
    scale: scale,
    overlay: 'assets/images/ticket_card_text.png',
    fallback: SizedBox(width: 64 * scale, height: 28 * scale),
  );
}

/// A row of three stars from ui.png.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.scale = 3});

  final int stars;
  final double scale;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: scale),
            child: AtlasSprite(
              'ui',
              i < stars ? 'star_full' : 'star_empty',
              scale: scale,
              fallback: Icon(
                i < stars ? Icons.star : Icons.star_border,
                size: 12 * scale,
                color: FtPalette.ticketPink,
              ),
            ),
          ),
      ],
    ),
  );
}
