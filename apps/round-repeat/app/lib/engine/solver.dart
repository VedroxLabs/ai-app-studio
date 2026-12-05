/// The multi-band repeat solver (spec.md "Rules", the canonical version).
/// Pure Dart, no Flutter imports.
library;

import 'limits.dart';
import 'math.dart';

/// What the solver needs to know about a band.
class SolverBand {
  const SolverBand(this.width, {this.filler = false});

  final int width;

  /// Seam filler bands keep their width and do not need to divide the count.
  final bool filler;
}

/// One candidate stitch count.
class CountOption {
  const CountOption({required this.count, required this.target});

  final int count;
  final int target;

  int get distance => (count - target).abs();

  /// Within ±10 % of the target, inclusive.
  bool get practical => isPractical(count, target);

  /// Signed difference in whole percent of the target.
  int get percent => ((count - target) * 100 / target).round();

  @override
  String toString() => 'CountOption($count${practical ? '' : ', far'})';
}

/// ±10 % inclusive, in integer maths.
bool isPractical(int count, int target) =>
    10 * (count - target).abs() <= target;

enum FixKind { widen, seamFiller }

/// A one-stitch fix for one band.
class Fix {
  const Fix._({
    required this.kind,
    required this.bandIndex,
    required this.width,
    required this.newLcm,
    required this.counts,
    required this.target,
    this.leftover = 0,
  });

  final FixKind kind;
  final int bandIndex;

  /// The band's current width (r).
  final int width;

  /// Widen: lcm after r→r+1. Seam filler: lcm of the other bands.
  final int newLcm;

  /// Widen: the nearest counts at or below and at or above T (ascending).
  /// Seam filler: the single count used.
  final List<int> counts;
  final int target;

  /// Seam filler: C mod r background stitches before the start of round.
  final int leftover;

  /// The count of this fix nearest the target (ties go to the lower count).
  int get bestCount {
    var best = counts.first;
    for (final c in counts) {
      if ((c - target).abs() < (best - target).abs()) best = c;
    }
    return best;
  }

  int get distance => (bestCount - target).abs();

  /// Seam filler: how many full repeats the band makes.
  int get repeats => counts.first ~/ width;

  @override
  String toString() =>
      'Fix(${kind.name}, band $bandIndex, r=$width, counts=$counts'
      '${kind == FixKind.seamFiller ? ', leftover=$leftover' : ''})';
}

class SolveResult {
  const SolveResult({
    required this.target,
    required this.lcm,
    required this.results,
    required this.fixes,
  });

  final int target;

  /// L = lcm of the widths of all non-filler bands (1 if none).
  final int lcm;

  /// Sorted by |count − T|, ties to the lower count.
  final List<CountOption> results;

  /// Only filled when no result is practical. Best 5, ranked by |count − T|.
  final List<Fix> fixes;

  bool get hasPractical => results.any((r) => r.practical);

  CountOption get best => results.first;
}

/// Most extra multiples listed beyond the two nearest.
const int maxExtraResults = 4;

/// Most fixes shown.
const int maxFixes = 5;

int _byDistance(int a, int b, int target) {
  final d = (a - target).abs().compareTo((b - target).abs());
  return d != 0 ? d : a.compareTo(b);
}

/// The nearest positive multiple of [l] at or below [t] (if any) and the
/// nearest at or above [t]. One value when [t] is a multiple.
List<int> nearestMultiples(int l, int t) {
  final lo = (t ~/ l) * l;
  if (lo == t) return [t];
  return [if (lo > 0) lo, lo + l];
}

/// The nearest positive multiple of [l] to [t], ties to the lower one.
int nearestMultiple(int l, int t) {
  final m = nearestMultiples(l, t);
  m.sort((a, b) => _byDistance(a, b, t));
  return m.first;
}

/// Results per the spec: the nearest multiple of [l] at or below [target],
/// the nearest at or above, and up to 4 more multiples within ±10 %, sorted
/// by distance (ties to the lower count).
List<CountOption> countOptions(int l, int target) {
  final counts = nearestMultiples(l, target);
  final lo = counts.first <= target ? counts.first : 0;
  final hi = counts.last;
  final extra = <int>[];
  // Bounded: at most 0.1·T / L steps each way, and T ≤ 600 in the app.
  for (var c = lo - l; c > 0 && isPractical(c, target); c -= l) {
    extra.add(c);
  }
  for (var c = hi + l; isPractical(c, target); c += l) {
    extra.add(c);
  }
  extra.sort((a, b) => _byDistance(a, b, target));
  final all = [...counts, ...extra.take(maxExtraResults)]
    ..sort((a, b) => _byDistance(a, b, target));
  return [for (final c in all) CountOption(count: c, target: target)];
}

/// Solves the stack of [bands] for target [target].
SolveResult solve(List<SolverBand> bands, int target) {
  assert(target > 0);
  final widths = [
    for (final b in bands)
      if (!b.filler) b.width,
  ];
  final l = lcmAll(widths);
  final results = countOptions(l, target);
  final hasPractical = results.any((r) => r.practical);
  return SolveResult(
    target: target,
    lcm: l,
    results: results,
    fixes: hasPractical ? const [] : _fixes(bands, target),
  );
}

List<Fix> _fixes(List<SolverBand> bands, int target) {
  final fixes = <Fix>[];
  for (var i = 0; i < bands.length; i++) {
    final band = bands[i];
    if (band.filler) continue;
    final others = [
      for (var j = 0; j < bands.length; j++)
        if (j != i && !bands[j].filler) bands[j].width,
    ];
    final otherLcm = lcmAll(others);
    // Widen r → r+1: a background column at the band's right edge.
    if (band.width < maxBandWidth) {
      final widened = lcm(otherLcm, band.width + 1);
      fixes.add(
        Fix._(
          kind: FixKind.widen,
          bandIndex: i,
          width: band.width,
          newLcm: widened,
          counts: nearestMultiples(widened, target),
          target: target,
        ),
      );
    }
    // Seam filler: keep r, use the nearest multiple of the other bands.
    final c = nearestMultiple(otherLcm, target);
    final leftover = c % band.width;
    if (leftover != 0 && c >= band.width) {
      fixes.add(
        Fix._(
          kind: FixKind.seamFiller,
          bandIndex: i,
          width: band.width,
          newLcm: otherLcm,
          counts: [c],
          target: target,
          leftover: leftover,
        ),
      );
    }
  }
  fixes.sort((a, b) {
    final d = a.distance.compareTo(b.distance);
    if (d != 0) return d;
    final c = a.bestCount.compareTo(b.bestCount);
    if (c != 0) return c;
    final k = a.kind.index.compareTo(b.kind.index);
    if (k != 0) return k;
    return a.bandIndex.compareTo(b.bandIndex);
  });
  return fixes.take(maxFixes).toList();
}
