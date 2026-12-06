import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:hook_across/features/storage/saved_pattern.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fixtures.dart';
import 'support/harness.dart';
import 'support/table.dart';

Future<AppStore> reload() async {
  SharedPreferences.resetStatic();
  return AppStore.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(resetPrefs);

  test('save, reload: text, diff and evidence are intact', () async {
    final store = await AppStore.load();
    final source = examplePattern();
    final c = engine.convert(source, Dialect.uk);
    final d = engine.detect(source);
    final saved = await store.save(
      title: 'Coaster',
      conversion: c,
      detection: d,
    );

    final again = await reload();
    expect(again.patterns.single.title, 'Coaster');
    expect(again.patterns.single.from, Dialect.uk);
    final back = again.open(saved.id)!;
    expect(back.conversion.source, source);
    expect(back.conversion.output, c.output);
    expect(back.conversion.changes.length, c.changes.length);
    expect(
      [for (final x in back.conversion.changes) x.toJson()],
      [for (final x in c.changes) x.toJson()],
    );
    expect(back.detection.kind, VerdictKind.uk);
    expect(hitList(back.detection.evidence), 'htr ×6, miss ×3');
  });

  test('newest first; rename; delete removes the text too', () async {
    final store = await AppStore.load();
    final c = engine.convert('2 tr', Dialect.uk);
    final d = engine.detect('2 tr');
    final a = await store.save(title: 'A', conversion: c, detection: d);
    final b = await store.save(title: 'B', conversion: c, detection: d);
    expect(store.patterns.map((p) => p.title), ['B', 'A']);
    await store.rename(a.id, 'A2');
    await store.delete(b.id);
    final again = await reload();
    expect(again.patterns.map((p) => p.title), ['A2']);
    expect(again.open(b.id), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where((k) => k.contains(b.id)), isEmpty);
    final dir = await AppStore.patternsDirectory();
    expect(File('${dir.path}/${b.id}.json').existsSync(), isFalse);
    expect(File('${dir.path}/${a.id}.json').existsSync(), isTrue);
  });

  test('the 101st save is refused', () async {
    resetPrefs(savedPrefs(maxSavedPatterns));
    final store = await AppStore.load();
    expect(store.patterns.length, 100);
    expect(store.isFull, isTrue);
    final c = engine.convert('2 tr', Dialect.uk);
    expect(
      () => store.save(title: 'x', conversion: c, detection: engine.detect('')),
      throwsA(isA<SaveLimitReached>()),
    );
    await store.delete('p0');
    expect(store.isFull, isFalse);
  });

  test('glossary filter is stored', () async {
    final store = await AppStore.load();
    expect(store.glossaryFilter, isNull);
    await store.setGlossaryFilter(TermCategory.yarn);
    expect((await reload()).glossaryFilter, TermCategory.yarn);
    await (await reload()).setGlossaryFilter(null);
    expect((await reload()).glossaryFilter, isNull);
  });

  test('corrupt storage starts empty instead of crashing', () async {
    resetPrefs({
      'hook_across.index': 'not json',
      'hook_across.glossary_filter': 'x',
    });
    final store = await AppStore.load();
    expect(store.patterns, isEmpty);
    expect(store.glossaryFilter, isNull);
  });

  test('a corrupt pattern entry cannot be opened but does not crash', () async {
    resetPrefs({...savedPrefs(1), 'hook_across.pattern.p0': '{"source": 1}'});
    final store = await AppStore.load();
    expect(store.patterns, hasLength(1));
    expect(store.open('p0'), isNull);
  });

  test('default title: first non-empty line, max 60 characters', () {
    expect(defaultTitle('\n  Lilac coaster \nRow 1'), 'Lilac coaster');
    expect(defaultTitle('A' * 70), 'A' * 60);
    expect(defaultTitle('   \n ', fallback: 'Untitled'), 'Untitled');
  });

  test('pattern bodies live in files; prefs hold only the index and '
      'filter', () async {
    final dir = useTempPatternsDirectory();
    final store = await AppStore.load();
    final text = examplePattern();
    final saved = await store.save(
      title: 't',
      conversion: engine.convert(text, Dialect.uk),
      detection: engine.detect(text),
    );
    await store.setGlossaryFilter(TermCategory.hooks);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {
      'hook_across.index',
      'hook_across.glossary_filter',
    });
    expect(prefs.getString('hook_across.index')!.contains('Lilac'), isFalse);
    final files = dir.listSync().whereType<File>().toList();
    expect(files, hasLength(1));
    expect(files.single.path, endsWith('${saved.id}.json'));
    expect(files.single.readAsStringSync(), contains('Lilac Ripple Coaster'));
  });

  test(
    'bodies saved in prefs by an earlier build are migrated to files',
    () async {
      resetPrefs(savedPrefs(3));
      final dir = useTempPatternsDirectory();
      final store = await AppStore.load();
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('hook_across.pattern.')),
        isEmpty,
      );
      expect(dir.listSync().whereType<File>(), hasLength(3));
      expect(store.patterns, hasLength(3));
      expect(store.open('p1')!.conversion.output, '2 dc, skip 1');
      // A second start finds nothing left to migrate and keeps the files.
      final again = await reload();
      expect(again.open('p2')!.conversion.output, '2 dc, skip 1');
    },
  );

  test('old orphan body files (no index entry) are removed on load', () async {
    final dir = useTempPatternsDirectory();
    final stray = File('${dir.path}/stray.json')..writeAsStringSync('{}');
    stray.setLastModifiedSync(
      DateTime.now().subtract(const Duration(hours: 1)),
    );
    final fresh = File('${dir.path}/fresh.json')..writeAsStringSync('{}');
    await AppStore.load();
    expect(stray.existsSync(), isFalse);
    // A file another instance may still be indexing is kept.
    expect(fresh.existsSync(), isTrue);
  });

  test('assets load through the bundle', () async {
    final json = await rootBundle.loadString('assets/terms.json');
    expect(json, contains('"hooks"'));
  });
}
