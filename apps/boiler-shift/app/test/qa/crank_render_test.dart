// QA (attempt 1): precheck C2 / spec AC 2 as rendered, not just as data.
// "The wrench is seated on the valve nut and turns the valve wheel."
// "Crank frames: the wrench stays on the nut; only the valve wheel visibly
// turns." These tests place Ebba where ShiftSim puts her while cranking and
// composite the real sprite over the real valve tile, exactly as
// RoomPainter does (Ebba drawn after the tiles, anchored at x - 8, y - 24).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:boiler_shift/game/render/sheets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

class _Rgba {
  _Rgba(this.w, this.h, this.px);
  final int w;
  final int h;
  final Uint8List px;
  int alpha(int x, int y) => px[(y * w + x) * 4 + 3];
  List<int> rgba(int x, int y) =>
      px.sublist((y * w + x) * 4, (y * w + x) * 4 + 4);
}

Future<_Rgba> _load(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  return _Rgba(img.width, img.height, data!.buffer.asUint8List());
}

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

/// Puts Ebba at gauge [g]'s valve and holds Crank until she is cranking.
ShiftSim _cranking(int shift, int g) {
  final room = diskContent.shift(shift);
  final sim = ShiftSim(room);
  final spec = room.gauges[g];
  sim.x = spec.valveX * Tuning.tile + Tuning.tile / 2;
  sim.y = spec.valveRow * Tuning.tile;
  sim.grounded = true;
  sim.pressure[g] = 50;
  sim.controls.crank = true;
  for (var i = 0; i < 12; i++) {
    sim.step(Tuning.step);
  }
  expect(sim.pose, Pose.crank);
  expect(sim.crankGauge, g);
  return sim;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ebbaMeta = _json('assets/images/ebba.json');
  final jaw = (ebbaMeta['crank_wrench_jaw'] as List).cast<int>();
  final crankRow =
      ((ebbaMeta['animations'] as Map)['crank'] as Map)['row'] as int;
  final valveFrames =
      ((_json('assets/images/tiles.json')['frames'] as Map)['valve'] as List)
          .map((e) => (e as List).cast<int>())
          .toList();

  test(
    'crank: the wrench jaw sits on the valve nut (facing right and left)',
    () {
      for (final shift in [1, 11, 30]) {
        final room = diskContent.shift(shift);
        for (var g = 0; g < room.gauges.length; g++) {
          final sim = _cranking(shift, g);
          final spec = room.gauges[g];
          final left = (sim.x - Sheets.ebbaW / 2).roundToDouble();
          final top = (sim.y - Sheets.ebbaH).roundToDouble();
          // Facing left uses the mirrored sheet.
          final jx = sim.facing >= 0
              ? left + jaw[0] + 0.5
              : left + (Sheets.ebbaW - 1 - jaw[0]) + 0.5;
          final jy = top + jaw[1] + 0.5;
          final vx = spec.valveX * Tuning.tile;
          final vy = (spec.valveRow - 1) * Tuning.tile;
          final onValve =
              jx >= vx &&
              jx < vx + Tuning.tile &&
              jy >= vy &&
              jy < vy + Tuning.tile;
          expect(
            onValve,
            isTrue,
            reason:
                'shift $shift gauge $g: jaw at ($jx, $jy), valve tile '
                '($vx..${vx + 8}, $vy..${vy + 8})',
          );
        }
      }
    },
  );

  test('crank: the turning valve wheel stays visible (>= 50 % of its '
      'pixels not covered by Ebba)', () async {
    final ebba = await _load('assets/images/ebba.png');
    final tiles = await _load('assets/images/tiles.png');
    final sim = _cranking(1, 0);
    final spec = sim.room.gauges[0];
    final left = (sim.x - Sheets.ebbaW / 2).round();
    final top = (sim.y - Sheets.ebbaH).round();
    final vx = spec.valveX * Tuning.tile.toInt();
    final vy = (spec.valveRow - 1) * Tuning.tile.toInt();
    for (var f = 0; f < 4; f++) {
      final vf = valveFrames[f];
      var valvePx = 0;
      var visible = 0;
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 8; x++) {
          if (tiles.alpha(vf[0] + x, vf[1] + y) == 0) continue;
          valvePx++;
          final sx = vx + x - left;
          final sy = vy + y - top;
          final covered =
              sx >= 0 &&
              sx < 16 &&
              sy >= 0 &&
              sy < 24 &&
              ebba.alpha(f * 16 + sx, crankRow * 24 + sy) > 0;
          if (!covered) visible++;
        }
      }
      expect(
        visible / valvePx,
        greaterThanOrEqualTo(0.5),
        reason:
            'crank frame $f: only $visible of $valvePx valve pixels '
            'are visible; Ebba hides the wheel that is meant to turn',
      );
    }
  });

  test(
    'crank: wrench head pixels are identical in every crank frame',
    () async {
      final ebba = await _load('assets/images/ebba.png');
      // Wrench head and shaft: copper pixels right of the body (x 13-15).
      for (var f = 1; f < 4; f++) {
        for (var y = 0; y < 24; y++) {
          for (var x = 13; x < 16; x++) {
            expect(
              ebba.rgba(f * 16 + x, crankRow * 24 + y),
              ebba.rgba(x, crankRow * 24 + y),
              reason: 'frame $f pixel ($x, $y)',
            );
          }
        }
      }
    },
  );

  test('no hammer, swing or strike frames in any sheet', () {
    for (final f in Directory(
      'assets/images',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final t = f.readAsStringSync().toLowerCase();
      for (final w in ['hammer', 'swing', 'strike', 'smash', 'whack']) {
        expect(t.contains('"$w'), isFalse, reason: '${f.path}: $w');
      }
    }
    final anims = (ebbaMeta['animations'] as Map).keys.toSet();
    expect(anims, {'idle', 'run', 'climb', 'jump', 'crank', 'stagger', 'hop'});
  });
}
