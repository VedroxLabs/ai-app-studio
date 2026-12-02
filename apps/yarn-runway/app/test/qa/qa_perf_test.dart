// QA-added: performance bounds for unbounded user inputs (ANR guard).
import 'package:flutter_test/flutter_test.dart';
import 'package:yarn_runway/features/buy/buy_estimate.dart';
import 'package:yarn_runway/features/runway/runway.dart';

void main() {
  RunwayInput worst({required int rows, bool shaping = true, int n = 6}) =>
      RunwayInput(
        colours: [
          for (var c = 0; c < n; c++)
            const YarnColour(
              before: 1e12,
              after: 1e12 - 0.001,
              remaining: 1e12,
              stripeRows: 99999,
            ),
        ],
        rowsNeeded: rows,
        shaping: shaping
            ? const Shaping(sampleStitches: 1, change: 99999, every: 1)
            : null,
        marginPercent: 15,
      );

  // Attempt 4 (QA): the original single-mean < 16 ms check measured shared
  // CI runner speed as much as the algorithm (9 ms locally, 17 ms on a
  // GitHub runner). It is replaced by (a) a median of warmed runs against a
  // generous absolute bound and (b) a machine-independent scaling check
  // that fails on anything super-linear (an O(n^2) regression would be
  // ~100x slower at 10x the rows, and seconds in absolute terms).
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

  void worstSet() {
    computeRunway(worst(rows: maxRowsNeeded));
    computeRunway(worst(rows: maxRowsNeeded, shaping: false));
    computeRunway(
      const RunwayInput(
        colours: [
          YarnColour(before: 1e9, after: 1e9 - 1e-5, stripeRows: 1),
          YarnColour(before: 1e9, after: 1e9 - 1e-5, stripeRows: 1),
        ],
        rowsNeeded: maxRowsNeeded,
      ),
    );
  }

  test('worst-case runway (6 colours, shaping, max rows, huge balls) is '
      'bounded', () {
    final perCall = medianMicros(worstSet) / 3;
    // ignore: avoid_print
    print('worst-case computeRunway: ${perCall.toStringAsFixed(0)} us/call');
    // Far below any ANR (5 s); a quadratic path would take seconds.
    expect(perCall, lessThan(50000));
  });

  test('runway cost grows linearly with the rows simulated', () {
    RunwayInput striped(int rows) => RunwayInput(
      colours: [
        for (var c = 0; c < 2; c++)
          YarnColour(before: 10, after: 9, remaining: rows.toDouble()),
      ],
      rowsNeeded: rows,
      shaping: const Shaping(sampleStitches: 100, change: 0, every: 4),
    );
    final small = medianMicros(() {
      for (var k = 0; k < 10; k++) {
        computeRunway(striped(9999));
      }
    });
    final large = medianMicros(() => computeRunway(striped(99999)));
    final ratio = large / (small / 10).clamp(1, double.infinity);
    // ignore: avoid_print
    print('10x rows -> ${ratio.toStringAsFixed(1)}x time');
    // Linear is ~10x; quadratic would be ~100x.
    expect(ratio, lessThan(40));
  });

  test('rowsNeeded above the cap is rejected, not simulated', () {
    expect(
      validateRunway(worst(rows: maxRowsNeeded + 1)),
      contains(const RunwayIssue(RunwayProblem.rowsNeededTooMany)),
    );
  });

  test('huge stripe/sample/every values stay finite and fast', () {
    final sw = Stopwatch()..start();
    final r = computeRunway(
      const RunwayInput(
        colours: [
          YarnColour(
            before: 99999,
            after: 1,
            sampleRows: 2147483647,
            stripeRows: 2147483647,
          ),
          YarnColour(before: 99999, after: 1, stripeRows: 2147483647),
        ],
        rowsNeeded: 99999,
        shaping: Shaping(sampleStitches: 99999, change: -1, every: 2147483647),
      ),
    );
    expect(sw.elapsedMilliseconds, lessThan(500));
    expect(r.rowsLeft, isNonNegative);
  });

  test('buy estimate with many/huge pieces is O(pieces) and finite', () {
    final r = estimateBuy(
      BuyInput(
        swatchWidth: 0.0001,
        swatchHeight: 0.0001,
        swatchWeight: 1e9,
        pieces: [
          for (var i = 0; i < 1000; i++)
            const Piece(width: 1e6, height: 1e6, count: 99999),
        ],
        ballSize: 0.0001,
      ),
    );
    expect(r.totalWeight.isFinite, isTrue);
  });
}
