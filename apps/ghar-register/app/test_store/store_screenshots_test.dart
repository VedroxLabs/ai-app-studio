// Raw store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/ghar-register/app with:
//   python3 test_store/make_store_fonts.py      # needs fontTools; once
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then
//   python3 test_store/compose_store.py
// which frames the raw captures (build/store_raw/, git-ignored) and writes
// apps/ghar-register/store/screenshots/{hi,en}/{phone,tablet-7,tablet-10}/*.png
// (24-bit RGB, 9:16).
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so every glyph would render as a box. The flutter-tester device used by
// `flutter run` has no such flag; FLUTTER_TEST keeps the headless automated
// test binding. Latin text uses Roboto (as on a phone); the SDK's Roboto lacks
// "✓" and "→", so make_store_fonts.py writes Roboto copies with those glyphs
// from DejaVu Sans to build/store_fonts/ (git-ignored, never shipped). The
// bundled Noto Sans Devanagari is loaded with Roboto's Latin glyphs merged in,
// because the Hisaab card paints with only that fallback family and a phone
// fills its Latin letters from the system fallback font (also build-only).
//
// Every screen is the real app (StudioApp, real screens, bundled presets) on
// an in-memory register (MemoryRegisterStore) with the fakes from
// test/helpers.dart: nothing is shared, no reminder is scheduled and the ads
// service is never initialised, so no ad slot appears. Vendors, rates and
// marks are demo data; "today" is fixed at 31 Dec 2026.
// This file lives outside test/ so the QA suite does not run it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/studio_app.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/testing.dart';

import '../test/helpers.dart';

const _raw = '../build/store_raw';
const _storeFonts = 'build/store_fonts';
final DateTime _now = DateTime(2026, 12, 31, 8);

/// Physical size and pixel ratio per Play device type: a phone (411 dp wide),
/// a 7-inch tablet (600 dp) and a 10-inch tablet (800 dp).
const _devices = <String, (Size, double)>{
  'phone': (Size(1080, 1920), 2.625),
  'tablet-7': (Size(1200, 1920), 2),
  'tablet-10': (Size(1600, 2560), 2),
};

/// The device the current test renders.
String _device = 'phone';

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

/// The demo household (31 Dec 2026), in the screenshot's language.
MemoryRegisterStore _store(String lang, {bool setupDone = true}) {
  final hi = lang == 'hi';
  final store = seededStore(
    lang: lang,
    setupDone: setupDone,
    settings: {'householdName': hi ? 'शर्मा परिवार' : 'Sharma family'},
    vendors: setupDone
        ? [
            vendor(
              1,
              'doodh',
              hi ? 'दूध' : 'Doodh',
              ServiceShape.quantity,
              unit: hi ? 'लीटर' : 'L',
            ),
            vendor(
              2,
              'akhbaar',
              hi ? 'अख़बार' : 'Akhbaar',
              ServiceShape.count,
              unit: hi ? 'प्रति' : 'copy',
            ),
            vendor(
              3,
              'bai',
              hi ? 'बाई' : 'Bai',
              ServiceShape.presence,
              freeLeaves: 2,
            ),
            vendor(
              4,
              'paani',
              hi ? 'पानी कैन' : 'Paani can',
              ServiceShape.count,
              unit: hi ? 'कैन' : 'can',
            ),
          ]
        : const [],
  );
  if (!setupDone) return store;
  store.rates[(4, const Day(2026, 11, 1).key)] = const RateChange(
    vendorId: 4,
    from: Day(2026, 11, 1),
    rate: 35,
  );
  // Milk went from ₹64 to ₹66 a litre on 10 Dec.
  store.rates[(1, const Day(2026, 12, 10).key)] = const RateChange(
    vendorId: 1,
    from: Day(2026, 12, 10),
    rate: 66,
  );
  void mark(int v, int d, DayMark m, [double qty = 0]) =>
      store.entries[(v, Day(2026, 12, d).key)] = Entry(
        vendorId: v,
        day: Day(2026, 12, d),
        mark: m,
        qty: qty,
      );
  mark(1, 5, DayMark.absent);
  mark(1, 6, DayMark.absent);
  mark(1, 20, DayMark.changed, 2);
  mark(3, 12, DayMark.leave);
  mark(3, 13, DayMark.leave);
  for (final d in [24, 25, 26]) {
    for (final v in [1, 2, 3, 4]) {
      if (v != 1) mark(v, d, DayMark.leave);
    }
  }
  mark(4, 31, DayMark.changed, 2); // Two cans today.
  mark(2, 31, DayMark.absent); // No paper today.
  return store;
}

/// Like helpers.settle, but gives real I/O (asset loads under flutter run)
/// more real time and never waits on an endless animation.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<TestApp> _pump(WidgetTester tester, MemoryRegisterStore store) async {
  // rootBundle caches asset futures; one created in an earlier test's fake
  // zone never completes in the next test, so start every test fresh.
  rootBundle.clear();
  final (size, ratio) = _devices[_device]!;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  final services = fakeStudioServices();
  final app = TestApp(
    services: services,
    store: store,
    reminders: FakeReminders(),
    sharer: FakeSharer(),
    pdf: FakePdfMaker(),
  );
  final cache = Directory.systemTemp.createTempSync('gr_store');
  addTearDown(() {
    if (cache.existsSync()) cache.deleteSync(recursive: true);
  });
  await tester.pumpWidget(
    StudioApp(
      services: services,
      store: store,
      clock: () => _now,
      reminders: app.reminders,
      sharer: app.sharer,
      cacheDir: () async => cache,
      yearPdf: app.pdf,
      deviceLanguage: store.settings['language'] ?? 'en',
    ),
  );
  // Wait (real time) until the register has loaded and the first screen
  // is up: Aaj after setup, the vendor presets before it.
  final ready = find.byKey(
    Key(store.vendors.isEmpty ? 'vendors-done' : 'tab-aaj'),
  );
  for (var i = 0; i < 300 && ready.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(ready, findsWidgets);
  await _settle(tester);
  return app;
}

Future<void> _shot(WidgetTester tester, String lang, String name) async {
  await _settle(tester);
  tester.binding.scheduleFrame();
  await tester.pump();
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_raw/$lang/$_device/$name.png'),
  );
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/ghar-register/app (see header).');
  }
  if (!File('$_storeFonts/NotoSansDevanagari-Bold.ttf').existsSync()) {
    throw StateError('Run python3 test_store/make_store_fonts.py first.');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    const roboto = [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Light.ttf',
    ];
    await _loadFont('Roboto', _storeFonts, roboto);
    // Text painted on a canvas with no family (the Hisaab card) uses the
    // engine's default family, which is the system Roboto on a phone; map the
    // host defaults flutter-tester may pick to Roboto as well.
    for (final alias in const [
      'DejaVu Sans',
      'sans-serif',
      'Ubuntu',
      'Cantarell',
      'Arial',
      'Helvetica',
      'Noto Sans',
      'Liberation Sans',
    ]) {
      await _loadFont(alias, _storeFonts, roboto);
    }
    // Bundled Noto Sans Devanagari plus Roboto Latin (make_store_fonts.py).
    await _loadFont('NotoSansDevanagari', _storeFonts, const [
      'NotoSansDevanagari-Regular.ttf',
      'NotoSansDevanagari-Bold.ttf',
    ]);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  for (final device in _devices.keys) {
    for (final lang in const ['hi', 'en']) {
      testWidgets('$device $lang 01 aaj', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        await _shot(tester, lang, '03-aaj');
      });

      testWidgets('$device $lang 02 hisaab check', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        await tapKey(tester, 'tab-hisaab');
        await tapKey(tester, 'hisaab-vendor-1');
        // The milkman counted every day at the old rate change: all-usual total.
        // 9 × 64 + 22 × 66 = 2028; register 2028 − 128 + 66 = 1966.
        await tester.enterText(find.byKey(const Key('asked-field')), '2028');
        await tester.pumpAndSettle();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('hint-all-usual')), findsOneWidget);
        await _shot(tester, lang, '01-hisaab-check');
      });

      testWidgets('$device $lang 03 hisaab card', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        await tapKey(tester, 'tab-hisaab');
        await tapKey(tester, 'hisaab-vendor-1');
        await tester.enterText(find.byKey(const Key('asked-field')), '2028');
        await tester.pumpAndSettle();
        await tapKey(tester, 'settle');
        await _settle(tester);
        await tapKey(tester, 'paid-toggle');
        await _shot(tester, lang, '04-hisaab-card');
      });

      testWidgets('$device $lang 04 away', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        await tapKey(tester, 'away');
        expect(find.byKey(const Key('away-mark')), findsOneWidget);
        await tapKey(tester, 'away-vendor-2'); // Keep the paper coming.
        await _shot(tester, lang, '02-away');
      });

      testWidgets('$device $lang 05 month', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        // Tap the help's name on Aaj: her December register.
        await tester.tap(
          find
              .descendant(
                of: find.byKey(const Key('row-3')),
                matching: find.byType(InkWell),
              )
              .first,
        );
        await _settle(tester);
        await _shot(tester, lang, '05-month');
      });

      testWidgets('$device $lang 06 vendors', (tester) async {
        _device = device;
        await _pump(tester, _store(lang));
        await tapKey(tester, 'tab-vendors');
        await _shot(tester, lang, '06-vendors');
      });

      testWidgets('$device $lang 07 add vendors', (tester) async {
        _device = device;
        await _pump(tester, _store(lang, setupDone: false));
        await _shot(tester, lang, '07-add-vendors');
      });
    }
  }
}
