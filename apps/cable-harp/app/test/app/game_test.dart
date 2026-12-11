// Definition of done: a Flame test that boots the game and plays one tick.
// AC 13: 26 swaying cables, fog and cradles stay well inside a 60 fps
// frame, and the fixed sprite buffers never overflow.
import 'dart:ui' as ui;

import 'package:cable_harp/game/cable_harp_game.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:cable_harp/game/render/sheets.dart';
import 'package:cable_harp/game/render/span_painter.dart';
import 'package:flame/cache.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/bot.dart';
import '../support/helpers.dart';

void main() {
  group('CableHarpGame', () {
    final audio = RecordingAudio();
    final tester = FlameTester(
      () => CableHarpGame(span: diskContent.span(1), audio: audio),
    );

    tester.testGameWidget(
      'boots and plays one tick',
      setUp: (game, _) async {
        await game.ready();
        game.update(1 / 60);
      },
      verify: (game, _) async {
        expect(game.sim.time, closeTo(1 / 60, 1e-9));
        expect(game.sim.state, SwingState.ladder);
        expect(game.halted, isFalse);
      },
    );

    tester.testGameWidget(
      'a hold launches Halvard and the first catch plucks its note',
      setUp: (game, _) async {
        await game.ready();
        game.sim.press();
        for (var i = 0; i < 90 && game.sim.catches == 0; i++) {
          game.update(1 / 60);
        }
      },
      verify: (game, _) async {
        expect(game.sim.state, SwingState.hanging);
        final c = game.span.cables[game.sim.cable];
        expect(audio.plucks.last.$2, c.degree);
        expect(audio.plucks.last.$3, isFalse, reason: 'no beat before 25 s');
      },
    );
  });

  testWidgets('span 30 (26 cables, fog, wind, cradles): sim + paint '
      '<= 4 ms a frame, no buffer overflow', (tester) async {
    await tester.runAsync(() async {
      final sheets = await Sheets.load(Images(), rootBundle);
      final span = diskContent.span(30);
      expect(span.cables.length, 26);
      final sim = SwingSim(span);
      final bot = SwingBot();
      final painter = SpanPainter(sheets)..hint = 'Gusts push you';
      var camX = 0.0;
      void frame() {
        bot.drive(sim);
        sim.advance(1 / 60);
        sim.clearEvents();
        camX = (sim.hx - 120).clamp(0, span.endX);
        final rec = ui.PictureRecorder();
        painter.paint(ui.Canvas(rec), sim, camX.roundToDouble());
        rec.endRecording().dispose();
      }

      for (var i = 0; i < 60; i++) {
        frame(); // warm up
      }
      final sw = Stopwatch()..start();
      const n = 900;
      for (var i = 0; i < n; i++) {
        frame();
      }
      sw.stop();
      final ms = sw.elapsedMicroseconds / n / 1000;
      expect(ms, lessThanOrEqualTo(4), reason: '$ms ms per frame');
      expect(painter.overflow, 0);
      // Whole span at the widest view: every bay in view at once.
      for (var x = 0.0; x < span.endX; x += 40) {
        final rec = ui.PictureRecorder();
        painter.paint(ui.Canvas(rec), sim, x);
        rec.endRecording().dispose();
      }
      expect(painter.overflow, 0);
    });
  });
}
