// AC 8 (copy bans [C5]), AC 1 (name [C1]), AC 2 (no hammer [C2]),
// AC 9 (ASSETS.md lists every bundled file) and test ad IDs only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Precheck condition 5, plus well-known classic game names.
final List<RegExp> banned = [
  for (final w in [
    'plumber',
    'pipes?',
    'mario',
    'kong',
    'barrels?',
    'girders?',
    'donkey',
    'jumpman',
    'pauline',
    'luigi',
    'wreck-?it',
    'fix-?it',
    'popeye',
    'pac-?man',
    'galaga',
    'nintendo',
  ])
    RegExp('\\b$w\\b', caseSensitive: false),
  RegExp(
    r'\blike (mario|kong|donkey|[A-Z][a-z]+ ?(Bros|Kong))',
    caseSensitive: false,
  ),
];

Iterable<File> textFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => RegExp(r'\.(dart|json|md|txt|xml|yaml)$').hasMatch(f.path));

void main() {
  test('no banned words in the app code, rooms or store copy', () {
    final files = [
      ...textFiles('lib'),
      ...textFiles('assets'),
      if (Directory('../store').existsSync()) ...textFiles('../store'),
      File('pubspec.yaml'),
      File('android/app/src/main/AndroidManifest.xml'),
    ];
    expect(files.length, greaterThan(40));
    final hits = <String>[];
    for (final f in files) {
      final text = f.readAsStringSync();
      for (final r in banned) {
        for (final m in r.allMatches(text)) {
          hits.add('${f.path}: "${m.group(0)}"');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('the hero is Ebba Fenwick; no "Ida"; "Fenwick" not in the title', () {
    final strings = File('lib/app/strings.dart').readAsStringSync();
    expect(strings, contains('Ebba Fenwick'));
    for (final f in [...textFiles('lib'), ...textFiles('assets')]) {
      expect(
        RegExp(r'\bIda\b').hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="Boiler Shift"'));
    expect(manifest.contains('Fenwick'), isFalse);
    expect(
      File('lib/app/app_config.dart').readAsStringSync().contains('Fenwick'),
      isFalse,
    );
  });

  test('no hammer asset, no striking animation in the atlas', () {
    for (final f in Directory('assets').listSync(recursive: true)) {
      expect(f.path.toLowerCase().contains('hammer'), isFalse);
      expect(f.path.toLowerCase().contains('swing'), isFalse);
    }
    final atlas = File('assets/images/ebba.json').readAsStringSync();
    for (final w in ['hammer', 'swing', 'strike', 'attack', 'hit']) {
      expect(atlas.contains('"$w'), isFalse, reason: w);
    }
  });

  test('every bundled file is listed in ASSETS.md', () {
    final md = File('../ASSETS.md').readAsStringSync();
    final missing = <String>[];
    for (final f in Directory('assets').listSync(recursive: true)) {
      if (f is! File) continue;
      final rel = f.path.replaceFirst(RegExp(r'^\./'), '');
      final name = rel.split('/').last;
      final listed =
          md.contains(rel) ||
          // Ranges such as "whistle_01.wav … whistle_10.wav" and
          // "shift_01.json … shift_30.json".
          (name.startsWith('whistle_') && md.contains('whistle_01.wav …')) ||
          (name.startsWith('shift_') && md.contains('shift_01.json …'));
      if (!listed) missing.add(rel);
    }
    expect(missing, isEmpty);
  });

  test('test ad IDs only: no real AdMob IDs or secrets in the app', () {
    final real = RegExp(r'ca-app-pub-(?!3940256099942544)\d{16}');
    for (final f in [
      ...textFiles('lib'),
      ...textFiles('android'),
      File('pubspec.yaml'),
    ]) {
      expect(real.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
    expect(File('android/app/google-services.json').existsSync(), isFalse);
  });
}
