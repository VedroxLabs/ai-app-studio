import 'dart:ui';

import 'package:flutter/rendering.dart';

import '../engine/scenes.dart';
import 'scene_colors.dart';
import 'scene_geometry.dart';

/// Draws [geo] with [colors] into a [size] box. Reuses [paint]; allocates
/// only Rects/Paths while recording (callers cache the result as a Picture
/// or behind a RepaintBoundary).
void paintScene(
  Canvas canvas,
  Size size,
  SceneGeometry geo,
  SceneColors colors,
  Paint paint,
) {
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  final sx = size.width;
  final sy = size.height;
  for (final p in geo.prims) {
    final c = colors.byLayer[p.layer.index];
    if (c == null) continue;
    paint.color = c;
    final r = Rect.fromLTWH(p.x * sx, p.y * sy, p.w * sx, p.h * sy);
    switch (p.shape) {
      case Shape.rect:
        canvas.drawRect(r, paint);
      case Shape.oval:
        canvas.drawOval(r, paint);
      case Shape.tri:
        canvas.drawPath(
          Path()
            ..moveTo(r.left, r.bottom)
            ..lineTo(r.center.dx, r.top)
            ..lineTo(r.right, r.bottom)
            ..close(),
          paint,
        );
    }
  }
  canvas.restore();
}

/// Records a scene into a Picture (done once per frame shown, not per tick).
Picture recordScene(Size size, SceneGeometry geo, SceneColors colors) {
  final rec = PictureRecorder();
  paintScene(Canvas(rec), size, geo, colors, Paint()..isAntiAlias = true);
  return rec.endRecording();
}

/// A scene thumbnail as a widget painter (contact sheet).
class ScenePainter extends CustomPainter {
  ScenePainter({required this.frame, required this.colors})
    : geo = geometryFor(frame.archetype, frame.seed);

  final FrameSpec frame;
  final SceneColors colors;
  final SceneGeometry geo;
  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) =>
      paintScene(canvas, size, geo, colors, _paint);

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.frame != frame || !identical(old.colors, colors);
}
