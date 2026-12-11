// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/flyaway-ticket/app with:
//   python3 test_store/make_store_fonts.py      (once; needs fontTools)
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output: apps/flyaway-ticket/store/screenshots/
// *.png (1920x1080, landscape: the game is landscape-locked). The feature
// graphic and icon are asset-art's files and are not touched here.
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so system-font text would render as boxes. The flutter-tester device used
// by `flutter run` has no such flag; FLUTTER_TEST keeps the headless
// automated test binding. The SDK's Roboto lacks the "★" and "☆" of the
// District map tiles (a phone draws them from its fallback fonts), so
// make_store_fonts.py writes Roboto copies with those glyphs added from
// DejaVu Sans to build/store_fonts/ (git-ignored, never shipped).
//
// Every chase shown is a shipped chase file run by the real ChaseSim on the
// real PlayScreen and FlyawayGame. Input comes only from the game's own
// ChaseBot (the scripted player the QA suite uses), pressing the same
// buttons a player can, or from holding Ease off for the escape; nothing
// in the sim is set by hand. Ads are never initialised, so no ad slot
// appears. This file lives outside test/ so the QA suite does not run it,
// which makes the analyzer treat SharedPreferences' @visibleForTesting
// mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flame/flame.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/game_context.dart';
import 'package:flyaway_ticket/app/theme.dart';
import 'package:flyaway_ticket/features/map/district_map_screen.dart';
import 'package:flyaway_ticket/features/play/play_screen.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:flyaway_ticket/features/results/results_screen.dart';
import 'package:flyaway_ticket/features/title/title_screen.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';
import 'package:flyaway_ticket/game/render/sheets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../test/disk.dart';
import '../test/helpers.dart' show servicesWith, pumpFor, gameOf;

const _shots = '../../store/screenshots';
const _storeFonts = 'build/store_fonts';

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

/// A record on chases 1..[upTo], from the game's own rules: the bot's
/// catch of each chase gives its stars, score and time.
Map<String, Object> _prefs(int upTo) {
  final stars = <String, int>{};
  final score = <String, int>{};
  final time = <String, int>{};
  for (var i = 1; i <= upTo; i++) {
    final s = runBot(ChaseSim(diskContent.chase(i)));
    if (!s.caught) continue;
    stars['$i'] = s.stars;
    score['$i'] = s.score;
    time['$i'] = (s.endTime * 10).round();
  }
  return {
    'flyaway_ticket.stars': jsonEncode(stars),
    'flyaway_ticket.best_score': jsonEncode(score),
    'flyaway_ticket.best_time': jsonEncode(time),
    'flyaway_ticket.music': false,
    'flyaway_ticket.sfx': false,
    'flyaway_ticket.haptics': false,
  };
}

Future<GameContext> _ctx(Map<String, Object> prefs) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  return GameContext(
    services: servicesWith(FakeAdsService()), // never initialised: no ads
    store: await ProgressStore.load(),
    content: diskContent,
    clock: () => DateTime(2026, 12, 11, 19),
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

/// Runs the chase on screen in 16 ms frames, with the bot pressing the
/// buttons before each frame, until [done] (or the chase ends).
Future<void> _botUntil(
  WidgetTester tester,
  ChaseSim s,
  ChaseBot bot,
  bool Function(ChaseSim) done, {
  bool firstTimer = false,
}) async {
  while (!s.finished && s.time < Tuning.maxSeconds && !done(s)) {
    bot.drive(s);
    // A first-time player lunges when the hint says so (as in the AC 8
    // test).
    if (firstTimer && s.hint != Hint.lunge) s.controls.lunge = false;
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// True while a gust's tell is showing (between its tell start and the
/// gust itself).
bool _tellShowing(ChaseSim s) {
  for (final g in s.plan.gusts) {
    if (s.time >= g.tellStart + 0.4 && s.time < g.t0) return true;
  }
  return false;
}

// Decode the atlases once into Flame's global cache (real async).
Future<void> _warm(WidgetTester tester) async {
  await tester.runAsync(() => Sheets.load(Flame.images, rootBundle));
}

/// Puts chase [id] on screen and returns its sim once the field is drawn.
Future<ChaseSim> _open(WidgetTester tester, GameContext ctx, int id) async {
  await _pump(tester, PlayScreen.chase(ctx: ctx, id: id));
  final game = gameOf(tester);
  for (var i = 0; i < 20 && !game.isLoadedAndReady; i++) {
    await _images(tester);
  }
  expect(game.isLoadedAndReady, isTrue);
  return game.sim;
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/flyaway-ticket/app (see header).');
  }
  if (!File('$_storeFonts/Roboto-Regular.ttf').existsSync()) {
    throw StateError(
      'Run python3 test_store/make_store_fonts.py first (adds ★ ☆).',
    );
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _storeFonts, _roboto);
    // The flutter-tester default family: unnamed text then uses Roboto.
    await _loadFont('DejaVu Sans', _storeFonts, _roboto);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  // One testWidgets for every shot: the app caches its atlas futures in
  // statics, and a future cached in an earlier test's fake-async zone never
  // completes its listeners in a later test (the sprites would fall back to
  // letters and the pixel font to the system font).
  testWidgets('store screenshots', (tester) async {
    _phone(tester);
    await _warm(tester);
    // Chase 1 first: it is the scripted first-time run of the AC 8 test.
    await shot02to04(tester);
    await shot01(tester);
    await shot05(tester);
    await shot06(tester);
    await shot07(tester);
    await shot08(tester);
    // Leave no chase running.
    await tester.pumpWidget(const SizedBox());
  });
}

Future<void> shot01(WidgetTester tester) async {
  final ctx = await _ctx(_prefs(11));
  final s = await _open(tester, ctx, 12);
  s.skipIntro();
  final bot = ChaseBot();
  await _botUntil(
    tester,
    s,
    bot,
    (s) => s.time > 11.5 && s.lane == Tuning.roof,
  );
  expect(s.finished, isFalse);
  await _shot(tester, '01-tram-depot');
}

Future<void> shot02to04(WidgetTester tester) async {
  final ctx = await _ctx(const {});
  final s = await _open(tester, ctx, 1);
  final bot = ChaseBot();
  // The opening flip plays (not skipped), then the first chase's hints.
  await _botUntil(
    tester,
    s,
    bot,
    (s) =>
        s.hint == Hint.laundry && s.time > s.plan.gusts.first.tellStart + 0.5,
    firstTimer: true,
  );
  await _shot(tester, '02-laundry-tell');
  await _botUntil(
    tester,
    s,
    bot,
    (s) => s.hint == Hint.lunge,
    firstTimer: true,
  );
  await _shot(tester, '03-lunge');
  await _botUntil(tester, s, bot, (s) => false, firstTimer: true);
  expect(
    s.caught,
    isTrue,
    reason: '${s.state} ${s.time} lane ${s.lane} x ${s.x}',
  );
  await pumpFor(tester, const Duration(milliseconds: 1500));
  expect(find.byType(ResultsScreen), findsOneWidget);
  await _shot(tester, '04-caught');
}

Future<void> shot05(WidgetTester tester) async {
  final ctx = await _ctx(_prefs(26));
  final s = await _open(tester, ctx, 27);
  s.skipIntro();
  final bot = ChaseBot();
  await _botUntil(
    tester,
    s,
    bot,
    (s) => s.time > 6.5 && s.lane != Tuning.street && _tellShowing(s),
  );
  expect(s.finished, isFalse);
  await _shot(tester, '05-ferry-steps');
}

Future<void> shot06(WidgetTester tester) async {
  final ctx = await _ctx(_prefs(13));
  final s = await _open(tester, ctx, 14);
  s.skipIntro();
  // Ease off the whole way: the ticket reaches the river.
  while (!s.finished) {
    s.controls.left = true;
    await tester.pump(const Duration(milliseconds: 16));
  }
  s.controls.clear();
  await pumpFor(tester, const Duration(milliseconds: 1200));
  // The escape card offers Second Wind; let it go to see the Results.
  await tester.tap(find.byKey(const Key('let-it-go')));
  await pumpFor(tester, const Duration(milliseconds: 800));
  expect(find.byType(ResultsScreen), findsOneWidget);
  // Let the replay play through: the whole flight and the marked tells.
  await pumpFor(tester, const Duration(seconds: 21));
  await _shot(tester, '06-gust-ghost');
}

Future<void> shot07(WidgetTester tester) async {
  final ctx = await _ctx(_prefs(9));
  await _pump(tester, DistrictMapScreen(ctx: ctx));
  await pumpFor(tester, const Duration(milliseconds: 300));
  await _shot(tester, '07-district-map');
}

Future<void> shot08(WidgetTester tester) async {
  final ctx = await _ctx(_prefs(9));
  await _pump(tester, TitleScreen(ctx: ctx));
  await pumpFor(tester, const Duration(milliseconds: 600));
  await _shot(tester, '08-title');
}
