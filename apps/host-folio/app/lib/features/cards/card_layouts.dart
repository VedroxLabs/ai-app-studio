import 'dart:math';
import 'dart:ui' show Color, Rect, TextAlign;

import '../../app/strings.dart';
import '../data/models.dart';
import '../edition/edition_code.dart';
import 'card_ops.dart';

enum CardType { menu, place, thanks }

/// Layout catalogue (mirrors assets/cards/layouts.json; a test keeps them in
/// sync). Face sizes in millimetres.
class CardLayout {
  const CardLayout(
    this.id,
    this.type,
    this.width,
    this.height, {
    this.foundingOnly = false,
  });

  final String id;
  final CardType type;
  final double width;
  final double height;
  final bool foundingOnly;
}

const cardLayouts = <CardLayout>[
  CardLayout('menu-salon', CardType.menu, 148, 210),
  CardLayout('menu-margin', CardType.menu, 148, 210),
  CardLayout('place-tent', CardType.place, 90, 55),
  CardLayout('place-corner', CardType.place, 90, 55),
  CardLayout('thanks-note', CardType.thanks, 148, 105),
  CardLayout('thanks-fold', CardType.thanks, 105, 148),
  CardLayout('founding-menu', CardType.menu, 148, 210, foundingOnly: true),
  CardLayout('founding-place', CardType.place, 90, 55, foundingOnly: true),
];

CardLayout layoutById(String id) => cardLayouts.firstWhere((l) => l.id == id);

/// Layouts offered for [type]. Founding-only layouts need a verified code.
List<CardLayout> layoutsFor(CardType type, {required bool hasCode}) => [
  for (final l in cardLayouts)
    if (l.type == type && (!l.foundingOnly || hasCode)) l,
];

/// Everything a card face shows.
class CardContent {
  const CardContent({
    required this.initials,
    required this.crest,
    required this.date,
    required this.occasion,
    required this.menu,
    this.guestName,
    this.thanksNote = '',
    this.seal,
  });

  final String initials;
  final String crest;
  final Day date;
  final String occasion;

  /// Courses that have dishes: (course name, dish names).
  final List<(String, List<String>)> menu;
  final String? guestName;
  final String thanksNote;

  /// The owner's verified code, when the seal is shown.
  final EditionCode? seal;
}

const _paper = Color(0xFFFCFAF6);
const _ink = Color(0xFF1B2340);
const _muted = Color(0xFF555B70);
const _hair = Color(0xFF9EA3B5);
const _gold = Color(0xFFB08D57);

/// Points to millimetres.
double pt(double points) => points * 25.4 / 72;

Color get cardPaper => _paper;

String _occasion(CardContent c) =>
    c.occasion.trim().isEmpty ? Strings.untitledDinner : c.occasion.trim();

/// Builds a face for [layout] and [content].
CardFace buildFace(CardLayout layout, CardContent c) {
  final ops = switch (layout.id) {
    'menu-salon' => _menuSalon(layout, c),
    'menu-margin' => _menuMargin(layout, c),
    'place-tent' => _placeTent(layout, c),
    'place-corner' => _placeCorner(layout, c),
    'thanks-note' => _thanksNote(layout, c),
    'thanks-fold' => _thanksFold(layout, c),
    'founding-menu' => _foundingMenu(layout, c),
    'founding-place' => _foundingPlace(layout, c),
    _ => throw ArgumentError('unknown layout ${layout.id}'),
  };
  final label = switch (layout.type) {
    CardType.menu => '${Strings.typeMenu}: ${_occasion(c)}',
    CardType.place => '${Strings.typePlace}: ${c.guestName ?? ''}',
    CardType.thanks => '${Strings.typeThanks}: ${c.guestName ?? ''}',
  };
  return CardFace(layout.width, layout.height, ops, label: label);
}

int _lines(String text, CardFont font, double size, double width) =>
    max(1, (CardMetrics.textAdvance(text, font) * size / width).ceil());

/// Centred course list from [top] to [bottom]; shrinks to fit.
List<CardOp> _centredMenu(
  CardContent c,
  double left,
  double width,
  double top,
  double bottom, {
  bool diamonds = true,
}) {
  var k = 1.0;
  double height(double k) {
    var h = 0.0;
    for (final (_, dishes) in c.menu) {
      h += pt(7) * k * 1.6 + pt(2) * k;
      for (final d in dishes) {
        h +=
            _lines(d, CardFont.serif, pt(12.5) * k, width) *
            pt(12.5) *
            k *
            1.25;
      }
      h += diamonds ? pt(14) * k : pt(10) * k;
    }
    return h;
  }

  while (k > 0.45 && height(k) > bottom - top) {
    k -= 0.05;
  }
  final ops = <CardOp>[];
  var y = top + max(0.0, (bottom - top - height(k)) / 2);
  for (var i = 0; i < c.menu.length; i++) {
    final (course, dishes) = c.menu[i];
    ops.add(
      TextOp(
        x: left,
        y: y,
        w: width,
        text: course.toUpperCase(),
        font: CardFont.sansSemi,
        size: pt(7) * k,
        color: _muted,
        tracking: 0.22,
      ),
    );
    y += pt(7) * k * 1.6 + pt(2) * k;
    for (final d in dishes) {
      final lines = _lines(d, CardFont.serif, pt(12.5) * k, width);
      ops.add(
        TextOp(
          x: left,
          y: y,
          w: width,
          text: d,
          font: CardFont.serif,
          size: pt(12.5) * k,
          color: _ink,
          maxLines: 3,
        ),
      );
      y += lines * pt(12.5) * k * 1.25;
    }
    if (i < c.menu.length - 1) {
      if (diamonds) {
        final s = pt(6) * k;
        ops.add(
          SvgOp(
            'assets/cards/ornaments/diamond.svg',
            Rect.fromLTWH(left + width / 2 - s / 2, y + pt(4) * k, s, s),
          ),
        );
        y += pt(14) * k;
      } else {
        y += pt(10) * k;
      }
    }
  }
  return ops;
}

List<CardOp> _smallSeal(CardContent c, Rect box) =>
    c.seal == null ? const [] : sealOps(c.seal!, box);

// Menu: Salon -----------------------------------------------------------------

List<CardOp> _menuSalon(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  return [
    RectOp(Rect.fromLTWH(8, 8, w - 16, h - 16), color: _ink, width: 0.35),
    RectOp(Rect.fromLTWH(10, 10, w - 20, h - 20), color: _hair, width: 0.2),
    ...monogramOps(c.initials, 'ring', Rect.fromLTWH(w / 2 - 15, 18, 30, 30)),
    TextOp(
      x: 16,
      y: 54,
      w: w - 32,
      text: _occasion(c),
      font: CardFont.serifItalic,
      size: pt(20),
      color: _ink,
      maxLines: 2,
    ),
    TextOp(
      x: 16,
      y: 66,
      w: w - 32,
      text: Strings.dateCard(c.date).toUpperCase(),
      font: CardFont.sans,
      size: pt(7),
      color: _muted,
      tracking: 0.25,
    ),
    LineOp(w / 2 - 10, 74, w / 2 + 10, 74, color: _hair),
    ..._centredMenu(c, 18, w - 36, 80, c.seal == null ? h - 18 : h - 38),
    ..._smallSeal(c, Rect.fromLTWH(w / 2 - 9, h - 34, 18, 18)),
  ];
}

// Menu: Margin ----------------------------------------------------------------

List<CardOp> _menuMargin(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  final ops = <CardOp>[
    ...monogramOps(c.initials, 'lozenge', const Rect.fromLTWH(14, 14, 24, 24)),
    TextOp(
      x: 42,
      y: 16,
      w: w - 56,
      text: _occasion(c),
      font: CardFont.serifItalic,
      size: pt(18),
      color: _ink,
      align: TextAlign.left,
    ),
    TextOp(
      x: 42,
      y: 28,
      w: w - 56,
      text: Strings.dateCard(c.date).toUpperCase(),
      font: CardFont.sans,
      size: pt(6.5),
      color: _muted,
      align: TextAlign.left,
      tracking: 0.22,
    ),
    LineOp(14, 44, w - 14, 44, color: _ink, width: 0.35),
    LineOp(14, h - 16, w - 14, h - 16, color: _ink, width: 0.35),
    LineOp(50, 52, 50, h - 24, color: _hair, width: 0.2),
  ];
  // Margin column with course labels; dishes to the right of the gutter.
  const top = 54.0;
  final bottom = c.seal == null ? h - 24 : h - 40;
  var k = 1.0;
  double height(double k) {
    var y = 0.0;
    for (final (_, dishes) in c.menu) {
      for (final d in dishes) {
        y += _lines(d, CardFont.serif, pt(12) * k, w - 70) * pt(12) * k * 1.3;
      }
      y += pt(11) * k;
    }
    return y;
  }

  while (k > 0.45 && height(k) > bottom - top) {
    k -= 0.05;
  }
  var y = top;
  for (final (course, dishes) in c.menu) {
    ops.add(
      TextOp(
        x: 14,
        y: y + pt(2.5) * k,
        w: 32,
        text: course.toUpperCase(),
        font: CardFont.sansSemi,
        size: pt(6.5) * k,
        color: _muted,
        align: TextAlign.right,
        tracking: 0.18,
        maxLines: 2,
      ),
    );
    for (final d in dishes) {
      ops.add(
        TextOp(
          x: 54,
          y: y,
          w: w - 68,
          text: d,
          font: CardFont.serif,
          size: pt(12) * k,
          color: _ink,
          align: TextAlign.left,
          maxLines: 3,
        ),
      );
      y += _lines(d, CardFont.serif, pt(12) * k, w - 70) * pt(12) * k * 1.3;
    }
    y += pt(11) * k;
  }
  ops.addAll(_smallSeal(c, Rect.fromLTWH(w - 30, h - 38, 16, 16)));
  return ops;
}

// Place cards -----------------------------------------------------------------

List<CardOp> _placeTent(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  return [
    RectOp(Rect.fromLTWH(4, 4, w - 8, h - 8), color: _ink, width: 0.25),
    ...monogramOps(c.initials, 'octagon', Rect.fromLTWH(w / 2 - 7, 7, 14, 14)),
    TextOp(
      x: 8,
      y: 24,
      w: w - 16,
      text: c.guestName ?? '',
      font: CardFont.serifSemi,
      size: pt(22),
      color: _ink,
    ),
    LineOp(w / 2 - 8, 40, w / 2 + 8, 40, color: _hair, width: 0.3),
    ..._smallSeal(c, Rect.fromLTWH(w - 17, h - 17, 10, 10)),
  ];
}

List<CardOp> _corner(double x, double y, double dx, double dy) => [
  LineOp(x, y, x + dx, y, color: _ink, width: 0.35),
  LineOp(x, y, x, y + dy, color: _ink, width: 0.35),
];

List<CardOp> _placeCorner(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  return [
    ..._corner(5, 5, 8, 8),
    ..._corner(w - 5, 5, -8, 8),
    ..._corner(5, h - 5, 8, -8),
    ..._corner(w - 5, h - 5, -8, -8),
    ...monogramOps(c.initials, 'cartouche', Rect.fromLTWH(w - 26, 8, 16, 16)),
    TextOp(
      x: 10,
      y: 27,
      w: w - 20,
      text: c.guestName ?? '',
      font: CardFont.serifItalic,
      size: pt(22),
      color: _ink,
      align: TextAlign.left,
    ),
    TextOp(
      x: 10,
      y: 42,
      w: w - 20,
      text: Strings.dateCard(c.date).toUpperCase(),
      font: CardFont.sans,
      size: pt(5.5),
      color: _muted,
      align: TextAlign.left,
      tracking: 0.25,
    ),
    ..._smallSeal(c, const Rect.fromLTWH(10, 8, 10, 10)),
  ];
}

// Thank-you -------------------------------------------------------------------

String _thanksBody(CardContent c) {
  final note = c.thanksNote.trim().isEmpty
      ? Strings.thanksDefault
      : c.thanksNote.trim();
  final name = c.guestName?.trim() ?? '';
  return name.isEmpty ? note : '$name, $note';
}

List<CardOp> _thanksNote(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  return [
    ...monogramOps(
      c.initials,
      'quatrefoil',
      const Rect.fromLTWH(10, 10, 22, 22),
    ),
    TextOp(
      x: 38,
      y: 11,
      w: w - 48,
      text: Strings.thankYou,
      font: CardFont.serifItalic,
      size: pt(26),
      color: _ink,
      align: TextAlign.left,
    ),
    TextOp(
      x: 38,
      y: 25,
      w: w - 48,
      text: '${_occasion(c)} · ${Strings.dateCard(c.date)}'.toUpperCase(),
      font: CardFont.sans,
      size: pt(6),
      color: _muted,
      align: TextAlign.left,
      tracking: 0.2,
    ),
    LineOp(10, 37, w - 10, 37, color: _hair, width: 0.25),
    TextOp(
      x: 10,
      y: 43,
      w: w - 20,
      text: _thanksBody(c),
      font: CardFont.serif,
      size: pt(12.5),
      color: _ink,
      align: TextAlign.left,
      maxLines: 5,
    ),
    TextOp(
      x: 10,
      y: h - 20,
      w: w - 20,
      text: c.initials,
      font: CardFont.serifItalic,
      size: pt(16),
      color: _ink,
      align: TextAlign.right,
    ),
    ..._smallSeal(c, Rect.fromLTWH(10, h - 24, 14, 14)),
  ];
}

List<CardOp> _thanksFold(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  final name = c.guestName?.trim() ?? '';
  return [
    ...monogramOps(
      c.initials,
      'sunburst',
      Rect.fromLTWH(w / 2 - 26, 20, 52, 52),
    ),
    TextOp(
      x: 8,
      y: 80,
      w: w - 16,
      text: Strings.withThanks,
      font: CardFont.serifItalic,
      size: pt(24),
      color: _ink,
    ),
    SvgOp(
      'assets/cards/ornaments/diamond.svg',
      Rect.fromLTWH(w / 2 - 2, 95, 4, 4),
    ),
    TextOp(
      x: 8,
      y: 103,
      w: w - 16,
      text: Strings.dateRoman(c.date),
      font: CardFont.sans,
      size: pt(6.5),
      color: _muted,
      tracking: 0.3,
    ),
    if (name.isNotEmpty)
      TextOp(
        x: 8,
        y: 112,
        w: w - 16,
        text: name,
        font: CardFont.serifItalic,
        size: pt(12),
        color: _ink,
      ),
    ..._smallSeal(c, Rect.fromLTWH(w / 2 - 7, h - 24, 14, 14)),
  ];
}

// Founding-only -----------------------------------------------------------------

List<CardOp> _beadBorder(Rect r, double step, double radius) {
  final ops = <CardOp>[];
  final nx = (r.width / step).round();
  final ny = (r.height / step).round();
  for (var i = 0; i <= nx; i++) {
    final x = r.left + r.width * i / nx;
    ops.add(CircleOp(x, r.top, radius, color: _gold));
    ops.add(CircleOp(x, r.bottom, radius, color: _gold));
  }
  for (var i = 1; i < ny; i++) {
    final y = r.top + r.height * i / ny;
    ops.add(CircleOp(r.left, y, radius, color: _gold));
    ops.add(CircleOp(r.right, y, radius, color: _gold));
  }
  return ops;
}

List<CardOp> _foundingMenu(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  return [
    ..._beadBorder(Rect.fromLTWH(6, 6, w - 12, h - 12), 3, 0.55),
    RectOp(Rect.fromLTWH(9, 9, w - 18, h - 18), color: _ink, width: 0.3),
    RectOp(Rect.fromLTWH(10.5, 10.5, w - 21, h - 21), color: _ink, width: 0.15),
    ...monogramOps(
      c.initials,
      'scallop',
      Rect.fromLTWH(w / 2 - 15, 17, 30, 30),
    ),
    TextOp(
      x: 16,
      y: 52,
      w: w - 32,
      text: _occasion(c),
      font: CardFont.serifItalic,
      size: pt(20),
      color: _ink,
      maxLines: 2,
    ),
    TextOp(
      x: 16,
      y: 64,
      w: w - 32,
      text: Strings.dateCard(c.date).toUpperCase(),
      font: CardFont.sans,
      size: pt(7),
      color: _muted,
      tracking: 0.25,
    ),
    ..._centredMenu(c, 18, w - 36, 74, h - 50, diamonds: false),
    ..._smallSeal(c, Rect.fromLTWH(w / 2 - 14, h - 46, 28, 28)),
  ];
}

List<CardOp> _foundingPlace(CardLayout l, CardContent c) {
  final w = l.width, h = l.height;
  const d = 4.0;
  return [
    RectOp(Rect.fromLTWH(3.5, 3.5, w - 7, h - 7), color: _gold, width: 0.5),
    for (final (x, y) in [
      (3.5, 3.5),
      (w - 3.5, 3.5),
      (3.5, h - 3.5),
      (w - 3.5, h - 3.5),
    ])
      SvgOp(
        'assets/cards/ornaments/corner-diamond-gold.svg',
        Rect.fromLTWH(x - d / 2, y - d / 2, d, d),
      ),
    ..._smallSeal(c, Rect.fromLTWH(8, h / 2 - 11, 22, 22)),
    LineOp(35, 12, 35, h - 12, color: _hair, width: 0.25),
    TextOp(
      x: 38,
      y: 17,
      w: w - 46,
      text: c.guestName ?? '',
      font: CardFont.serifSemi,
      size: pt(19),
      color: _ink,
    ),
    ...monogramOps(
      c.initials,
      'rule',
      Rect.fromLTWH(38 + (w - 46) / 2 - 9, 31, 18, 18),
    ),
  ];
}
