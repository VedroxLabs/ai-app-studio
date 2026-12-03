import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../engine/design.dart';
import '../../engine/limits.dart';
import '../../engine/palette.dart';
import '../../engine/seam.dart';
import '../../app/theme.dart';

/// Rasterises the unrolled round once, one pixel per cell. The Seam view
/// then only scales this image for pan and zoom (spec "Speed").
ui.Image rasteriseSeam(Design d, int count) {
  final cells = seamCells(d, count);
  final rows = d.totalRows;
  final paints = [
    for (final p in d.palette)
      Paint()
        ..color = Color(swatchArgb[p])
        ..isAntiAlias = false,
  ];
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, count.toDouble(), rows.toDouble()),
    paints[0],
  );
  // Runs of one colour per row become one rect.
  for (var y = 0; y < rows; y++) {
    final base = y * count;
    var x = 0;
    while (x < count) {
      final c = cells[base + x];
      var end = x + 1;
      while (end < count && cells[base + end] == c) {
        end++;
      }
      if (c != 0) {
        canvas.drawRect(
          Rect.fromLTRB(x.toDouble(), y.toDouble(), end.toDouble(), y + 1.0),
          paints[c.clamp(0, paints.length - 1)],
        );
      }
      x = end;
    }
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(count, math.max(rows, 1));
  picture.dispose();
  return image;
}

/// Draws the round image into [size], with a dashed coral outline around
/// every breaking band and the start-of-round marker at the left edge (the
/// right edge is the stitch just before it).
void paintSeam(
  Canvas canvas,
  Size size,
  ui.Image image,
  SeamLayout layout, {
  double stroke = 2,
}) {
  final dst = Offset.zero & size;
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    dst,
    Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false,
  );
  final cellH = size.height / layout.totalRows;
  final outline = Paint()
    ..color = AppTheme.coral
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke;
  for (final b in layout.breaking) {
    final r = Rect.fromLTWH(
      0,
      b.rowStart * cellH,
      size.width,
      b.rows * cellH,
    ).deflate(stroke / 2);
    _dashedRect(canvas, r, outline, dash: stroke * 4);
  }
  final marker = Paint()
    ..color = AppTheme.coral
    ..strokeWidth = stroke * 1.5;
  canvas.drawLine(
    Offset(marker.strokeWidth / 2, 0),
    Offset(marker.strokeWidth / 2, size.height),
    marker,
  );
}

void _dashedRect(Canvas canvas, Rect r, Paint paint, {required double dash}) {
  void line(Offset a, Offset b) {
    final len = (b - a).distance;
    final dir = (b - a) / len;
    for (var d = 0.0; d < len; d += dash * 2) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, len), paint);
    }
  }

  line(r.topLeft, r.topRight);
  line(r.topRight, r.bottomRight);
  line(r.bottomRight, r.bottomLeft);
  line(r.bottomLeft, r.topLeft);
}

class SeamPainter extends CustomPainter {
  SeamPainter(this.image, this.layout);

  final ui.Image image;
  final SeamLayout layout;

  /// Bands drawn with the dashed outline (tests read this).
  List<int> get outlinedBands => [for (final b in layout.breaking) b.index];

  @override
  void paint(Canvas canvas, Size size) =>
      paintSeam(canvas, size, image, layout);

  @override
  bool shouldRepaint(SeamPainter old) =>
      old.image != image || old.layout != layout;
}

/// A finished PNG export.
class PngExport {
  const PngExport(this.bytes, this.width, this.height);

  final Uint8List bytes;
  final int width;
  final int height;
}

/// Most pixels per cell side in an export.
const double maxExportCellPx = 32;

/// Export size for a grid [unitsWide] × [unitsHigh] cells (cell width already
/// scaled by the aspect). The long side is at most 4096 px.
(int, int, double) exportSize(double unitsWide, double unitsHigh) {
  final k = math.min(
    maxExportCellPx,
    maxExportPx / math.max(unitsWide, unitsHigh),
  );
  return (
    (unitsWide * k).floor().clamp(1, maxExportPx),
    (unitsHigh * k).floor().clamp(1, maxExportPx),
    k,
  );
}

/// "Full round": the whole unrolled round at true gauge with its outlines.
Future<PngExport> exportFullRound(Design d, int count) async {
  final layout = SeamLayout(d, count);
  final (w, h, _) = exportSize(count * d.aspect, d.totalRows.toDouble());
  final image = rasteriseSeam(d, count);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size(w.toDouble(), h.toDouble());
  paintSeam(
    canvas,
    size,
    image,
    layout,
    stroke: math.max(2, h / layout.totalRows / 6),
  );
  return _encode(recorder, w, h, [image]);
}

/// "One repeat per band": each band once, stacked, one row apart.
Future<PngExport> exportRepeats(Design d) async {
  final widest = d.bands.fold(0, (m, b) => math.max(m, b.width));
  final gaps = d.bands.length - 1;
  final unitsHigh = (d.totalRows + gaps).toDouble();
  final (w, h, k) = exportSize(widest * d.aspect, unitsHigh);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  final paints = [
    for (final p in d.palette) Paint()..color = Color(swatchArgb[p]),
  ];
  final cw = k * d.aspect;
  var top = 0.0;
  for (final b in d.bands) {
    for (var y = 0; y < b.rows; y++) {
      for (var x = 0; x < b.width; x++) {
        canvas.drawRect(
          Rect.fromLTWH(x * cw, top + y * k, cw, k),
          paints[b.cell(x, y).clamp(0, paints.length - 1)],
        );
      }
    }
    top += (b.rows + 1) * k;
  }
  return _encode(recorder, w, h, const []);
}

Future<PngExport> _encode(
  ui.PictureRecorder recorder,
  int w,
  int h,
  List<ui.Image> dispose,
) async {
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  for (final i in dispose) {
    i.dispose();
  }
  if (data == null) throw StateError('PNG encoding failed');
  return PngExport(data.buffer.asUint8List(), w, h);
}
