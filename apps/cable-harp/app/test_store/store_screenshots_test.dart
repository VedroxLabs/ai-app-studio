// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/cable-harp/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output: apps/cable-harp/store/screenshots/
// *.png (1920x1080, landscape: the game is landscape-locked). The feature
// graphic and icon are asset-art's files and are not touched here.
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so system-font text would render as boxes. The flutter-tester device used
// by `flutter run` has no such flag; FLUTTER_TEST keeps the headless
// automated test binding. Roboto and Material Icons come from the SDK.
//
// Every span shown is a shipped span file run by the real SwingSim on the
// real PlayScreen and CableHarpGame. Input comes only from the QA suite's
// SwingBot (test/support/bot.dart), which presses and releases the one
// touch control as the hints teach; nothing in the sim is set by hand. The
// melodies on the cards and in Melodies are the notes those runs caught,
// kept with the real Keep button. Ads are never initialised, so no ad slot
// appears. All shots run in one testWidgets: the app caches its atlas and
// font futures in statics, and a future cached in an earlier test's
// fake-async zone never completes its listeners in a later test.
// This file lives outside test/, so the analyzer treats SharedPreferences'
// @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:cable_harp/app/game_context.dart';
import 'package:cable_harp/app/theme.dart';
import 'package:cable_harp/features/map/bridge_map_screen.dart';
import 'package:cable_harp/features/melodies/melodies_screen.dart';
import 'package:cable_harp/features/melody/melody_card.dart';
import 'package:cable_harp/features/progress/progress_store.dart';
import 'package:cable_harp/features/play/play_screen.dart';
import 'package:cable_harp/features/title/title_screen.dart';
import 'package:cable_harp/game/cable_harp_game.dart';
import 'package:cable_harp/game/engine/scoring.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:cable_harp/game/render/sheets.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../test/support/bot.dart';
import '../test/support/helpers.dart'
    show diskContent, servicesWith, pumpFor, FakeSharer;

const _shots = '../../store/screenshots';

String get _sdkFonts {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  return '$root/bin/cache/artifacts/material_fonts';
}

const _roboto = [
  'Roboto-Regular.ttf',
  'Roboto-Medium.ttf',
  'Roboto-Bold.ttf',
  'Roboto-Light.ttf',
];

Future<void> _loadFont(String family, String dir, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$dir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// A 1920 x 1080 landscape phone at 2.625 dpr (731 x 411 dp).
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// A record on spans 1..[upTo] from the game's own rules: the bot's run of
/// each span gives its stars, score and best combo.
Map<String, Object> _record(int upTo) {
  final stars = <String, int>{};
  final best = <String, int>{};
  final combo = <String, int>{};
  for (var id = 1; id <= upTo; id++) {
    final s = SwingSim(diskContent.span(id));
    final bot = SwingBot();
    while (!s.finished && s.time < 400) {
      bot.drive(s);
      s.advance(1 / 60);
      s.clearEvents();
    }
    if (!s.reachedEnd) continue;
    stars['$id'] = starsFor(
      reached: true,
      falls: s.fallsTotal,
      clean: s.clean,
      rated: s.rated,
    );
    best['$id'] = spanScore(
      catches: s.catches,
      clean: s.clean,
      bestCombo: s.bestCombo,
    );
    combo['$id'] = s.bestCombo;
  }
  return {
    'cable_harp.stars': jsonEncode(stars),
    'cable_harp.best': jsonEncode(best),
    'cable_harp.combo': jsonEncode(combo),
  };
}

Future<GameContext> _ctx(Map<String, Object> prefs) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    ...prefs,
    'cable_harp.music': false,
    'cable_harp.sfx': false,
    'cable_harp.haptics': false,
  });
  return GameContext(
    services: servicesWith(FakeAdsService()), // never initialised: no ads
    store: await ProgressStore.load(),
    content: diskContent,
    sharer: FakeSharer(),
    clock: () => DateTime(2026, 12, 11, 20),
  );
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  // A fresh app per shot (the previous one may have pushed routes).
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: home,
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await pumpFor(tester, const Duration(milliseconds: 100));
  await _images(tester);
}

/// Lets every asynchronous atlas load and image decode on screen finish,
/// alternating real time and frames.
Future<void> _images(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _images(tester);
  tester.binding.scheduleFrame();
  await tester.pump();
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_shots/$name.png'),
  );
}

Future<void> _warm(WidgetTester tester) async {
  await tester.runAsync(() => Sheets.load(Flame.images, rootBundle));
}

/// Puts span [id] on screen and returns its sim once the field is drawn.
Future<SwingSim> _open(WidgetTester tester, GameContext ctx, int id) async {
  await _pump(tester, PlayScreen.span(ctx: ctx, id: id));
  final game = tester
      .widget<GameWidget<CableHarpGame>>(find.byType(GameWidget<CableHarpGame>))
      .game!;
  for (var i = 0; i < 20 && !game.isLoadedAndReady; i++) {
    await _images(tester);
  }
  expect(game.isLoadedAndReady, isTrue);
  return game.sim;
}

/// Runs the span on screen in 20 ms frames, with the bot driving before
/// each frame, until [done] (or the span ends).
Future<void> _botUntil(
  WidgetTester tester,
  SwingSim s,
  SwingBot bot,
  bool Function(SwingSim) done,
) async {
  while (!s.finished && s.time < 400 && !done(s)) {
    bot.drive(s);
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Plays the rest of the span, waits for the Melody card and keeps the
/// melody with the real Keep button.
Future<void> _finishAndKeep(
  WidgetTester tester,
  SwingSim s,
  SwingBot bot, {
  String? shot,
  Duration replay = const Duration(seconds: 3),
}) async {
  await _botUntil(tester, s, bot, (_) => false);
  expect(s.reachedEnd, isTrue, reason: bot.log.join('\n'));
  await pumpFor(tester, const Duration(milliseconds: 900));
  expect(find.byType(MelodyCard), findsOneWidget);
  await pumpFor(tester, replay);
  if (shot != null) await _shot(tester, shot);
  await tester.tap(find.byKey(const Key('keep')));
  await pumpFor(tester, const Duration(milliseconds: 400));
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/cable-harp/app (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _sdkFonts, _roboto);
    // The flutter-tester default family: unnamed text then uses Roboto.
    await _loadFont('DejaVu Sans', _sdkFonts, _roboto);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('store screenshots', (tester) async {
    _phone(tester);
    await _warm(tester);
    // One record for the whole session: spans 1..23 as the bot played
    // them, then the runs below add their own results and melodies.
    final ctx = await _ctx(_record(23));

    // 01 span 1, a patient first-timer (as in the AC 8 test).
    var s = await _open(tester, ctx, 1);
    var bot = SwingBot(hangSeconds: 6, startDelay: 3);
    await _botUntil(tester, s, bot, (s) => s.catches >= 3 && s.holding);
    await _botUntil(
      tester,
      s,
      bot,
      (s) => s.state == SwingState.flying && s.time > 26,
    );
    await _shot(tester, '01-span-1');
    await _finishAndKeep(tester, s, bot);

    // 02 span 14 (Dorian): fog banks and a cradle, mid-flight.
    s = await _open(tester, ctx, 14);
    bot = SwingBot();
    await _botUntil(
      tester,
      s,
      bot,
      (s) => s.catches >= 6 && s.state == SwingState.flying,
    );
    await _shot(tester, '02-span-14');
    await _finishAndKeep(tester, s, bot);

    // 03 span 24 (Mixolydian): mid-flight with a combo running; 04 its
    // Melody card (chord tones from clean catches), then Keep.
    s = await _open(tester, ctx, 24);
    bot = SwingBot();
    await _botUntil(
      tester,
      s,
      bot,
      (s) => s.catches >= 8 && s.state == SwingState.flying,
    );
    await _shot(tester, '03-span-24');
    await _finishAndKeep(tester, s, bot, shot: '04-melody-card');

    // 05 Melodies: the three melodies kept above.
    await _pump(tester, MelodiesScreen(ctx: ctx));
    await pumpFor(tester, const Duration(milliseconds: 300));
    await _shot(tester, '05-melodies');

    // 06 Bridge map, 07 Title.
    await _pump(tester, BridgeMapScreen(ctx: ctx));
    await pumpFor(tester, const Duration(milliseconds: 300));
    await _shot(tester, '06-bridge-map');
    await _pump(tester, TitleScreen(ctx: ctx));
    await pumpFor(tester, const Duration(milliseconds: 600));
    await _shot(tester, '07-title');

    // Leave nothing running.
    await tester.pumpWidget(const SizedBox());
  });
}
