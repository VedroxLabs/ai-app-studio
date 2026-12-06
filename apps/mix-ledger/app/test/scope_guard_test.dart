// AC2 (no timer, no database) and AC8 (no presets, string scan).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Every source and asset file a user can see text from.
List<File> shippedTextFiles() => [
  ...Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart')),
  ...Directory('assets')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json') || f.path.endsWith('.svg')),
];

/// Developer/fixer/film-chemistry brand and product names.
const brands = [
  'kodak',
  'ilford',
  'ilfosol',
  'ilfotec',
  'perceptol',
  'microphen',
  'hypam',
  'd-76',
  'd76',
  'xtol',
  'hc-110',
  'hc110',
  'tmax',
  't-max',
  'rodinal',
  'adonal',
  'adox',
  'tetenal',
  'foma',
  'fomadon',
  'bellini',
  'cinestill',
  'fujifilm',
  'fuji',
  'agfa',
  'arista',
  'unicolor',
  'legacy pro',
  'formulary',
  'diafine',
  'pyrocat',
  'moersch',
  'df96',
  'kodak flexicolor',
  'flexicolor',
  'c-41',
  'c41',
  'e-6',
  'ecn-2',
];

/// Wording reserved for other apps [B4] or excluded by the spec.
const forbiddenWords = [
  'exposure',
  'metering',
  'light meter',
  'reciprocity',
  'pinhole',
  'f-stop',
  'aperture',
  'shutter',
  'agitat',
  'countdown',
  'process timer',
  'step timer',
  'toxic',
  'hazard',
  'poison',
  'gloves',
  'ventilat',
  'health',
  'safety',
  'first aid',
  'skin',
  'inhal',
];

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  group('AC2: no timer, no time database', () {
    test('the clip-test stopwatch is the only running clock', () {
      final clocks = RegExp(
        r'Timer\.periodic|createTicker|Ticker\(|AnimationController\(|'
        r'Stream\.periodic|CountdownTimer',
      );
      final users = [
        for (final f in Directory('lib').listSync(recursive: true))
          if (f is File &&
              f.path.endsWith('.dart') &&
              clocks.hasMatch(f.readAsStringSync()))
            f.path.replaceAll(r'\', '/'),
      ];
      expect(users, ['lib/features/clip_test/clip_test_screen.dart']);
    });

    test('no film/developer time list is bundled', () {
      final assets =
          Directory('assets')
              .listSync(recursive: true)
              .whereType<File>()
              .map((f) => f.path.replaceAll(r'\', '/'))
              .toList()
            ..sort();
      expect(assets, [
        'assets/formats.json',
        'assets/icon/icon-background.svg',
        'assets/icon/icon-foreground.svg',
        'assets/icon/icon.svg',
      ]);
      final formats = File('assets/formats.json').readAsStringSync();
      for (final k in ['time', 'min', 'sec', 'temp', 'dilution']) {
        expect(formats.toLowerCase(), isNot(contains(k)));
      }
    });
  });

  group('AC8: no presets', () {
    testWidgets('a new batch has every numeric field empty', (tester) async {
      await boot(tester);
      await tapKey(tester, 'mix-batch');
      String fieldText(String key) => tester
          .widget<TextField>(find.byKey(Key('field-$key')))
          .controller!
          .text;
      for (final k in ['volume', 'capacity', 'shelf', 'base']) {
        await reveal(tester, find.byKey(Key('field-$k')));
        expect(fieldText(k), isEmpty, reason: k);
      }
      for (final shape in ['percentPerRoll', 'secondsPerRoll', 'replenish']) {
        await tapKey(tester, 'rule-$shape');
        for (final k in ['x', 'y', 'n', 'z']) {
          if (find.byKey(Key('field-$k')).evaluate().isEmpty) continue;
          expect(fieldText(k), isEmpty, reason: '$shape $k');
        }
      }
      // No hint suggests a number either (the base hint is the format).
      final hints = tester
          .widgetList<TextField>(find.byType(TextField))
          .map((t) => t.decoration?.hintText ?? '')
          .join(' ');
      expect(RegExp(r'\d').hasMatch(hints.replaceAll('m:ss', '')), isFalse);
    });

    test('shipped strings and assets: no brand names, no exposure/'
        'metering/reciprocity/pinhole wording, no safety or health text', () {
      for (final f in shippedTextFiles()) {
        final t = f.readAsStringSync().toLowerCase();
        for (final w in [...brands, ...forbiddenWords]) {
          expect(
            RegExp('\\b${RegExp.escape(w)}').hasMatch(t),
            isFalse,
            reason: '"$w" in ${f.path}',
          );
        }
      }
    });

    test('the only disposal wording is the static Detail line', () {
      final hits = <String>[];
      for (final f in shippedTextFiles()) {
        // The word itself, not identifiers such as disposalLine.
        final t = f.readAsStringSync();
        hits.addAll(
          RegExp(r'(?<![\w-])[Dd]isposal(?![\w-])')
              .allMatches(t)
              .map((_) => f.path.replaceAll(r'\', '/')),
        );
      }
      expect(hits, ['lib/app/strings.dart']);
    });
  });
}
