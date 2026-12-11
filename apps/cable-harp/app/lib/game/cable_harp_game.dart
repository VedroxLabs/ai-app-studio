import 'dart:async';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'audio/game_audio.dart';
import 'engine/long_span.dart';
import 'engine/span.dart';
import 'engine/swing_sim.dart';
import 'engine/tuning.dart';
import 'render/sheets.dart';
import 'render/span_painter.dart';

/// Hosts one span. The rules live in [SwingSim]; this class runs it on
/// Flame's loop, draws it with [SpanPainter], moves the camera, and turns
/// sim events into notes, sounds and haptics. The play screen sizes it to
/// a whole multiple of 320 x 176, so the field is never stretched.
class CableHarpGame extends FlameGame {
  CableHarpGame({
    required this.span,
    LongSpanGrower? grower,
    double beatOffset = 0,
    this.audio = const SilentAudio(),
    this.haptics = _noHaptics,
    this.onFinished,
    this.onOutOfLanyard,
    this.bundle,
  }) : sim = SwingSim(span, beatOffset: beatOffset, grower: grower) {
    camX = _cameraTarget();
  }

  final Span span;
  final SwingSim sim;
  final GameAudio audio;
  final bool Function() haptics;
  final AssetBundle? bundle;

  /// Called once when Halvard reaches the end tower.
  void Function()? onFinished;

  /// Called when the 3rd fall uses up the lanyard.
  void Function()? onOutOfLanyard;

  SpanPainter? _painter;

  /// True while stopped (pause menu, lanyard panel). The field keeps
  /// drawing; the sim does not advance.
  bool halted = false;
  bool _reported = false;
  int _metres = -1;

  /// World x at the left edge of the field.
  double camX = 0;

  static bool _noHaptics() => false;

  double get pixelScale => size.x / Tuning.fieldWidth;
  bool get isLoadedAndReady => _painter != null;

  @override
  Color backgroundColor() => const Color(0xFF101A2E);

  @override
  Future<void> onLoad() async {
    // The atlases decode in the background: the span clock never waits for
    // images, and the field draws as soon as they are in.
    unawaited(
      Sheets.load(images, bundle ?? rootBundle).then((sheets) {
        if (!isRemoved) _painter = SpanPainter(sheets);
      }, onError: (Object e) => debugPrint('sheets failed: $e')),
    );
  }

  double _cameraTarget() {
    var x = sim.hx - Tuning.cameraLead;
    final minX = span.startX - 24;
    if (x < minX) x = minX;
    if (span.end != SpanEnd.none) {
      final extra = span.end == SpanEnd.anchorage
          ? Tuning.anchorageGap + 30
          : 30;
      final maxX = span.endX + extra - Tuning.fieldWidth;
      if (x > maxX) x = maxX < minX ? minX : maxX;
    }
    return x;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (halted) return;
    sim.advance(dt);
    _drainEvents();
    final target = _cameraTarget();
    final k = (dt * 6).clamp(0.0, 1.0);
    camX += (target - camX) * k;
    final p = _painter;
    if (p != null) {
      p.hint = sim.hint;
      if (span.isLong && sim.metres != _metres) {
        _metres = sim.metres;
        p.distance = '${_metres}M';
      }
    }
    if (_reported || !sim.finished) return;
    _reported = true;
    if (sim.reachedEnd) {
      onFinished?.call();
    } else {
      onOutOfLanyard?.call();
    }
  }

  /// After a Safety Line continue the span runs again and may end again.
  void resumeAfterSafetyLine() {
    _reported = false;
    halted = false;
  }

  void _drainEvents() {
    for (var i = 0; i < sim.eventCount; i++) {
      final p = sim.eventParam(i);
      switch (sim.eventCode(i)) {
        case SimEvent.launch:
          audio.play(Sfx.release);
        case SimEvent.catchNote:
          final clean = p & 256 != 0;
          audio.pluck(span.mode, p & 255, chord: clean);
          audio.play(Sfx.grab);
          if (haptics()) {
            clean
                ? HapticFeedback.mediumImpact()
                : HapticFeedback.lightImpact();
          }
        case SimEvent.release:
          audio.play(Sfx.release);
        case SimEvent.tuck:
          audio.play(Sfx.tuck);
        case SimEvent.fall:
          audio.play(Sfx.fall);
          if (haptics()) HapticFeedback.heavyImpact();
        case SimEvent.lanyardCatch:
          audio.play(Sfx.lanyardCatch);
        case SimEvent.reelStart:
          audio.play(Sfx.reel);
        case SimEvent.cradleHit:
          audio.play(Sfx.cradleRoll);
          if (haptics()) HapticFeedback.mediumImpact();
        case SimEvent.gust:
          audio.play(Sfx.gust);
        case SimEvent.drumsStart:
          audio.startLoop(span.mode);
        case SimEvent.finish:
          audio.play(Sfx.spanClear);
        case SimEvent.gustWarn:
        case SimEvent.reelEnd:
        case SimEvent.beat:
        case SimEvent.outOfLanyard:
          break;
      }
    }
    sim.clearEvents();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final p = _painter;
    if (p == null) return;
    final s = pixelScale;
    canvas.save();
    canvas.scale(s, s);
    canvas.clipRect(
      const Rect.fromLTWH(0, 0, Tuning.fieldWidth, Tuning.fieldHeight),
    );
    p.paint(canvas, sim, camX.roundToDouble());
    canvas.restore();
  }
}
