// Store screenshots and feature graphic for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/boiler-shift/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output: apps/boiler-shift/store/screenshots/*.png
// (1920x1080, landscape: the game is landscape-locked) and
// apps/boiler-shift/store/feature-graphic.png (1024x500).
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so system-font text would render as boxes. The flutter-tester device used
// by `flutter run` has no such flag; FLUTTER_TEST keeps the headless
// automated test binding. The SDK's Roboto lacks the "★" and "☆" of the
// Shift select tiles (a phone draws them from its fallback fonts), so
// make_store_fonts.py writes Roboto copies with those glyphs added from
// DejaVu Sans to build/store_fonts/ (git-ignored, never shipped); this
// harness refuses to run without them.
//
// Every shift shown is a shipped room played by the real ShiftSim on the
// real PlayScreen: inputs are scripted (walk, climb, jump, crank), nothing in
// the sim is set by hand. Ads are never initialised, so no ad slot appears.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test
// use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:boiler_shift/app/game_context.dart';
import 'package:boiler_shift/app/theme.dart';
import 'package:boiler_shift/features/common/pixel_widgets.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/progress/progress_store.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/features/shifts/shift_select_screen.dart';
import 'package:boiler_shift/features/title/title_screen.dart';
import 'package:boiler_shift/game/boiler_shift_game.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:boiler_shift/game/render/room_painter.dart';
import 'package:boiler_shift/game/render/sheets.dart';
import 'package:boiler_shift/theme/bs_palette.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../test/app/autopilot.dart';
import '../test/disk.dart';
import '../test/helpers.dart' show servicesWith, pumpFor;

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

/// A plausible record: stars and bests on shifts 1..[upTo], from the
/// game's own scoring (bleeds x 100 + (100 - peak) x 10).
Map<String, Object> _prefs(int upTo) {
  final stars = <String, int>{};
  final best = <String, int>{};
  for (var i = 1; i <= upTo; i++) {
    final peak = const {4, 9, 13, 16}.contains(i) ? 81 : (i % 3 == 0 ? 74 : 66);
    stars['$i'] = peak <= 70 ? 3 : 2;
    final bleeds = 6 + i ~/ 2 + i % 4;
    best['$i'] = bleeds * 100 + (100 - peak) * 10;
  }
  return {
    'boiler_shift.stars': jsonEncode(stars),
    'boiler_shift.best': jsonEncode(best),
    'boiler_shift.music': false,
    'boiler_shift.sfx': false,
    'boiler_shift.haptics': false,
  };
}

Future<GameContext> _ctx(Map<String, Object> prefs) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  return GameContext(
    services: servicesWith(FakeAdsService()), // never initialised: no ads
    store: await ProgressStore.load(),
    content: diskContent,
    clock: () => DateTime(2026, 12, 6, 21),
  );
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: home,
    ),
  );
  // Let the cached atlases resolve (real async), then settle a frame.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await pumpFor(tester, const Duration(milliseconds: 400));
  await _images(tester);
}

/// Lets every Image.asset on screen (control glyphs, stars) finish its
/// real asynchronous load and decode, alternating real time and frames.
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  tester.binding.scheduleFrame();
  await tester.pump();
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_shots/$name.png'),
  );
}

ShiftSim _sim(WidgetTester tester) => tester
    .widget<GameWidget<BoilerShiftGame>>(
      find.byType(GameWidget<BoilerShiftGame>),
    )
    .game!
    .sim;

/// Runs the shift one 20 ms frame at a time, calling [drive] before each
/// frame, until [done] or [limit] seconds of shift time.
Future<void> _play(
  WidgetTester tester,
  ShiftSim s,
  void Function(ShiftSim) drive,
  bool Function(ShiftSim) done, {
  double limit = 200,
}) async {
  while (!done(s) && s.time < limit && !s.finished) {
    drive(s);
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Walks along the current catwalk to x = [target] (field px).
void Function(ShiftSim) _walkTo(double target) =>
    (s) => s.controls
      ..crank = false
      ..right = s.x < target - 1
      ..left = s.x > target + 1;

/// Walks along the current catwalk to valve [g] and holds Crank until it
/// bleeds.
void Function(ShiftSim) _toValve(int g) {
  return (s) {
    final c = s.controls;
    if (s.valveHere == g) {
      c
        ..left = false
        ..right = false
        ..crank = true;
      return;
    }
    final target = s.room.gauges[g].valveX * Tuning.tile + 4.0;
    c
      ..crank = false
      ..right = s.x < target - 1
      ..left = s.x > target + 1;
  };
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/boiler-shift/app (see header).');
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

  // Decode the atlases once into Flame's global cache (real async).
  Future<Sheets> warm(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        await PixelFont.load();
        return Sheets.load(Flame.images, rootBundle);
      }))!;

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 shift 23: crank under pressure', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(_prefs(22));
    await _pump(tester, PlayScreen.shift(ctx: ctx, id: 23));
    final s = _sim(tester);
    // Let the six gauges climb, then walk left to valve 1 and crank it;
    // the shot is mid-crank (wrench on the nut, wheel turning).
    await _play(tester, s, (s) => s.controls.clear(), (s) => s.time >= 26);
    await _play(
      tester,
      s,
      _toValve(0),
      (s) => s.pose == Pose.crank && s.crankT >= 0.35,
    );
    await _shot(tester, '01-shift-23');
  });

  testWidgets('02 shift 1: the first bleed', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(const {});
    await _pump(tester, PlayScreen.shift(ctx: ctx, id: 1));
    final s = _sim(tester);
    final pilot = ShiftOneAutopilot();
    await _play(tester, s, pilot.drive, (s) => pilot.phase >= 2);
    await _play(tester, s, pilot.drive, (s) => s.jetLeft[0] < 1.5);
    await _shot(tester, '02-first-bleed');
  });

  testWidgets('03 shift 1: steam hop, then 04 results', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(const {});
    await _pump(tester, PlayScreen.shift(ctx: ctx, id: 1));
    final s = _sim(tester);
    final pilot = ShiftOneAutopilot();
    await _play(
      tester,
      s,
      pilot.drive,
      (s) => s.pose == Pose.hop && s.y < 15 * Tuning.tile,
    );
    await _shot(tester, '03-steam-hop');
    await _play(tester, s, pilot.drive, (s) => false);
    await pumpFor(tester, const Duration(milliseconds: 1500));
    expect(find.byType(ResultsScreen), findsOneWidget);
    await _shot(tester, '04-results');
  });

  testWidgets('05 shift 18: soot lane and steam', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(_prefs(17));
    await _pump(tester, PlayScreen.shift(ctx: ctx, id: 18));
    final s = _sim(tester);
    await _play(tester, s, (s) => s.controls.clear(), (s) => s.time >= 14);
    // Walk past valve 3 and turn back, so the crank stance is on the far
    // side of its left-firing jet.
    await _play(tester, s, _walkTo(27 * 8 + 4), (s) => s.x >= 27 * 8 + 3);
    await _play(tester, s, _toValve(2), (s) => s.bleeds >= 1);
    s.controls.clear();
    await _play(tester, s, (_) {}, (s) => s.jetLeft[2] < 1.3);
    expect(s.pose, isNot(Pose.stagger));
    await _shot(tester, '05-shift-18');
  });

  testWidgets('06 shift select', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(_prefs(17));
    await _pump(tester, ShiftSelectScreen(ctx: ctx));
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await pumpFor(tester, const Duration(milliseconds: 300));
    await _shot(tester, '06-shifts');
  });

  testWidgets('07 title', (tester) async {
    _phone(tester);
    await warm(tester);
    final ctx = await _ctx(_prefs(17));
    await _pump(tester, TitleScreen(ctx: ctx));
    await _shot(tester, '07-title');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sheets = await warm(tester);

    // Shift 18 played by the sim: wait, walk past valve 3, turn back and
    // crank it; frozen while its jet fires along the catwalk, away from her.
    final room = diskContent.shift(18);
    final s = ShiftSim(room);
    final drive = _toValve(2);
    while (s.time < 14) {
      s.advance(0.02);
      s.clearEvents();
    }
    final walk = _walkTo(27 * 8 + 4);
    while (s.x < 27 * 8 + 3 && s.time < 60) {
      walk(s);
      s.advance(0.02);
      s.clearEvents();
    }
    while (s.bleeds < 1 && s.time < 60) {
      drive(s);
      s.advance(0.02);
      s.clearEvents();
    }
    s.controls.clear();
    while (s.jetLeft[2] > 1.5) {
      s.advance(0.02);
      s.clearEvents();
    }
    final painter = RoomPainter(sheets, room)..scanlines = false;
    final fgKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: RepaintBoundary(
          key: fgKey,
          child: _FeatureGraphic(painter: painter, sim: s),
        ),
      ),
    );
    expect(s.pose, isNot(Pose.stagger));
    await _images(tester);
    await expectLater(
      find.byKey(fgKey),
      matchesGoldenFile('../../store/feature-graphic.png'),
    );
  });
}

/// Full-bleed room at 4x (field columns 4..36, rows 6.4..22), with a
/// riveted copper nameplate bolted to the upper wall like a works sign.
/// Not the dark-ground / text-left / icon-right layout of other studio
/// graphics: the scene is the whole ground and the plate sits in it.
class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.painter, required this.sim});

  final RoomPainter painter;
  final ShiftSim sim;

  static const double scale = 4;
  static const Offset origin = Offset(-4 * 8, -51);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 1024,
      height: 500,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRect(child: CustomPaint(painter: _Field(painter, sim))),
          ),
          // Bolted to the empty stretch of wall between gauges 4 and 3.
          Positioned(
            left: 376,
            top: 30,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
              decoration: BoxDecoration(
                color: BsPalette.copper,
                border: Border.all(color: BsPalette.copperDark, width: 4),
              ),
              child: const Stack(
                clipBehavior: Clip.none,
                children: [
                  PixelText(
                    'BOILER SHIFT',
                    scale: 6,
                    color: BsPalette.soot,
                    shadow: BsPalette.copperLight,
                  ),
                  Positioned(left: -16, top: -10, child: _Rivet()),
                  Positioned(right: -16, top: -10, child: _Rivet()),
                  Positioned(left: -16, bottom: -6, child: _Rivet()),
                  Positioned(right: -16, bottom: -6, child: _Rivet()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rivet extends StatelessWidget {
  const _Rivet();

  @override
  Widget build(BuildContext context) =>
      Container(width: 6, height: 6, color: BsPalette.copperLight);
}

class _Field extends CustomPainter {
  _Field(this.painter, this.sim);

  final RoomPainter painter;
  final ShiftSim sim;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = BsPalette.soot)
      ..save()
      ..scale(_FeatureGraphic.scale)
      ..translate(_FeatureGraphic.origin.dx, _FeatureGraphic.origin.dy);
    painter.paint(canvas, sim, label: '');
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Field old) => false;
}
