import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/features/plan/in_row.dart';
import 'package:shaping_steps/features/plan/plan_models.dart';
import 'package:shaping_steps/features/plan/plan_text.dart';

Matcher planError(PlanErrorCode code) =>
    throwsA(isA<PlanException>().having((e) => e.code, 'code', code));

int spread(List<int> xs) =>
    xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);

void main() {
  group('spaceInRow', () {
    test('AC1: 64 -> 72 in the round: 8 increases, even gaps, sums to 64', () {
      final p = spaceInRow(start: 64, target: 72, fabric: Fabric.round);
      expect(p.changes, 8);
      expect(p.isIncrease, isTrue);
      expect(p.beforeChanges, hasLength(8));
      expect(spread(p.segments), lessThanOrEqualTo(1));
      expect(p.segments.reduce((a, b) => a + b), 64);
      expect(p.stitchesAfter, 72);
      expect(p.isConsistent, isTrue);
    });

    test('AC1: 64 -> 72 flat: 8 increases, 9 gaps differ by <= 1, sum 64', () {
      final p = spaceInRow(start: 64, target: 72, fabric: Fabric.flat);
      expect(p.changes, 8);
      expect(p.segments, hasLength(9));
      expect(spread(p.segments), lessThanOrEqualTo(1));
      expect(p.segments.reduce((a, b) => a + b), 64);
      expect(p.stitchesAfter, 72);
    });

    test('balanced remainder groups shorter gaps first (52 -> 64 round)', () {
      final p = spaceInRow(start: 52, target: 64, fabric: Fabric.round);
      expect(p.segments, [4, 4, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5]);
      const w = Wording(Craft.knit, Terminology.us);
      expect(
        w.inRowSummary(p),
        '*K4, M1; rep from * 8 times, *K5, M1; rep from * 4 times',
      );
    });

    test('decrease in the round: 100 -> 90 works 10 x (K8, k2tog)', () {
      final p = spaceInRow(start: 100, target: 90, fabric: Fabric.round);
      expect(p.changes, 10);
      expect(p.segments, List.filled(10, 8));
      expect(p.stitchesWorked, 100);
      expect(p.stitchesAfter, 90);
    });

    test('decrease flat: 100 -> 93 uses every stitch', () {
      final p = spaceInRow(start: 100, target: 93, fabric: Fabric.flat);
      expect(p.segments, hasLength(8));
      expect(p.segments.reduce((a, b) => a + b), 100 - 14);
      expect(spread(p.segments), lessThanOrEqualTo(1));
      expect(p.isConsistent, isTrue);
    });

    test('crochet increase uses one stitch per increase', () {
      final p = spaceInRow(
        start: 24,
        target: 30,
        craft: Craft.crochet,
        fabric: Fabric.round,
      );
      expect(p.segments, List.filled(6, 3));
      expect(p.stitchesWorked, 24);
      expect(p.stitchesAfter, 30);
    });

    test('halving with decreases leaves no plain stitches (20 -> 10)', () {
      final p = spaceInRow(start: 20, target: 10, fabric: Fabric.round);
      expect(p.segments, List.filled(10, 0));
      expect(p.isConsistent, isTrue);
    });

    test('too many decreases for one row is an error', () {
      expect(
        () => spaceInRow(start: 20, target: 9, fabric: Fabric.round),
        planError(PlanErrorCode.tooManyInRow),
      );
    });

    test('knit flat cannot add as many M1 as stitches; round can', () {
      expect(
        () => spaceInRow(start: 10, target: 20, fabric: Fabric.flat),
        planError(PlanErrorCode.tooManyInRow),
      );
      final p = spaceInRow(start: 10, target: 20, fabric: Fabric.round);
      expect(p.segments, List.filled(10, 1));
    });

    test('no change, zero start and zero target are errors', () {
      expect(
        () => spaceInRow(start: 40, target: 40),
        planError(PlanErrorCode.noChange),
      );
      expect(
        () => spaceInRow(start: 0, target: 10),
        planError(PlanErrorCode.startTooSmall),
      );
      expect(
        () => spaceInRow(start: 10, target: 0),
        planError(PlanErrorCode.targetTooSmall),
      );
    });

    test('every valid input from 1..80 to 1..160 passes the stitch check', () {
      var checked = 0;
      for (final craft in Craft.values) {
        for (final fabric in Fabric.values) {
          for (var s = 1; s <= 80; s++) {
            for (var t = 1; t <= 160; t++) {
              if (s == t) continue;
              try {
                final p = spaceInRow(
                  start: s,
                  target: t,
                  craft: craft,
                  fabric: fabric,
                );
                expect(p.isConsistent, isTrue, reason: '$s->$t $craft');
                checked++;
              } on PlanException catch (e) {
                expect(e.code, PlanErrorCode.tooManyInRow);
              }
            }
          }
        }
      }
      expect(checked, greaterThan(10000));
    });
  });
}
