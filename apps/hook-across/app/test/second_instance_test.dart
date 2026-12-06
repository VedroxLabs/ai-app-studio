// D7 (QA attempt 2), both fixes: MainActivity is single-instance, and
// AppStore merges the stored index before every write, so even two engines
// in one process cannot lose each other's patterns.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/harness.dart';
import 'support/table.dart';

/// Another engine in the same process: fresh prefs cache, same storage.
Future<AppStore> newEngineStore() async {
  SharedPreferences.resetStatic();
  return AppStore.load();
}

Future<String> save(AppStore s, String text) async => (await s.save(
  title: text,
  conversion: engine.convert(text, Dialect.uk),
  detection: engine.detect(text),
)).id;

void main() {
  setUp(resetPrefs);

  test('manifest: MainActivity is singleTask, SEND filter, no permission', () {
    final xml = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(xml, contains('android:launchMode="singleTask"'));
    expect(xml, contains('android.intent.action.SEND'));
    expect(xml, contains('android:mimeType="text/plain"'));
    expect(xml, isNot(contains('uses-permission')));
  });

  test('two instances: saves, renames and deletes from both survive', () async {
    final a = await newEngineStore();
    final x = await save(a, 'X: 2 tr, miss 1');
    final b = await newEngineStore();
    final y = await save(b, 'Y: 3 htr, miss 2');
    final z = await save(a, 'Z: dc in each st'); // A has not seen Y
    await b.rename(y, 'Y renamed'); // B has not seen Z
    expect(a.patterns.map((p) => p.id), containsAll([x, y, z]));
    expect(b.patterns.map((p) => p.id), containsAll([x, y, z]));

    final fresh = await newEngineStore();
    expect(fresh.patterns.map((p) => p.title).toSet(), {
      'X: 2 tr, miss 1',
      'Y renamed',
      'Z: dc in each st',
    });
    for (final p in fresh.patterns) {
      expect(fresh.open(p.id), isNotNull, reason: p.title);
    }
  });

  test(
    'a delete in one instance is not undone by a write in the other',
    () async {
      final a = await newEngineStore();
      final x = await save(a, 'X: 2 tr');
      final b = await newEngineStore();
      await b.delete(x);
      await save(a, 'W: miss 1'); // A still lists X in memory
      final fresh = await newEngineStore();
      expect(fresh.patterns.map((p) => p.title), ['W: miss 1']);
    },
  );

  test(
    'a rename of a pattern deleted elsewhere does not bring it back',
    () async {
      final a = await newEngineStore();
      final x = await save(a, 'X: 2 tr');
      final b = await newEngineStore();
      await b.delete(x);
      await a.rename(x, 'X again');
      expect(a.patterns, isEmpty);
      expect((await newEngineStore()).patterns, isEmpty);
    },
  );

  test('the limit counts patterns saved by the other instance', () async {
    final a = await newEngineStore();
    final b = await newEngineStore();
    for (var i = 0; i < 99; i++) {
      await save(b, 'B$i: tr');
    }
    await save(a, 'A: tr'); // 100th
    expect(() => save(a, 'A2: tr'), throwsA(isA<SaveLimitReached>()));
  });

  test('refresh() shows what another instance saved', () async {
    final a = await newEngineStore();
    final b = await newEngineStore();
    await save(b, 'Y: htr');
    expect(a.patterns, isEmpty);
    await a.refresh();
    expect(a.patterns.single.title, 'Y: htr');
  });

  test(
    'a cold start never removes a body the stored index references',
    () async {
      final a = await newEngineStore();
      final y = await save(a, 'Y: htr');
      final dir = await AppStore.patternsDirectory();
      final file = File('${dir.path}/$y.json');
      file.setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      final fresh = await newEngineStore();
      expect(file.existsSync(), isTrue);
      expect(fresh.open(y), isNotNull);
    },
  );
}
