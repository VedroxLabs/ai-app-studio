// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/round-repeat/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output:
// apps/round-repeat/store/screenshots/*.png (1080x1920) and
// apps/round-repeat/store/feature-graphic.png (1024x500).
//
// Same harness as apps/float-rule/app/test_store: `flutter run` on the
// headless flutter-tester device instead of `flutter test`, because
// `flutter test` forces box-glyph test fonts for any text whose family is
// not loaded by name, and has no glyph fallback. Roboto (from the Flutter
// SDK) is registered under its own name, which is the family the Material
// theme asks for; missing glyphs fall back to an installed system font, as
// they do on Android. FLUTTER_TEST keeps the headless automated test binding.
// Ads are never initialised, so no ad slot appears in the screenshots.
// Designs are built from the app's own motif library (lib/data/motifs.dart)
// and opened through the real screens; nothing is drawn by hand.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/app/studio_app.dart';
import 'package:round_repeat/app/theme.dart';
import 'package:round_repeat/data/motifs.dart';
import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

const _shots = '../../store/screenshots';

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

Motif _motif(String id) => motifLibrary.firstWhere((m) => m.id == id);

/// A band made from a library motif, named as the user would.
Band _band(String id, String name, {bool filler = false}) {
  final m = _motif(id);
  return Band(
    id: 'band-$id-$name',
    name: name,
    width: m.width,
    rows: m.rows,
    cells: m.cells,
    filler: filler,
  );
}

/// A hat: bands of 4, 6, 8 and 12 sts (repeat every 24), 56 cm at
/// 22 sts / 28 rows per 10 cm, so the target is 123 sts and 120 fits.
Design _hat({int? chosen = 120}) => Design(
  id: 'd-hat',
  name: 'Sage hat',
  bands: [
    _band('checks-4', 'Brim checks'),
    _band('zigzag-12', 'Zigzag'),
    _band('dots-6', 'Dots'),
    _band('steps-8', 'Steps'),
  ],
  palette: const [0, 3, 5],
  targetMode: TargetMode.circumference,
  circumferenceCm: 56,
  stsPer10: 22,
  rowsPer10: 28,
  chosenCount: chosen,
  updated: 3,
);

/// A cowl that does not fit: bands of 6, 13 and 8 sts at a 120-st target
/// (repeat every 312, nothing within 10 %). Its best one-stitch fixes are
/// seam fillers, so no "→" (widen label) is on screen: Roboto from the SDK
/// has no arrow glyph and the tester has no system font fallback.
Design _cowl({int? chosen}) => Design(
  id: 'd-cowl',
  name: 'Coral cowl',
  bands: [
    _band('checks-6', 'Checks'),
    _band('diamond-13', 'Diamond'),
    _band('zigzag-8', 'Zigzag'),
  ],
  palette: const [1, 2, 5],
  targetSts: 120,
  stsPer10: 20,
  rowsPer10: 26,
  chosenCount: chosen,
  updated: 2,
);

/// A yoke sampler with three colours and a wide band.
Design _yoke() => Design(
  id: 'd-yoke',
  name: 'Yoke sampler',
  bands: [
    _band('dots-8', 'Dots'),
    _band('diamond-9', 'Diamond'),
    _band('checks-6', 'Checks'),
  ],
  palette: const [0, 8, 7],
  targetSts: 216,
  stsPer10: 24,
  rowsPer10: 30,
  chosenCount: 216,
  updated: 1,
);

Future<void> _pump(WidgetTester tester, List<Design> designs) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'round_repeat.designs': jsonEncode([for (final d in designs) d.toJson()]),
  });
  await tester.pumpWidget(
    StudioApp(services: fakeStudioServices(firstSession: false)),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _top(WidgetTester tester) async {
  final list = find.byType(Scrollable);
  if (list.evaluate().isEmpty) return;
  tester.state<ScrollableState>(list.first).position.jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Let any SnackBar time out so it is not in the shot.
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
  // Draw real elevation shadows for store art, restored straight after (the
  // test binding checks the flag is back to default before tear-down).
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

void main() {
  // Outside `flutter test` nothing sets up golden files: write them here,
  // relative to this file (run from apps/round-repeat/app).
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/round-repeat/app (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _roboto);
    // Unlike float-rule, the app draws no text without a family, so the
    // tester's default family is left alone: glyphs Roboto lacks (the "→" in
    // fix labels) then fall back to a system font, as Android does.
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  // `flutter run` keeps the process alive: leave once everything is written.
  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 band stack (hat, every band fits)', (tester) async {
    _phone(tester);
    await _pump(tester, [_hat(), _cowl(), _yoke()]);
    await _tap(tester, find.text('Sage hat'));
    expect(find.byKey(const Key('count-chip')), findsOneWidget);
    await _shot(tester, '01-band-stack');
  });

  testWidgets('02 fit: counts every band fits (hat)', (tester) async {
    _phone(tester);
    await _pump(tester, [_hat()]);
    await _tap(tester, find.text('Sage hat'));
    await _tap(tester, find.byKey(const Key('open-fit')));
    await _top(tester);
    await _shot(tester, '02-fit-results');
  });

  testWidgets('03 fit: one-stitch fixes (cowl)', (tester) async {
    _phone(tester);
    await _pump(tester, [_cowl()]);
    await _tap(tester, find.text('Coral cowl'));
    await _tap(tester, find.byKey(const Key('open-fit')));
    // Scroll as far down as possible while the first widen fix (its label
    // has a "→", see _cowl) stays just below the screen, so the results and
    // the seam-filler fixes above it fill the shot. No fix is applied.
    final widen = find.textContaining('Widen');
    await tester.scrollUntilVisible(
      widen,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final screenBottom =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    // Card top = label top minus the card's inner padding (about 24 dp).
    final cardTop = tester.getTopLeft(widen.first).dy - 28;
    position.jumpTo(position.pixels + cardTop - screenBottom);
    await tester.pumpAndSettle();
    expect(widen.hitTestable(), findsNothing);
    expect(find.textContaining('Seam filler on 13-st band'), findsOneWidget);
    await _shot(tester, '03-fit-fixes');
  });

  testWidgets('04 seam view: a band breaks at the start', (tester) async {
    _phone(tester);
    await _pump(tester, [_cowl(chosen: 120)]);
    await _tap(tester, find.text('Coral cowl'));
    await _tap(tester, find.byKey(const Key('open-seam')));
    await _shot(tester, '04-seam-break');
  });

  testWidgets('05 seam view: every band repeats evenly', (tester) async {
    _phone(tester);
    await _pump(tester, [_hat()]);
    await _tap(tester, find.text('Sage hat'));
    await _tap(tester, find.byKey(const Key('open-seam')));
    await _shot(tester, '05-seam-fits');
  });

  testWidgets('06 band editor', (tester) async {
    _phone(tester);
    await _pump(tester, [_yoke()]);
    await _tap(tester, find.text('Yoke sampler'));
    await _tap(tester, find.byKey(const Key('band-1')));
    await _shot(tester, '06-band-editor');
  });

  testWidgets('07 library', (tester) async {
    _phone(tester);
    await _pump(tester, [_hat()]);
    await _tap(tester, find.byKey(const Key('open-library')));
    await _shot(tester, '07-library');
  });

  testWidgets('08 designs (home)', (tester) async {
    _phone(tester);
    await _pump(tester, [_hat(), _cowl(chosen: 120), _yoke()]);
    await _shot(tester, '08-designs');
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
            color: AppTheme.bottleGreen,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 64, right: 48),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Round Repeat',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 72,
                                  color: AppTheme.sage,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Stack your bands. Find the stitch count\n'
                                'every band fits. Check the round.',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 29,
                                  fontWeight: FontWeight.w500,
                                  height: 1.35,
                                  color: AppTheme.coralLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(48),
                          child: Image(image: icon, width: 300, height: 300),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 84,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _StripPainter([
                      _motif('checks-4'),
                      _motif('zigzag-12'),
                    ]),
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

/// Library motifs repeated across the width, stacked as bands (the same
/// cells the app draws), in the default palette.
class _StripPainter extends CustomPainter {
  _StripPainter(this.motifs);

  final List<Motif> motifs;

  @override
  void paint(Canvas canvas, Size size) {
    final colours = [for (final i in defaultPalette) Color(swatchArgb[i])];
    final rows = motifs.fold(0, (s, m) => s + m.rows);
    final cell = size.height / rows;
    final cols = (size.width / cell).ceil();
    var top = 0.0;
    for (final m in motifs) {
      for (var y = 0; y < m.rows; y++) {
        for (var x = 0; x < cols; x++) {
          final v = m.cells[y * m.width + x % m.width];
          canvas.drawRect(
            Rect.fromLTWH(x * cell, top + y * cell, cell, cell),
            Paint()..color = colours[v.clamp(0, colours.length - 1)],
          );
        }
      }
      top += m.rows * cell;
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) => false;
}
