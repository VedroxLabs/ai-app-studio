import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/stitch_palette.dart';

Path _vStitch() => Path()
  ..moveTo(0.47, 0.93)
  ..quadraticBezierTo(0.04, 0.62, 0.10, 0.08)
  ..quadraticBezierTo(0.44, 0.30, 0.47, 0.93)
  ..close()
  ..moveTo(0.53, 0.93)
  ..quadraticBezierTo(0.96, 0.62, 0.90, 0.08)
  ..quadraticBezierTo(0.56, 0.30, 0.53, 0.93)
  ..close();

/// A static band of knitted V-stitches (menu decoration).
class KnitBand extends StatelessWidget {
  const KnitBand({super.key, required this.rows, required this.palette});

  /// `#` contrast, anything else main. Repeats sideways to fill the width.
  final List<String> rows;
  final StitchPalette palette;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const cell = 18.0;
        return ExcludeSemantics(
          child: CustomPaint(
            size: Size(constraints.maxWidth, cell * rows.length),
            painter: _BandPainter(rows, palette, cell),
          ),
        );
      },
    );
  }
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.rows, this.palette, this.cell);

  final List<String> rows;
  final StitchPalette palette;
  final double cell;
  final Path _v = _vStitch();

  @override
  void paint(Canvas canvas, Size size) {
    final main = Paint()..color = palette.main;
    final mainShade = Paint()..color = palette.mainShade;
    final contrast = Paint()..color = palette.contrast;
    final contrastShade = Paint()..color = palette.contrastShade;
    final marker = Paint()..color = palette.marker;
    final cols = (size.width / cell).floor();
    final ox = (size.width - cols * cell) / 2;
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      for (var c = 0; c < cols; c++) {
        final dark = row[c % row.length] == '#';
        canvas.save();
        canvas.translate(ox + c * cell, r * cell);
        canvas.scale(cell);
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 1, 1),
          dark ? contrast : main,
        );
        canvas.drawPath(_v, dark ? contrastShade : mainShade);
        if (dark && palette.markContrast) {
          canvas.drawCircle(const Offset(0.5, 0.5), 0.12, marker);
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.palette != palette || old.rows != rows;
}

/// The animated example row in a tutorial overlay: pinned stitches first,
/// then the rest fill in one by one, and the clue chip turns green.
class DemoRow extends StatefulWidget {
  const DemoRow({super.key, required this.tutorial, required this.palette});

  final Tutorial tutorial;
  final StitchPalette palette;

  @override
  State<DemoRow> createState() => _DemoRowState();
}

class _DemoRowState extends State<DemoRow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.tutorial.demo.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth / (n + 2.6)).clamp(16.0, 40.0);
        return ExcludeSemantics(
          child: CustomPaint(
            size: Size(
              cell * (n + 2.6),
              cell * (widget.tutorial.round ? 1.6 : 1),
            ),
            painter: _DemoPainter(
              _controller,
              widget.tutorial,
              widget.palette,
              cell,
            ),
          ),
        );
      },
    );
  }
}

class _DemoPainter extends CustomPainter {
  _DemoPainter(this.animation, this.tutorial, this.palette, this.cell)
    : super(repaint: animation);

  final Animation<double> animation;
  final Tutorial tutorial;
  final StitchPalette palette;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final demo = tutorial.demo;
    final n = demo.length;
    final pinned = [
      for (var i = 0; i < n; i++)
        tutorial.anchors.length == n && tutorial.anchors[i] == 'x',
    ];
    final free = pinned.where((p) => !p).length;
    final t = animation.value;
    final top = tutorial.round ? cell * 0.6 : 0.0;
    final empty = Paint()..color = palette.empty;
    final main = Paint()..color = palette.main;
    final contrast = Paint()..color = palette.contrast;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = palette.mainBorder;
    final pin = Paint()..color = StitchPalette.rust;
    final marker = Paint()..color = palette.marker;
    var k = 0;
    var placed = 0;
    for (var i = 0; i < n; i++) {
      final rect = Rect.fromLTWH(
        i * cell,
        top,
        cell,
        cell,
      ).deflate(cell * 0.06);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.14));
      var shown = pinned[i];
      if (!shown) {
        shown = t > (k + 1) / (free + 2);
        k++;
      }
      final dark = demo[i] == 'C';
      if (shown) placed++;
      canvas.drawRRect(rrect, shown ? (dark ? contrast : main) : empty);
      canvas.drawRRect(rrect, border);
      if (shown && dark && palette.markContrast) {
        canvas.drawCircle(rect.center, cell * 0.12, marker);
      }
      if (pinned[i]) {
        canvas.drawPath(
          Path()
            ..moveTo(rect.left, rect.top)
            ..lineTo(rect.left + cell * 0.34, rect.top)
            ..lineTo(rect.left, rect.top + cell * 0.34)
            ..close(),
          pin,
        );
      }
    }
    if (tutorial.round) {
      // Arc from the last stitch back to the first.
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = StitchPalette.rust;
      final path = Path()
        ..moveTo((n - 0.5) * cell, top)
        ..quadraticBezierTo(n * cell / 2, -cell * 0.4, cell * 0.5, top);
      canvas.drawPath(path, arc);
    }
    final count = 'C'.allMatches(demo).length;
    final done = placed == n;
    final chip = RRect.fromLTRBR(
      n * cell + cell * 0.25,
      top + cell * 0.12,
      n * cell + cell * 2.4,
      top + cell * 0.88,
      Radius.circular(cell * 0.38),
    );
    canvas.drawRRect(
      chip,
      Paint()..color = done ? StitchPalette.valid : StitchPalette.chip,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        chip.left + cell * 0.22,
        top + cell * 0.32,
        cell * 0.36,
        cell * 0.36,
      ),
      contrast,
    );
    final text = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(
          color: done ? Colors.white : StitchPalette.indigo,
          fontSize: cell * 0.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset(chip.left + cell * 0.72, top + (cell - text.height) / 2),
    );
    text.dispose();
  }

  @override
  bool shouldRepaint(_DemoPainter old) => true;
}
