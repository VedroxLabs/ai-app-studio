import 'dart:math';
import 'dart:ui' show Color, Rect;

import '../data/folio_controller.dart';
import 'card_layouts.dart';
import 'card_ops.dart';

/// A face placed on a printed page (millimetres).
class PlacedFace {
  const PlacedFace(
    this.face,
    this.x,
    this.y,
    this.scale, {
    this.rotated = false,
  });

  final CardFace face;
  final double x, y, scale;

  /// Drawn upside down (top half of a tent fold).
  final bool rotated;
}

class CardPage {
  const CardPage(this.width, this.height, this.faces, this.extra);

  final double width, height;
  final List<PlacedFace> faces;

  /// Page-level marks (tent fold lines).
  final List<CardOp> extra;
}

(double, double) paperMm(PaperSize p) => switch (p) {
  PaperSize.a4 => (210, 297),
  PaperSize.letter => (215.9, 279.4),
  PaperSize.a5 => (148, 210),
};

const _margin = 10.0;
const _gap = 6.0;
const _foldInk = Color(0xFF9EA3B5);

/// Lays [faces] out on pages of [paper]. Menus get one page each, scaled to
/// fit. Place cards print as tent folds (face twice, top copy rotated, dashed
/// fold line) and, like thank-you notes, are tiled.
List<CardPage> paginate(List<CardFace> faces, CardType type, PaperSize paper) {
  final (pw, ph) = paperMm(paper);
  if (faces.isEmpty) return const [];
  if (type == CardType.menu) {
    return [
      for (final f in faces)
        () {
          final s = min(
            (pw - 2 * _margin) / f.width,
            (ph - 2 * _margin) / f.height,
          );
          return CardPage(pw, ph, [
            PlacedFace(f, (pw - f.width * s) / 2, (ph - f.height * s) / 2, s),
          ], const []);
        }(),
    ];
  }
  final tent = type == CardType.place;
  final uw = faces.first.width;
  final uh = faces.first.height * (tent ? 2 : 1);
  var cols = ((pw - 2 * _margin + _gap) / (uw + _gap)).floor();
  var rows = ((ph - 2 * _margin + _gap) / (uh + _gap)).floor();
  var s = 1.0;
  if (cols < 1 || rows < 1) {
    s = min((pw - 2 * _margin) / uw, (ph - 2 * _margin) / uh);
    cols = 1;
    rows = 1;
  }
  final perPage = cols * rows;
  final pages = <CardPage>[];
  for (var start = 0; start < faces.length; start += perPage) {
    final placed = <PlacedFace>[];
    final extra = <CardOp>[];
    final chunk = faces.sublist(start, min(start + perPage, faces.length));
    final usedW = cols * uw * s + (cols - 1) * _gap;
    final usedH = rows * uh * s + (rows - 1) * _gap;
    final ox = (pw - usedW) / 2;
    final oy = (ph - usedH) / 2;
    for (var i = 0; i < chunk.length; i++) {
      final x = ox + (i % cols) * (uw * s + _gap);
      final y = oy + (i ~/ cols) * (uh * s + _gap);
      final f = chunk[i];
      if (tent) {
        final fh = f.height * s;
        placed.add(PlacedFace(f, x, y, s, rotated: true));
        placed.add(PlacedFace(f, x, y + fh, s));
        extra.add(
          LineOp(
            x,
            y + fh,
            x + f.width * s,
            y + fh,
            color: _foldInk,
            dashed: true,
          ),
        );
        extra.add(
          RectOp(_rect(x, y, f.width * s, fh * 2), color: _foldInk, width: 0.1),
        );
      } else {
        placed.add(PlacedFace(f, x, y, s));
        extra.add(
          RectOp(
            _rect(x, y, f.width * s, f.height * s),
            color: _foldInk,
            width: 0.1,
          ),
        );
      }
    }
    pages.add(CardPage(pw, ph, placed, extra));
  }
  return pages;
}

Rect _rect(double x, double y, double w, double h) => Rect.fromLTWH(x, y, w, h);
