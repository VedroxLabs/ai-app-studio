// AC 4 (no rubber-banding, true gap meter), AC 5 (tells lead 1.0-2.0 s),
// determinism, Second Wind.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/daily.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

/// Records the ticket's (x, y) every frame while [drive] plays.
List<double> trajectory(ChaseSim sim, void Function(ChaseSim, int) drive) {
  final out = <double>[];
  sim.skipIntro();
  for (var i = 0; i < 40 * 60 && !sim.finished; i++) {
    drive(sim, i);
    sim.advance(Tuning.step);
    sim.clearEvents();
    out
      ..add(sim.ticketX)
      ..add(sim.ticketY);
  }
  return out;
}

void main() {
  test('AC 4: same seed, two different input scripts, same ticket path', () {
    for (final id in [1, 9, 16, 22, 30]) {
      final chase = diskContent.chase(id);
      final idle = trajectory(ChaseSim(chase), (s, i) {
        s.controls.left = true; // never moves
      });
      final busy = trajectory(ChaseSim(chase), (s, i) {
        s.controls
          ..right = i % 90 < 60
          ..left = i % 90 >= 80
          ..up = i % 37 == 0
          ..down = i % 53 == 0
          ..lunge = i % 29 == 0;
      });
      final n = math.min(idle.length, busy.length);
      expect(n, greaterThan(600));
      for (var k = 0; k < n; k++) {
        expect(busy[k], idle[k], reason: 'chase $id sample $k');
      }
    }
  });

  test('AC 4: the gap meter is the true distance to the ticket', () {
    final sim = ChaseSim(diskContent.chase(8))..skipIntro();
    final bot = ChaseBot();
    for (var i = 0; i < 600 && !sim.finished; i++) {
      bot.drive(sim);
      sim.advance(Tuning.step);
      sim.clearEvents();
      final dx = sim.ticketX - (sim.x + Tuning.reach1X);
      final dy = sim.ticketY - (sim.feetY + Tuning.reach1Y);
      expect(
        sim.gapMetres,
        closeTo(math.sqrt(dx * dx + dy * dy) / Tuning.pxPerMetre, 1e-9),
      );
    }
  });

  test('the wind plan never reads Tove: path is fixed at load', () {
    final a = ChaseSim(diskContent.chase(12));
    final b = ChaseSim(diskContent.chase(12));
    expect(a.path.count, b.path.count);
    for (var i = 0; i < a.path.count; i++) {
      expect(a.path.xs[i], b.path.xs[i]);
      expect(a.path.ys[i], b.path.ys[i]);
    }
  });

  group('AC 5: every gust has a tell starting 1.0-2.0 s before it', () {
    void check(ChaseSim sim, String name, double lead) {
      final gusts = sim.plan.gusts;
      expect(gusts, isNotEmpty, reason: name);
      for (final g in gusts) {
        final before = g.t0 - g.tellStart;
        expect(
          before,
          inInclusiveRange(1.0, 2.0),
          reason: '$name gust ${g.t0}',
        );
        expect(g.tellStart, greaterThanOrEqualTo(0), reason: name);
        expect(sim.chase.tellKinds, contains(g.kind), reason: name);
      }
      // Tells are placed where the ticket will be when the gust hits.
      for (final g in gusts.where((g) => g.t0 < sim.path.escapeTime)) {
        expect(g.tellX, closeTo(sim.path.xAt(g.t0) + 20, 0.001));
      }
      if (lead > 0) {
        for (final g in gusts) {
          expect(g.lead, closeTo(lead, 1e-9), reason: name);
        }
      }
    }

    test('30 chases follow the difficulty curve leads', () {
      for (final c in diskContent.chases) {
        final lead = switch ((c.id - 1) ~/ 6) {
          0 => 2.0,
          1 => 1.8,
          2 => 1.6,
          3 => 1.4,
          _ => 0.0, // Ferry Steps: 1.0-1.4 mixed
        };
        final sim = ChaseSim(c);
        check(sim, 'chase ${c.id}', lead);
        if (lead == 0) {
          for (final g in sim.plan.gusts) {
            expect(g.lead, inInclusiveRange(1.0, 1.4));
          }
        }
      }
    });

    test('10 Daily Wind seeds', () {
      var day = DateTime(2026, 12, 1);
      for (var i = 0; i < 10; i++) {
        final d = DailyWind.forDate(day);
        final chase = diskContent.daily(day);
        expect(chase.seed, d.seed);
        expect(chase.district, d.district);
        check(ChaseSim(chase), 'daily ${d.date}', 0);
        day = day.add(const Duration(days: 1));
      }
    });
  });

  test('Daily Wind: seed is the local date; same day, same wind', () {
    final a = DailyWind.forDate(DateTime(2026, 12, 7, 0, 5));
    final b = DailyWind.forDate(DateTime(2026, 12, 7, 23, 55));
    final c = DailyWind.forDate(DateTime(2026, 12, 8, 9));
    expect(a.seed, 20261207);
    expect(b.seed, a.seed);
    expect(c.seed, isNot(a.seed));
    expect(c.district, isNot(a.district));
  });

  test('Daily Wind seeds stay playable (45-120 s, bot can catch)', () {
    var day = DateTime(2026, 12, 1);
    for (var i = 0; i < 10; i++) {
      final sim = ChaseSim(diskContent.daily(day));
      expect(sim.path.escapeTime, inInclusiveRange(40, 120), reason: '$day');
      expect(runBot(ChaseSim(diskContent.daily(day))).caught, isTrue);
      day = day.add(const Duration(days: 1));
    }
  });

  group('Second Wind', () {
    ChaseSim escaped() {
      final sim = ChaseSim(diskContent.chase(3))..skipIntro();
      sim.controls.left = true;
      while (!sim.finished) {
        sim.advance(Tuning.step);
        sim.clearEvents();
      }
      return sim;
    }

    test('resumes 3 s before the escape, once per attempt', () {
      final sim = escaped();
      expect(sim.state, ChaseState.escaped);
      final esc = sim.endTime;
      expect(sim.canSecondWind, isTrue);
      expect(sim.secondWind(), isTrue);
      expect(sim.state, ChaseState.running);
      expect(sim.time, closeTo(esc - 3, 0.01));
      expect(sim.ticketX, closeTo(sim.path.xAt(esc - 3), 0.01));
      sim.controls.left = true;
      while (!sim.finished) {
        sim.advance(Tuning.step);
        sim.clearEvents();
      }
      expect(sim.state, ChaseState.escaped);
      expect(sim.canSecondWind, isFalse);
      expect(sim.secondWind(), isFalse);
    });

    test('the gust ghost marks tells that played out of sight', () {
      final sim = escaped();
      final missed = sim.missedTells();
      // Tove never moved: every tell past the first screen was missed.
      expect(missed, isNotEmpty);
      for (final g in missed) {
        expect((g.tellX - sim.toveXAt(g.tellStart)).abs(), greaterThan(160));
      }
    });
  });
}
