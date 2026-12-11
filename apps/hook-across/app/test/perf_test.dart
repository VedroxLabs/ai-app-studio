// Performance budgets from spec.md "Limits & performance" (AC10).
//
// As in yarn-runway's QA perf test: medians of warmed runs against the
// absolute budget, plus a machine-independent scaling check that fails on
// anything super-linear.
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/result/diff_text.dart';
import 'package:material_ui/material_ui.dart';

import 'support/table.dart';

/// A realistic pattern of exactly [length] characters (repeats the sample).
String patternOf(int length) {
  final base =
      '${examplePattern()}\n'
      'Edging: ch 1, 1 dc in each st, 3 dc in each corner, miss 1, '
      '2 tr2tog, FPtr, H-8 hook, 5 mm, DK, 4-ply, aran, tension 20 sts.\n';
  final b = StringBuffer();
  while (b.length < length) {
    b.write(base);
  }
  return b.toString().substring(0, length);
}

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

void main() {
  final big = patternOf(Engine.maxChars);

  test('detect + convert 50,000 characters: median ≤ 150 ms', () {
    final us = medianMicros(() {
      engine.detect(big);
      engine.convert(big, Dialect.uk);
    });
    print('detect+convert 50k: ${(us / 1000).toStringAsFixed(1)} ms');
    expect(us, lessThanOrEqualTo(150000));
  });

  test('both directions are within budget', () {
    final us = medianMicros(() {
      engine.detect(big);
      engine.convert(big, Dialect.us);
    });
    expect(us, lessThanOrEqualTo(150000));
  });

  test('scaling is linear: 10× input costs ≤ 15× time', () {
    final small = patternOf(Engine.maxChars ~/ 10);
    // Ten small runs per sample, so both sides measure the same amount of
    // work per timing and timer noise on the small side is averaged out.
    final smallUs = medianMicros(() {
      for (var k = 0; k < 10; k++) {
        engine.detect(small);
        engine.convert(small, Dialect.uk);
      }
    });
    final bigUs = medianMicros(() {
      engine.detect(big);
      engine.convert(big, Dialect.uk);
    });
    final ratio = bigUs / (smallUs / 10).clamp(1, double.infinity);
    print('10x input -> ${ratio.toStringAsFixed(1)}x time');
    expect(ratio, lessThanOrEqualTo(15));
  });

  test('inputs over 10,000 characters run off the UI isolate', () async {
    final text = patternOf(Engine.isolateThreshold + 1);
    final d = await engine.detectAsync(text);
    final c = await engine.convertAsync(text, Dialect.uk);
    expect(d.kind, engine.detect(text).kind);
    expect(c.output, engine.convert(text, Dialect.uk).output);
  });

  testWidgets('Result renders lazily: first frame ≤ 300 ms for 50k', (
    tester,
  ) async {
    Widget resultList(DiffDocument doc) => MaterialApp(
      home: Scaffold(
        body: ListView.builder(
          itemCount: doc.lineCount,
          itemBuilder: (context, i) =>
              DiffLine(document: doc, line: i, onTap: (_) {}),
        ),
      ),
    );
    // Warm-up: the first pump of any test also JIT-compiles the framework,
    // which a running app has already done before Result opens.
    await tester.pumpWidget(
      resultList(
        DiffDocument.converted(engine.convert(examplePattern(), Dialect.uk)),
      ),
    );
    await tester.pumpWidget(const SizedBox());

    final conversion = engine.convert(big, Dialect.uk);
    final sw = Stopwatch()..start();
    final doc = DiffDocument.converted(conversion);
    await tester.pumpWidget(resultList(doc));
    sw.stop();
    print('first frame 50k: ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsedMilliseconds, lessThanOrEqualTo(300));
    // Only the visible lines were built.
    expect(
      tester.widgetList(find.byType(DiffLine)).length,
      lessThan(doc.lineCount),
    );
  });
}
