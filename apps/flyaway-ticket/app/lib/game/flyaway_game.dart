import 'dart:async';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../theme/ft_palette.dart';
import 'audio/game_audio.dart';
import 'engine/chase.dart';
import 'engine/chase_sim.dart';
import 'engine/tuning.dart';
import 'render/chase_painter.dart';
import 'render/sheets.dart';

/// Hosts one chase. The rules live in [ChaseSim]; this class runs it on
/// Flame's loop, draws it with [ChasePainter], and turns sim events into
/// sound and haptics. The widget around it sizes it to a whole multiple of
/// 320 x 176, so the field is never stretched.
class FlyawayGame extends FlameGame {
  FlyawayGame({
    required this.chase,
    required this.label,
    this.hintText = _noHints,
    this.audio = const SilentAudio(),
    this.haptics = _noHaptics,
    this.reduceParticles = false,
    this.onEnd,
    this.bundle,
  }) : sim = ChaseSim(chase);

  final Chase chase;

  /// HUD label, e.g. "CHASE 07" or "DAILY WIND".
  final String label;

  /// Maps a hint to its (upper-case) text.
  final String? Function(Hint?) hintText;
  final GameAudio audio;
  final bool Function() haptics;
  final bool reduceParticles;
  final ChaseSim sim;

  /// Asset bundle for the atlases (tests may inject one).
  final AssetBundle? bundle;

  /// Called once when the chase ends (catch or escape).
  void Function(ChaseSim sim)? onEnd;

  ChasePainter? _painter;
  late final Hud _hud = Hud(label: label);

  /// True while the chase is stopped (pause menu, escape card). The field
  /// keeps drawing; the sim does not advance.
  bool halted = false;
  bool _reported = false;
  double _afterEnd = 0;

  static bool _noHaptics() => false;
  static String? _noHints(Hint? h) => null;

  /// Field pixels are drawn at this many logical pixels each.
  double get pixelScale => size.x / Tuning.fieldWidth;

  bool get isLoadedAndReady => _painter != null;
  ChasePainter? get painter => _painter;

  @override
  Color backgroundColor() => FtPalette.letterbox;

  /// The atlases decode in the background: the chase clock never waits
  /// for images, and the field draws as soon as they are in.
  @override
  Future<void> onLoad() async {
    unawaited(
      Sheets.load(images, bundle ?? rootBundle).then((sheets) {
        if (!isRemoved) {
          _painter = ChasePainter(
            sheets,
            chase,
            particles: reduceParticles ? 8 : 24,
          );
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
    _hud.hint = hintText(sim.hint);
    if (!sim.finished) {
      audio.chaseTick(dt, sim.gapMetres);
      return;
    }
    // Let the catch (or splash) play for a moment before the card.
    _afterEnd += dt;
    if (_reported || _afterEnd < 0.8) return;
    _reported = true;
    onEnd?.call(sim);
  }

  /// After Second Wind the chase runs again and may end again.
  void resumeAfterSecondWind() {
    _reported = false;
    _afterEnd = 0;
    halted = false;
  }

  void _drainEvents() {
    for (var i = 0; i < sim.eventCount; i++) {
      switch (sim.eventCode(i)) {
        case SimEvent.tellStart:
          if (sim.eventParam(i) == TellKind.laundry.index) {
            audio.play(Sfx.laundrySnap);
          } else {
            audio.play(Sfx.flutter);
          }
        case SimEvent.gust:
          audio.play(Sfx.gust);
        case SimEvent.hop:
        case SimEvent.climb:
          audio.play(Sfx.jump);
        case SimEvent.vault:
          audio.play(Sfx.vault);
        case SimEvent.drop:
          audio.play(Sfx.drop);
        case SimEvent.lunge:
          audio.play(Sfx.lunge);
        case SimEvent.stumble:
          audio.play(Sfx.stumble);
          if (haptics()) HapticFeedback.lightImpact();
        case SimEvent.caught:
          audio.play(Sfx.caught);
          if (haptics()) HapticFeedback.mediumImpact();
        case SimEvent.splash:
          audio.play(Sfx.splash);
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
    canvas.clipRect(const Rect.fromLTWH(0, 0, 320, 176));
    p.paint(canvas, sim, _hud);
    canvas.restore();
  }
}
