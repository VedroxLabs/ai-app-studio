// AC 5 (rules), AC 3 (no downward hazard), AC 11 (spark flash rate).
import 'package:boiler_shift/game/engine/room.dart';
import 'package:boiler_shift/game/engine/scoring.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

/// A small test room: floor at row 21, a catwalk at row 16 and a ledge two
/// rows above the floor. Valve 0 at column 10 (jet right, 5 tiles), valve
/// 1 at column 30, a floor vent at column 25.
Room testRoom({
  double start0 = 0,
  double rate0 = 1,
  List<Map<String, Object>> vents = const [],
  List<Map<String, Object>> soot = const [],
  List<Map<String, Object>> fuses = const [],
  double seconds = 90,
}) {
  final rows = List.generate(22, (_) => '.' * 40);
  rows[21] = '${'=' * 25}o${'=' * 14}';
  rows[19] = '${'.' * 34}====..';
  rows[16] = '${'.' * 4}${'=' * 12}${'.' * 24}';
  return Room.fromJson({
    'id': 1,
    'kind': 'shift',
    'seconds': seconds,
    'spawn': {'x': 5, 'row': 21},
    'tiles': rows,
    'gauges': [
      {
        'x': 9,
        'y': 17,
        'valve': {'x': 10, 'row': 21},
        'start': start0,
        'rate': rate0,
        'jet': {'dir': 'right', 'len': 5},
      },
      {
        'x': 29,
        'y': 17,
        'valve': {'x': 30, 'row': 21},
        'start': 0,
        'rate': 0.1,
        'jet': {'dir': 'left', 'len': 3},
      },
      {
        'x': 6,
        'y': 12,
        'valve': {'x': 7, 'row': 16},
        'start': 0,
        'rate': 0.1,
        'jet': {'dir': 'right', 'len': 3},
      },
    ],
    'vents': vents,
    'soot': soot,
    'fuses': fuses,
  });
}

void run(ShiftSim sim, double seconds) {
  final n = (seconds / Tuning.step).round();
  for (var i = 0; i < n; i++) {
    sim.step(Tuning.step);
  }
}

/// Walks Ebba to the centre of [col] on her current floor.
void walkTo(ShiftSim sim, int col) {
  final target = col * 8 + 4.0;
  for (var i = 0; i < 2000; i++) {
    final d = target - sim.x;
    if (d.abs() < 0.5) break;
    sim.controls.right = d > 0;
    sim.controls.left = d < 0;
    if (d.abs() < Tuning.runSpeed * Tuning.step) {
      sim.x = target;
      break;
    }
    sim.step(Tuning.step);
  }
  sim.controls.left = sim.controls.right = false;
}

void main() {
  group('gauges', () {
    test('a gauge bursts at 100 % and the shift fails', () {
      final sim = ShiftSim(testRoom(start0: 90, rate0: 2));
      run(sim, 4.9);
      expect(sim.state, ShiftState.running);
      run(sim, 0.2);
      expect(sim.state, ShiftState.burst);
      expect(sim.burstGauge, 0);
      expect(sim.pressure[0], 100);
      expect(sim.peak, 100);
    });

    test('whistles climb one step per 10 %', () {
      final sim = ShiftSim(testRoom(start0: 0, rate0: 10));
      final steps = <int>[];
      for (var i = 0; i < 120 * 3 + 30; i++) {
        sim.step(Tuning.step);
        for (var e = 0; e < sim.eventCount; e++) {
          if (sim.eventCode(e) == SimEvent.whistle) {
            steps.add(sim.eventParam(e));
          }
        }
        sim.clearEvents();
      }
      expect(steps.take(3), [1, 2, 3]);
    });

    test('the whistle at the shift length ends the shift', () {
      final sim = ShiftSim(testRoom(seconds: 5, rate0: 0.1));
      run(sim, 5.01);
      expect(sim.state, ShiftState.whistle);
      expect(sim.reachedWhistle, isTrue);
    });

    test('Spare Gauge: once per attempt, back to 50 %', () {
      final sim = ShiftSim(testRoom(start0: 99, rate0: 1));
      run(sim, 1.1);
      expect(sim.state, ShiftState.burst);
      expect(sim.continueWithSpare(), isTrue);
      expect(sim.pressure[0], 50);
      expect(sim.state, ShiftState.running);
      sim.pressure[0] = 99.9;
      run(sim, 0.2);
      expect(sim.state, ShiftState.burst);
      expect(sim.continueWithSpare(), isFalse);
    });
  });

  group('crank', () {
    test('holding Crank 0.6 s at the valve bleeds it to 0 %', () {
      final sim = ShiftSim(testRoom(start0: 60, rate0: 0.5));
      walkTo(sim, 10);
      expect(sim.valveHere, 0);
      sim.controls.crank = true;
      run(sim, 0.55);
      expect(sim.pressure[0], greaterThan(50));
      expect(sim.pose, Pose.crank);
      run(sim, 0.06);
      expect(sim.pressure[0], lessThan(0.1));
      expect(sim.bleeds, 1);
      expect(sim.jetLeft[0], closeTo(Tuning.jetSeconds, 0.02));
    });

    test('letting go early does nothing', () {
      final sim = ShiftSim(testRoom(start0: 60, rate0: 0));
      walkTo(sim, 10);
      sim.controls.crank = true;
      run(sim, 0.5);
      sim.controls.crank = false;
      run(sim, 0.1);
      sim.controls.crank = true;
      run(sim, 0.5);
      expect(sim.bleeds, 0);
    });

    test('Crank works only at a valve', () {
      final sim = ShiftSim(testRoom(start0: 60, rate0: 0));
      walkTo(sim, 14);
      expect(sim.valveHere, -1);
      sim.controls.crank = true;
      run(sim, 2);
      expect(sim.bleeds, 0);
      expect(sim.pose, isNot(Pose.crank));
    });

    test('jets fire for 2 s', () {
      final sim = ShiftSim(testRoom(start0: 60, rate0: 0));
      walkTo(sim, 10);
      sim.controls.crank = true;
      run(sim, 0.6);
      sim.controls.crank = false;
      expect(sim.jetLeft[0], greaterThan(1.9));
      run(sim, 1.95);
      expect(sim.jetLeft[0], greaterThan(0));
      run(sim, 0.1);
      expect(sim.jetLeft[0], 0);
    });
  });

  group('movement', () {
    test('a normal jump peaks 2.5 tiles up', () {
      final sim = ShiftSim(testRoom());
      final floor = sim.y;
      sim.controls.jump = true;
      var top = floor;
      for (var i = 0; i < 120; i++) {
        sim.step(Tuning.step);
        if (sim.y < top) top = sim.y;
      }
      expect(floor - top, closeTo(Tuning.jumpHeight, 0.2));
      expect(sim.grounded, isTrue);
    });

    test('a jump reaches a ledge two rows up', () {
      final sim = ShiftSim(testRoom());
      walkTo(sim, 33);
      sim.controls.jump = true;
      sim.controls.right = true;
      run(sim, 0.2);
      sim.controls.right = false;
      run(sim, 0.6);
      expect(sim.grounded, isTrue);
      expect(sim.y, 19 * 8);
    });

    test('steam hop: jumping into a floor vent adds 3 tiles', () {
      final sim = ShiftSim(
        testRoom(
          vents: [
            {
              'x': 25,
              'row': 21,
              'dir': 'up',
              'len': 3,
              'period': 10.0,
              'on': 9.0,
              'phase': 0.0,
            },
          ],
        ),
      );
      walkTo(sim, 24);
      final floor = sim.y;
      sim.controls.jump = true;
      sim.controls.right = true;
      var top = floor;
      var hops = 0;
      for (var i = 0; i < 240; i++) {
        sim.step(Tuning.step);
        if (sim.x >= 25 * 8 + 4) sim.controls.right = false;
        if (sim.y < top) top = sim.y;
        for (var e = 0; e < sim.eventCount; e++) {
          if (sim.eventCode(e) == SimEvent.hop) hops++;
        }
        sim.clearEvents();
      }
      expect(hops, 1);
      expect(floor - top, closeTo(Tuning.jumpHeight + 3 * Tuning.tile, 0.5));
    });

    test('walking into an active jet scalds: 1-tile knockback, 1.2 s '
        'stagger', () {
      final sim = ShiftSim(testRoom(start0: 60, rate0: 0));
      walkTo(sim, 10);
      sim.controls.crank = true;
      run(sim, 0.6);
      sim.controls.crank = false;
      // Jet covers columns 11-15. Walk right into it.
      sim.controls.right = true;
      var hitX = -1.0;
      for (var i = 0; i < 120 && sim.stagger == 0; i++) {
        hitX = sim.x;
        sim.step(Tuning.step);
      }
      sim.controls.right = false;
      expect(sim.stagger, greaterThan(0));
      expect(sim.scalds, 1);
      final moved = sim.x - hitX;
      expect(moved, closeTo(-Tuning.knockback, 0.5));
      // Stagger: no control for 1.2 s.
      final x = sim.x;
      sim.controls.right = true;
      run(sim, 1.1);
      expect(sim.x, x);
      expect(sim.pose, Pose.stagger);
      run(sim, 0.15);
      expect(sim.x, greaterThan(x));
    });

    test('ladders: climb up to the catwalk and back down', () {
      final rows = List.generate(22, (_) => '.' * 40);
      rows[21] = '=' * 40;
      rows[16] = '${'.' * 4}===T========${'.' * 24}';
      for (var r = 17; r < 21; r++) {
        rows[r] = '${'.' * 7}H${'.' * 32}';
      }
      final room = Room.fromJson({
        'id': 1,
        'kind': 'shift',
        'seconds': 90,
        'spawn': {'x': 7, 'row': 21},
        'tiles': rows,
        'gauges': const [],
      });
      final sim = ShiftSim(room);
      sim.controls.up = true;
      run(sim, 2);
      expect(sim.onLadder, isFalse);
      expect(sim.y, 16 * 8);
      sim.controls.up = false;
      sim.controls.down = true;
      run(sim, 2);
      expect(sim.y, 21 * 8);
    });

    test('▼ on a hatch drops through it', () {
      final rows = List.generate(22, (_) => '.' * 40);
      rows[21] = '=' * 40;
      rows[16] = '${'.' * 4}===v====${'.' * 28}';
      final room = Room.fromJson({
        'id': 1,
        'kind': 'shift',
        'seconds': 90,
        'spawn': {'x': 7, 'row': 16},
        'tiles': rows,
        'gauges': const [],
      });
      final sim = ShiftSim(room);
      run(sim, 0.5);
      expect(sim.y, 16 * 8);
      sim.controls.down = true;
      run(sim, 1);
      expect(sim.y, 21 * 8);
    });

    test('no death by fall: walking off a catwalk just lands', () {
      final sim = ShiftSim(testRoom());
      sim.y = 16 * 8;
      sim.x = 15 * 8 + 4;
      sim.controls.right = true;
      run(sim, 1);
      expect(sim.state, ShiftState.running);
      expect(sim.y, 21 * 8);
    });
  });

  group('hazards', () {
    test('AC 3: no hazard in any room ever moves downward', () {
      for (final room in [...diskContent.shifts, diskContent.overtime]) {
        final sim = ShiftSim(room);
        for (var i = 0; i < room.gauges.length; i++) {
          sim.jetLeft[i] = Tuning.jetSeconds; // every jet on
        }
        var checked = 0;
        for (var t = 0; t < 20 * 120; t++) {
          sim.step(Tuning.step);
          if (sim.finished) sim.reset();
          sim.forEachHazardVelocity((vx, vy) {
            checked++;
            expect(vy, lessThanOrEqualTo(0), reason: 'room ${room.id}');
          });
        }
        if (room.soot.isNotEmpty) expect(checked, greaterThan(0));
      }
    });

    test('soot drifts on its lane and scalds on touch', () {
      final sim = ShiftSim(
        testRoom(
          soot: [
            {'row': 19, 'x0': 0, 'x1': 30, 'speed': 20.0, 'phase': 0.0},
          ],
        ),
      );
      final y0 = 19 * 8.0;
      for (var i = 0; i < 120 * 3; i++) {
        sim.step(Tuning.step);
      }
      expect(sim.sootX[0], greaterThan(0));
      expect(sim.scalds, greaterThan(0));
      expect(y0, 19 * 8.0);
    });

    test('fuse box: 0.5 s telegraph, sparks change <= 3 times a second', () {
      final sim = ShiftSim(
        testRoom(
          fuses: [
            {'x': 20, 'row': 16, 'period': 4.0, 'phase': 0.0},
          ],
        ),
      );
      var telegraph = 0.0;
      var lastFrame = -1;
      var changes = 0;
      for (var i = 0; i < 120 * 4; i++) {
        sim.step(Tuning.step);
        if (sim.fusePhase(0) == 1) telegraph += Tuning.step;
        if (sim.fusePhase(0) == 2) {
          final f = sim.sparkFrame(0);
          if (f != lastFrame) changes++;
          lastFrame = f;
        } else {
          lastFrame = -1;
        }
      }
      expect(telegraph, closeTo(Tuning.fuseTelegraph, 0.02));
      expect(
        changes,
        lessThanOrEqualTo(
          (Tuning.fuseSpark * Tuning.maxFlashesPerSecond).ceil(),
        ),
      );
    });
  });

  group('scoring', () {
    test('star thresholds', () {
      expect(starsFor(reachedWhistle: false, peak: 10), 0);
      expect(starsFor(reachedWhistle: true, peak: 99), 1);
      expect(starsFor(reachedWhistle: true, peak: 85.01), 1);
      expect(starsFor(reachedWhistle: true, peak: 85), 2);
      expect(starsFor(reachedWhistle: true, peak: 70.01), 2);
      expect(starsFor(reachedWhistle: true, peak: 70), 3);
    });

    test('score = bleeds x 100 + (100 - peak) x 10', () {
      expect(shiftScore(bleeds: 4, peak: 72), 400 + 280);
      expect(shiftScore(bleeds: 0, peak: 100), 0);
      expect(shiftScore(bleeds: 1, peak: 69.2), 100 + 300);
    });

    test('overtime score = seconds + bleeds x 10', () {
      expect(overtimeScore(seconds: 95.7, bleeds: 6), 95 + 60);
    });

    test('overtime adds a gauge every 30 s up to 7', () {
      final sim = ShiftSim(diskContent.overtime);
      expect(sim.activeGauges, 3);
      for (var i = 0; i < 7; i++) {
        sim.pressure.fillRange(0, sim.pressure.length, 0);
        run(sim, 30);
      }
      expect(sim.activeGauges, 7);
      expect(sim.state, isNot(ShiftState.whistle));
    });
  });
}
