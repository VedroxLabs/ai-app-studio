// AC 6: lunge timing and reach ring, stumble, river-line fail, stars.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/rules.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

/// Steps [sim] until [until] is true (or [maxSeconds] passes).
void stepUntil(ChaseSim sim, bool Function() until, {double maxSeconds = 30}) {
  final end = sim.time + maxSeconds;
  while (!until() && sim.time < end && !sim.finished) {
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
}

/// A street-only copy of chase [id] with no obstacles.
Chase bare(int id, {List<Obstacle> obstacles = const []}) {
  final c = diskContent.chase(id);
  return Chase(
    id: c.id,
    district: c.district,
    seed: c.seed,
    riverX: c.riverX,
    baseWind: c.baseWind,
    sink: c.sink,
    leadMin: c.leadMin,
    leadMax: c.leadMax,
    gapMin: c.gapMin,
    gapMax: c.gapMax,
    durMin: c.durMin,
    durMax: c.durMax,
    axMin: c.axMin,
    axMax: c.axMax,
    ayMin: c.ayMin,
    ayMax: c.ayMax,
    doubleGust: c.doubleGust,
    crosswind: c.crosswind,
    tellKinds: c.tellKinds,
    awnings: c.awnings,
    roofs: c.roofs,
    vaults: c.vaults,
    lamps: c.lamps,
    chimneys: c.chimneys,
    eddies: c.eddies,
    galleries: c.galleries,
    obstacles: obstacles,
  );
}

void main() {
  group('stars and score', () {
    test('★ any catch, ★★ from 40 % left, ★★★ from 60 % left', () {
      expect(starsFor(caught: false, riverLeftFraction: 0.9), 0);
      expect(starsFor(caught: true, riverLeftFraction: 0.0), 1);
      expect(starsFor(caught: true, riverLeftFraction: 0.399), 1);
      expect(starsFor(caught: true, riverLeftFraction: 0.40), 2);
      expect(starsFor(caught: true, riverLeftFraction: 0.599), 2);
      expect(starsFor(caught: true, riverLeftFraction: 0.60), 3);
      expect(starsFor(caught: true, riverLeftFraction: 1.0), 3);
    });

    test('score = river distance left (m) x 10; escapes score 0', () {
      expect(scoreFor(caught: true, riverLeftMetres: 123.4), 1234);
      expect(scoreFor(caught: true, riverLeftMetres: 0), 0);
      expect(scoreFor(caught: false, riverLeftMetres: 200), 0);
    });
  });

  group('lunge', () {
    test('0.35 s active window with the three reach_hand offsets', () {
      expect(reachOffset(-0.01), isNull);
      expect(reachOffset(0), (Tuning.reach0X, Tuning.reach0Y));
      expect(reachOffset(0.1), (Tuning.reach1X, Tuning.reach1Y));
      expect(reachOffset(0.3), (Tuning.reach2X, Tuning.reach2Y));
      expect(reachOffset(0.35), isNotNull);
      expect(reachOffset(0.36), isNull);
      expect(Tuning.lungeActive, 0.35);
      expect(Tuning.lungeRecover, 0.5);
    });

    test('reach ring is 1.5 tiles (12 px)', () {
      expect(Tuning.reachRadius, 1.5 * Tuning.tile);
      expect(insideRing(0, 0, 12, 0), isTrue);
      expect(insideRing(0, 0, 8.4, 8.4), isTrue);
      expect(insideRing(0, 0, 12.1, 0), isFalse);
      expect(insideRing(0, 0, 9, 9), isFalse);
    });

    test('a lunge lasts 0.35 s, then 0.5 s of recovery, then running', () {
      final sim = ChaseSim(bare(2))..skipIntro();
      sim.controls.lunge = true;
      sim.advance(Tuning.step);
      expect(sim.action, ToveAction.lunge);
      sim.controls.lunge = false;
      // Far from the ticket: no catch.
      stepUntil(sim, () => sim.action != ToveAction.lunge, maxSeconds: 1);
      expect(sim.caught, isFalse);
      expect(sim.action, ToveAction.recover);
      expect(sim.time - Tuning.introSeconds, closeTo(0.35, 0.04));
      stepUntil(sim, () => sim.action == ToveAction.run, maxSeconds: 1);
      expect(sim.time - Tuning.introSeconds, closeTo(0.85, 0.05));
    });

    test('catches when the ticket is inside the ring on an active frame', () {
      final sim = ChaseSim(bare(2))..skipIntro();
      // Put Tove under the ticket at a moment its height is in street reach.
      var t = Tuning.introSeconds;
      while (t < 60) {
        final y = sim.path.yAt(t + 0.1);
        if ((y - (Tuning.laneFeet[0] + Tuning.reach1Y)).abs() < 4) break;
        t += Tuning.step;
      }
      expect(t, lessThan(60), reason: 'ticket dips into street reach');
      while (sim.time < t) {
        sim.controls.left = true; // stand still
        sim.advance(Tuning.step);
        sim.clearEvents();
      }
      sim.x = sim.path.xAt(sim.time + 0.1) - Tuning.reach1X;
      sim.speed = 0;
      sim.controls
        ..left = true
        ..lunge = true;
      stepUntil(sim, () => sim.finished, maxSeconds: 0.4);
      expect(sim.caught, isTrue);
      expect(sim.stars, greaterThanOrEqualTo(1));
    });
  });

  test('stumble: contact stops Tove for 0.4 s, then a grace period', () {
    final sim = ChaseSim(
      bare(2, obstacles: const [Obstacle(type: ObstacleType.crate, x: 120)]),
    )..skipIntro();
    stepUntil(sim, () => sim.action == ToveAction.stumble, maxSeconds: 5);
    expect(sim.action, ToveAction.stumble);
    expect(sim.stumbles, 1);
    final t0 = sim.time;
    stepUntil(sim, () => sim.action != ToveAction.stumble, maxSeconds: 1);
    expect(sim.time - t0, closeTo(Tuning.stumble, 0.04));
    // Still overlapping the crate, but inside the grace period.
    sim.advance(0.2);
    expect(sim.stumbles, 1);
  });

  test('a sprinting hop clears a crate', () {
    final sim = ChaseSim(
      bare(2, obstacles: const [Obstacle(type: ObstacleType.crate, x: 120)]),
    )..skipIntro();
    sim.controls.right = true;
    stepUntil(sim, () => sim.x >= 101, maxSeconds: 5);
    sim.controls.up = true;
    stepUntil(sim, () => sim.x > 140, maxSeconds: 3);
    expect(sim.stumbles, 0);
  });

  test('river line: the ticket crossing it ends the chase (escape)', () {
    final sim = ChaseSim(diskContent.chase(5))..skipIntro();
    sim.controls.left = true; // Tove never moves.
    stepUntil(sim, () => sim.finished, maxSeconds: 200);
    expect(sim.state, ChaseState.escaped);
    expect(sim.endTime, closeTo(sim.path.escapeTime, 0.05));
    expect(
      sim.path.xAt(sim.endTime),
      greaterThanOrEqualTo(sim.chase.riverX - 1),
    );
    expect(sim.stars, 0);
    expect(sim.score, 0);
  });

  test('lamp posts are scenery: no vault, no collision', () {
    for (final c in diskContent.chases) {
      for (final lamp in c.lamps) {
        final v = c.vaultNear(lamp);
        expect(v, isNull, reason: 'chase ${c.id} lamp $lamp is a vault point');
        for (final o in c.obstacles) {
          if (o.type == ObstacleType.tram) continue;
          expect(
            (o.x - lamp).abs(),
            greaterThanOrEqualTo(16),
            reason: 'chase ${c.id}',
          );
        }
      }
    }
  });
}
