// AC 3 [B2]: the contact-sheet render through the shared tone curve.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/scenes.dart';
import 'package:meterless/game/render/scene_colors.dart';
import 'package:meterless/game/render/scene_geometry.dart';
import 'package:meterless/game/render/scene_painter.dart';
import 'package:meterless/theme/scene_style.dart';

import '../helpers.dart';

void main() {
  final street = content.scenes['clear-side-street']!;

  test('tone curve is S-shaped and monotone, mid-grey 0.46', () {
    expect(toneAt(0), closeTo(0.46, 1e-9));
    expect(toneAt(-10), 0);
    expect(toneAt(10), 1);
    var last = -1.0;
    for (var s = -6.0; s <= 6; s += 0.25) {
      expect(toneAt(s), greaterThanOrEqualTo(last));
      last = toneAt(s);
    }
    // Steeper in the middle than at the ends.
    expect(toneAt(0.5) - toneAt(-0.5), greaterThan(toneAt(5) - toneAt(4)));
  });

  group('e = −2 / 0 / +2 on Slide 100', () {
    SceneColors at(int e) => developedColors(street, e * 3, Film.slide100);

    test('0: nothing clipped or blocked', () {
      final c = at(0);
      expect(
        c.count(ToneState.clipped),
        lessThanOrEqualTo(1),
        reason: 'sun disc only',
      );
      expect(c.count(ToneState.blocked), 0);
      expect(
        c.byLayer[Layer.skyTop.index],
        toneOf(street, Layer.skyTop)!.color,
      );
    });

    test('+2: highlights clip to white', () {
      final c = at(2);
      expect(c.byLayer[Layer.skyTop.index], const Color(0xFFFFFFFF));
      expect(c.byLayer[Layer.skyHorizon.index], const Color(0xFFFFFFFF));
      expect(c.count(ToneState.blocked), 0);
    });

    test('−2: shadows block to black', () {
      final c = at(-2);
      expect(c.byLayer[Layer.buildingShade.index], const Color(0xFF000000));
      expect(c.byLayer[Layer.treeShade.index], const Color(0xFF000000));
      expect(c.count(ToneState.clipped), 0);
      expect(c.byLayer[Layer.skyTop.index], isNot(const Color(0xFF000000)));
    });

    test('lighter when over, darker when under (unclipped layers)', () {
      final l0 = HSLColor.fromColor(at(0).byLayer[Layer.ground.index]!)
          .lightness;
      final lo = HSLColor.fromColor(
        developedColors(
          street,
          2,
          Film.colourNeg400,
        ).byLayer[Layer.ground.index]!,
      ).lightness;
      final lu = HSLColor.fromColor(
        developedColors(
          street,
          -2,
          Film.colourNeg400,
        ).byLayer[Layer.ground.index]!,
      ).lightness;
      expect(lo, greaterThan(l0));
      expect(lu, lessThan(l0));
    });
  });

  test('clipped area grows with each further stop past the edge', () {
    for (final film in Film.values) {
      for (final a in content.scenes.values) {
        var clipped = -1;
        var blocked = -1;
        for (var e = 0; e <= 6; e++) {
          final c = developedColors(a, e * 3, film).count(ToneState.clipped);
          expect(c, greaterThanOrEqualTo(clipped), reason: '${a.id} +$e');
          clipped = c;
          final b = developedColors(a, -e * 3, film).count(ToneState.blocked);
          expect(b, greaterThanOrEqualTo(blocked), reason: '${a.id} −$e');
          blocked = b;
        }
        // Far enough over, everything is white; far enough under, black.
        expect(developedColors(a, 30, film).count(ToneState.normal), 0);
        expect(developedColors(a, -30, film).count(ToneState.normal), 0);
      }
    }
  });

  test('clip edge follows film latitude: wider film clips later', () {
    final cn = developedColors(
      street,
      6,
      Film.colourNeg400,
    ).count(ToneState.clipped);
    final slide = developedColors(
      street,
      6,
      Film.slide100,
    ).count(ToneState.clipped);
    expect(slide, greaterThan(cn));
    expect(kClipStops, 2.5);
    expect(kBlockStops, -2.5);
  });

  for (final e in [-2, 0, 2]) {
    testWidgets('golden: contact frame at e = $e (Slide 100)', (tester) async {
      final frame = FrameSpec(street, 4242, 0);
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: const Key('frame'),
            child: SizedBox(
              width: 300,
              height: 200,
              child: CustomPaint(
                painter: ScenePainter(
                  frame: frame,
                  colors: developedColors(street, e * 3, Film.slide100),
                ),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('frame')),
        matchesGoldenFile(
          'goldens/contact_e${e < 0 ? 'm' : 'p'}${e.abs()}.png',
        ),
      );
    });
  }

  // Keepers stay readable: Colour Neg 400 at +2 and −1 (its latitude edges).
  for (final (e, name) in [(6, 'cn400_p2_keeper'), (-3, 'cn400_m1_keeper')]) {
    testWidgets('golden: $name', (tester) async {
      expect(gradeThirds(e, Film.colourNeg400), Grade.keeper);
      final frame = FrameSpec(street, 4242, 0);
      final colors = developedColors(street, e, Film.colourNeg400);
      expect(colors.count(ToneState.clipped), 0);
      expect(colors.count(ToneState.blocked), 0);
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: const Key('frame'),
            child: SizedBox(
              width: 300,
              height: 200,
              child: CustomPaint(
                painter: ScenePainter(frame: frame, colors: colors),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('frame')),
        matchesGoldenFile('goldens/contact_$name.png'),
      );
    });
  }

  test('a rendered frame at +2 has more pure white pixels than at 0', () async {
    Future<(int, int)> whitesAndBlacks(int e) async {
      final frame = FrameSpec(street, 4242, 0);
      final pic = recordScene(
        const Size(150, 100),
        geometryFor(frame.archetype, frame.seed),
        developedColors(street, e * 3, Film.slide100),
      );
      final img = await pic.toImage(150, 100);
      final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      var w = 0;
      var b = 0;
      for (var i = 0; i < data.lengthInBytes; i += 4) {
        final r = data.getUint8(i),
            g = data.getUint8(i + 1),
            bl = data.getUint8(i + 2);
        if (r == 255 && g == 255 && bl == 255) w++;
        if (r == 0 && g == 0 && bl == 0) b++;
      }
      return (w, b);
    }

    final (w0, b0) = await whitesAndBlacks(0);
    final (wp, _) = await whitesAndBlacks(2);
    final (_, bm) = await whitesAndBlacks(-2);
    expect(wp, greaterThan(w0 + 1000));
    expect(bm, greaterThan(b0 + 500));
  });
}
