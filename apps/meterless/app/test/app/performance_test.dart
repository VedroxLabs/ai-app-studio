// AC 12: render budget, contact sheet first frame, no per-tick recording.
// The 60 fps low-end device check is a profile run (QA, emulator).
import 'dart:ui' show PictureRecorder;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/render/scene_colors.dart';
import 'package:meterless/game/render/scene_geometry.dart';
import 'package:meterless/game/render/scene_painter.dart';

import '../helpers.dart';

void main() {
  test('scene render <= 8 ms per frame (every archetype, 1080 × 720)', () {
    const size = Size(1080, 720);
    final paint = Paint();
    // Warm up the JIT once.
    for (final a in content.scenes.values) {
      recordScene(size, geometryFor(a, 1), eyeColors(a, 0)).dispose();
    }
    final sw = Stopwatch()..start();
    var n = 0;
    for (final a in content.scenes.values) {
      for (var seed = 100; seed < 110; seed++) {
        // Cold for this seed: geometry and colours built here too.
        final rec = PictureRecorder();
        paintScene(
          Canvas(rec),
          size,
          geometryFor(a, seed),
          eyeColors(a, 0),
          paint,
        );
        rec.endRecording().dispose();
        n++;
      }
    }
    sw.stop();
    final perFrame = sw.elapsedMicroseconds / n / 1000;
    expect(perFrame, lessThanOrEqualTo(8), reason: '$perFrame ms');
  });

  testWidgets('36-frame contact sheet: first frame shown <= 500 ms', (
    tester,
  ) async {
    freshPrefs();
    final ctx = await makeCtx();
    final s = finishedSession(
      content.roll(46),
      av: apertureIndex('f/8'),
      tv: shutterIndex('1/250'),
    );
    await pumpHome(tester, ctx);
    final sw = Stopwatch()..start();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => ContactSheetScreen(ctx: ctx, session: s),
      ),
    );
    await tester.pump();
    sw.stop();
    expect(
      sw.elapsedMilliseconds,
      lessThan(500),
      reason: 'build + layout + paint',
    );
    // Animation time: the first frame is fully developed by 400 ms.
    await tester.pump(ContactSheetScreen.frameFade);
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byKey(const Key('frame-0')),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1);
    final last = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byKey(const Key('frame-35')),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(last.opacity.value, 0, reason: 'the roll develops frame by frame');
    await pumpFor(tester, ContactSheetScreen.developTime);
    expect(last.opacity.value, 1);
  });

  test(
    'colours and geometry are cached (render loop allocates nothing new)',
    () {
      final a = content.scenes['dusk']!;
      expect(identical(eyeColors(a, 0), eyeColors(a, 0)), isTrue);
      expect(identical(geometryFor(a, 3), geometryFor(a, 3)), isTrue);
      expect(
        identical(
          developedColors(a, 2, Film.bw400),
          developedColors(a, 2, Film.bw400),
        ),
        isTrue,
      );
    },
  );
}
