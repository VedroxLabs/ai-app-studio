// Dials per camera, opt-in uses per roll (AC 7, engine level).
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/roll_session.dart';
import 'package:meterless/game/engine/rolls.dart';

import '../helpers.dart';

RollSession sessionFor(RollSpec r) => RollSession(r, content.framesFor(r));

void shootAll(RollSession s) {
  while (!s.done) {
    s.shoot();
  }
}

void main() {
  test('dials park at f/8 1/60 and step by full stops on R1', () {
    final s = sessionFor(content.roll(1));
    expect(apertureLabel(s.av), 'f/8');
    expect(shutterLabel(s.tv), '1/60');
    s.stepAperture(1);
    expect(apertureLabel(s.av), 'f/11');
    s.stepShutter(1);
    expect(shutterLabel(s.tv), '1/125');
  });

  test('thirds from R16', () {
    final s = sessionFor(content.roll(16));
    s.stepAperture(1);
    expect(apertureLabel(s.av), 'f/9');
  });

  test('box camera: shutter fixed at 1/125', () {
    final r = content.rolls.firstWhere((r) => r.camera == Camera.box);
    final s = sessionFor(r);
    expect(shutterLabel(s.tv), '1/125');
    expect(s.stepShutter(1), isFalse);
    expect(s.stepShutter(-1), isFalse);
    expect(s.canFaster || s.canSlower, isFalse);
  });

  test('old folder tops out at 1/250; fast glass f/1.4–f/4', () {
    final folder = sessionFor(
      content.rolls.firstWhere((r) => r.camera == Camera.folder),
    );
    while (folder.stepShutter(1)) {}
    expect(shutterLabel(folder.tv), '1/250');
    final glass = sessionFor(
      content.rolls.firstWhere((r) => r.camera == Camera.glass),
    );
    expect(apertureLabel(glass.av), 'f/4');
    while (glass.stepAperture(-1)) {}
    expect(apertureLabel(glass.av), 'f/1.4');
  });

  test('dials stop at the ends of the scale', () {
    final s = sessionFor(content.roll(1));
    while (s.stepAperture(1)) {}
    expect(apertureLabel(s.av), 'f/22');
    while (s.stepShutter(1)) {}
    expect(shutterLabel(s.tv), '1/1000');
    while (s.stepShutter(-1)) {}
    expect(shutterLabel(s.tv), '1 s');
  });

  group('Spot meter', () {
    test('at most 2 per roll, one per frame, base EV100 only', () {
      final s = sessionFor(content.roll(7));
      expect(s.canSpot, isTrue);
      expect(s.grantSpot(), isTrue);
      expect(s.spotEv100, s.current.archetype.ev100);
      expect(s.grantSpot(), isFalse, reason: 'same frame');
      s.shoot();
      expect(s.grantSpot(), isTrue);
      s.shoot();
      expect(s.canSpot, isFalse);
      expect(s.grantSpot(), isFalse);
      expect(s.spotUsed, 2);
    });

    test('the reading ignores direction and hidden modifiers', () {
      final s = sessionFor(content.roll(7));
      while (s.current.archetype.directionStops == 0) {
        s.shoot();
      }
      expect(s.spotEv100, s.current.archetype.ev100);
      expect(
        s.current.targetThirds(s.film),
        isNot(3 * s.spotEv100 + s.film.isoThirds),
      );
    });

    test('unused uses do not carry over to the next roll', () {
      final a = sessionFor(content.roll(7));
      shootAll(a);
      expect(a.spotUsed, 0);
      final b = sessionFor(content.roll(8));
      expect(b.spotLeft, RollSession.maxSpot);
      expect(b.reshootUsed, 0);
    });
  });

  group('Re-shoot', () {
    test('only after the roll, at most once, tagged re-shot', () {
      final s = sessionFor(content.roll(1));
      expect(s.canReshoot, isFalse);
      s.setDials(apertureIndex('f/2'), shutterIndex('1/60'));
      shootAll(s);
      expect(s.keepers, 0);
      expect(s.canReshoot, isTrue);
      expect(s.grantReshoot(2), isTrue);
      expect(apertureLabel(s.av), 'f/2', reason: 'dials return to that frame');
      s.setDials(apertureIndex('f/16'), shutterIndex('1/500'));
      final r = s.applyReshoot(2);
      expect(r.reshot, isTrue);
      expect(r.grade, Grade.perfect);
      expect(s.results[2].reshot, isTrue);
      expect(s.keepers, 1);
      expect(s.canReshoot, isFalse);
      expect(s.grantReshoot(1), isFalse);
    });

    test('absent on daily rolls', () {
      final s = sessionFor(content.daily(DateTime(2026, 12, 5)));
      shootAll(s);
      expect(s.reshootAllowed, isFalse);
      expect(s.canReshoot, isFalse);
      expect(s.grantReshoot(0), isFalse);
    });

    test('allowed in free play', () {
      final s = sessionFor(content.free(42));
      shootAll(s);
      expect(s.canReshoot, isTrue);
    });
  });
}
