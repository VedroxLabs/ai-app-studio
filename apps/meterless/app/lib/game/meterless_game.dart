import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../theme/mt_palette.dart';
import 'engine/scenes.dart';
import 'render/scene_colors.dart';
import 'render/scene_geometry.dart';
import 'render/scene_painter.dart';

/// The viewfinder: draws the current frame's scene by eye and the shutter
/// curtain. Dials and buttons are Flutter widgets around it. No ads are
/// ever shown from here.
///
/// Render loop: the scene is recorded into a [Picture] once per frame shown
/// (and on resize); every tick only draws that picture and, while the
/// shutter fires, a scaled cached rect. No allocations per tick.
class MeterlessGame extends FlameGame {
  MeterlessGame({required this.frame});

  /// The frame in the viewfinder.
  FrameSpec frame;

  /// Seconds the shutter curtain takes to close and open.
  static const double curtainSeconds = 0.22;

  late final ViewfinderComponent viewfinder;

  /// Ticks run so far (tests check the loop runs).
  int ticks = 0;

  @override
  Color backgroundColor() => MtPalette.contactSheetBase;

  @override
  Future<void> onLoad() async {
    viewfinder = ViewfinderComponent(frame);
    await add(viewfinder);
  }

  @override
  void update(double dt) {
    super.update(dt);
    ticks++;
  }

  /// Shows [next] (after the curtain if it is closing).
  void showFrame(FrameSpec next) {
    frame = next;
    if (isLoaded) viewfinder.setFrame(next);
  }

  /// Fires the shutter: a short black curtain wipe.
  void fireShutter() {
    if (isLoaded) viewfinder.curtain = curtainSeconds;
  }
}

class ViewfinderComponent extends Component
    with HasGameReference<MeterlessGame> {
  ViewfinderComponent(this._frame);

  FrameSpec _frame;
  Picture? _picture;
  Size _pictureSize = Size.zero;

  /// Remaining curtain time in seconds (0 = open).
  double curtain = 0;

  final Paint _curtainPaint = Paint()..color = const Color(0xFF000000);
  static const Rect _unit = Rect.fromLTWH(0, 0, 1, 1);

  /// Pictures recorded so far (tests check ticks do not re-record).
  int recordings = 0;

  void setFrame(FrameSpec f) {
    _frame = f;
    _invalidate();
  }

  void _invalidate() {
    _picture?.dispose();
    _picture = null;
  }

  void _ensurePicture() {
    final s = game.size;
    if (_picture != null &&
        _pictureSize.width == s.x &&
        _pictureSize.height == s.y) {
      return;
    }
    _picture?.dispose();
    _pictureSize = Size(s.x, s.y);
    _picture = recordScene(
      _pictureSize,
      geometryFor(_frame.archetype, _frame.seed),
      eyeColors(_frame.archetype, _frame.hiddenThirds),
    );
    recordings++;
  }

  @override
  void update(double dt) {
    if (curtain > 0) {
      curtain -= dt;
      if (curtain < 0) curtain = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    final s = game.size;
    if (s.x <= 0 || s.y <= 0) return;
    _ensurePicture();
    canvas.drawPicture(_picture!);
    if (curtain > 0) {
      // Closes then opens: 0 → 1 → 0 over the curtain time.
      final t = curtain / MeterlessGame.curtainSeconds;
      final cover = t > 0.5 ? (1 - t) * 2 : t * 2;
      canvas.save();
      canvas.scale(s.x, s.y * cover);
      canvas.drawRect(_unit, _curtainPaint);
      canvas.restore();
    }
  }

  @override
  void onRemove() {
    _invalidate();
    super.onRemove();
  }
}
