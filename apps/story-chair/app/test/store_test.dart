import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:baithak_voice/features/stories/send.dart';
import 'package:baithak_voice/features/stories/story_store.dart';

void main() {
  late Directory root;
  late StoryStore store;

  setUp(() {
    root = Directory.systemTemp.createTempSync('bv_store');
    store = StoryStore(root);
  });
  tearDown(() => root.deleteSync(recursive: true));

  Story record(DateTime at, {String q = 'Question?'}) {
    final path = store.newRecordingPath(at);
    File(path).writeAsBytesSync([1, 2, 3]);
    return store.add(
      path: path,
      questionId: 'q001',
      question: q,
      otherQuestion: 'सवाल?',
      createdAt: at,
    );
  }

  test('recordings live in the app-private recordings folder [SC-5]', () {
    final s = record(DateTime(2026, 12, 7));
    expect(store.fileOf(s).path, startsWith('${root.path}/recordings/'));
    expect(store.fileOf(s).path, endsWith('.m4a'));
  });

  test('list is newest first and survives a reload', () {
    record(DateTime(2026, 12, 7), q: 'old');
    record(DateTime(2026, 12, 8), q: 'new');
    final reloaded = StoryStore(root).all();
    expect([for (final s in reloaded) s.question], ['new', 'old']);
  });

  test('delete one removes the file from disk [SC-8]', () {
    final a = record(DateTime(2026, 12, 7));
    final b = record(DateTime(2026, 12, 8));
    final file = store.fileOf(a);
    store.delete(a);
    expect(file.existsSync(), isFalse);
    expect(store.all().map((s) => s.id), [b.id]);
    expect(StoryStore(root).all().map((s) => s.id), [b.id]);
  });

  test('delete all removes recordings and cards [SC-8]', () {
    final a = record(DateTime(2026, 12, 7));
    store.cardsDir.createSync(recursive: true);
    File('${store.cardsDir.path}/x.png').writeAsBytesSync([1]);
    final file = store.fileOf(a);
    store.deleteAll();
    expect(file.existsSync(), isFalse);
    expect(store.recordingsDir.existsSync(), isFalse);
    expect(store.cardsDir.existsSync(), isFalse);
    expect(store.all(), isEmpty);
  });

  test('entries whose file vanished are dropped', () {
    final a = record(DateTime(2026, 12, 7));
    store.fileOf(a).deleteSync();
    expect(StoryStore(root).all(), isEmpty);
  });

  test('Send all zip holds every recording and a question list', () {
    record(DateTime(2026, 12, 7), q: 'First?');
    record(DateTime(2026, 12, 8), q: 'Second?');
    final cache = Directory('${root.path}/cache')..createSync();
    final zip = buildStoriesZip(
      store: store,
      cacheDir: cache,
      formatDate: (d) => '${d.day}',
    );
    expect(zip.path, startsWith(cache.path));
    final archive = ZipDecoder().decodeBytes(zip.readAsBytesSync());
    final names = archive.files.map((f) => f.name).toList();
    expect(names.where((n) => n.endsWith('.m4a')), hasLength(2));
    expect(names, contains('questions.txt'));
    final txt = String.fromCharCodes(
      archive.files.firstWhere((f) => f.name == 'questions.txt').content,
    );
    expect(txt, contains('First?'));
    expect(txt, contains('Second?'));
  });

  test('Send all streams many larger recordings into the zip', () {
    for (var i = 0; i < 40; i++) {
      final at = DateTime(2026, 1, 1).add(Duration(days: i));
      final path = store.newRecordingPath(at);
      File(path).writeAsBytesSync(List.filled(256 * 1024, i % 251));
      store.add(
        path: path,
        questionId: 'q$i',
        question: 'Q$i?',
        otherQuestion: '',
        createdAt: at,
      );
    }
    final cache = Directory('${root.path}/cache')..createSync();
    final job = prepareStoriesZip(
      store: store,
      cacheDir: cache,
      formatDate: (d) => '${d.day}',
    );
    expect(job.files, hasLength(40));
    final zip = File(writeZip(job));
    final archive = ZipDecoder().decodeBytes(zip.readAsBytesSync());
    final m4a = archive.files.where((f) => f.name.endsWith('.m4a')).toList();
    expect(m4a, hasLength(40));
    expect(m4a.every((f) => f.size == 256 * 1024), isTrue);
  });
}
