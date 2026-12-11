// QA (attempt 1): crash / ANR risk in the rules engine. Every shipped room
// is played to its end with seeded random input; nothing may throw, Ebba
// stays inside the field, no hazard ever moves downward (AC 3), and long
// frame gaps (app resumed after a pause) are clamped.
import 'dart:math';

import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

void main() {
  final rooms = [...diskContent.shifts, diskContent.overtime];

  test('random play over every room: no throw, Ebba in bounds, no '
      'downward hazard', () {
    for (final room in rooms) {
      final rnd = Random(room.id + 7);
      final sim = ShiftSim(room);
      final seconds = room.isOvertime ? 240.0 : room.seconds + 1;
      var downward = 0;
      var t = 0.0;
      while (t < seconds) {
        if (rnd.nextInt(30) == 0) {
          final c = sim.controls;
          c.left = rnd.nextBool();
          c.right = !c.left && rnd.nextBool();
          c.up = rnd.nextInt(3) == 0;
          c.down = rnd.nextInt(4) == 0;
          c.jump = rnd.nextInt(4) == 0;
          c.crank = rnd.nextInt(3) == 0;
        }
        // Keep the run going through bursts so every second is exercised.
        for (var i = 0; i < sim.pressure.length; i++) {
          if (sim.pressure[i] > 90) sim.pressure[i] = 20;
        }
        sim.advance(1 / 60);
        sim.clearEvents();
        sim.forEachHazardVelocity((vx, vy) {
          if (vy > 0) downward++;
        });
        expect(sim.x, inInclusiveRange(0, Tuning.fieldWidth));
        expect(sim.y, inInclusiveRange(0, Tuning.fieldHeight));
        expect(sim.x.isFinite && sim.y.isFinite, isTrue);
        t += 1 / 60;
      }
      expect(downward, 0, reason: 'room ${room.id}');
    }
  });

  test('a 30 s frame gap runs at most 0.25 s of game time', () {
    final sim = ShiftSim(diskContent.shift(30));
    final steps = sim.advance(30);
    expect(steps, lessThanOrEqualTo((0.25 / Tuning.step).ceil()));
    expect(sim.state, ShiftState.running);
  });

  test('the event queue never overflows into an exception', () {
    final sim = ShiftSim(diskContent.overtime);
    for (var i = 0; i < 120 * 600; i++) {
      sim.step(Tuning.step);
      if (sim.finished) break;
    }
    expect(sim.eventCount, lessThanOrEqualTo(64));
  });
}
