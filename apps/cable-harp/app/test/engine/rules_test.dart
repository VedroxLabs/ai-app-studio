// AC 5: pendulum release, reach, length-to-degree mapping, the ±90 ms
// clean window with offset, combo, falls and star thresholds.
import 'dart:math' as math;

import 'package:cable_harp/game/engine/modes.dart';
import 'package:cable_harp/game/engine/scoring.dart';
import 'package:cable_harp/game/engine/span.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:cable_harp/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/helpers.dart';

/// A flat test span: cables at the given x, 40 px long.
Span testSpan({
  List<double> xs = const [70, 120, 170],
  double drumsAt = 0,
  double fallGrace = 0,
  double reach = Tuning.reach,
}) {
  const bay = Bay(xL: 24, xR: 260, yL: 20, yR: 20, sag: 0);
  return Span(
    id: 99,
    mode: ScaleMode.pentatonic,
    bays: [bay],
    cables: [
      for (final x in xs) Span.makeCable([bay], 0, x, 40, ScaleMode.pentatonic),
    ],
    drumsAt: drumsAt,
    fallGrace: fallGrace,
    reach: reach,
  );
}

/// Puts [sim] on cable [i] at angle [theta], angular speed [omega].
void hangOn(SwingSim sim, int i, {double theta = 0, double omega = 0}) {
  final c = sim.span.cables[i];
  sim
    ..state = SwingState.hanging
    ..cable = i
    ..lastCable = i
    ..radius = c.len
    ..theta = theta
    ..omega = omega
    ..hx = c.x + c.len * math.sin(theta)
    ..hy = c.top + c.len * math.cos(theta);
}

void main() {
  group('pendulum', () {
    test('release keeps the tangential velocity r·ω', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 0, theta: 0, omega: 3);
      sim.releaseInput();
      expect(sim.state, SwingState.flying);
      expect(sim.vx, closeTo(40 * 3, 1e-9));
      expect(sim.vy, closeTo(0, 1e-9));
    });

    test('release at 30° rising goes up and forward', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 0, theta: math.pi / 6, omega: 4);
      expect(sim.wouldTuck, isFalse);
      sim.releaseInput();
      expect(sim.vx, closeTo(40 * 4 * math.cos(math.pi / 6), 1e-9));
      expect(sim.vy, closeTo(-40 * 4 * math.sin(math.pi / 6), 1e-9));
    });

    test('a release within 0.2 s of the apex is a tuck: +10 % speed', () {
      final sim = SwingSim(testSpan());
      // Near the forward apex: slow and decelerating.
      hangOn(sim, 0, theta: 1.2, omega: 0.5);
      expect(sim.wouldTuck, isTrue);
      final vx = sim.releaseVx;
      sim.releaseInput();
      expect(sim.tucks, 1);
      expect(sim.vx, closeTo(40 * 0.5 * math.cos(1.2) * 1.1, 1e-9));
      expect(vx, closeTo(sim.vx, 1e-9));
    });

    test('swinging under gravity stays on the arc and pumps up', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 1, theta: 0, omega: 0);
      var maxTheta = 0.0;
      for (var i = 0; i < 600; i++) {
        sim.advance(1 / 60);
        final c = sim.span.cables[1];
        final r = math.sqrt(
          math.pow(sim.hx - c.x, 2) + math.pow(sim.hy - c.top, 2),
        );
        expect(r, closeTo(sim.radius, 1e-6));
        maxTheta = math.max(maxTheta, sim.theta.abs());
      }
      expect(maxTheta, greaterThan(1.2));
      expect(maxTheta, lessThanOrEqualTo(Tuning.maxAngle + 0.01));
    });
  });

  group('reach', () {
    test('a cable within 1.5 tiles of the hands is caught', () {
      final sim = SwingSim(testSpan());
      sim
        ..state = SwingState.flying
        ..hx = 120 - Tuning.reach + 0.5
        ..hy = 40;
      expect(sim.cableInReach(), 1);
      sim.press();
      expect(sim.state, SwingState.hanging);
      expect(sim.cable, 1);
      expect(sim.catches, 1);
    });

    test('a cable just out of reach is not', () {
      final sim = SwingSim(testSpan());
      sim
        ..state = SwingState.flying
        ..hx = 120 - Tuning.reach - 0.5
        ..hy = 40;
      expect(sim.cableInReach(), -1);
      sim.press();
      expect(sim.state, SwingState.flying);
    });

    test('below the foot the reach is measured to the foot', () {
      final sim = SwingSim(testSpan());
      final c = sim.span.cables[1];
      sim
        ..state = SwingState.flying
        ..hx = c.x
        ..hy = c.foot + Tuning.reach - 0.5;
      expect(sim.cableInReach(), 1);
      sim.hy = c.foot + Tuning.reach + 0.5;
      expect(sim.cableInReach(), -1);
    });

    test(
      'holding while flying catches the first cable that comes in reach',
      () {
        final sim = SwingSim(testSpan());
        sim.press(); // launch from the ladder, still holding
        var t = 0;
        while (sim.state == SwingState.flying && t++ < 120) {
          sim.advance(1 / 60);
        }
        expect(sim.state, SwingState.hanging);
        expect(sim.cable, 0);
      },
    );

    test('span 1 has generous reach', () {
      expect(diskContent.span(1).reach, greaterThan(Tuning.reach));
      for (var id = 2; id <= 30; id++) {
        expect(diskContent.span(id).reach, Tuning.reach);
      }
    });
  });

  group('pitch', () {
    test('every shipped cable maps to a degree in its mode\'s scale', () {
      for (final s in diskContent.spans) {
        for (final c in s.cables) {
          expect(c.degree, inInclusiveRange(0, s.mode.noteCount - 1));
          expect(s.mode.inScale(s.mode.midi(c.degree)), isTrue);
          expect(c.degree, Span.degreeFor(c.len, s.mode));
        }
      }
    });

    test('shorter cables are higher notes', () {
      for (final m in ScaleMode.values) {
        var last = -1;
        for (var len = Tuning.maxLen; len >= Tuning.minLen; len -= 1) {
          final d = Span.degreeFor(len, m);
          expect(d, greaterThanOrEqualTo(last));
          last = d;
        }
        expect(Span.degreeFor(Tuning.maxLen, m), 0);
        expect(Span.degreeFor(Tuning.minLen, m), m.noteCount - 1);
      }
    });

    test('mode note sets match the pre-rendered files', () {
      expect(ScaleMode.pentatonic.midi(0), 48); // C3
      expect(ScaleMode.pentatonic.midi(14), 81); // A5
      expect(ScaleMode.dorian.midi(0), 50); // D3
      expect(ScaleMode.dorian.midi(20), 84); // C6
      expect(ScaleMode.mixolydian.midi(0), 55); // G3
      expect(ScaleMode.mixolydian.midi(20), 89); // F6
      expect(ScaleMode.pentatonic.bpm, 92);
      expect(ScaleMode.dorian.bpm, 104);
      expect(ScaleMode.mixolydian.bpm, 116);
      for (final m in ScaleMode.values) {
        for (var d = 0; d < m.noteCount; d++) {
          final w = ScaleMode.whistleIndex(m.midi(d));
          expect(w, inInclusiveRange(0, ScaleMode.whistleCount - 1));
        }
      }
    });
  });

  group('clean window', () {
    const beat = 60 / 92;
    bool? clean(double t, {double offset = 0, double drumsAt = 0}) =>
        SwingSim.cleanAt(
          t,
          drumsAt: drumsAt,
          beatSeconds: beat,
          offset: offset,
        );

    test('±90 ms around a beat is clean, outside is not', () {
      expect(clean(4 * beat), isTrue);
      expect(clean(4 * beat + 0.089), isTrue);
      expect(clean(4 * beat - 0.089), isTrue);
      expect(clean(4 * beat + 0.091), isFalse);
      expect(clean(4 * beat - 0.091), isFalse);
      expect(clean(4 * beat + beat / 2), isFalse);
    });

    test('the beat offset shifts the window', () {
      // A player who hears the beat 60 ms late taps 60 ms late.
      expect(clean(4 * beat + 0.140), isFalse);
      expect(clean(4 * beat + 0.140, offset: 0.060), isTrue);
      expect(clean(4 * beat - 0.040, offset: 0.060), isFalse);
      expect(clean(4 * beat - 0.040, offset: -0.060), isTrue);
    });

    test('before the drums start a catch is not rated', () {
      expect(clean(10, drumsAt: 25), isNull);
      expect(clean(25, drumsAt: 25), isTrue);
    });
  });

  group('combo', () {
    SwingSim simAt(double t) {
      final sim = SwingSim(testSpan(xs: [70, 120, 170, 220]));
      sim.time = t;
      return sim;
    }

    void catchAt(SwingSim sim, int i, double t) {
      sim
        ..time = t
        ..state = SwingState.flying
        ..hx = sim.span.cables[i].x
        ..hy = 40;
      sim.press();
      expect(sim.cable, i);
    }

    test('clean catches build the combo, an off-beat one resets it', () {
      const beat = 60 / 92;
      final sim = simAt(0);
      catchAt(sim, 0, 2 * beat);
      catchAt(sim, 1, 3 * beat + 0.05);
      expect(sim.combo, 2);
      expect(sim.clean, 2);
      catchAt(sim, 2, 4 * beat + 0.3);
      expect(sim.combo, 0);
      expect(sim.bestCombo, 2);
      expect(sim.rated, 3);
      catchAt(sim, 3, 6 * beat);
      expect(sim.combo, 1);
      expect(sim.melody.map((n) => n.clean), [true, true, false, true]);
    });

    test('an off-beat catch still sounds (note event, no chord)', () {
      final sim = simAt(0);
      catchAt(sim, 0, 0.3);
      expect(sim.melody.single.clean, isFalse);
      expect(sim.eventCount, greaterThan(0));
      final p = sim.eventParam(0);
      expect(sim.eventCode(0), SimEvent.catchNote);
      expect(p & 255, sim.span.cables[0].degree);
      expect(p & 256, 0);
    });
  });

  group('falls', () {
    void dropFrom(SwingSim sim, int cable) {
      sim
        ..state = SwingState.flying
        ..holding = false
        ..hx = sim.span.cables[cable].x + 20
        ..hy = Tuning.fallLine + 1
        ..vx = 0
        ..vy = 50;
      sim.advance(1 / 60);
    }

    void settle(SwingSim sim) {
      for (var i = 0; i < 200 && !sim.finished; i++) {
        if (sim.state == SwingState.hanging) return;
        sim.advance(1 / 60);
      }
    }

    test('a fall reels Halvard back to his last cable in ~2.4 s', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 1);
      sim.combo = 3;
      dropFrom(sim, 1);
      expect(sim.state, SwingState.falling);
      expect(sim.falls, 1);
      expect(sim.combo, 0);
      expect(sim.melody.last.rest, isTrue);
      final t0 = sim.time;
      settle(sim);
      expect(sim.state, SwingState.hanging);
      expect(sim.cable, 1);
      expect(
        sim.time - t0,
        closeTo(Tuning.lanyardDrop + Tuning.reelSeconds, 0.05),
      );
    });

    test('two falls are allowed; the third ends the span', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 0);
      for (var f = 1; f <= 2; f++) {
        dropFrom(sim, 0);
        settle(sim);
        expect(sim.state, SwingState.hanging, reason: 'fall $f');
      }
      expect(sim.fallsLeft, 0);
      dropFrom(sim, 0);
      settle(sim);
      expect(sim.state, SwingState.outOfLanyard);
      expect(sim.finished, isTrue);
    });

    test('Safety Line continues once from the last cable', () {
      final sim = SwingSim(testSpan());
      hangOn(sim, 2);
      for (var f = 0; f < 3; f++) {
        dropFrom(sim, 2);
        settle(sim);
      }
      expect(sim.state, SwingState.outOfLanyard);
      expect(sim.continueWithSafetyLine(), isTrue);
      settle(sim);
      expect(sim.state, SwingState.hanging);
      expect(sim.cable, 2);
      dropFrom(sim, 2);
      settle(sim);
      expect(sim.state, SwingState.outOfLanyard);
      expect(sim.continueWithSafetyLine(), isFalse);
    });

    test('span 1: falls before 60 s do not use up the lanyard', () {
      final sim = SwingSim(testSpan(fallGrace: 60));
      hangOn(sim, 0);
      for (var f = 0; f < 5; f++) {
        dropFrom(sim, 0);
        settle(sim);
        expect(sim.state, SwingState.hanging);
      }
      expect(sim.falls, 0);
      expect(sim.fallsTotal, 5);
    });
  });

  group('stars and score', () {
    test('score = catches×10 + clean×15 + best combo×20', () {
      expect(spanScore(catches: 12, clean: 8, bestCombo: 5), 120 + 120 + 100);
    });

    test('star thresholds', () {
      int s({
        bool reached = true,
        int falls = 0,
        int clean = 8,
        int rated = 10,
      }) =>
          starsFor(reached: reached, falls: falls, clean: clean, rated: rated);
      expect(s(reached: false), 0);
      expect(s(), 3); // no falls, 80 %
      expect(s(clean: 75, rated: 100), 3);
      expect(s(clean: 74, rated: 100), 2);
      expect(s(falls: 1), 2);
      expect(s(falls: 1, clean: 50, rated: 100), 2);
      expect(s(falls: 1, clean: 49, rated: 100), 1);
      expect(s(falls: 2), 1);
      expect(s(clean: 0, rated: 0), 1);
    });

    test('reaching the end tower finishes the span', () {
      final sim = SwingSim(testSpan());
      sim
        ..state = SwingState.flying
        ..hx = sim.span.finishX - 1
        ..hy = 60
        ..vx = 120
        ..vy = 0;
      sim.advance(1 / 30);
      expect(sim.reachedEnd, isTrue);
      expect(sim.finished, isTrue);
    });
  });
}
