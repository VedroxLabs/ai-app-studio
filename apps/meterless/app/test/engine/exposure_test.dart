// AC 2: scoring, latitude edges (inclusive), stars, tags.
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/roll_session.dart';
import 'package:meterless/game/engine/rolls.dart';
import 'package:meterless/game/engine/scenes.dart';

import '../helpers.dart';

int ev(String f, String s) => setEv(apertureIndex(f), shutterIndex(s));

/// Error in thirds for [frame] on [film] at a printed setting.
int err(FrameSpec frame, Film film, String f, String s) =>
    frame.targetThirds(film) - ev(f, s);

void main() {
  final street = content.scenes['clear-front-street']!;
  final frame = FrameSpec(street, 1, 0);

  group('dials', () {
    test('index tables cover Av 1..9 and Tv 0..10 in thirds', () {
      expect(apertureLabels, hasLength(25));
      expect(shutterLabels, hasLength(31));
      expect(apertureIndex('f/1.4'), 3);
      expect(apertureIndex('f/16'), 24);
      expect(apertureIndex('f/22'), 27);
      expect(shutterIndex('1 s'), 0);
      expect(shutterIndex('1/125'), 21);
      expect(shutterIndex('1/500'), 27);
      expect(shutterIndex('1/1000'), 30);
      // Full stops sit on multiples of 3.
      for (final f in ['f/2', 'f/2.8', 'f/4', 'f/5.6', 'f/8', 'f/11']) {
        expect(apertureIndex(f) % 3, 0, reason: f);
      }
      for (final s in ['1/2', '1/4', '1/8', '1/15', '1/30', '1/60', '1/250']) {
        expect(shutterIndex(s) % 3, 0, reason: s);
      }
    });
  });

  group('AC 2 scoring', () {
    test('clear front-lit street, Colour Neg 400: f/16 1/500 is Perfect', () {
      final e = err(frame, Film.colourNeg400, 'f/16', '1/500');
      expect(e, 0);
      expect(gradeThirds(e, Film.colourNeg400), Grade.perfect);
    });

    test('f/16 1/125 is +2, Keeper on Colour Neg 400', () {
      final e = err(frame, Film.colourNeg400, 'f/16', '1/125');
      expect(e, 6);
      expect(errorTag(e), '+2');
      expect(gradeThirds(e, Film.colourNeg400), Grade.keeper);
    });

    test('same frame on B&W 400 at +2 is a Miss', () {
      final e = err(frame, Film.bw400, 'f/16', '1/125');
      expect(e, 6);
      expect(gradeThirds(e, Film.bw400), Grade.miss);
    });

    test('Slide 100, EV 15: f/16 1/125 Perfect; f/16 1/250 −1 Miss', () {
      expect(street.ev100, 15);
      final e0 = err(frame, Film.slide100, 'f/16', '1/125');
      expect(e0, 0);
      expect(gradeThirds(e0, Film.slide100), Grade.perfect);
      final e1 = err(frame, Film.slide100, 'f/16', '1/250');
      expect(e1, -3);
      expect(errorTag(e1), '−1');
      expect(gradeThirds(e1, Film.slide100), Grade.miss);
    });

    test('set EV comes from the index, not the printed numbers', () {
      // f/11 (Av 7) at 1/1000 (Tv 10) = EV 17, same as f/16 1/500.
      expect(ev('f/11', '1/1000'), ev('f/16', '1/500'));
      expect(ev('f/16', '1/500'), 51);
    });

    test('target = EV100 + log2(ISO/100) + modifiers', () {
      final back = FrameSpec(content.scenes['clear-back-street']!, 1, 0);
      final side = FrameSpec(content.scenes['hazy-side-grass']!, 1, 1);
      expect(back.targetThirds(Film.colourNeg400), 3 * (15 + 2 - 2));
      expect(side.targetThirds(Film.fastBw1600), 3 * (14 + 4 - 1) + 1);
      expect(
        FrameSpec(
          content.scenes['snow-front']!,
          1,
          -1,
        ).targetThirds(Film.slide100),
        3 * 16 - 1,
      );
    });
  });

  group('latitude edges (inclusive)', () {
    // Exact edges in stops.
    final edges = <Film, (double, double)>{
      Film.slide100: (-0.5, 0.5),
      Film.colourNeg400: (-1, 2),
      Film.bw400: (-1, 1.5),
      Film.fastBw1600: (-1, 1),
    };
    for (final MapEntry(key: film, value: (under, over)) in edges.entries) {
      test('${film.label}: $under/+$over', () {
        expect(film.under, -under);
        expect(film.over, over);
        // On the edge: keeper (inclusive).
        expect(gradeStops(under, film).isKeeper, isTrue);
        expect(gradeStops(over, film).isKeeper, isTrue);
        // Just past it: miss.
        expect(gradeStops(under - 0.01, film), Grade.miss);
        expect(gradeStops(over + 0.01, film), Grade.miss);
        // On the dial grid (thirds): last keeper and first miss each side.
        final overT = (over * 3 + 1e-9).floor();
        final underT = (under * 3 - 1e-9).ceil();
        expect(gradeThirds(overT, film).isKeeper, isTrue);
        expect(gradeThirds(overT + 1, film), Grade.miss);
        expect(gradeThirds(underT, film).isKeeper, isTrue);
        expect(gradeThirds(underT - 1, film), Grade.miss);
      });
    }

    test('Perfect is |e| <= ⅓ on every film', () {
      for (final film in Film.values) {
        expect(gradeThirds(0, film), Grade.perfect);
        expect(gradeThirds(1, film), Grade.perfect);
        expect(gradeThirds(-1, film), Grade.perfect);
        expect(gradeThirds(2, film), isNot(Grade.perfect));
        expect(gradeThirds(-2, film), isNot(Grade.perfect));
      }
    });

    test('grid edges named in the spec', () {
      expect(gradeThirds(4, Film.bw400), Grade.keeper); // +1⅓
      expect(gradeThirds(5, Film.bw400), Grade.miss); // +1⅔
      expect(gradeThirds(-3, Film.colourNeg400), Grade.keeper);
      expect(gradeThirds(-4, Film.colourNeg400), Grade.miss);
      expect(gradeThirds(6, Film.colourNeg400), Grade.keeper);
      expect(gradeThirds(7, Film.colourNeg400), Grade.miss);
      expect(gradeThirds(-2, Film.slide100), Grade.miss);
      expect(gradeThirds(3, Film.fastBw1600), Grade.keeper);
      expect(gradeThirds(4, Film.fastBw1600), Grade.miss);
    });
  });

  group('stars', () {
    test('thresholds are exact: 50 / 75 / 90 %', () {
      expect(starsFor(5, 10), 1);
      expect(starsFor(4, 10), 0);
      expect(starsFor(3, 4), 2);
      expect(starsFor(9, 10), 3);
      expect(starsFor(8, 10), 2);
      expect(starsFor(7, 10), 1);
      expect(starsFor(6, 12), 1);
      expect(starsFor(5, 12), 0);
      expect(starsFor(9, 12), 2);
      expect(starsFor(11, 12), 3);
      expect(starsFor(10, 12), 2);
      expect(starsFor(2, 4), 1);
      expect(starsFor(4, 4), 3);
      expect(starsFor(0, 0), 0);
    });

    test('a session counts Perfect frames as keepers', () {
      final roll = content.roll(1);
      final s = RollSession(roll, content.framesFor(roll));
      for (var i = 0; i < 4; i++) {
        s.setDials(apertureIndex('f/16'), shutterIndex('1/500'));
        s.shoot();
      }
      expect(s.keepers, 4);
      expect(s.stars, 3);
      expect(s.results.every((r) => r.grade == Grade.perfect), isTrue);
    });
  });

  test('tags carry text', () {
    expect(errorTag(0), '✓');
    expect(errorTag(4), '+1⅓');
    expect(errorTag(-2), '−⅔');
    expect(errorTag(1), '+⅓');
    expect(errorTag(-9), '−3');
  });

  test('films and cameras are exactly as in the spec', () {
    expect(Film.values.map((f) => f.label), [
      'Slide 100',
      'Colour Neg 400',
      'B&W 400',
      'Fast B&W 1600',
    ]);
    expect(Camera.values.map((c) => c.label), [
      'Field camera',
      'Box camera',
      'Old folder',
      'Fast glass',
    ]);
    expect(
      Film.colourNeg400.card,
      'Colour Neg 400: forgiving, 1 under / 2 over',
    );
    expect(Camera.box.minTv, shutterIndex('1/125'));
    expect(Camera.box.maxTv, shutterIndex('1/125'));
    expect(Camera.folder.maxTv, shutterIndex('1/250'));
    expect(Camera.glass.minAv, apertureIndex('f/1.4'));
    expect(Camera.glass.maxAv, apertureIndex('f/4'));
    expect(RollKind.values, hasLength(3));
  });
}
