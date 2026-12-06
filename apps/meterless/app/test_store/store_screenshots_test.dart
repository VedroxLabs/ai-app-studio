// Store screenshots and feature graphic for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/meterless/app with:
//   python3 test_store/make_store_fonts.py      # needs fontTools; once
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output: apps/meterless/store/screenshots/*.png
// (1080x1920) and apps/meterless/store/feature-graphic.png (1024x500).
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so every glyph would render as a box. The flutter-tester device used by
// `flutter run` has no such flag; FLUTTER_TEST keeps the headless automated
// test binding. The SDK's Roboto lacks glyphs the game shows ("⅓", "⅔", "✓",
// "★", "☆"; a phone draws them from its fallback fonts), so
// make_store_fonts.py writes Roboto copies with those glyphs added from
// DejaVu Sans to build/store_fonts/ (git-ignored, never shipped); this
// harness refuses to run without them.
// Ads are never initialised (except for the Spot meter shot, where the fake
// rewarded ad grants at once), so no ad slot appears. Every roll, frame,
// film, camera and note shown is shipped content; frames are graded by the
// game's own engine and drawn by its own scene painter.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/app/game_context.dart';
import 'package:meterless/app/theme.dart';
import 'package:meterless/features/home/home_screen.dart';
import 'package:meterless/features/notes/field_notes_screen.dart';
import 'package:meterless/features/progress/progress_store.dart';
import 'package:meterless/features/rolls/roll_select_screen.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/roll_session.dart';
import 'package:meterless/game/engine/rolls.dart';
import 'package:meterless/game/engine/scenes.dart';
import 'package:meterless/game/render/scene_colors.dart';
import 'package:meterless/game/render/scene_painter.dart';
import 'package:meterless/theme/mt_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../test/helpers.dart';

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

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Prefs as if from earlier sessions: stars per roll, notes, daily results.
Map<String, Object> _prefs({
  required Map<int, int> stars,
  Map<int, int> daily = const {},
}) {
  final notes = <String>{
    for (final r in content.rolls)
      if ((stars[r.id] ?? 0) > 0 && r.note != null) r.note!,
  }.toList()..sort();
  return {
    'meterless.stars': jsonEncode({
      for (final e in stars.entries) '${e.key}': e.value,
    }),
    'meterless.notes': notes,
    'meterless.daily': jsonEncode({
      for (final e in daily.entries) '${e.key}': e.value,
    }),
    'meterless.sound': false,
    'meterless.haptics': false,
  };
}

/// A plausible campaign record: rolls 1..[upTo], mostly 2–3 stars.
Map<int, int> _record(int upTo) => {
  for (var i = 1; i <= upTo; i++)
    i: const {4, 9, 12, 16, 18}.contains(i) ? 2 : 3,
};

Future<GameContext> _ctx(
  Map<String, Object> prefs, {
  FakeAdsService? ads,
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  return GameContext(
    services: servicesWith(ads ?? FakeAdsService()),
    store: await ProgressStore.load(),
    content: content,
    clock: () => DateTime(2026, 12, 5, 10),
  );
}

Future<void> _pumpApp(WidgetTester tester, GameContext ctx) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: HomeScreen(ctx: ctx),
    ),
  );
  await pumpFor(tester, const Duration(milliseconds: 300));
}

/// Dials that give error [e] (thirds, + = over) on the current frame.
void _dialFor(RollSession s, int e) {
  final setEv = s.current.targetThirds(s.film) - e;
  for (var a = s.camera.minAv; a <= s.camera.maxAv; a++) {
    for (var t = s.camera.minTv; t <= s.camera.maxTv; t++) {
      if (a % s.step == 0 && t % s.step == 0 && a + t == setEv) {
        s.setDials(a, t);
        return;
      }
    }
  }
  throw StateError('no dial pair for e=$e on ${s.current.key}');
}

/// A session of [roll] with [errors] shot (one per frame, in thirds).
RollSession _session(RollSpec roll, List<int> errors) {
  final s = RollSession(roll, content.framesFor(roll));
  for (final e in errors) {
    _dialFor(s, e);
    s.shoot();
  }
  return s;
}

Future<void> _push(WidgetTester tester, Widget screen) async {
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(builder: (_) => screen));
  await pumpFor(tester, const Duration(milliseconds: 1000));
}

Future<void> _shot(WidgetTester tester, String name) async {
  debugDisableShadows = false;
  tester.binding.scheduleFrame();
  await tester.pump();
  try {
    await expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile('$_shots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

/// Shoot screen on [roll] at frame [shotSoFar] + 1, dials at error [e].
Future<void> _shootAt(
  WidgetTester tester,
  GameContext ctx,
  RollSpec roll,
  List<int> shotSoFar,
  int e,
) async {
  final s = _session(roll, shotSoFar);
  _dialFor(s, e);
  await _push(tester, ShootScreen(ctx: ctx, roll: roll, session: s));
  await pumpFor(tester, ShootScreen.filmCardTime + const Duration(seconds: 1));
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/meterless/app (see header).');
  }
  if (!File('$_storeFonts/Roboto-Regular.ttf').existsSync()) {
    throw StateError(
      'Run python3 test_store/make_store_fonts.py first (adds ⅓ ⅔ ✓ ★ ☆).',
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

  testWidgets('01 read the light (R11, frame 5)', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(10)));
    await _pumpApp(tester, ctx);
    await _shootAt(tester, ctx, content.roll(11), [0, 3, 0, -3], 0);
    await _shot(tester, '01-shoot');
  });

  // Slide 100 (±½ stop): a mixed roll, so Perfect, Keeper and Miss frames,
  // clipped highlights and blocked shadows all show.
  const slideErrors = [0, 1, 0, -2, 0, 4, -1, 0, 1, -5, 0, 0];

  testWidgets('02 contact sheet (R16 Slide day)', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(15)));
    await _pumpApp(tester, ctx);
    await _push(
      tester,
      ContactSheetScreen(
        ctx: ctx,
        session: _session(content.roll(16), slideErrors),
      ),
    );
    await pumpFor(tester, ContactSheetScreen.developTime);
    await _shot(tester, '02-contact-sheet');
  });

  testWidgets('03 why a frame missed (reason sheet)', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(15)));
    await _pumpApp(tester, ctx);
    await _push(
      tester,
      ContactSheetScreen(
        ctx: ctx,
        session: _session(content.roll(16), slideErrors),
      ),
    );
    await pumpFor(tester, ContactSheetScreen.developTime);
    await tester.ensureVisible(find.byKey(const Key('frame-3')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('frame-3')));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.byKey(const Key('reason-sheet')), findsOneWidget);
    await _shot(tester, '03-reason');
  });

  testWidgets('04 film card (R26 The box)', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(25)));
    await _pumpApp(tester, ctx);
    final roll = content.roll(26);
    await _push(tester, ShootScreen(ctx: ctx, roll: roll));
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.byKey(const Key('film-card')), findsOneWidget);
    await _shot(tester, '04-film-card');
  });

  testWidgets('05 night street, fast film (R42, frame 6)', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(41)));
    await _pumpApp(tester, ctx);
    await _shootAt(tester, ctx, content.roll(42), [0, 1, 0, -1, 0], -1);
    await _shot(tester, '05-night');
  });

  testWidgets('06 spot meter hint (R19 Gold hour, frame 3)', (tester) async {
    _phone(tester);
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await _ctx(_prefs(stars: _record(18)), ads: ads);
    await _pumpApp(tester, ctx);
    await _shootAt(tester, ctx, content.roll(19), [0, 1], 2);
    await tester.tap(find.byKey(const Key('spot-meter')));
    await pumpFor(tester, const Duration(milliseconds: 800));
    // Since 9b6eb3e the reward is disclosed first; choose "Watch ad".
    expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('watch-ad')));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.byKey(const Key('rewarded-offer')), findsNothing);
    expect(find.byKey(const Key('spot-reading')), findsOneWidget);
    await _shot(tester, '06-spot-meter');
  });

  testWidgets('07 rolls and chapters', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(21)));
    await _pumpApp(tester, ctx);
    await _push(tester, RollSelectScreen(ctx: ctx));
    // Chapter 2 at the top: stars on 11–21, roll 22 open, the rest locked.
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(658);
    await pumpFor(tester, const Duration(milliseconds: 300));
    await _shot(tester, '07-rolls');
  });

  testWidgets('08 field notes', (tester) async {
    _phone(tester);
    final ctx = await _ctx(_prefs(stars: _record(21)));
    await _pumpApp(tester, ctx);
    await _push(tester, FieldNotesScreen(ctx: ctx));
    await _shot(tester, '08-field-notes');
  });

  testWidgets('09 home with daily roll', (tester) async {
    _phone(tester);
    final ctx = await _ctx(
      _prefs(stars: _record(21), daily: {20261204: 3, 20261205: 2}),
    );
    await _pumpApp(tester, ctx);
    await _shot(tester, '09-home');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Five shipped frames from R18 (Slide 100), developed at the brief's
    // errors (−2, −⅔, ✓, +1⅓, +2 stops) by the game's own painter.
    final roll = content.roll(18);
    final frames = content.framesFor(roll);
    const errors = [-6, -2, 0, 4, 6];
    final picks = [0, 2, 4, 6, 8];
    final fgKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: RepaintBoundary(
          key: fgKey,
          child: Material(
            color: MtPalette.warmGrey,
            child: Column(
              children: [
                const SizedBox(height: 22),
                Container(
                  height: 300,
                  color: MtPalette.contactSheetBase,
                  padding: const EdgeInsets.fromLTRB(10, 18, 10, 10),
                  child: Row(
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _FgFrame(
                            frame: frames[picks[i]],
                            film: roll.film,
                            e: errors[i],
                            number: picks[i] + 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Meterless',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                        fontSize: 96,
                        letterSpacing: 1,
                        color: MtPalette.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(fgKey),
      matchesGoldenFile('../../store/feature-graphic.png'),
    );
  });
}

class _FgFrame extends StatelessWidget {
  const _FgFrame({
    required this.frame,
    required this.film,
    required this.e,
    required this.number,
  });

  final FrameSpec frame;
  final Film film;
  final int e;
  final int number;

  @override
  Widget build(BuildContext context) {
    final grade = gradeThirds(e, film);
    final miss = grade == Grade.miss;
    const tagStyle = TextStyle(
      fontFamily: 'Roboto',
      fontWeight: FontWeight.w500,
      fontSize: 26,
      color: MtPalette.warmGrey,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$number',
          style: tagStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 4),
        AspectRatio(
          aspectRatio: 1.5,
          child: CustomPaint(
            painter: ScenePainter(
              frame: frame,
              colors: developedColors(frame.archetype, e, film),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(errorTag(e), style: tagStyle),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: miss ? MtPalette.signalRed : null,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                grade.label,
                style: tagStyle.copyWith(
                  fontSize: 18,
                  color: miss ? Colors.white : MtPalette.warmGrey,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
