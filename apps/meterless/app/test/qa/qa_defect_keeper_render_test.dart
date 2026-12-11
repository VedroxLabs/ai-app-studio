// QA defect test (kept in the report, not committed): within the film's
// latitude a Keeper must not render clipped. Spec "Contact sheet render":
// highlights clip to white only past the over-latitude edge; shadows block
// to black only past the under edge.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/render/scene_colors.dart';
import 'package:meterless/game/render/scene_geometry.dart';
import 'package:meterless/game/render/scene_painter.dart';

import '../helpers.dart';

void main() {
  test('Keeper frames: no unclipped layer renders as white or black', () {
    final bad = <String>[];
    for (final film in Film.values) {
      for (final a in content.scenes.values) {
        for (var e = -9; e <= 9; e++) {
          if (e == 0 || gradeThirds(e, film) != Grade.keeper) continue;
          final c = developedColors(a, e, film);
          final base = colorsFor(a);
          for (final layer in Layer.values) {
            final col = c.byLayer[layer.index];
            final b0 = base.byLayer[layer.index];
            if (col == null || b0 == null) continue;
            final l = HSLColor.fromColor(col).lightness;
            final l0 = HSLColor.fromColor(b0).lightness;
            if (e > 0 && l >= 0.97 && l0 < 0.85) {
              bad.add('${film.id} ${a.id} ${layer.name} e=$e/3 → white');
            }
            if (e < 0 && l <= 0.03 && l0 > 0.15) {
              bad.add('${film.id} ${a.id} ${layer.name} e=$e/3 → black');
            }
          }
        }
      }
    }
    expect(bad, isEmpty, reason: '${bad.length} cases, e.g. ${bad.take(8)}');
  });

  test('AC 2 frame: clear front-lit street, Colour Neg 400, f/16 1/125 (+2, '
      'Keeper) is not mostly white', () async {
    final a = content.scenes['clear-front-street']!;
    final pic = recordScene(
      const ui.Size(150, 100),
      geometryFor(a, 4242),
      developedColors(a, 6, Film.colourNeg400),
    );
    final img = await pic.toImage(150, 100);
    final d = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    var w = 0;
    for (var i = 0; i < d.lengthInBytes; i += 4) {
      if (d.getUint8(i) >= 245 &&
          d.getUint8(i + 1) >= 245 &&
          d.getUint8(i + 2) >= 245) {
        w++;
      }
    }
    expect(w / 15000, lessThan(0.25));
  });
}
