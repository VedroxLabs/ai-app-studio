// AC 2 [C2] and AC 10 [C4, C5]: no bell/chime/castle/knight/rescue terms
// and none of the banned names in the app code, assets (names and text),
// Android resources, audio sources or store folder.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const List<String> bannedWords = [
  'bell',
  'bells',
  'chime',
  'chimes',
  'ding',
  'castle',
  'knight',
  'rescue',
  'princess',
];

const List<String> bannedPhrases = [
  'ring to finish',
  'hunchback',
  'circus charlie',
  'stickman hook',
  'magic tiles',
  'geometry dash',
  'human harp',
  'night-shift',
  'night shift',
];

final RegExp _textFile = RegExp(r'\.(dart|json|xml|yaml|md|py|txt|kts)$');

Iterable<File> filesUnder(String dir) sync* {
  final d = Directory(dir);
  if (!d.existsSync()) return;
  for (final e in d.listSync(recursive: true)) {
    if (e is File) yield e;
  }
}

List<String> scan(Iterable<File> files) {
  final hits = <String>[];
  final words = RegExp(
    '\\b(${bannedWords.join('|')})\\b',
    caseSensitive: false,
  );
  for (final f in files) {
    final name = f.path.toLowerCase();
    // Asset names: words split on _ - . / count as whole words.
    final nameWords = name.split(RegExp(r'[_\-./\\]'));
    for (final w in bannedWords) {
      if (nameWords.contains(w)) hits.add('name: ${f.path}');
    }
    for (final p in bannedPhrases) {
      if (name.contains(p.replaceAll(' ', '_'))) hits.add('name: ${f.path}');
    }
    if (!_textFile.hasMatch(name)) continue;
    final text = f.readAsStringSync();
    for (final m in words.allMatches(text)) {
      hits.add('${f.path}: "${m[0]}"');
    }
    final lower = text.toLowerCase();
    for (final p in bannedPhrases) {
      if (lower.contains(p)) hits.add('${f.path}: "$p"');
    }
  }
  return hits;
}

void main() {
  test('app code, assets and Android resources are clean', () {
    final hits = scan([
      ...filesUnder('lib'),
      ...filesUnder('assets'),
      ...filesUnder('android/app/src/main'),
      File('pubspec.yaml'),
    ]);
    expect(hits, isEmpty);
  });

  test('audio sources and the store folder are clean', () {
    final hits = scan([...filesUnder('../audio'), ...filesUnder('../store')]);
    expect(hits, isEmpty);
  });

  test('the scan does catch a banned term', () {
    final tmp = Directory.systemTemp.createTempSync('scan');
    addTearDown(() => tmp.deleteSync(recursive: true));
    File('${tmp.path}/a.dart').writeAsStringSync('// the Bell tolls');
    File('${tmp.path}/sfx_chime.wav').writeAsStringSync('');
    expect(scan(filesUnder(tmp.path)).length, 2);
  });

  test('every bundled audio file is a pluck, chord, whistle, loop, sfx or '
      'ui sound', () {
    final names = filesUnder('assets/audio')
        .map((f) => f.uri.pathSegments.last)
        .toList();
    final ok = RegExp(
      r'^(pluck_(pen|dor|mix)_\d\d|chord_(pen|dor|mix)_\d\d|whistle_\d\d|'
      r'loop_(pen|dor|mix)|sfx_[a-z_]+|ui_(tap|back)|calib_tick)\.wav$',
    );
    expect(names.where((n) => !ok.hasMatch(n)), isEmpty);
    expect(names.length, 175);
  });
}
