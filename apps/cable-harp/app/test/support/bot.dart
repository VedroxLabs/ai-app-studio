import 'package:cable_harp/game/engine/span_rules.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';

/// Plays a span the way the hints teach it: hold to grab, hang for a few
/// swings, let go on the rising forward swing when the flight would catch
/// the next cable. Call [drive] before every frame.
class SwingBot {
  SwingBot({this.hangSeconds = 1.2, this.startDelay = 0.5});

  /// Seconds to hang on each cable before looking for a release.
  final double hangSeconds;
  final double startDelay;
  final List<String> log = [];

  void drive(SwingSim s) {
    switch (s.state) {
      case SwingState.ladder:
        if (s.time >= startDelay) {
          s.press();
          log.add('${s.time.toStringAsFixed(1)} launch');
        }
      case SwingState.flying:
      case SwingState.reeling:
      case SwingState.falling:
        if (!s.holding) s.press();
      case SwingState.hanging:
        if (s.omega <= 0) return;
        const cradleNear = false;
        if (s.stateAge < hangSeconds && !cradleNear) return;
        // Wait out a telegraphed gust (pennant up) unless a cradle comes.
        final w = s.span.wind;
        final windy =
            w != null &&
            (w.warning(s.time) || w.gusting(s.time) || w.warning(s.time + 0.8));
        if (windy && !cradleNear) return;
        final next = s.cable + 1;
        final target = next >= s.span.cables.length ? -2 : next;
        if (SpanRules.flies(
          s.span,
          s.hx,
          s.hy,
          s.releaseVx,
          s.releaseVy,
          target: target,
          skip: s.cable,
          push: s.windPush,
          t0: s.time,
          margin: 4,
        )) {
          log.add('${s.time.toStringAsFixed(1)} release ${s.cable}');
          s.releaseInput();
        }
      case SwingState.outOfLanyard:
      case SwingState.done:
        break;
    }
  }
}
