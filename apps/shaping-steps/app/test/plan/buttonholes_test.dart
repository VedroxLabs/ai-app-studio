import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/features/plan/buttonholes.dart';
import 'package:shaping_steps/features/plan/plan_models.dart';

Matcher planError(PlanErrorCode code) =>
    throwsA(isA<PlanException>().having((e) => e.code, 'code', code));

int spread(List<int> xs) => xs.isEmpty
    ? 0
    : xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);

void main() {
  group('spaceButtonholes', () {
    test('AC4: 7 holes on a 100-st band (2-st holes)', () {
      final p = spaceButtonholes(bandSts: 100, holes: 7, holeSts: 2);
      expect(spread(p.gaps), lessThanOrEqualTo(1));
      expect((p.leftMargin - p.rightMargin).abs(), lessThanOrEqualTo(1));
      expect(p.stitchesWorked, 100);
      expect(p.spaces, [10, 11, 11, 11, 11, 11, 11, 10]);
    });

    test('AC4: 7 holes on a 100-st band (1-st holes)', () {
      final p = spaceButtonholes(bandSts: 100, holes: 7, holeSts: 1);
      expect(spread(p.gaps), lessThanOrEqualTo(1));
      expect((p.leftMargin - p.rightMargin).abs(), lessThanOrEqualTo(1));
      expect(p.stitchesWorked, 100);
    });

    test('one hole is centred', () {
      expect(spaceButtonholes(bandSts: 11, holes: 1, holeSts: 1).spaces, [
        5,
        5,
      ]);
      expect(spaceButtonholes(bandSts: 12, holes: 1, holeSts: 1).spaces, [
        5,
        6,
      ]);
    });

    test('extras go to gaps first', () {
      final p = spaceButtonholes(bandSts: 50, holes: 5, holeSts: 2);
      expect(p.spaces, [6, 7, 7, 7, 7, 6]);
    });

    test('when every gap has an extra, one margin takes the last one', () {
      final p = spaceButtonholes(bandSts: 29, holes: 3, holeSts: 2);
      expect(p.spaces, [5, 6, 6, 6]);
    });

    test('extra stitches are spread out among gaps, not bunched', () {
      final p = spaceButtonholes(bandSts: 100, holes: 9, holeSts: 2);
      final gaps = p.gaps;
      expect(gaps.where((g) => g == 9), hasLength(2));
      final first = gaps.indexOf(9);
      final last = gaps.lastIndexOf(9);
      expect(last - first, greaterThan(1));
    });

    test('narrowest possible band has 1 st in every space', () {
      final p = spaceButtonholes(bandSts: 22, holes: 7, holeSts: 2);
      expect(p.spaces, List.filled(8, 1));
    });

    test('band too narrow is an error with the minimum', () {
      expect(
        () => spaceButtonholes(bandSts: 21, holes: 7, holeSts: 2),
        throwsA(
          isA<PlanException>()
              .having((e) => e.code, 'code', PlanErrorCode.bandTooNarrow)
              .having((e) => e.values['min'], 'min', 22),
        ),
      );
    });

    test('zero holes, zero hole size and zero band are errors', () {
      expect(
        () => spaceButtonholes(bandSts: 100, holes: 0),
        planError(PlanErrorCode.holesTooFew),
      );
      expect(
        () => spaceButtonholes(bandSts: 100, holes: 3, holeSts: 0),
        planError(PlanErrorCode.holeSizeInvalid),
      );
      expect(
        () => spaceButtonholes(bandSts: 0, holes: 3),
        planError(PlanErrorCode.startTooSmall),
      );
    });

    test('every band 1..200, 1..12 holes, 1..4 sts passes the check', () {
      var made = 0;
      for (var band = 1; band <= 200; band++) {
        for (var holes = 1; holes <= 12; holes++) {
          for (var w = 1; w <= 4; w++) {
            try {
              final p = spaceButtonholes(
                bandSts: band,
                holes: holes,
                holeSts: w,
              );
              expect(p.isConsistent, isTrue);
              expect(spread(p.gaps), lessThanOrEqualTo(1));
              expect(
                (p.leftMargin - p.rightMargin).abs(),
                lessThanOrEqualTo(1),
              );
              made++;
            } on PlanException catch (e) {
              expect(e.code, PlanErrorCode.bandTooNarrow);
            }
          }
        }
      }
      expect(made, greaterThan(5000));
    });
  });
}
