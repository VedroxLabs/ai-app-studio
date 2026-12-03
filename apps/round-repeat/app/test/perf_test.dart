// AC11: the performance budgets from spec.md "Limits & performance".
// Timings use the median of warmed runs, so a busy CI runner does not flake.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/engine/solver.dart';
import 'package:round_repeat/features/seam/seam_raster.dart';

import 'harness.dart';

int medianMicros(void Function() body, {int runs = 9}) {
  body(); // warm-up (JIT)
  final times = <int>[];
  for (var k = 0; k < runs; k++) {
    final sw = Stopwatch()..start();
    body();
    times.add(sw.elapsedMicroseconds);
  }
  times.sort();
  return times[runs ~/ 2];
}

/// Worst case for the raster: 8 bands × 20 rows, a one-stitch check in
/// three colours, so no run of one colour is longer than a stitch.
Design worstDesign() => Design(
  id: 'worst',
  name: 'Worst',
  bands: [
    for (var b = 0; b < maxBands; b++)
      Band(
        id: 'b$b',
        name: 'Band $b',
        width: 17 + b,
        rows: maxBandRows,
        cells: [
          for (var y = 0; y < maxBandRows; y++)
            for (var x = 0; x < 17 + b; x++) (x + y) % 3,
        ],
      ),
  ],
  palette: const [0, 3, 5],
  stsPer10: 5,
  rowsPer10: 80,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('solver over 8 bands (widths 17–24) ≤ 20 ms', () {
    final bands = [for (var w = 17; w <= 24; w++) SolverBand(w)];
    late SolveResult r;
    final us = medianMicros(() {
      for (final t in [minTarget, 100, 333, maxTarget]) {
        r = solve(bands, t);
      }
    });
    // ignore: avoid_print
    print('solver, 4 targets: $us us');
    expect(r.lcm, 205931880);
    expect(r.fixes, isNotEmpty);
    expect(us / 4, lessThan(20000));
  });

  test('solver: 1000 random 8-band stacks stay fast', () {
    final rng = Random(7);
    final cases = [
      for (var k = 0; k < 1000; k++)
        (
          [
            for (var i = 0; i < maxBands; i++)
              SolverBand(minBandWidth + rng.nextInt(23)),
          ],
          minTarget + rng.nextInt(maxTarget - minTarget + 1),
        ),
    ];
    final us = medianMicros(() {
      for (final (b, t) in cases) {
        solve(b, t);
      }
    }, runs: 3);
    // ignore: avoid_print
    print('1000 solves: $us us');
    expect(us / 1000, lessThan(20000));
  });

  test('Seam view raster at 600 × 160 cells ≤ 300 ms', () {
    final d = worstDesign();
    expect(d.totalRows, maxSeamRows);
    final us = medianMicros(() => rasteriseSeam(d, maxTarget).dispose());
    // ignore: avoid_print
    print('raster 600 x 160: ${us ~/ 1000} ms');
    expect(us, lessThan(300000));
  });

  testWidgets('PNG export at max size ≤ 2 s, long side ≤ 4096 px', (
    tester,
  ) async {
    final d = worstDesign();
    await tester.runAsync(() async {
      for (final full in [true, false]) {
        await (full ? exportFullRound(d, maxTarget) : exportRepeats(d));
        final sw = Stopwatch()..start();
        final png = full
            ? await exportFullRound(d, maxTarget)
            : await exportRepeats(d);
        final ms = sw.elapsedMilliseconds;
        // ignore: avoid_print
        print(
          'export ${full ? 'full' : 'repeats'}: $ms ms, '
          '${png.width} x ${png.height}',
        );
        expect(ms, lessThan(2000));
        final (w, h) = pngSize(png.bytes);
        expect((w, h), (png.width, png.height));
        expect(max(w, h), lessThanOrEqualTo(maxExportPx));
      }
    });
  });

  test('export size: long side ≤ 4096 px at every count and gauge', () {
    for (final aspect in [5 / 60, 1.0, 80 / 5]) {
      for (final count in [minTarget, 96, 333, maxTarget]) {
        for (final rows in [1, 37, maxSeamRows]) {
          final (w, h, _) = exportSize(count * aspect, rows.toDouble());
          expect(max(w, h), lessThanOrEqualTo(maxExportPx));
          expect(min(w, h), greaterThanOrEqualTo(1));
        }
      }
    }
  });

  testWidgets('a paint stroke keeps frames ≤ 16 ms', (tester) async {
    seed([
      Design(
        id: 'p',
        name: 'Paint',
        bands: [
          Band.blank(id: 'b', name: 'Big', width: maxBandWidth, rows: 20),
        ],
      ),
    ]);
    await boot(tester);
    await tapText(tester, 'Paint');
    await tapKey(tester, 'band-0');
    final grid = tester.getTopLeft(find.byKey(const Key('band-grid')));
    final gesture = await tester.startGesture(grid + const Offset(5, 5));
    final frames = <int>[];
    for (var i = 0; i < 60; i++) {
      await gesture.moveBy(Offset(i.isEven ? 7 : 6, i % 3 == 0 ? 3 : 0));
      final sw = Stopwatch()..start();
      await tester.pump();
      frames.add(sw.elapsedMicroseconds);
    }
    await gesture.up();
    await tester.pump();
    frames.sort();
    final median = frames[frames.length ~/ 2];
    // ignore: avoid_print
    print('stroke frame median ${median}us, worst ${frames.last}us');
    expect(median, lessThan(16000));
  });

  testWidgets('cold start to the first screen < 3 s', (tester) async {
    seed([worstDesign()]);
    final sw = Stopwatch()..start();
    await boot(tester);
    // ignore: avoid_print
    print('cold start: ${sw.elapsedMilliseconds} ms');
    expect(find.text('Worst'), findsOneWidget);
    expect(sw.elapsedMilliseconds, lessThan(3000));
  });
}
