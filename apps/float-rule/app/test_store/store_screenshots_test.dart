// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/float-rule/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done). Output:
// apps/float-rule/store/screenshots/*.png (1080x1920) and
// apps/float-rule/store/feature-graphic.png (1024x500).
//
// Why `flutter run` and not `flutter test`: the board draws its clue numbers
// with a TextPainter that names no font family, so it gets the platform
// default (Roboto on Android). `flutter test` always starts the engine with
// --use-test-fonts, which turns every unnamed-family glyph into a box. The
// flutter-tester device used by `flutter run` has no such flag; FLUTTER_TEST
// keeps the headless automated test binding. Roboto (from the Flutter SDK)
// is registered under its own name and under the tester's default family
// name, so unnamed text renders in Roboto as it does on a phone.
// Ads are never initialised, so no ad slot appears in the screenshots.
// Every chart shown is a shipped level; partly solved rows use the level's
// own solution, restored through the game's saved-work format.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flame/game.dart';
import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/features/common/knit_widgets.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/logic/level_data.dart';
import 'package:float_rule/game/stitch_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../test/helpers.dart';

const _shots = '../../store/screenshots';
final _catalog = loadCatalogFromDisk();

String get _fontDir {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  return '$root/bin/cache/artifacts/material_fonts';
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$_fontDir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

const _roboto = [
  'Roboto-Regular.ttf',
  'Roboto-Medium.ttf',
  'Roboto-Bold.ttf',
  'Roboto-Light.ttf',
];

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Stars for levels [from]..[to]; [twos] get 2 stars, the rest 3.
Map<String, int> _stars(int from, int to, {Set<int> twos = const {}}) => {
  for (var i = from; i <= to; i++) '$i': twos.contains(i) ? 2 : 3,
};

/// Saved work for [id]: rows before [fullRows] solved, row [fullRows]
/// solved up to [partial] stitches, the rest empty (anchors stay fixed).
String _work(int id, int fullRows, int partial) {
  final level = _catalog.byId(id)!;
  final cells = <String>[];
  final hints = <String>[];
  for (var r = 0; r < level.rows; r++) {
    final sol = level.solution[r];
    if (r < fullRows) {
      cells.add(sol);
    } else if (r == fullRows) {
      cells.add(
        sol.substring(0, partial) + noAnchorLetter * (level.stitches - partial),
      );
    } else {
      cells.add(noAnchorLetter * level.stitches);
    }
    hints.add('-' * level.stitches);
  }
  return jsonEncode({
    'id': id,
    'cells': cells,
    'hints': hints,
    'mistakes': 0,
    'hintsUsed': 0,
  });
}

/// All rows solved except the last stitch of the last row.
String _almostDone(int id) {
  final level = _catalog.byId(id)!;
  return _work(id, level.rows - 1, level.stitches - 1);
}

Future<ProgressStore> _pump(
  WidgetTester tester,
  Map<String, Object> prefs,
) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  final store = await ProgressStore.load();
  await tester.pumpWidget(
    FloatRuleApp(
      services: fakeStudioServices(firstSession: false),
      store: store,
      catalog: _catalog,
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Map<String, Object> _prefs({
  required Map<String, int> stars,
  String? work,
  int hints = 3,
  bool colourBlind = false,
}) => {
  'float_rule.stars': jsonEncode(stars),
  'float_rule.hints': hints,
  'float_rule.sound': false,
  'float_rule.colour_blind': colourBlind,
  'float_rule.work': ?work,
};

/// GameWidget never settles: pump fixed frames.
Future<void> _frames(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

FloatRuleGame _game(WidgetTester tester) => tester
    .widget<GameWidget<FloatRuleGame>>(find.byType(GameWidget<FloatRuleGame>))
    .game!;

Future<void> _openPlay(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('play')));
  await _frames(tester);
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Draw real elevation shadows for store art, restored straight after (the
  // test binding checks the flag is back to default before tear-down).
  debugDisableShadows = false;
  tester.binding.scheduleFrame();
  await tester.pump();
  try {
    await expectLater(
      find.byType(FloatRuleApp),
      matchesGoldenFile('$_shots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  // Outside `flutter test` nothing sets up golden files: write them here,
  // relative to this file (run from apps/float-rule/app).
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/float-rule/app (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _roboto);
    // The flutter-tester default family: unnamed text then uses Roboto.
    await _loadFont('DejaVu Sans', _roboto);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  // `flutter run` keeps the process alive: leave once everything is written.
  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 flat chart in progress (L12, max 3)', (tester) async {
    _phone(tester);
    await _pump(
      tester,
      _prefs(
        stars: _stars(1, 11, twos: {7, 10}),
        work: _work(12, 5, 4),
      ),
    );
    await _openPlay(tester);
    await _shot(tester, '01-chart-in-progress');
  });

  testWidgets('02 motif complete (L20)', (tester) async {
    _phone(tester);
    await _pump(tester, _prefs(stars: _stars(1, 19), work: _almostDone(20)));
    await _openPlay(tester);
    final game = _game(tester);
    final p = game.puzzle;
    final r = p.rows - 1;
    final c = p.stitches - 1;
    final origin = tester.getTopLeft(find.byType(GameWidget<FloatRuleGame>));
    var guard = 0;
    while (p.cells[r][c] != p.solution[r][c] && guard++ < 3) {
      final at = game.board.stitchCentre(r, c);
      await tester.tapAt(origin + Offset(at.x, at.y));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(p.solved, isTrue);
    await _frames(tester, 30); // Reveal animation (1.8 s).
    expect(find.byKey(const Key('complete')), findsOneWidget);
    await _shot(tester, '02-motif-complete');
  });

  testWidgets('03 how to play: the float limit (L2 overlay)', (tester) async {
    _phone(tester);
    await _pump(tester, _prefs(stars: _stars(1, 1)));
    await _openPlay(tester);
    expect(find.byKey(const Key('tutorial')), findsOneWidget);
    await _frames(tester, 20);
    await _shot(tester, '03-how-to-play');
  });

  testWidgets('04 tighter floats (L25, max 2)', (tester) async {
    _phone(tester);
    await _pump(
      tester,
      _prefs(
        stars: _stars(1, 24, twos: {7, 10, 16, 22}),
        work: _work(25, 4, 6),
      ),
    );
    await _openPlay(tester);
    await _shot(tester, '04-max-2');
  });

  testWidgets('05 in the round (L45)', (tester) async {
    _phone(tester);
    await _pump(
      tester,
      _prefs(
        stars: _stars(1, 44, twos: {7, 10, 16, 22, 30, 37}),
        work: _work(45, 5, 5),
      ),
    );
    await _openPlay(tester);
    expect(find.byKey(const Key('round-badge')), findsOneWidget);
    await _shot(tester, '05-in-the-round');
  });

  testWidgets('06 colour-blind palette (L8)', (tester) async {
    _phone(tester);
    await _pump(
      tester,
      _prefs(stars: _stars(1, 7), work: _work(8, 3, 5), colourBlind: true),
    );
    await _openPlay(tester);
    await _shot(tester, '06-colour-blind');
  });

  testWidgets('07 packs and progress (menu)', (tester) async {
    _phone(tester);
    await _pump(
      tester,
      _prefs(
        stars: {
          ..._stars(1, 20, twos: {7, 10, 14, 16, 19}),
          ..._stars(21, 28, twos: {22, 25, 27}),
        },
      ),
    );
    await _shot(tester, '07-packs');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final iconBytes = File('../store/icon-512.png').readAsBytesSync();
    final icon = MemoryImage(iconBytes);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: Material(
            color: StitchPalette.indigo,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Image(image: icon, width: 420, height: 420),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: 56),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Float Rule',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 76,
                                  color: StitchPalette.cream,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Count the stitches. Mind the floats.\n'
                                'Knit the chart by logic.',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w500,
                                  height: 1.35,
                                  color: Color(0xFFE9B49B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const ColoredBox(
                  color: StitchPalette.pageColor,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: KnitBand(
                      rows: ['#..#..', '.#.#.#', '..###.'],
                      palette: StitchPalette.standard,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final element = tester.element(find.byType(Image));
      await precacheImage(icon, element);
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('../../store/feature-graphic.png'),
    );
  });
}
