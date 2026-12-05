import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/engine/math.dart';
import 'package:round_repeat/engine/solver.dart';
import 'package:round_repeat/strings.dart';

import '../helpers.dart';

List<SolverBand> bands(List<int> widths) => [
  for (final w in widths) SolverBand(w),
];

List<int> counts(SolveResult r) => [for (final o in r.results) o.count];

void main() {
  group('gcd / lcm', () {
    test('gcd and lcm basics', () {
      expect(gcd(12, 18), 6);
      expect(gcd(7, 8), 1);
      expect(lcm(4, 6), 12);
      expect(lcm(7, 8), 56);
      expect(lcmAll(const []), 1);
      expect(lcmAll([6, 8, 12]), 24);
    });

    test('worst-case lcm of widths 17–24 fits an int', () {
      expect(lcmAll([17, 18, 19, 20, 21, 22, 23, 24]), 205931880);
    });
  });

  group('AC1: fit case', () {
    final r = solve(bands([6, 8, 12]), 160);

    test('L = 24', () => expect(r.lcm, 24));

    test('results are 168 then 144, both practical', () {
      expect(counts(r), [168, 144]);
      expect(r.results.every((o) => o.practical), isTrue);
    });

    test('192 (+20 %) and 120 are not listed', () {
      expect(counts(r), isNot(contains(192)));
      expect(counts(r), isNot(contains(120)));
    });

    test('no fixes when a practical count exists', () {
      expect(r.hasPractical, isTrue);
      expect(r.fixes, isEmpty);
    });

    test('percent from target', () {
      expect(r.results[0].percent, 5);
      expect(r.results[1].percent, -10);
    });
  });

  group('AC2: no-fit case', () {
    final r = solve(bands([7, 8]), 100);

    test('L = 56, 56 and 112 shown as not practical', () {
      expect(r.lcm, 56);
      expect(counts(r), [112, 56]);
      expect(r.results.any((o) => o.practical), isFalse);
    });

    test('seam filler on the 8-st band ranks first', () {
      final f = r.fixes.first;
      expect(f.kind, FixKind.seamFiller);
      expect(f.width, 8);
      expect(f.counts, [98]);
      expect(f.leftover, 2);
      expect(f.repeats, 12);
      expect(
        Strings.fixLabel(f),
        'Seam filler on 8-st band: 98 sts, 2 left over',
      );
    });

    test('includes widen 7→8 (96 or 104) and seam filler on 7 (96, 5)', () {
      final labels = [for (final f in r.fixes) Strings.fixLabel(f)];
      expect(labels, contains('Widen 7→8: 96 or 104 sts'));
      expect(labels, contains('Seam filler on 7-st band: 96 sts, 5 left over'));
      expect(labels.indexOf('Widen 7→8: 96 or 104 sts'), 1);
    });

    test('fixes are ranked by distance to the target', () {
      final d = [for (final f in r.fixes) f.distance];
      expect(d, [...d]..sort());
      expect(r.fixes.length, lessThanOrEqualTo(maxFixes));
    });

    test('widen 8→9 gives L 63 and is ranked last', () {
      final f = r.fixes.last;
      expect(f.kind, FixKind.widen);
      expect(f.width, 8);
      expect(f.newLcm, 63);
      expect(f.counts, [63, 126]);
    });
  });

  group('results rules', () {
    test('±10 % is inclusive', () {
      expect(isPractical(110, 100), isTrue);
      expect(isPractical(90, 100), isTrue);
      expect(isPractical(111, 100), isFalse);
      expect(isPractical(89, 100), isFalse);
    });

    test('an exact multiple is listed once, plus up to 4 more', () {
      final r = solve(bands([8]), 160);
      expect(counts(r), [160, 152, 168, 144, 176]);
    });

    test('never more than 4 extra multiples', () {
      final r = solve(bands([2]), 100);
      expect(counts(r), [100, 98, 102, 96, 104]);
    });

    test('ties go to the lower count', () {
      final r = solve(bands([10]), 105);
      expect(counts(r).take(2), [100, 110]);
    });

    test('L above T lists only the multiple above', () {
      final r = solve(bands([7, 8]), 30);
      expect(counts(r), [56]);
      expect(r.hasPractical, isFalse);
    });

    test('seam filler bands do not count towards L', () {
      final r = solve([
        const SolverBand(7, filler: true),
        const SolverBand(8),
      ], 100);
      expect(r.lcm, 8);
      expect(counts(r).first, 96);
    });

    test('all bands as seam fillers: any count works', () {
      final r = solve([const SolverBand(7, filler: true)], 100);
      expect(r.lcm, 1);
      expect(counts(r).first, 100);
      expect(r.best.practical, isTrue);
    });
  });

  group('fixes rules', () {
    test('no widen past 24 sts', () {
      final r = solve(bands([24, 23]), 30);
      expect(
        r.fixes.where((f) => f.kind == FixKind.widen && f.width == 24),
        isEmpty,
      );
      final w = r.fixes.firstWhere((f) => f.kind == FixKind.widen);
      expect(w.width, 23);
      expect(w.newLcm, 24);
    });

    test('a seam filler that leaves 0 over is not offered', () {
      final r = solve(bands([8, 16, 7]), 100);
      expect(r.hasPractical, isFalse);
      final fillers = r.fixes.where((f) => f.kind == FixKind.seamFiller);
      expect(fillers.map((f) => f.width), [7]);
      expect(fillers.single.counts, [96]);
      expect(fillers.single.leftover, 5);
    });

    test('at most 5 fixes', () {
      final r = solve(bands([7, 11, 13, 17]), 100);
      expect(r.fixes.length, maxFixes);
    });

    test('widen best count ties go lower', () {
      final r = solve(bands([7, 8]), 100);
      final w = r.fixes.firstWhere((f) => f.width == 7);
      expect(w.bestCount, 96);
    });
  });

  group('design wiring', () {
    test('out-of-range target gives no result', () {
      expect(testDesign([6], target: 23).solveTarget(), isNull);
      expect(testDesign([6], target: 601).solveTarget(), isNull);
      expect(testDesign([6], target: 24).solveTarget(), isNotNull);
    });

    test('breaking bands at a count', () {
      final d = testDesign([6, 7, 8]);
      expect(d.breakingBands(96), [1]);
      expect(d.breakingBands(168), isEmpty);
    });

    test('seam count falls back to the best usable result', () {
      expect(testDesign([6, 8, 12]).seamCount, 168);
      expect(testDesign([6, 8, 12], chosen: 144).seamCount, 144);
    });
  });

  test('1000 random cases: every count divides every band', () {
    final rng = Random(20261203);
    for (var k = 0; k < 1000; k++) {
      final n = 1 + rng.nextInt(maxBands);
      final sb = [
        for (var i = 0; i < n; i++)
          SolverBand(
            minBandWidth + rng.nextInt(maxBandWidth - minBandWidth + 1),
            filler: rng.nextInt(6) == 0,
          ),
      ];
      final t = minTarget + rng.nextInt(maxTarget - minTarget + 1);
      final r = solve(sb, t);
      final widths = [
        for (final b in sb)
          if (!b.filler) b.width,
      ];
      expect(r.results, isNotEmpty);
      expect(r.results.length, lessThanOrEqualTo(2 + maxExtraResults));
      for (final o in r.results) {
        expect(o.count, greaterThan(0));
        for (final w in widths) {
          expect(o.count % w, 0, reason: 'count ${o.count} vs width $w');
        }
      }
      final d = [for (final o in r.results) o.distance];
      expect(d, [...d]..sort());
      for (final f in r.fixes) {
        if (f.kind == FixKind.widen) {
          final w2 = [
            for (var i = 0; i < sb.length; i++)
              if (!sb[i].filler)
                i == f.bandIndex ? sb[i].width + 1 : sb[i].width,
          ];
          for (final c in f.counts) {
            for (final w in w2) {
              expect(c % w, 0);
            }
          }
        } else {
          final c = f.counts.single;
          for (var i = 0; i < sb.length; i++) {
            if (i != f.bandIndex && !sb[i].filler) {
              expect(c % sb[i].width, 0);
            }
          }
          expect(f.leftover, c % sb[f.bandIndex].width);
          expect(f.leftover, isNot(0));
        }
      }
    }
  });
}
