// QA (attempt 1): persistence at the spec's limits (100 saved patterns of up
// to 50,000 characters each).
//
// shared_preferences on Android is one XML file that is read whole into
// memory at start-up (getAll, over the platform channel) and rewritten whole
// on every write. Large pattern bodies there risk OOM, slow cold starts and
// long writes on low-end phones. D4: bodies must not live in
// shared_preferences; the footprint there must stay small at the limits.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';
import '../support/table.dart';

/// A realistic 50,000-character UK pattern (the bundled example, repeated).
String bigPattern() {
  final base = '${examplePattern()}\n';
  final b = StringBuffer();
  while (b.length + base.length <= Engine.maxChars) {
    b.write(base);
  }
  return b.toString();
}

/// Characters held in shared_preferences (keys plus string values).
Future<int> prefsChars() async {
  final prefs = await SharedPreferences.getInstance();
  var n = 0;
  for (final k in prefs.getKeys()) {
    n += k.length;
    final v = prefs.get(k);
    n += v is String ? v.length : jsonEncode(v).length;
  }
  return n;
}

/// Budget for everything the app keeps in shared_preferences.
const int budgetChars = 1000000;

void main() {
  setUp(resetPrefs);

  test('one 50k pattern: what a single save writes', () async {
    final store = await AppStore.load();
    final text = bigPattern();
    final c = engine.convert(text, Dialect.uk);
    await store.save(title: 't', conversion: c, detection: engine.detect(text));
    final n = await prefsChars();
    // ignore: avoid_print
    print('one 50k pattern: ${c.changes.length} changes, $n chars in prefs');
    expect(n, greaterThan(0));
  });

  test(
    'D4: 100 saved 50k patterns keep shared_preferences ≤ 1 M chars',
    () async {
      final store = await AppStore.load();
      final text = bigPattern();
      final c = engine.convert(text, Dialect.uk);
      final d = engine.detect(text);
      for (var i = 0; i < 100; i++) {
        await store.save(title: 'Pattern $i', conversion: c, detection: d);
      }
      expect(store.isFull, isTrue);
      final n = await prefsChars();
      // ignore: avoid_print
      print('100 × 50k: $n chars in shared_preferences');
      expect(n, lessThanOrEqualTo(budgetChars));

      // Every saved pattern still opens after a restart with its full diff.
      SharedPreferences.resetStatic();
      final again = await AppStore.load();
      expect(again.patterns, hasLength(100));
      final opened = again.open(again.patterns.last.id)!;
      expect(opened.conversion.output, c.output);
      expect(opened.conversion.changes, hasLength(c.changes.length));
    },
  );
}
