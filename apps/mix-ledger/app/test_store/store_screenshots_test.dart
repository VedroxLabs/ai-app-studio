// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/mix-ledger/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output:
// apps/mix-ledger/store/screenshots/*.png (1080x1920) and
// apps/mix-ledger/store/feature-graphic.png (1024x500).
//
// Same harness as apps/hook-across/app/test_store: `flutter run` on the
// headless flutter-tester device instead of `flutter test`, because
// `flutter test` forces box-glyph test fonts. Soup Count shows no glyph that
// the SDK's Roboto lacks (×, –, · are all in Roboto), so no font patching is
// needed; Roboto and Material Icons are loaded straight from the SDK.
// No reminder scheduler is passed, exactly like the production main.dart in
// v1, so the reminder switch is not on screen. Ads are never initialised, so
// no ad slot appears.
// The ledger is seeded as a stored JSON file (as if from earlier sessions);
// every screen is then reached through the real UI (taps, typing).
// All labels are generic ("Dev A", "Fixer 1"); no brand, kit or process name.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/studio_app.dart';
import 'package:mix_ledger/app/theme.dart';
import 'package:mix_ledger/features/batches/batch_card.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/rules.dart';
import 'package:mix_ledger/features/storage/ledger_store.dart';
import 'package:mix_ledger/theme/ml_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

const _shots = '../../store/screenshots';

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

RunLine _l(String label, int eqCenti, int count) =>
    RunLine(label: label, eqCenti: eqCenti, count: count);

RunEntry _run(
  DateTime at,
  List<RunLine> lines, {
  int? time,
  String note = '',
}) => RunEntry(
  at: at,
  lines: lines,
  equivCenti: lines.fold(0, (s, l) => s + l.eqCenti * l.count),
  timeSec: time,
  note: note,
);

ClipTest _clip(DateTime at, int clearTenths) =>
    ClipTest(at: at, clearTenths: clearTenths, multiplierTenths: 20);

/// Developer, +2 % per roll after roll 8, 8.5 rolls in: next run 6:38.
Batch _devA() => Batch(
  id: 1,
  type: BathType.developer,
  label: 'Dev A',
  mixed: DateTime(2026, 11, 3),
  volumeMl: 1000,
  capacityCenti: 1600,
  shelfDays: 60,
  baseSec: 390,
  rule: const ReuseRule.percent(xTenths: 20, n: 8),
  tempNote: '20 °C',
  runs: [
    _run(DateTime(2026, 11, 4), [_l('135-36', 100, 2)], time: 390),
    _run(DateTime(2026, 11, 9), [_l('120', 100, 2)], time: 390),
    _run(DateTime(2026, 11, 16), [
      _l('135-36', 100, 1),
      _l('4×5 sheet', 25, 4),
    ], time: 390),
    _run(DateTime(2026, 11, 23), [_l('135-36', 100, 1)], time: 390),
    _run(
      DateTime(2026, 11, 30),
      [_l('120', 100, 1), _l('4×5 sheet', 25, 2)],
      time: 390,
      note: 'Holiday rolls',
    ),
  ],
);

/// Fixer with three clip tests, 17 / 20 rolls: Near limit.
Batch _fixer1() => Batch(
  id: 2,
  type: BathType.fixer,
  label: 'Fixer 1',
  mixed: DateTime(2026, 11, 10),
  volumeMl: 1000,
  capacityCenti: 2000,
  shelfDays: 90,
  runs: [
    _run(DateTime(2026, 11, 10), [_l('135-36', 100, 4)]),
    _run(DateTime(2026, 11, 17), [_l('120', 100, 5)]),
    _run(DateTime(2026, 11, 24), [_l('135-36', 100, 4)]),
    _run(DateTime(2026, 12, 1), [_l('135-36', 100, 2), _l('120', 100, 2)]),
  ],
  clips: [
    _clip(DateTime(2026, 11, 10), 300),
    _clip(DateTime(2026, 11, 24), 410),
  ],
);

Batch _stop() => Batch(
  id: 3,
  type: BathType.stop,
  label: 'Stop bath',
  mixed: DateTime(2026, 12, 4),
  volumeMl: 500,
  capacityCenti: 1000,
  shelfDays: 30,
);

/// Developer, +15 s per roll after roll 4.
Batch _devB() => Batch(
  id: 4,
  type: BathType.developer,
  label: 'Dev B (colour)',
  mixed: DateTime(2026, 11, 20),
  volumeMl: 600,
  capacityCenti: 1200,
  shelfDays: 42,
  baseSec: 300,
  rule: const ReuseRule.seconds(y: 15, n: 4),
  runs: [
    _run(DateTime(2026, 11, 21), [_l('135-36', 100, 2)], time: 300),
    _run(DateTime(2026, 11, 28), [_l('135-36', 100, 2)], time: 300),
    _run(DateTime(2026, 12, 2), [_l('120', 100, 2)], time: 315),
  ],
);

Batch _oldFixer() => Batch(
  id: 5,
  type: BathType.fixer,
  label: 'Fixer 0',
  mixed: DateTime(2026, 9, 1),
  capacityCenti: 2000,
  dumpedOn: DateTime(2026, 11, 10),
  runs: [
    _run(DateTime(2026, 9, 2), [_l('135-36', 100, 12)]),
  ],
  clips: [_clip(DateTime(2026, 9, 2), 300), _clip(DateTime(2026, 11, 8), 620)],
);

Future<void> _boot(WidgetTester tester, List<Batch> batches) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({});
  final dir = Directory.systemTemp.createTempSync('mix_ledger_store_');
  LedgerStore.directory = () async => dir;
  final next = batches.fold(0, (m, b) => b.id > m ? b.id : m) + 1;
  File('${dir.path}/${LedgerStore.fileName}').writeAsStringSync(
    jsonEncode({
      'version': 1,
      'nextId': next,
      'batches': [for (final b in batches) b.toJson()],
    }),
  );
  await tester.runAsync(() => rootBundle.loadString('assets/formats.json'));
  await tester.pumpWidget(
    StudioApp(
      services: fakeStudioServices(firstSession: false),
      clock: () => _now,
      monotonic: () => Duration.zero,
    ),
  );
  await _settle(tester);
}

List<Batch> _all() => [_devA(), _fixer1(), _stop(), _devB(), _oldFixer()];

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
  await tester.pumpAndSettle();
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
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await _reveal(tester, f);
  await tester.tap(f);
  await _settle(tester);
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key));
  await _reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

Future<void> _unfocus(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _top(WidgetTester tester) async {
  tester.state<ScrollableState>(_mainList()).position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// Scrolls the main list so [key] starts just under the app bar.
Future<void> _alignTop(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await _reveal(tester, f);
  final list = _mainList();
  final position = tester.state<ScrollableState>(list).position;
  final dy = tester.getRect(f).top - tester.getRect(list).top - 8;
  position.jumpTo((position.pixels + dy).clamp(0.0, position.maxScrollExtent));
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String item) async {
  await tester.tap(find.byKey(const Key('overflow')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('menu-$item')));
  await _settle(tester);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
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
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/mix-ledger/app (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _sdkFonts, const [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Light.ttf',
    ]);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 batches: the ledger home', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    expect(find.text('Next 6:38'), findsOneWidget);
    expect(find.text('Near limit'), findsWidgets);
    await _shot(tester, '01-batches');
  });

  testWidgets('02 detail: next run from your rule', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _tapKey(tester, 'batch-1');
    expect(find.text('Next run: 6:38'), findsOneWidget);
    await _top(tester);
    await _shot(tester, '02-detail-next-run');
  });

  testWidgets('03 log a run: formats become rolls', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _tapKey(tester, 'batch-1');
    await _tapKey(tester, 'log-run');
    for (var i = 0; i < 2; i++) {
      await _tapKey(tester, 'inc-120');
    }
    for (var i = 0; i < 4; i++) {
      await _tapKey(tester, 'inc-4x5');
    }
    expect(find.text('= 3.0 rolls'), findsOneWidget);
    await _shot(tester, '03-log-run');
  });

  testWidgets('04 clip test: fixing time and x fresh', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _tapKey(tester, 'batch-2');
    await _tapKey(tester, 'clip-test');
    await _enter(tester, 'clip-typed', '52');
    await _unfocus(tester);
    await _top(tester);
    await _shot(tester, '04-clip-test');
  });

  testWidgets('05 status: Near limit and Dumped', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _tapKey(tester, 'dumped-toggle');
    await _alignTop(tester, 'batch-2');
    await _shot(tester, '05-dumped');
  });

  testWidgets('06 editor: your own rule numbers', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _tapKey(tester, 'mix-batch');
    await _tapKey(tester, 'type-developer');
    await _enter(tester, 'field-label', 'Dev C');
    await _enter(tester, 'field-volume', '500');
    await _enter(tester, 'field-capacity', '12');
    await _enter(tester, 'field-shelf', '45');
    await _enter(tester, 'field-base', '7:00');
    await _tapKey(tester, 'rule-percentPerRoll');
    await _enter(tester, 'field-x', '2');
    await _enter(tester, 'field-n', '6');
    await _unfocus(tester);
    await _alignTop(tester, 'field-shelf');
    await _shot(tester, '06-editor-rule');
  });

  testWidgets('07 mix calculator', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _menu(tester, 'calculator');
    await _enter(tester, 'calc-n', '9');
    await _enter(tester, 'calc-volume', '500');
    await _unfocus(tester);
    await _shot(tester, '07-calculator');
  });

  testWidgets('08 settings: format equivalents', (tester) async {
    _phone(tester);
    await _boot(tester, _all());
    await _menu(tester, 'settings');
    await _shot(tester, '08-formats');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final today = _now;
    // Fresh, In use, Near limit: user-style labels, no brands.
    final fresh = _stop();
    final inUse = _devA();
    final near = _fixer1();
    Widget card(Batch b, double deg) => Transform.rotate(
      angle: deg * 3.1415926535 / 180,
      child: SizedBox(
        width: 360,
        child: BatchCard(batch: b, today: today),
      ),
    );

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Material(
            color: MlPalette.paleSteel,
            child: Row(
              children: [
                SizedBox(
                  width: 512,
                  height: 500,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(left: 40, top: 26, child: card(fresh, -6)),
                      Positioned(left: 80, top: 128, child: card(inUse, 0)),
                      Positioned(left: 120, top: 290, child: card(near, 6)),
                    ],
                  ),
                ),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 60, left: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Soup Count',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.bold,
                            fontSize: 70,
                            color: MlPalette.deepTeal,
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Rolls counted, next time worked out,\n'
                          'and a clear sign when a bath is done.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 25,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: Color(0xFF1B2328),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
