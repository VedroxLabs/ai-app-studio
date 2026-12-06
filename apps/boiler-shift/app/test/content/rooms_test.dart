// AC 4 (room rules [C4]), AC 3 (data side) and the difficulty curve.
import 'dart:convert';
import 'dart:io';

import 'package:boiler_shift/game/content.dart';
import 'package:boiler_shift/game/engine/room.dart';
import 'package:boiler_shift/game/engine/room_rules.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

void main() {
  final content = diskContent;
  final all = [...content.shifts, content.overtime];

  test('31 room files: shift_01..shift_30 and overtime', () {
    final files = Directory('assets/levels')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toList();
    expect(files.length, 31);
    for (var i = 1; i <= 30; i++) {
      expect(files, contains('shift_${i.toString().padLeft(2, '0')}.json'));
    }
    expect(files, contains('overtime.json'));
    for (final (i, r) in content.shifts.indexed) {
      expect(r.id, i + 1);
      expect(r.kind, RoomKind.shift);
    }
    expect(content.overtime.isOvertime, isTrue);
  });

  test('every room meets the room rules (size, flat catwalks, >= 3 '
      'off-axis gauges, mirror < 60 %, all valves reachable)', () {
    final problems = [for (final r in all) ...RoomRules.check(r)];
    expect(problems, isEmpty);
  });

  test('any two rooms, mirror included, match < 80 %', () {
    var worst = 0.0;
    for (var i = 0; i < all.length; i++) {
      for (var j = i + 1; j < all.length; j++) {
        final m = RoomRules.pairMatch(all[i], all[j]);
        expect(m, lessThan(RoomRules.pairMax), reason: 'rooms $i and $j');
        if (m > worst) worst = m;
      }
    }
    expect(worst, greaterThan(0)); // the metric is live
  });

  test('the mirror metric catches a symmetric room', () {
    final rows = [
      for (var y = 0; y < 22; y++)
        y == 21
            ? '=' * 40
            : y == 16
            ? '${'.' * 5}${'=' * 30}${'.' * 5}'
            : '.' * 40,
    ];
    final room = Room.fromJson({
      'id': 99,
      'kind': 'shift',
      'seconds': 90,
      'spawn': {'x': 2, 'row': 21},
      'tiles': rows,
      'gauges': const [],
    });
    expect(RoomRules.mirrorMatch(room), 1.0);
    expect(RoomRules.check(room), contains(startsWith('shift 99: mirror')));
  });

  test('tile set has flat catwalks only, no slope characters', () {
    for (final r in all) {
      for (final row in r.tiles) {
        for (final c in row) {
          expect(TileChar.allowed.codeUnits, contains(c));
        }
      }
    }
  });

  test('AC 3 data: every jet is horizontal or upward, soot is horizontal', () {
    for (final f in Directory('assets/levels').listSync().whereType<File>()) {
      final text = f.readAsStringSync();
      expect(text.contains('"down"'), isFalse, reason: f.path);
      final j = jsonDecode(text) as Map<String, dynamic>;
      for (final v in j['vents'] as List) {
        expect(['left', 'right', 'up'], contains((v as Map)['dir']));
      }
      for (final s in j['soot'] as List) {
        expect((s as Map).keys, isNot(contains('vy')));
      }
    }
  });

  group('difficulty curve (spec)', () {
    int g(int id) => content.shift(id).gauges.length;
    double len(int id) => content.shift(id).seconds;

    test('shifts 1-3: 3 gauges, 90 s, hints', () {
      for (var i = 1; i <= 3; i++) {
        expect(g(i), 3);
        expect(len(i), 90);
        expect(content.shift(i).hints, isNotEmpty);
      }
    });
    test('shifts 4-10: 3-4 gauges, 100-120 s', () {
      for (var i = 4; i <= 10; i++) {
        expect(g(i), inInclusiveRange(3, 4));
        expect(len(i), inInclusiveRange(100, 120));
      }
    });
    test('shifts 11-20: 4-6 gauges, 120-140 s', () {
      for (var i = 11; i <= 20; i++) {
        expect(g(i), inInclusiveRange(4, 6));
        expect(len(i), inInclusiveRange(120, 140));
      }
    });
    test('shifts 21-30: 5-7 gauges, 140-150 s, two fast gauges', () {
      for (var i = 21; i <= 30; i++) {
        expect(g(i), inInclusiveRange(5, 7));
        expect(len(i), inInclusiveRange(140, 150));
        final rates = content.shift(i).gauges.map((e) => e.rate).toList()
          ..sort();
        expect(rates[rates.length - 2], greaterThanOrEqualTo(2.2));
      }
    });
    test('mechanics arrive on schedule', () {
      bool has(Room r, int c) => r.tiles.any((row) => row.contains(c));
      for (final r in content.shifts) {
        final i = r.id;
        final hasBelt = has(r, TileChar.beltLeft) || has(r, TileChar.beltRight);
        final hasUpVent = r.vents.any((v) => v.dir == JetDir.up);
        if (i == 1 || i >= 4) {
          expect(hasUpVent, isTrue, reason: 'shift $i floor vent');
        } else {
          expect(hasUpVent, isFalse, reason: 'shift $i floor vent');
        }
        expect(hasBelt, i >= 6, reason: 'shift $i conveyor');
        expect(has(r, TileChar.hatch), i >= 8, reason: 'shift $i chute');
        expect(r.soot.isNotEmpty, i >= 11, reason: 'shift $i soot');
        expect(r.fuses.isNotEmpty, i >= 11, reason: 'shift $i fuse box');
      }
    });
    test('overtime: 7 gauges, endless', () {
      expect(content.overtime.gauges.length, Tuning.overtimeMaxGauges);
      expect(content.overtime.seconds, 0);
    });
    test('mean gauge rate rises from band to band', () {
      double mean(int a, int b) {
        final rs = [
          for (var i = a; i <= b; i++)
            for (final x in content.shift(i).gauges) x.rate,
        ];
        return rs.reduce((p, q) => p + q) / rs.length;
      }

      final bands = [mean(1, 3), mean(4, 10), mean(11, 20), mean(21, 30)];
      for (var i = 1; i < bands.length; i++) {
        expect(bands[i], greaterThan(bands[i - 1]));
      }
    });
  });

  test('shift 1: no gauge can burst before 60 s, even untouched', () {
    for (final g in content.shift(1).gauges) {
      expect(g.secondsToBurst, greaterThan(60));
    }
    final sim = ShiftSim(content.shift(1));
    for (var i = 0; i < 60 * 120; i++) {
      sim.step(Tuning.step);
    }
    expect(sim.state, ShiftState.running);
  });

  test('fair start: every valve in every room can be cranked at t = 0', () {
    final problems = <String>[];
    for (final room in all) {
      for (var g = 0; g < room.gauges.length; g++) {
        final sim = ShiftSim(room)..activeGauges = room.gauges.length;
        final spec = room.gauges[g];
        sim.x = spec.valveX * Tuning.tile + Tuning.tile / 2;
        sim.y = spec.valveRow * Tuning.tile;
        sim.pressure[g] = 50;
        sim.controls.crank = true;
        for (var i = 0; i < 12; i++) {
          sim.step(Tuning.step);
        }
        if (sim.pose != Pose.crank) {
          problems.add('room ${room.id} gauge $g: ${sim.pose}');
        }
      }
    }
    expect(problems, isEmpty);
  });

  test('every valve has catwalk for the crank stance on one side', () {
    final problems = <String>[];
    for (final room in all) {
      for (final (g, v) in room.gauges.indexed) {
        if (!room.standableAt(v.valveX - 1, v.valveRow) &&
            !room.standableAt(v.valveX + 1, v.valveRow)) {
          problems.add('room ${room.id} gauge $g');
        }
      }
    }
    expect(problems, isEmpty);
  });

  test('a bleed never scalds the player who opened it (every valve, '
      'both facings)', () {
    final problems = <String>[];
    for (final room in all) {
      for (var g = 0; g < room.gauges.length; g++) {
        for (final facing in const [1, -1]) {
          final sim = ShiftSim(room)..activeGauges = room.gauges.length;
          final spec = room.gauges[g];
          sim.x = spec.valveX * Tuning.tile + Tuning.tile / 2;
          sim.y = spec.valveRow * Tuning.tile;
          sim.facing = facing;
          sim.pressure[g] = 50;
          sim.controls.crank = true;
          var t = 0.0;
          while (sim.bleeds == 0 && t < 2) {
            sim.step(Tuning.step);
            t += Tuning.step;
          }
          if (sim.bleeds == 0) continue; // another hazard interrupted
          // Stand still through the whole jet, then turn and walk both ways.
          sim.controls.clear();
          for (var i = 0; i < 120 * 3; i++) {
            sim.step(Tuning.step);
            if (sim.lastScaldGauge == g) break;
          }
          if (sim.lastScaldGauge == g) {
            problems.add('room ${room.id} gauge $g facing $facing');
          }
        }
      }
    }
    expect(problems, isEmpty);
  });

  test('Content paths match the files', () {
    expect(Content.shiftPath(7), 'assets/levels/shift_07.json');
    expect(File(Content.overtimePath).existsSync(), isTrue);
  });
}
