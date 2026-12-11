import 'dart:ui' show Color, Rect, TextAlign;

import '../edition/edition_code.dart';

/// A card face as drawing operations in millimetres (origin top left).
/// One description, two renderers: the Flutter painter (preview, PNG and the
/// on-screen monogram) and the PDF writer. Layouts are original to Host
/// Folio (U6): no ruled page, dog-ear, day grid, stamp, colour band, arch or
/// voice-bar strip.
enum CardFont { serif, serifSemi, serifItalic, sans, sansSemi }

sealed class CardOp {
  const CardOp();
}

/// Text in a box [w] wide starting at ([x], [y]) (top of the line box).
/// [size] is the em size in millimetres.
class TextOp extends CardOp {
  const TextOp({
    required this.x,
    required this.y,
    required this.w,
    required this.text,
    required this.font,
    required this.size,
    required this.color,
    this.align = TextAlign.center,
    this.tracking = 0,
    this.maxLines = 1,
  });

  final double x, y, w;
  final String text;
  final CardFont font;
  final double size;
  final Color color;
  final TextAlign align;

  /// Letter spacing in em.
  final double tracking;
  final int maxLines;
}

class LineOp extends CardOp {
  const LineOp(
    this.x1,
    this.y1,
    this.x2,
    this.y2, {
    required this.color,
    this.width = 0.25,
    this.dashed = false,
  });

  final double x1, y1, x2, y2;
  final Color color;
  final double width;
  final bool dashed;
}

class RectOp extends CardOp {
  const RectOp(this.rect, {required this.color, this.width = 0.25});

  final Rect rect;
  final Color color;
  final double width;
}

class CircleOp extends CardOp {
  const CircleOp(this.cx, this.cy, this.r, {required this.color});

  final double cx, cy, r;
  final Color color;
}

/// A bundled SVG (crest frame, seal, ornament) stretched into [rect].
class SvgOp extends CardOp {
  const SvgOp(this.asset, this.rect);

  final String asset;
  final Rect rect;
}

class CardFace {
  const CardFace(this.width, this.height, this.ops, {this.label = ''});

  final double width;
  final double height;
  final List<CardOp> ops;

  /// Screen-reader description of the face.
  final String label;
}

/// Font metrics needed to place text the same way in both renderers.
abstract final class CardMetrics {
  /// hhea ascent / em, the distance from line top to baseline.
  static const serifAscent = 0.924;
  static const sansAscent = 0.969;
  static const serifCapHeight = 0.625;

  /// Cormorant Garamond SemiBold capital advances per 1000 em.
  static const _caps = {
    'A': 711,
    'B': 582,
    'C': 683,
    'D': 700,
    'E': 547,
    'F': 518,
    'G': 725,
    'H': 762,
    'I': 339,
    'J': 333,
    'K': 653,
    'L': 541,
    'M': 850,
    'N': 732,
    'O': 766,
    'P': 549,
    'Q': 766,
    'R': 689,
    'S': 507,
    'T': 640,
    'U': 701,
    'V': 662,
    'W': 918,
    'X': 649,
    'Y': 616,
    'Z': 602,
  };

  static double capAdvance(String letter) => (_caps[letter] ?? 680) / 1000;

  /// Rough advance of mixed text in em, for wrapping estimates.
  static double textAdvance(String text, CardFont font) =>
      text.length *
      switch (font) {
        CardFont.sans || CardFont.sansSemi => 0.56,
        _ => 0.45,
      };
}

/// Monogram crest frames (assets/crests/crests.json): initials slot per
/// style in the 200 x 200 view box.
abstract final class Crests {
  static const viewBox = 200.0;
  static const slots = <String, (double, double, double, double)>{
    'ring': (100, 100, 104, 56),
    'lozenge': (100, 100, 84, 44),
    'octagon': (100, 100, 100, 54),
    'wreath': (100, 104, 96, 52),
    'cartouche': (100, 100, 128, 58),
    'quatrefoil': (100, 100, 92, 50),
    'hexagon': (100, 100, 104, 54),
    'sunburst': (100, 100, 92, 50),
    'scallop': (100, 100, 96, 52),
    'rule': (100, 100, 150, 62),
  };

  static List<String> get styles => slots.keys.toList();

  static String asset(String style) => 'assets/crests/$style.svg';
}

/// Monogram: crest frame plus initials fitted to its slot (crests.json rule:
/// 1-2 initials equal; 3 with the middle letter 1.0 and the outer 0.72;
/// letter gap 0.06 em; cap height fits the slot height, total width the
/// slot width).
List<CardOp> monogramOps(
  String initials,
  String style,
  Rect box, {
  Color ink = const Color(0xFF1B2340),
}) {
  final slot = Crests.slots[style] ?? Crests.slots['ring']!;
  final k = box.width / Crests.viewBox;
  final ops = <CardOp>[SvgOp(Crests.asset(style), box)];
  final letters = initials.toUpperCase().split('').take(3).toList();
  if (letters.isEmpty) return ops;
  final scales = letters.length == 3 ? [0.72, 1.0, 0.72] : [1.0, 1.0];
  const gap = 0.06;
  var widthEm = 0.0;
  for (var i = 0; i < letters.length; i++) {
    widthEm += CardMetrics.capAdvance(letters[i]) * scales[i];
  }
  widthEm += gap * (letters.length - 1);
  final (cx, cy, sw, sh) = slot;
  final size = [
    sh / CardMetrics.serifCapHeight,
    sw / widthEm,
  ].reduce((a, b) => a < b ? a : b);
  final baseline = cy + CardMetrics.serifCapHeight * size / 2;
  var x = cx - widthEm * size / 2;
  for (var i = 0; i < letters.length; i++) {
    final s = size * scales[i];
    final adv = CardMetrics.capAdvance(letters[i]) * s;
    final centre = x + adv / 2;
    ops.add(
      TextOp(
        x: box.left + (centre - adv * 1.5) * k,
        y: box.top + (baseline - CardMetrics.serifAscent * s) * k,
        w: adv * 3 * k,
        text: letters[i],
        font: CardFont.serifSemi,
        size: s * k,
        color: ink,
      ),
    );
    x += adv + gap * size;
  }
  return ops;
}

/// Seal artwork (assets/seals/seals.json) with its runtime number.
abstract final class Seals {
  static const viewBox = 240.0;

  static String asset(EditionType type) => switch (type) {
    EditionType.founding => 'assets/seals/founding.svg',
    EditionType.guest => 'assets/seals/guest.svg',
    EditionType.review => 'assets/seals/review.svg',
  };
}

List<CardOp> sealOps(EditionCode code, Rect box) {
  final k = box.width / Seals.viewBox;
  final ops = <CardOp>[SvgOp(Seals.asset(code.type), box)];
  final (
    String? text,
    double baseline,
    double size,
    Color colour,
  ) = switch (code.type) {
    EditionType.founding => (
      code.paddedNumber,
      138.0,
      46.0,
      const Color(0xFFF5F1EA),
    ),
    EditionType.guest => (
      'No. ${code.paddedNumber}',
      142.0,
      34.0,
      const Color(0xFF1B2340),
    ),
    EditionType.review => (null, 0.0, 0.0, const Color(0xFF1B2340)),
  };
  if (text != null) {
    ops.add(
      TextOp(
        x: box.left,
        y: box.top + (baseline - CardMetrics.serifAscent * size) * k,
        w: box.width,
        text: text,
        font: CardFont.serifSemi,
        size: size * k,
        color: colour,
      ),
    );
  }
  return ops;
}
