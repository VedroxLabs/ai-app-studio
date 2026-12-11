import 'chase.dart';
import 'chase_sim.dart';
import 'rules.dart';
import 'tuning.dart';

/// A scripted player for tests and content checks (spec AC 7 and AC 8).
/// It reads the ticket's future path, which a human reads from the tells,
/// and only ever presses the same buttons a player can.
class ChaseBot {
  bool _upWas = false;
  bool _downWas = false;
  bool _lungeWas = false;

  /// Presses for this tick. Call once per sim step (or per frame).
  void drive(ChaseSim s) {
    final c = s.controls;
    var up = false, down = false, lunge = false;
    if (s.state != ChaseState.running) {
      c.clear();
      _upWas = _downWas = _lungeWas = false;
      return;
    }
    final t = s.time;
    final ready = s.action == ToveAction.run;

    // Lunge when the ticket is (about to be) inside the ring.
    if (ready) {
      for (var k = 0; k <= 4; k++) {
        final dt = k * 0.04;
        final px = s.x + s.speed * dt;
        final tx = s.path.xAt(t + dt + 0.06);
        final ty = s.path.yAt(t + dt + 0.06);
        if (insideRing(px + Tuning.reach1X, s.feetY + Tuning.reach1Y, tx, ty)) {
          lunge = true;
          break;
        }
      }
    }

    // Keep the ring under the ticket; pick the lane from a moment ahead.
    final fx = s.path.xAt(t + 0.4);
    final fy = s.path.yAt(t + 0.4);
    final dx = s.path.xAt(t + 0.1) - Tuning.reach1X - s.x;
    c.right = dx > 4;
    c.left = dx < -4;

    // Lane: the one whose reach height is nearest the ticket.
    var best = s.lane;
    var bestErr = (Tuning.laneFeet[s.lane] + Tuning.reach1Y - fy).abs();
    for (var l = 0; l < Chase.laneCount; l++) {
      if (l != Tuning.street && !s.chase.laneAt(l, fx)) continue;
      final err = (Tuning.laneFeet[l] + Tuning.reach1Y - fy).abs();
      if (err + 10 < bestErr) {
        best = l;
        bestErr = err;
      }
    }
    if (ready && !lunge) {
      if (best > s.lane) {
        if (s.lane == Tuning.street) {
          final v = s.chase.vaultNear(s.x);
          if (v != null &&
              (s.chase.laneAt(Tuning.awning, v.x) ||
                  s.chase.laneAt(Tuning.roof, v.x))) {
            up = true;
          } else if (_vaultAhead(s) && dx > -60) {
            // Keep moving to reach the crates.
            c.left = false;
          }
        } else if (s.chase.laneAt(Tuning.roof, s.x + 4)) {
          up = true;
        }
      } else if (best < s.lane) {
        down = true;
      }
      // Hop street obstacles.
      if (!up && s.onStreetGround && _obstacleAhead(s)) up = true;
    }

    // Presses are edges: release for a tick after each one.
    c.up = up && !_upWas;
    c.down = down && !_downWas;
    c.lunge = lunge && !_lungeWas;
    _upWas = c.up;
    _downWas = c.down;
    _lungeWas = c.lunge;
  }

  bool _vaultAhead(ChaseSim s) {
    for (final v in s.chase.vaults) {
      if (v.x > s.x && v.x < s.x + 80) return true;
    }
    return false;
  }

  bool _obstacleAhead(ChaseSim s) {
    final obs = s.chase.obstacles;
    for (var i = 0; i < obs.length; i++) {
      final o = obs[i];
      if (o.type == ObstacleType.pigeons) continue;
      final d = o.xAt(s.time + 0.1) - s.x;
      final reach = o.width / 2 + 3 + s.speed * 0.12;
      if (d > 0 && d < reach) return true;
    }
    return false;
  }
}

/// Runs [sim] with the bot until the chase ends. Returns the sim.
ChaseSim runBot(ChaseSim sim, {double maxSeconds = Tuning.maxSeconds}) {
  final bot = ChaseBot();
  sim.skipIntro();
  while (!sim.finished && sim.time < maxSeconds) {
    bot.drive(sim);
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
  return sim;
}

/// Runs [sim] with the bot, but every press reaches the sim [delaySteps]
/// fixed steps late: a stand-in for human reaction time (QA difficulty
/// bands; 15 steps = 0.25 s).
ChaseSim runBotDelayed(
  ChaseSim sim,
  int delaySteps, {
  double maxSeconds = Tuning.maxSeconds,
}) {
  final bot = ChaseBot();
  sim.skipIntro();
  final n = delaySteps + 1;
  final queue = List<int>.filled(n, 0);
  var head = 0;
  while (!sim.finished && sim.time < maxSeconds) {
    bot.drive(sim);
    final c = sim.controls;
    queue[head] =
        (c.left ? 1 : 0) |
        (c.right ? 2 : 0) |
        (c.up ? 4 : 0) |
        (c.down ? 8 : 0) |
        (c.lunge ? 16 : 0);
    head = (head + 1) % n;
    final a = queue[head];
    c
      ..left = a & 1 != 0
      ..right = a & 2 != 0
      ..up = a & 4 != 0
      ..down = a & 8 != 0
      ..lunge = a & 16 != 0;
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
  return sim;
}
