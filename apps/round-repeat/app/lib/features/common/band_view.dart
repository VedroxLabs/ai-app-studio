import 'package:material_ui/material_ui.dart';

import '../../engine/palette.dart';

Color swatch(int index) => Color(swatchArgb[index]);

/// Palette indexes → colours for one design.
List<Color> paletteColours(List<int> palette) => [
  for (final p in palette) swatch(p),
];

/// A small strip of a band's motif, repeated across [size].
class BandThumbnail extends StatelessWidget {
  const BandThumbnail({
    super.key,
    required this.width,
    required this.rows,
    required this.cells,
    required this.colours,
    this.size = const Size(64, 40),
  });

  final int width;
  final int rows;
  final List<int> cells;
  final List<Color> colours;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: CustomPaint(
        size: size,
        painter: _ThumbPainter(width, rows, cells, colours),
      ),
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.width, this.rows, this.cells, this.colours);

  final int width;
  final int rows;
  final List<int> cells;
  final List<Color> colours;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.height / rows;
    final paints = [for (final c in colours) Paint()..color = c];
    canvas.drawRect(Offset.zero & size, paints[0]);
    final cols = (size.width / cell).ceil();
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final c = cells[y * width + x % width];
        if (c == 0) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
          paints[c.clamp(0, paints.length - 1)],
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.cells != cells || old.colours != colours;
}

/// Wraps list children in side padding. Banners stay outside it, so a
/// 320 dp banner gets the full width of a 320 dp screen.
List<Widget> gutter(double side, List<Widget> children) => [
  for (final c in children)
    Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: c,
    ),
];
