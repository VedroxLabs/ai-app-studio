// QA (attempt 1): large inputs on Result.
//
// The builder's 50k first-frame test uses a pattern with many short lines.
// Text shared from a web page or PDF often arrives as long paragraphs with
// no line breaks, so lazy-per-line rendering does not help. This measures
// the worst case: 50,000 characters in one line.
//
// D6: today the whole 50k line is laid out in the first frame (~280-320 ms
// on the CI-class host with the test font; far slower on a low-end phone).
// The acceptance check is deterministic: the first frame may build at most
// 5,000 characters of pattern text, whatever the line structure.
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/result/diff_text.dart';
import 'package:material_ui/material_ui.dart';

import '../support/table.dart';

Widget _list(DiffDocument doc) => MaterialApp(
  home: Scaffold(
    body: ListView.builder(
      itemCount: doc.lineCount,
      itemBuilder: (context, i) =>
          DiffLine(document: doc, line: i, onTap: (_) {}),
    ),
  ),
);

void main() {
  testWidgets('D6: one 50,000-character line: first frame builds ≤ 5,000 '
      'characters', (tester) async {
    // Warm-up.
    await tester.pumpWidget(
      _list(DiffDocument.converted(engine.convert('2 tr', Dialect.uk))),
    );
    await tester.pumpWidget(const SizedBox());

    final base = examplePattern().replaceAll('\n', ' ');
    final b = StringBuffer();
    while (b.length + base.length <= Engine.maxChars) {
      b.write(base);
    }
    final text = b.toString();
    expect(text.contains('\n'), isFalse);
    final conversion = engine.convert(text, Dialect.uk);
    final sw = Stopwatch()..start();
    await tester.pumpWidget(_list(DiffDocument.converted(conversion)));
    sw.stop();
    // ignore: avoid_print
    print(
      'one-line 50k (${conversion.changes.length} spans): '
      '${sw.elapsedMilliseconds} ms',
    );
    expect(tester.takeException(), isNull);
    var built = 0;
    for (final w in tester.widgetList<DiffLine>(find.byType(DiffLine))) {
      final (a, z) = w.document.lineRange(w.line);
      built += z - a;
    }
    // ignore: avoid_print
    print('characters built in the first frame: $built');
    expect(built, lessThanOrEqualTo(5000));
  });
}
