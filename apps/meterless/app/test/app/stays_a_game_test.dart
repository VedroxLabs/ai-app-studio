// AC 1 [B1], AC 10 [B3, B4], AC 11 [B5, B6]: static and on-screen scans.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/theme/mt_palette.dart';

import '../helpers.dart';

/// Every user-facing text source: Dart code (strings live in
/// lib/app/strings.dart, a few labels elsewhere) and the content JSON.
List<File> textSources() => [
  ...Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart')),
  ...Directory('assets')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json')),
];

/// String literals in a Dart file (single and double quoted).
Iterable<String> literals(String src) => RegExp(
  r"'((?:[^'\\\n]|\\.)*)'"
  '|'
  r'"((?:[^"\\\n]|\\.)*)"',
).allMatches(src).map((m) => m.group(1) ?? m.group(2) ?? '');

/// All user-visible strings: Dart literals (minus imports/keys) + JSON text.
List<(String, String)> userStrings() {
  final out = <(String, String)>[];
  for (final f in textSources()) {
    final src = f.readAsStringSync();
    if (f.path.endsWith('.json')) {
      void walk(Object? v) {
        if (v is String) out.add((f.path, v));
        if (v is List) v.forEach(walk);
        if (v is Map) v.values.forEach(walk);
      }

      walk(jsonDecode(src));
    } else {
      for (final l in literals(src)) {
        if (l.startsWith('package:') || l.endsWith('.dart')) continue;
        out.add((f.path, l));
      }
    }
  }
  return out;
}

void main() {
  group('AC 1: it stays a game', () {
    final meterWord = RegExp(r'\bmeter(s|ed|ing)?\b', caseSensitive: false);

    test('no "calculator", "exposure tool"; "meter" only in "Spot meter"', () {
      final bad = <String>[];
      for (final (path, s) in userStrings()) {
        final lower = s.toLowerCase();
        if (lower.contains('calculator') || lower.contains('exposure tool')) {
          bad.add('$path: $s');
        }
        final stripped = s
            .replaceAll('Spot meter', '')
            .replaceAll('spot-meter', ''); // widget key
        if (meterWord.hasMatch(stripped)) bad.add('$path: $s');
      }
      expect(bad, isEmpty);
    });

    test('app manifest adds no permission; no CAMERA anywhere', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, isNot(contains('uses-permission')));
      expect(manifest, isNot(contains('CAMERA')));
    });

    test('plugin manifests: only studio_core ads declare a permission', () {
      final cfg = jsonDecode(
        File('.dart_tool/package_config.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final declared = <String, List<String>>{};
      for (final p in (cfg['packages'] as List).cast<Map<String, dynamic>>()) {
        final root = Uri.parse(p['rootUri'] as String);
        final dir = root.isAbsolute
            ? Directory.fromUri(root)
            : Directory.fromUri(
                Uri.file('${Directory.current.path}/.dart_tool/')
                    .resolveUri(root),
              );
        final m = File('${dir.path}/android/src/main/AndroidManifest.xml');
        if (!m.existsSync()) continue;
        final perms = RegExp(r'uses-permission[^>]*android:name="([^"]+)"')
            .allMatches(m.readAsStringSync())
            .map((x) => x.group(1)!)
            .toList();
        if (perms.isNotEmpty) declared[p['name'] as String] = perms;
      }
      expect(declared, {
        'google_mobile_ads': ['android.permission.INTERNET'],
      });
    });

    testWidgets(
      'Shoot shows no EV, needle or suggestion (coach on R1 f1 only)',
      (tester) async {
        tester.view.physicalSize = const Size(411, 891) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final ev = RegExp(r'\bEV\b');
        for (final id in [1, 7, 16, 28, 40]) {
          freshPrefs();
          final ctx = await makeCtx();
          final roll = content.roll(id);
          await pumpOverHome(tester, ctx, ShootScreen(ctx: ctx, roll: roll));
          await pumpFor(tester, ShootScreen.filmCardTime);
          for (var f = 0; f < roll.frames; f++) {
            final texts = tester
                .widgetList<Text>(find.byType(Text))
                .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
                .toList();
            for (final t in texts) {
              expect(ev.hasMatch(t), isFalse, reason: 'R$id f${f + 1}: $t');
              expect(t.toLowerCase(), isNot(contains('meter:')));
            }
            final coach = find.byKey(const Key('coach'));
            if (id == 1 && f == 0) {
              expect(coach, findsOneWidget);
            } else {
              expect(coach, findsNothing, reason: 'R$id f${f + 1}');
            }
            await tester.tap(find.byKey(const Key('shutter-button')));
            await pumpFor(tester, const Duration(milliseconds: 200));
          }
          // Roll done: the contact sheet replaced Shoot.
          await pumpFor(tester, const Duration(seconds: 1));
          expect(find.byType(ShootScreen), findsNothing, reason: 'R$id');
        }
      },
    );
  });

  group('AC 10: art and IP', () {
    test('no bitmap in assets/ (scenes drawn in code)', () {
      final bitmaps = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => RegExp(
              r'\.(png|jpe?g|webp|gif|bmp)$',
              caseSensitive: false,
            ).hasMatch(f.path),
          )
          .map((f) => f.path)
          .toList();
      expect(bitmaps, isEmpty);
      // Launcher icon bitmaps live only under android/res/mipmap-*.
      final res = Directory('android/app/src/main/res')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .map((f) => f.path)
          .toList();
      expect(
        res.every((p) => p.contains('/mipmap-') && p.contains('ic_launcher')),
        isTrue,
        reason: '$res',
      );
    });

    test('pubspec bundles only levels, notes and audio', () {
      final pub = File('pubspec.yaml').readAsStringSync();
      expect(pub, contains('- assets/levels/'));
      expect(pub, contains('- assets/notes.json'));
      expect(pub, contains('- assets/audio/'));
      expect(pub, isNot(contains('- assets/icon')));
      expect(pub, isNot(contains('fonts:')));
    });

    test('no real film or camera brand names anywhere in code or content', () {
      const brands = [
        'kodak',
        'kodachrome',
        'ektachrome',
        'ektar',
        'portra',
        'tri-x',
        'trix',
        'fuji',
        'fujifilm',
        'velvia',
        'provia',
        'superia',
        'acros',
        'ilford',
        'hp5',
        'fp4',
        'agfa',
        'lomography',
        'cinestill',
        'foma',
        'rollei',
        'leica',
        'nikon',
        'canon',
        'pentax',
        'olympus',
        'minolta',
        'hasselblad',
        'yashica',
        'mamiya',
        'zeiss',
        'contax',
        'voigtlander',
        'voigtländer',
        'polaroid',
        'holga',
        'zenit',
        'praktica',
        'konica',
        'ricoh',
        'sony',
        'kiev',
        'lubitel',
        'brownie',
        'instax',
        'sekonic',
        'gossen',
      ];
      final hits = <String>[];
      for (final f in textSources()) {
        final src = f.readAsStringSync().toLowerCase();
        for (final b in brands) {
          if (RegExp('\\b${RegExp.escape(b)}\\b').hasMatch(src)) {
            hits.add('${f.path}: $b');
          }
        }
      }
      expect(hits, isEmpty);
    });
  });

  group('AC 11: separation', () {
    test('no pinhole, reciprocity, grid or deduction content', () {
      final banned = RegExp(
        r'\b(pinhole|reciprocity|grid|deduc\w*|nonogram|picross)\b',
        caseSensitive: false,
      );
      final hits = [
        for (final (path, s) in userStrings())
          if (banned.hasMatch(s)) '$path: $s',
      ];
      expect(hits, isEmpty);
    });

    test('palette matches ASSETS.md (warm grey / ink / signal red)', () {
      final assets = File('../ASSETS.md').readAsStringSync();
      for (final (c, hex) in [
        (MtPalette.warmGrey, '#ECEAE6'),
        (MtPalette.ink, '#151515'),
        (MtPalette.signalRed, '#D7263D'),
      ]) {
        expect(assets, contains(hex));
        expect(c.toARGB32() & 0xFFFFFF, int.parse(hex.substring(1), radix: 16));
      }
      expect(assets, contains('aperture dial'));
      expect(assets, contains('contact-sheet strip of five frames'));
    });

    test('no currency anywhere (stars are progress only)', () {
      final banned = RegExp(
        r'\b(coins?|gems?|currency|gacha|loot|credits? balance)\b',
        caseSensitive: false,
      );
      final hits = [
        for (final (path, s) in userStrings())
          if (banned.hasMatch(s)) '$path: $s',
      ];
      expect(hits, isEmpty);
    });
  });
}
