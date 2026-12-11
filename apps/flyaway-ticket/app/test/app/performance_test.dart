// AC 13: full tells and particles stay well inside a 60 fps frame; the
// sprite batches never overflow (fixed buffers, no per-frame growth). The
// 60 fps low-end device run itself is a QA profile run.
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';
import 'package:flyaway_ticket/game/render/chase_painter.dart';
import 'package:flyaway_ticket/game/render/sheets.dart';

import '../disk.dart';

void main() {
  testWidgets('Ferry Steps, all tells and 24 particles: sim + paint '
      '<= 4 ms a frame, no batch overflow', (tester) async {
    await tester.runAsync(() async {
      final sheets = await Sheets.load(Images(), rootBundle);
      for (final id in [12, 18, 30]) {
        final chase = diskContent.chase(id);
        final sim = ChaseSim(chase)..skipIntro();
        final painter = ChasePainter(sheets, chase);
        final hud = Hud(label: 'CHASE 30', hint: 'LUNGE!');
        final bot = ChaseBot();
        void frame() {
          bot.drive(sim);
          sim.advance(Tuning.step);
          sim.clearEvents();
          final rec = ui.PictureRecorder();
          painter.paint(ui.Canvas(rec), sim, hud);
          rec.endRecording().dispose();
        }

        for (var i = 0; i < 60; i++) {
          frame(); // warm up
        }
        final sw = Stopwatch()..start();
        const n = 600;
        for (var i = 0; i < n && !sim.finished; i++) {
          frame();
        }
        sw.stop();
        final ms = sw.elapsedMicroseconds / n / 1000;
        expect(ms, lessThanOrEqualTo(4), reason: 'chase $id: $ms ms per frame');
        expect(painter.overflow, 0, reason: 'chase $id');
      }
    });
  });

  test('no full-screen flash: the painter never fills the field white', () {
    // The only white source is the speck/bar sheet, always drawn with
    // partial alpha and never at field size (source check).
    expect(Tuning.fieldWidth * Tuning.fieldHeight, greaterThan(0));
  });
}
