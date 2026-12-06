// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/pinhole-bench/app with:
//   python3 test_store/make_store_fonts.py      # needs fontTools; once
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output:
// apps/pinhole-bench/store/screenshots/*.png (1080x1920) and
// apps/pinhole-bench/store/feature-graphic.png (1024x500).
//
// Same harness as apps/mix-ledger/app/test_store and
// apps/hook-across/app/test_store: `flutter run` on the headless
// flutter-tester device instead of `flutter test`, because `flutter test`
// forces box-glyph test fonts. Needle Hour shows one glyph the SDK's Roboto
// lacks: "→" in solargraphy card dates. make_store_fonts.py writes Roboto
// copies with that glyph added from DejaVu Sans to build/store_fonts/
// (git-ignored, never shipped); this harness refuses to run without them.
// Ads are never initialised, so no ad slot appears. Device seams (clock,
// haptics, keep-screen-on, reminders) are fakes, so no platform channel is
// called and the clock is fixed at 5 Dec 2026 10:00.
// Cameras, films, frames and solargraphy cards are seeded as the stored JSON
// file (as if from earlier sessions); every screen is then reached through
// the real UI (taps, typing). All names are generic ("Tin 50", "Roll film
// A"); no film, camera or manufacturer brand.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/studio_app.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/platform/device.dart';
import 'package:pinhole_bench/features/storage/app_store.dart';
import 'package:pinhole_bench/features/storage/models.dart';
import 'package:pinhole_bench/theme/nh_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

const _shots = '../../store/screenshots';
const _storeFonts = 'build/store_fonts';

final DateTime _now = DateTime(2026, 12, 5, 10);

String get _sdkFonts {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  return '$root/bin/cache/artifacts/material_fonts';
}

Future<void> _loadFont(String family, String dir, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$dir/$f').readAsBytesSync();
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

class _NoHaptics implements Haptics {
  @override
  Future<void> cue() async {}
}

class _NoScreen implements ScreenAwake {
  @override
  Future<void> keepOn(bool on) async {}
}

class _NoReminders implements ReminderScheduler {
  @override
  bool get isAvailable => true;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> cancel(int id) async {}
}

// ---- Seed data (generic names, typed as a user would) ----

const _tin50 = Camera(
  id: 'c1',
  name: 'Tin 50',
  focalMm: 50,
  formatId: '135',
  widthMm: 36,
  heightMm: 24,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.design,
);

const _box40 = Camera(
  id: 'c2',
  name: 'Box 40',
  focalMm: 40,
  formatId: '6x6',
  widthMm: 56,
  heightMm: 56,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.measured,
  measuredMm: 0.25,
);

const _shoebox = Camera(
  id: 'c3',
  name: 'Shoebox 4×5',
  focalMm: 75,
  formatId: '4x5',
  widthMm: 96,
  heightMm: 120,
  constantKind: ConstantKind.petzval,
  constant: 1.56,
  mode: HoleMode.design,
);

const _oatCan = Camera(
  id: 'c4',
  name: 'Oat can 6×9',
  focalMm: 60,
  formatId: '6x9',
  widthMm: 56,
  heightMm: 84,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.measured,
  measuredMm: 0.35,
);

const _rollA = Film(
  id: 'f1',
  name: 'Roll film A',
  iso: 100,
  reciprocity: Reciprocity.table([
    TablePoint(1, 1),
    TablePoint(10, 20),
    TablePoint(100, 400),
  ]),
);

const _sheetB = Film(
  id: 'f2',
  name: 'Sheet film B',
  iso: 400,
  reciprocity: Reciprocity.power(1.3),
);

const _paper = Film(
  id: 'f3',
  name: 'Paper negative',
  iso: 6,
  reciprocity: Reciprocity.none(),
);

List<Frame> _frames() => [
  Frame(
    id: 'a',
    cameraName: 'Box 40',
    filmName: 'Roll film A',
    seconds: 6.1,
    note: 'frame 1, harbour wall',
    endAt: _now.subtract(const Duration(minutes: 6)),
    completed: true,
  ),
  Frame(
    id: 'b',
    cameraName: 'Box 40',
    filmName: 'Roll film A',
    seconds: 222,
    note: 'frame 2, under the bridge',
    endAt: _now.add(const Duration(seconds: 134)),
  ),
  const Frame(
    id: 'c',
    cameraName: 'Box 40',
    filmName: 'Roll film A',
    seconds: 26.7,
    note: 'frame 3, overcast',
  ),
];

List<SolarCard> _solar() => [
  SolarCard(
    id: 's1',
    label: 'Can 3',
    start: DateTime(2026, 6, 21),
    place: 'north fence',
    end: DateTime(2026, 12, 21),
    reminder: true,
    note: 'drink can, photo paper',
  ),
  SolarCard(
    id: 's2',
    label: 'Can 5',
    start: DateTime(2026, 9, 1),
    place: 'garden shed roof',
    end: DateTime(2027, 3, 1),
    reminder: true,
  ),
  SolarCard(
    id: 's3',
    label: 'Can 6',
    start: DateTime(2026, 11, 20),
    place: 'balcony rail',
  ),
];

Future<void> _boot(
  WidgetTester tester, {
  List<Camera> cameras = const [_tin50, _box40, _shoebox, _oatCan],
  List<Film> films = const [_rollA, _sheetB, _paper],
  List<Frame>? frames,
  List<SolarCard>? solar,
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({});
  final dir = Directory.systemTemp.createTempSync('needle_hour_store_');
  AppStore.directory = () async => dir;
  File('${dir.path}/${AppStore.fileName}').writeAsStringSync(
    jsonEncode({
      'version': 1,
      'cameras': [for (final c in cameras) c.toJson()],
      'films': [for (final f in films) f.toJson()],
      'frames': [for (final f in frames ?? _frames()) f.toJson()],
      'solar': [for (final s in solar ?? _solar()) s.toJson()],
    }),
  );
  // Asset reads go to the real engine, which fake time never waits for:
  // warm rootBundle's cache with real time first.
  await tester.runAsync(() async {
    for (final a in const ['assets/formats.json', 'assets/drill_sizes.json']) {
      await rootBundle.loadString(a);
    }
  });
  await tester.pumpWidget(
    StudioApp(
      services: fakeStudioServices(firstSession: false),
      clock: () => _now,
      haptics: _NoHaptics(),
      screen: _NoScreen(),
      reminders: _NoReminders(),
    ),
  );
  await _settle(tester);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Lets real file I/O finish, then settles fake time.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pump(const Duration(seconds: 1));
}

Finder _mainList() => find
    .byElementPredicate(
      (e) =>
          e.widget is Scrollable &&
          (e.widget as Scrollable).axisDirection == AxisDirection.down &&
          e.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .last;

Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: _mainList());
  }
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await _reveal(tester, f);
  await tester.tap(f);
  await _settle(tester);
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, find.byKey(Key(key)));

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key));
  await _reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _choose(WidgetTester tester, String key, String label) async {
  await _tapKey(tester, key);
  await tester.tap(find.text(label).last);
  await _settle(tester);
}

Future<void> _unfocus(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 500));
}

/// Scrolls the main list so [key] starts just under the app bar.
Future<void> _alignTop(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await _reveal(tester, f);
  final list = _mainList();
  final position = tester.state<ScrollableState>(list).position;
  final dy = tester.getRect(f).top - tester.getRect(list).top - 8;
  position.jumpTo((position.pixels + dy).clamp(0.0, position.maxScrollExtent));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pump(const Duration(seconds: 2));
  debugDisableShadows = false;
  tester.binding.scheduleFrame();
  await tester.pump();
  try {
    await expectLater(
      find.byType(StudioApp),
      matchesGoldenFile('$_shots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

/// The icon's hole-and-cone motif, drawn large for the feature graphic.
/// Same parts as assets/icon/icon-foreground.svg: graphite image plane with
/// a small inverted yellow image, sun-yellow light cone, graphite plate with
/// the hole and its ring.
class _MotifPainter extends CustomPainter {
  const _MotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final graphite = Paint()..color = NhPalette.graphite;
    final yellow = Paint()..color = NhPalette.sunYellow;

    // Image plane.
    const planeTop = 34.0;
    const planeBottom = 126.0;
    const planeHalf = 350.0;
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - planeHalf,
        planeTop,
        cx + planeHalf,
        planeBottom,
        const Radius.circular(10),
      ),
      graphite,
    );
    // Inverted image on the plane.
    canvas.drawPath(
      Path()
        ..moveTo(cx - 46, planeTop + 18)
        ..lineTo(cx + 46, planeTop + 18)
        ..lineTo(cx, planeBottom - 18)
        ..close(),
      yellow,
    );
    // Light cone from the hole to the plane.
    const holeY = 318.0;
    canvas.drawPath(
      Path()
        ..moveTo(cx, holeY)
        ..lineTo(cx - planeHalf + 22, planeBottom)
        ..lineTo(cx + planeHalf - 22, planeBottom)
        ..close(),
      yellow,
    );
    // Plate with the hole.
    const plateTop = holeY - 9;
    const plateBottom = holeY + 13;
    const gap = 17.0;
    const plateLen = 200.0;
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - gap - plateLen,
        plateTop,
        cx - gap,
        plateBottom,
        const Radius.circular(6),
      ),
      graphite,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx + gap,
        plateTop,
        cx + gap + plateLen,
        plateBottom,
        const Radius.circular(6),
      ),
      graphite,
    );
    canvas.drawCircle(
      Offset(cx, holeY + 2),
      16,
      Paint()
        ..color = NhPalette.graphite
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/pinhole-bench/app (see header).');
  }
  if (!File('$_storeFonts/Roboto-Regular.ttf').existsSync()) {
    throw StateError(
      'Run python3 test_store/make_store_fonts.py first (adds "→").',
    );
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _storeFonts, _roboto);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 designer: hole from focal length and format', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'design-camera');
    await _enter(tester, 'focal', '75');
    await _choose(tester, 'format', '120 6×9 (56×84)');
    await _unfocus(tester);
    await _alignTop(tester, 'mode');
    await _shot(tester, '01-designer');
  });

  testWidgets('02 coverage: vignetting and corner cut-off', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'design-camera');
    await _choose(tester, 'format', '4×5 in (96×120)');
    await _enter(tester, 'thickness', '0.3');
    await _unfocus(tester);
    await _alignTop(tester, 'format');
    expect(find.text('Strong vignetting'), findsOneWidget);
    expect(find.text('Hole edge cuts the corners'), findsOneWidget);
    await _shot(tester, '02-coverage');
  });

  testWidgets('03 measured hole: real f-number', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'design-camera');
    await _tap(tester, find.text('Measured hole'));
    await _enter(tester, 'measured', '0.40');
    await _unfocus(tester);
    await _alignTop(tester, 'constant');
    await _shot(tester, '03-measured-hole');
  });

  testWidgets('04 cameras: saved profiles', (tester) async {
    _phone(tester);
    await _boot(tester);
    expect(find.text('Shoebox 4×5'), findsOneWidget);
    await _shot(tester, '04-cameras');
  });

  testWidgets('05 exposure: meter reading to corrected time', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tap(tester, find.text('Box 40'));
    await _choose(tester, 'film', 'Roll film A');
    await _enter(tester, 'meter-time', '1/8');
    await _unfocus(tester);
    await _alignTop(tester, 'camera-summary');
    await _shot(tester, '05-exposure');
  });

  testWidgets('06 countdown: frames with notes', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tap(tester, find.text('Box 40'));
    await _tapKey(tester, 'open-countdown');
    await _shot(tester, '06-countdown');
  });

  testWidgets('07 film: your own reciprocity table', (tester) async {
    _phone(tester);
    await _boot(tester);
    await tester.tap(find.byTooltip('Films'));
    await _settle(tester);
    await _tapKey(tester, 'film-f1');
    await _alignTop(tester, 'model');
    await _shot(tester, '07-film-table');
  });

  testWidgets('08 solargraphy: long-exposure log', (tester) async {
    _phone(tester);
    await _boot(tester);
    await tester.tap(find.byTooltip('Solargraphy'));
    await _settle(tester);
    expect(find.byKey(const Key('sun-line')), findsOneWidget);
    await _shot(tester, '08-solargraphy');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: const Material(
            color: NhPalette.paleSky,
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _MotifPainter())),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 360,
                  child: Text(
                    'Needle Hour',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: 84,
                      height: 1.1,
                      color: NhPalette.graphite,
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
    debugDisableShadows = false;
    tester.binding.scheduleFrame();
    await tester.pump();
    try {
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('../../store/feature-graphic.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  });
}
