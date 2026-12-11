// AC 1 (band [C1]), AC 2 (post vault, no rain/umbrella/dance [C2]),
// AC 3 (ticket [C3]), AC 10 (copy [C4, C6]), AC 11 (art [C5, C7]),
// ASSETS.md lists every bundled file, test ad IDs only, no data.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/app_config.dart';
import 'package:flyaway_ticket/app/strings.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:flyaway_ticket/theme/ft_ticket_text.dart';

Iterable<File> textFiles(String dir) => Directory(dir).existsSync()
    ? Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => RegExp(r'\.(dart|json|md|txt|xml|yaml)$').hasMatch(f.path),
          )
    : const <File>[];

/// Player-facing text: code, level data, runtime strings, manifest, store.
List<File> copyFiles() => [
  ...textFiles('lib'),
  ...textFiles('assets/levels'),
  File('assets/ticket_text.json'),
  ...textFiles('../store'),
  File('pubspec.yaml'),
  File('android/app/src/main/AndroidManifest.xml'),
];

/// Atlas frame and tile names (the notes in asset-art's JSON describe
/// what is *not* drawn, so only names are scanned there).
List<String> atlasNames() {
  final names = <String>[];
  for (final f in Directory('assets/images').listSync().whereType<File>()) {
    if (!f.path.endsWith('.json')) continue;
    final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final frames = (j['frames'] ?? j['glyphs']) as Map<String, dynamic>;
    names.addAll(frames.keys);
    if (j['tiles'] is List) names.addAll((j['tiles'] as List).cast<String>());
    if (j['columns'] is List) {
      names.addAll((j['columns'] as List).cast<String>());
    }
  }
  return names;
}

List<String> hits(List<RegExp> banned, {bool withAtlas = true}) {
  final out = <String>[];
  for (final f in copyFiles()) {
    final text = f.readAsStringSync();
    for (final r in banned) {
      for (final m in r.allMatches(text)) {
        out.add('${f.path}: "${m.group(0)}"');
      }
    }
  }
  if (withAtlas) {
    for (final n in atlasNames()) {
      for (final r in banned) {
        if (r.hasMatch(n)) out.add('atlas: $n');
      }
    }
  }
  return out;
}

RegExp word(String w) => RegExp('\\b$w\\b', caseSensitive: false);

Future<List<int>> rgba(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

Set<int> opaqueColours(List<int> px) => {
  for (var i = 0; i < px.length; i += 4)
    if (px[i + 3] > 0) (px[i] << 16) | (px[i + 1] << 8) | px[i + 2],
};

void main() {
  test('AC 1: band is Quillfen, from the one generated constant only', () {
    expect(kTicketBand, 'QUILLFEN');
    final j = jsonDecode(File('assets/ticket_text.json').readAsStringSync());
    expect((j as Map)['band'], kTicketBand);
    final name = RegExp('quillfen', caseSensitive: false);
    for (final f in [...textFiles('lib'), ...textFiles('assets')]) {
      if (f.path.endsWith('ft_ticket_text.dart') ||
          f.path.endsWith('ticket_text.json')) {
        continue;
      }
      expect(name.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });

  test('AC 1: no "Tide"/"Tides" anywhere in the app, assets or store', () {
    final tide = [word('tides?'), RegExp('low ?tide', caseSensitive: false)];
    expect(hits(tide), isEmpty);
    // Asset-art notes included for this one.
    for (final f in textFiles('assets')) {
      expect(word('tides?').hasMatch(f.readAsStringSync()), isFalse);
    }
  });

  test('AC 2: no rain, umbrella, puddle or dance asset; lamps are scenery', () {
    final bad = RegExp(
      r'rain|umbrella|puddle|dance|swing|spin',
      caseSensitive: false,
    );
    for (final f in Directory('assets').listSync(recursive: true)) {
      expect(bad.hasMatch(f.path), isFalse, reason: f.path);
    }
    for (final n in atlasNames()) {
      expect(bad.hasMatch(n), isFalse, reason: n);
    }
    final lamps = atlasNames().where((n) => n.contains('lamp'));
    expect(lamps, isNotEmpty);
    for (final n in lamps) {
      expect(n.endsWith('_scenery'), isTrue, reason: n);
    }
    // The vault animation exists and is the only way up from the street.
    expect(atlasNames(), containsAll(['vault_0', 'vault_3']));
    expect(hits([word('rain'), word('umbrella'), word('puddles?')]), isEmpty);
  });

  test('AC 3 / AC 10: banned words, names, venues and cabinet terms', () {
    final banned = [
      for (final w in [
        'golden',
        'gold',
        'chocolate',
        'wonka',
        'train ticket',
        'subway surfers?',
        'vector',
        'jetpack joyride',
        'road ?runner',
        'gust buster',
        'wile',
        'coyote',
        'mario',
        'circus charlie',
        'nintendo',
        'singin',
        'ticketmaster',
        'eventbrite',
        'live nation',
        'stubhub',
        'cabinets?',
        'marquees?',
        'joysticks?',
        'coin-?op',
        'insert coin',
        'endless runner',
        'eiffel',
        'big ben',
        'thames',
        'brooklyn',
        'times square',
        'colosseum',
        'rialto',
      ])
        word(w),
      // The district formerly named after a bridge is Ferry Steps.
      RegExp(r'\bBridge\b'),
    ];
    expect(hits(banned), isEmpty);
  });

  test('AC 10: no runner/surf/dash/rush/gust in the title or app label', () {
    final title = RegExp(r'runner|surf|dash|rush|gust', caseSensitive: false);
    expect(title.hasMatch(AppConfig.appName), isFalse);
    expect(title.hasMatch(Strings.appName), isFalse);
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="Flyaway Ticket"'));
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final desc = RegExp(
      r'^description: (.*)$',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1)!;
    expect(title.hasMatch(desc), isFalse);
  });

  test('AC 10: districts are the five fictional ones', () {
    final names = {
      for (var i = 1; i <= 30; i++)
        (jsonDecode(
          File('assets/levels/chase_${i.toString().padLeft(2, '0')}.json')
              .readAsStringSync(),
        ) as Map)['district'],
    };
    expect(names, {'market', 'tram', 'arcade', 'dock', 'ferry'});
    final d = jsonDecode(
      File('assets/images/districts.json').readAsStringSync(),
    );
    expect((d as Map)['district_names'], {
      'market': 'Market Row',
      'tram': 'Tram Depot',
      'arcade': 'Old Arcade Street',
      'dock': 'Dockside',
      'ferry': 'Ferry Steps',
    });
  });

  testWidgets('AC 3: ticket art is pink, cream and pink dark only '
      '(never gold or yellow); the band is on its own text layer', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const pink = 0xF25C8A, pinkDark = 0xB8406A, cream = 0xF4E9D0;
      const teal = 0x2F7F89, tealLight = 0x5EC4C9; // river / splash only
      final ticket = opaqueColours(await rgba('assets/images/ticket.png'));
      expect(
        ticket.difference({pink, pinkDark, cream, teal, tealLight}),
        isEmpty,
      );
      for (final c in ticket) {
        final r = c >> 16, g = (c >> 8) & 255, b = c & 255;
        final yellowish = r > 180 && g > 140 && b < 90;
        expect(yellowish, isFalse, reason: c.toRadixString(16));
      }
      final text = opaqueColours(
        await rgba('assets/images/ticket_card_text.png'),
      );
      expect(text, {0x2B2140}, reason: 'dusk violet text layer');
    });
  });

  testWidgets('AC 11: Tove uses no brick or pink-dark (no red accents)', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final tove = opaqueColours(await rgba('assets/images/tove.png'));
      expect(tove.contains(0x8E5A4B), isFalse, reason: 'brick');
      expect(tove.contains(0xB8406A), isFalse, reason: 'pink dark');
      final palette =
          (jsonDecode(File('assets/palette.json').readAsStringSync()) as Map)
              .values
              .map(
                (v) => int.parse(
                  ((v as Map)['hex'] as String).substring(1),
                  radix: 16,
                ),
              )
              .toSet();
      expect(palette, hasLength(16));
      expect(tove.difference(palette), isEmpty, reason: '16-colour palette');
    });
  });

  test('every bundled file is listed in ASSETS.md', () {
    final md = File('../ASSETS.md').readAsStringSync();
    final missing = <String>[];
    for (final f in Directory('assets').listSync(recursive: true)) {
      if (f is! File) continue;
      final rel = f.path.replaceFirst(RegExp(r'^\./'), '');
      final name = rel.split('/').last;
      final stem = name.replaceAll(RegExp(r'\.\w+$'), '');
      final listed =
          md.contains(rel) ||
          md.contains(name) ||
          (rel.startsWith('assets/audio/') && md.contains(stem)) ||
          (name.startsWith('chase_') && md.contains('chase_01.json …'));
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
    expect(File('android/key.properties').existsSync(), isFalse);
  });

  test('data: no permissions added; only progress keys are stored', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest.contains('<uses-permission'), isFalse);
    expect(manifest, contains('sensorLandscape'));
    for (final k in ProgressStore.keys) {
      expect(k, startsWith('flyaway_ticket.'));
    }
    // No network or analytics endpoints in our code.
    for (final f in textFiles('lib')) {
      final t = f.readAsStringSync();
      expect(t.contains('http.'), isFalse, reason: f.path);
      expect(t.contains('HttpClient'), isFalse, reason: f.path);
    }
  });
}
