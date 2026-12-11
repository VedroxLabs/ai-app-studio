import 'dart:async';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'audio/game_audio.dart';
import 'engine/room.dart';
import 'engine/shift_sim.dart';
import 'engine/tuning.dart';
import 'render/room_painter.dart';
import 'render/sheets.dart';

/// Hosts one shift. The rules live in [ShiftSim]; this class runs it on
/// Flame's loop, draws it with [RoomPainter], and turns sim events into
/// sound and haptics. The widget around it sizes it to an integer multiple
/// of 320 x 176, so the field is never stretched.
class BoilerShiftGame extends FlameGame {
  BoilerShiftGame({
    required this.room,
    required this.label,
    this.audio = const SilentAudio(),
    this.haptics = _noHaptics,
    this.scanlines = true,
    this.onBurst,
    this.onWhistle,
    this.bundle,
  }) : sim = ShiftSim(room);

  final Room room;

  /// HUD label, e.g. "SHIFT 07" or "OVERTIME".
  final String label;
  final GameAudio audio;
  final bool Function() haptics;
  final bool scanlines;
  final ShiftSim sim;

  /// Asset bundle for the atlases (tests may inject one).
  final AssetBundle? bundle;

  /// Called once when a gauge bursts (index of the gauge).
  void Function(int gauge)? onBurst;

  /// Called once when the whistle blows (shift complete).
  void Function()? onWhistle;

  RoomPainter? _painter;

  /// True while the shift is stopped (pause menu, burst card). The field
  /// keeps drawing; the sim does not advance.
  bool halted = false;
  bool _reported = false;
  double _lastWhistleSfx = -1;

  static bool _noHaptics() => false;

  /// Field pixels are drawn at this many logical pixels each.
  double get pixelScale => size.x / Tuning.fieldWidth;

  bool get isLoadedAndReady => _painter != null;

  @override
  Color backgroundColor() => const Color(0xFF16161D);

  /// The atlases decode in the background: the shift clock never waits
  /// for images, and the field draws as soon as they are in.
  @override
  Future<void> onLoad() async {
    unawaited(
      Sheets.load(images, bundle ?? rootBundle).then((sheets) {
        if (!isRemoved) {
          _painter = RoomPainter(sheets, room)..scanlines = scanlines;
        }
      }, onError: (Object e) => debugPrint('sheets failed: $e')),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (halted) return;
    sim.advance(dt);
    _drainEvents();
    if (_reported || !sim.finished) return;
    _reported = true;
    if (sim.state == ShiftState.burst) {
      onBurst?.call(sim.burstGauge);
    } else {
      onWhistle?.call();
    }
  }

  /// After a Spare Gauge continue the shift runs again and may end again.
  void resumeAfterSpare() {
    _reported = false;
    halted = false;
  }

  void _drainEvents() {
    for (var i = 0; i < sim.eventCount; i++) {
      switch (sim.eventCode(i)) {
        case SimEvent.crankStart:
          audio.play(Sfx.crank);
        case SimEvent.bleed:
          audio.play(Sfx.bleed);
          if (haptics()) HapticFeedback.lightImpact();
        case SimEvent.hop:
          audio.play(Sfx.hop);
        case SimEvent.scald:
          audio.play(Sfx.scald);
          if (haptics()) HapticFeedback.mediumImpact();
        case SimEvent.burst:
          audio.play(Sfx.burst);
          if (haptics()) HapticFeedback.heavyImpact();
        case SimEvent.spark:
          audio.play(Sfx.spark);
        case SimEvent.whistle:
          // Several gauges may cross a step together; one whistle at a
          // time keeps the mix readable.
          if (sim.time - _lastWhistleSfx > 0.25) {
            _lastWhistleSfx = sim.time;
            audio.whistle(sim.eventParam(i));
          }
        case SimEvent.shiftEnd:
          audio.play(Sfx.shiftEnd);
        case SimEvent.gaugeAdded:
          audio.play(Sfx.uiTick);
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
    p.paint(canvas, sim, label: label);
    canvas.restore();
  }

  @override
  void onRemove() {
    _painter?.dispose();
    super.onRemove();
  }
}
