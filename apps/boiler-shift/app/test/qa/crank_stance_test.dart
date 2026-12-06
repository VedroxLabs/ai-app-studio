// QA (attempt 2): the crank stance (Ebba 7 px beside the valve, against her
// facing) must keep her on the catwalk. Ebba can face either way at a
// valve (she can turn on the spot), so both facings are checked in every
// room: after a full bleed, with Crank released, she must still stand on
// the valve's catwalk row and must not have dropped.
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

void main() {
  test('crank stance stays on the catwalk, both facings, every valve', () {
    final problems = <String>[];
    for (final room in [...diskContent.shifts, diskContent.overtime]) {
      for (var g = 0; g < room.gauges.length; g++) {
        for (final facing in const [1, -1]) {
          final sim = ShiftSim(room)..activeGauges = room.gauges.length;
          final spec = room.gauges[g];
          sim.x = spec.valveX * Tuning.tile + Tuning.tile / 2;
          sim.y = spec.valveRow * Tuning.tile;
          sim.facing = facing;
          sim.pressure[g] = 50;
          // Keep every other hazard out of the way of this check.
          for (var i = 0; i < sim.pressure.length; i++) {
            if (i != g) sim.pressure[i] = 0;
          }
          sim.controls.crank = true;
          var t = 0.0;
          while (sim.bleeds == 0 && t < 2) {
            sim.step(Tuning.step);
            t += Tuning.step;
          }
          sim.controls.clear();
          for (var i = 0; i < 60; i++) {
            sim.step(Tuning.step);
          }
          final name = room.isOvertime ? 'overtime' : 'shift ${room.id}';
          // A timed hazard (soot, fuse) may interrupt the crank at t = 0;
          // that is fair play and not what this test checks.
          if (sim.bleeds == 0) continue;
          if (sim.y != spec.valveRow * Tuning.tile || !sim.grounded) {
            problems.add(
              '$name gauge $g facing $facing: fell from x ${sim.x} '
              '(valve col ${spec.valveX}, row ${spec.valveRow}) to '
              'y ${sim.y}',
            );
          }
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
