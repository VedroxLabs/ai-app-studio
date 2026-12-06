// QA attempt 2: the contact-sheet render rule [B2] after the attempt-1 fix.
// Inside the film's latitude nothing clips or blocks; past the edge the
// clipped (blocked) area appears and grows; brightness never reverses as
// the error grows.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/render/scene_colors.dart';
import 'package:meterless/game/render/scene_geometry.dart';

import '../helpers.dart';

void main() {
  test(
    'inside latitude: no layer clips or blocks, on every film and scene',
    () {
      for (final f in Film.values) {
        for (final a in content.scenes.values) {
          for (var e = -9; e <= 9; e++) {
            if (gradeThirds(e, f) == Grade.miss) continue;
            final c = developedColors(a, e, f);
            expect(c.count(ToneState.clipped), 0, reason: '${f.id} ${a.id} $e');
            expect(c.count(ToneState.blocked), 0, reason: '${f.id} ${a.id} $e');
          }
        }
      }
    },
  );

  test('one stop past either edge: every scene shows clipping / blocking', () {
    for (final f in Film.values) {
      final over = (f.over * 3).floor() + 3;
      final under = -((f.under * 3).floor() + 3);
      expect(gradeThirds(over, f), Grade.miss);
      expect(gradeThirds(under, f), Grade.miss);
      for (final a in content.scenes.values) {
        expect(
          developedColors(a, over, f).count(ToneState.clipped),
          greaterThan(0),
          reason: '${f.id} ${a.id} +$over/3',
        );
        expect(
          developedColors(a, under, f).count(ToneState.blocked),
          greaterThan(0),
          reason: '${f.id} ${a.id} $under/3',
        );
      }
    }
  });

  test('clipped and blocked areas only grow past the edge (per third)', () {
    for (final f in Film.values) {
      for (final a in content.scenes.values) {
        var c = 0, b = 0;
        for (var e = 0; e <= 15; e++) {
          final n = developedColors(a, e, f).count(ToneState.clipped);
          final m = developedColors(a, -e, f).count(ToneState.blocked);
          expect(n, greaterThanOrEqualTo(c), reason: '${f.id} ${a.id} +$e');
          expect(m, greaterThanOrEqualTo(b), reason: '${f.id} ${a.id} -$e');
          c = n;
          b = m;
        }
      }
    }
  });

  test('every layer gets lighter (never darker) as the error grows', () {
    for (final f in Film.values) {
      for (final a in content.scenes.values) {
        for (final layer in Layer.values) {
          double? last;
          for (var e = -12; e <= 12; e++) {
            final col = developedColors(a, e, f).byLayer[layer.index];
            if (col == null) break;
            final l = HSLColor.fromColor(col).lightness;
            if (last != null) {
              expect(
                l,
                greaterThanOrEqualTo(last - 1e-6),
                reason: '${f.id} ${a.id} ${layer.name} at $e/3',
              );
            }
            last = l;
          }
        }
      }
    }
  });

  test('pure white / black only for clipped / blocked layers', () {
    for (final f in Film.values) {
      for (final a in content.scenes.values) {
        for (var e = -12; e <= 12; e++) {
          if (e == 0) continue;
          final c = developedColors(a, e, f);
          for (final layer in Layer.values) {
            final col = c.byLayer[layer.index];
            if (col == null) continue;
            final st = c.states[layer.index];
            if (col == const Color(0xFFFFFFFF)) {
              expect(st, ToneState.clipped, reason: '${a.id} ${layer.name} $e');
            }
            if (col == const Color(0xFF000000)) {
              expect(st, ToneState.blocked, reason: '${a.id} ${layer.name} $e');
            }
          }
        }
      }
    }
  });

  test('the eye view on Shoot (hidden ±⅓) never clips or blocks', () {
    for (final a in content.scenes.values) {
      for (final h in [-1, 0, 1]) {
        final c = eyeColors(a, h);
        expect(c.count(ToneState.clipped), 0, reason: '${a.id} $h');
        expect(c.count(ToneState.blocked), 0, reason: '${a.id} $h');
      }
    }
  });
}
