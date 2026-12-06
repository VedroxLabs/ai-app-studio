// AC 10: 7 gauges and all jets on stay well inside a 60 fps frame; the
// sprite batches never overflow (fixed buffers, no per-frame growth).
// The 60 fps low-end device run itself is a QA profile run.
import 'dart:ui' as ui;

import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:boiler_shift/game/render/room_painter.dart';
import 'package:boiler_shift/game/render/sheets.dart';
import 'package:flame/cache.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../disk.dart';

void main() {
  testWidgets('overtime, 7 gauges, every jet and vent on: sim + paint '
      '<= 4 ms a frame', (tester) async {
    await tester.runAsync(() async {
      final sheets = await Sheets.load(Images(), rootBundle);
      final room = diskContent.overtime;
      final sim = ShiftSim(room)..activeGauges = 7;
      final painter = RoomPainter(sheets, room);
      void frame() {
        for (var i = 0; i < room.gauges.length; i++) {
          sim.jetLeft[i] = Tuning.jetSeconds;
          sim.pressure[i] = 40;
        }
        sim.advance(1 / 60);
        sim.clearEvents();
        final rec = ui.PictureRecorder();
        painter.paint(ui.Canvas(rec), sim, label: 'OVERTIME');
        rec.endRecording().dispose();
      }

      for (var i = 0; i < 60; i++) {
        frame(); // warm up
      }
      final sw = Stopwatch()..start();
      const n = 600;
      for (var i = 0; i < n; i++) {
        frame();
      }
      sw.stop();
      final ms = sw.elapsedMicroseconds / n / 1000;
      expect(ms, lessThanOrEqualTo(4), reason: '$ms ms per frame');
      expect(sim.state, ShiftState.running);
    });
  });
}
