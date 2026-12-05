// QA gate (round-repeat, attempt 1): solver correctness.
//
// Checks the spec's worked cases word for word, then compares the solver
// with an independent brute-force reading of spec.md "Rules" on thousands of
// random stacks, plus edge cases: coprime widths, a single band, 8 bands,
// duplicate widths and the 24 / 600 target limits.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/gauge.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/engine/solver.dart';
import 'package:round_repeat/strings.dart';

List<SolverBand> _bands(List<int> w, {Set<int> fillers = const {}}) => [
  for (var i = 0; i < w.length; i++)
    SolverBand(w[i], filler: fillers.contains(i)),
];

List<int> _counts(SolveResult r) => [for (final o in r.results) o.count];

bool _practical(int c, int t) => (c - t).abs() * 10 <= t;

int _cmp(int a, int b, int t) {
  final d = (a - t).abs().compareTo((b - t).abs());
  return d != 0 ? d : a.compareTo(b);
}

/// Brute force: every positive count up to T + L that every width divides.
List<int> _multiplesBrute(List<int> widths, int t) {
  final out = <int>[];
  final limit = 2 * t + 2 * widths.fold(1, (m, w) => m * w);
  for (var c = 1; c <= limit && out.length < 400; c++) {
    if (widths.every((w) => c % w == 0)) out.add(c);
    if (out.isNotEmpty && c > t && out.last > t && !_practical(c, t)) break;
  }
  return out;
}

/// spec.md "Results", read independently: nearest multiple at or below T,
/// nearest at or above, plus up to 4 more practical ones, sorted by distance
/// (ties to the lower count).
List<int> _expectedResults(List<int> widths, int t) {
  final m = _multiplesBrute(widths, t);
  final below = m.where((c) => c <= t).toList();
  final above = m.where((c) => c >= t).toList();
  final core = <int>{
    if (below.isNotEmpty) below.last,
    if (above.isNotEmpty) above.first,
  };
  final extra = m.where((c) => !core.contains(c) && _practical(c, t)).toList()
    ..sort((a, b) => _cmp(a, b, t));
  return [...core, ...extra.take(4)]..sort((a, b) => _cmp(a, b, t));
}

void main() {
  group('spec worked cases', () {
    test('AC1: 6, 8, 12 at T = 160', () {
      final r = solve(_bands([6, 8, 12]), 160);
      expect(r.lcm, 24);
      expect(_counts(r), [168, 144]);
      expect(r.results.every((o) => o.practical), isTrue);
      expect(_counts(r), isNot(contains(192)));
      expect(_counts(r), isNot(contains(120)));
      expect(r.fixes, isEmpty);
    });

    test('AC2: 7, 8 at T = 100, labels exactly as the spec words them', () {
      final r = solve(_bands([7, 8]), 100);
      expect(r.lcm, 56);
      expect(_counts(r), [112, 56]);
      expect(r.results.any((o) => o.practical), isFalse);
      final labels = [for (final f in r.fixes) Strings.fixLabel(f)];
      expect(labels.first, 'Seam filler on 8-st band: 98 sts, 2 left over');
      expect(labels, contains('Widen 7→8: 96 or 104 sts'));
      expect(labels, contains('Seam filler on 7-st band: 96 sts, 5 left over'));
      for (var i = 1; i < r.fixes.length; i++) {
        expect(
          r.fixes[i].distance,
          greaterThanOrEqualTo(r.fixes[i - 1].distance),
        );
      }
    });

    test('AC3: 56 cm and 22.05 in at 22 sts both give T = 123', () {
      expect(targetFromCircumference(56, 22), 123);
      expect(targetFromCircumference(inchesToCm(22.05), 22), 123);
      expect(
        cellAspect(stsPer10: 22, rowsPer10: 28),
        closeTo(28 / 22, 28 / 22 * 0.01),
      );
    });
  });

  group('edge cases', () {
    test('coprime widths 5, 7, 9 at 300: L = 315, the only result', () {
      final r = solve(_bands([5, 7, 9]), 300);
      expect(r.lcm, 315);
      expect(_counts(r), [315]);
      expect(r.best.practical, isTrue); // +5 %
      expect(r.fixes, isEmpty);
    });

    test('coprime widths 7, 11 at 100: nothing practical, fixes ranked', () {
      final r = solve(_bands([7, 11]), 100);
      expect(r.lcm, 77);
      expect(_counts(r), [77, 154]);
      expect(r.hasPractical, isFalse);
      expect(r.fixes, isNotEmpty);
      expect(r.fixes.length, lessThanOrEqualTo(maxFixes));
      // Seam filler on 11: nearest multiple of 7 to 100 is 98, 98 mod 11 = 10.
      // Seam filler on 7: nearest multiple of 11 is 99, 99 mod 7 = 1.
      final first = r.fixes.first;
      expect(first.kind, FixKind.seamFiller);
      expect(first.counts, [99]);
      expect(first.leftover, 1);
    });

    test('a single band lists up to 4 extra practical multiples', () {
      final r = solve(_bands([6]), 100);
      expect(r.lcm, 6);
      expect(_counts(r), [102, 96, 108, 90]);
      expect(r.results.every((o) => o.practical), isTrue);
    });

    test('a single band at an exact multiple lists it once', () {
      expect(_counts(solve(_bands([24]), 24)), [24]);
      expect(_counts(solve(_bands([2]), 600)).first, 600);
      expect(_counts(solve(_bands([2]), 600)).length, 5);
    });

    test('a single 17-st band at T = 24 offers fixes, none crashes', () {
      final r = solve(_bands([17]), 24);
      expect(_counts(r), [17, 34]);
      expect(r.hasPractical, isFalse);
      for (final f in r.fixes) {
        expect(f.bestCount, greaterThan(0));
        if (f.kind == FixKind.seamFiller) {
          expect(f.counts.first, greaterThanOrEqualTo(f.width));
          expect(f.leftover, inInclusiveRange(1, f.width - 1));
        }
      }
    });

    test('8 bands 17–24 at 600: one huge count, 5 fixes, fast', () {
      final sw = Stopwatch()..start();
      final r = solve(_bands([17, 18, 19, 20, 21, 22, 23, 24]), 600);
      sw.stop();
      expect(r.lcm, 205931880);
      expect(_counts(r), [205931880]);
      expect(r.hasPractical, isFalse);
      expect(r.fixes.length, maxFixes);
      expect(isUsableCount(r.best.count), isFalse);
      expect(sw.elapsedMilliseconds, lessThan(20));
    });

    test('8 identical bands behave as one', () {
      final r = solve(_bands(List.filled(maxBands, 8)), 100);
      expect(_counts(r), _counts(solve(_bands([8]), 100)));
    });

    test('target limits: 24 and 600 accepted, 23 and 601 rejected', () {
      expect(checkTarget('24'), isNull);
      expect(checkTarget('600'), isNull);
      expect(checkTarget('23'), InputError.tooLow);
      expect(checkTarget('601'), InputError.tooHigh);
      expect(checkTarget('100.5'), InputError.notNumber);
      expect(checkTarget(''), InputError.missing);
    });

    test('filler bands drop out of L; widen never passes 24 sts', () {
      final r = solve(_bands([7, 8], fillers: {0}), 100);
      expect(r.lcm, 8);
      final w = solve(_bands([24, 7]), 100);
      expect(
        w.fixes.where((f) => f.kind == FixKind.widen && f.width == 24),
        isEmpty,
      );
    });
  });

  test('5000 random stacks match an independent brute-force reading', () {
    final rng = Random(20261203);
    var checked = 0;
    var withFixes = 0;
    for (var i = 0; i < 5000; i++) {
      final n = 1 + rng.nextInt(4);
      final widths = [for (var j = 0; j < n; j++) 2 + rng.nextInt(11)];
      final t = minTarget + rng.nextInt(maxTarget - minTarget + 1);
      final r = solve(_bands(widths), t);
      final expected = _expectedResults(widths, t);
      expect(_counts(r), expected, reason: 'widths $widths, T $t');
      for (final o in r.results) {
        for (final w in widths) {
          expect(o.count % w, 0);
        }
        expect(o.practical, _practical(o.count, t));
      }
      final practical = expected.any((c) => _practical(c, t));
      expect(r.fixes.isEmpty, practical, reason: 'widths $widths, T $t');
      for (final f in r.fixes) {
        final others = [
          for (var j = 0; j < widths.length; j++)
            if (j != f.bandIndex) widths[j],
        ];
        if (f.kind == FixKind.widen) {
          final nw = [...others, f.width + 1];
          for (final c in f.counts) {
            expect(nw.every((w) => c % w == 0), isTrue, reason: '$f');
          }
        } else {
          final c = f.counts.single;
          expect(others.every((w) => c % w == 0), isTrue, reason: '$f');
          expect(f.leftover, c % f.width);
          expect(f.leftover, isNot(0));
          // Nearest multiple of the other bands' lcm (ties to the lower).
          final m = _multiplesBrute(others.isEmpty ? [1] : others, t)
            ..sort((a, b) => _cmp(a, b, t));
          expect(c, m.first, reason: '$f');
        }
      }
      for (var k = 1; k < r.fixes.length; k++) {
        expect(
          r.fixes[k].distance,
          greaterThanOrEqualTo(r.fixes[k - 1].distance),
        );
      }
      checked++;
      if (r.fixes.isNotEmpty) withFixes++;
    }
    expect(checked, 5000);
    expect(withFixes, greaterThan(50), reason: 'fixes path exercised');
  });
}
