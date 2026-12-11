import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/reciprocity.dart';

/// Log-log preview of a reciprocity model, 1 s to 1000 s metered. The
/// diagonal (no correction) is drawn faint for reference; table points are
/// dots; the extrapolated part is dashed.
class CurvePreview extends StatelessWidget {
  const CurvePreview({super.key, required this.model});

  final Reciprocity model;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1.6,
      child: CustomPaint(
        painter: _CurvePainter(
          model: model,
          line: s.primary,
          faint: s.outlineVariant,
          accent: s.secondary,
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.model,
    required this.line,
    required this.faint,
    required this.accent,
  });

  final Reciprocity model;
  final Color line;
  final Color faint;
  final Color accent;

  static const double _minLog = 0; // 1 s
  static const double _maxLogX = 3; // 1000 s
  static const double _maxLogY = 4; // 10000 s

  double _lg(double v) => math.log(v) / math.ln10;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) {
      final lx = (_lg(x) - _minLog) / (_maxLogX - _minLog);
      final ly =
          (_lg(y).clamp(_minLog, _maxLogY) - _minLog) / (_maxLogY - _minLog);
      return Offset(lx * size.width, size.height - ly * size.height);
    }

    final axis = Paint()
      ..color = faint
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      axis,
    );
    canvas.drawLine(Offset.zero, Offset(0, size.height), axis);
    canvas.drawLine(at(1, 1), at(1000, 1000), axis);

    final solid = Paint()
      ..color = line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final dashed = Paint()
      ..color = accent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    Offset? prev;
    for (var i = 0; i <= 60; i++) {
      final x = math.pow(10, _maxLogX * i / 60).toDouble();
      final c = model.correct(x);
      final p = at(x, c.seconds);
      if (prev != null) {
        if (c.extrapolated) {
          if (i.isEven) canvas.drawLine(prev, p, dashed);
        } else {
          canvas.drawLine(prev, p, solid);
        }
      }
      prev = p;
    }
    if (model.kind == ReciprocityKind.table) {
      final dot = Paint()..color = line;
      for (final pt in model.points) {
        if (pt.metered >= 1 && pt.metered <= 1000) {
          canvas.drawCircle(at(pt.metered, pt.corrected), 4, dot);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.model != model || old.line != line;
}
