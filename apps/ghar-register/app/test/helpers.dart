import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/studio_app.dart';
import 'package:ghar_register/app/strings.dart';
import 'package:ghar_register/features/export/year_pdf.dart';
import 'package:ghar_register/features/platform/file_share.dart';
import 'package:ghar_register/features/platform/reminders.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/store.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// 15 Dec 2026, a Tuesday.
final DateTime testNow = DateTime(2026, 12, 15, 9);
Day get testToday => Day.fromDateTime(testNow);

class FakeReminders implements ReminderScheduler {
  bool grant = true;
  final List<String> calls = [];

  @override
  Future<void> cancel() async => calls.add('cancel');

  @override
  Future<bool> requestPermission() async {
    calls.add('request');
    return grant;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async =>
      calls.add('schedule $hour:$minute');
}

class FakeSharer implements FileSharer {
  final List<String> paths = [];
  final List<String> mimeTypes = [];
  final List<int> sizes = [];

  @override
  Future<void> shareFile(File file, {required String mimeType}) async {
    paths.add(file.path);
    mimeTypes.add(mimeType);
    sizes.add(await file.length());
  }
}

class FakePdfMaker implements YearPdfMaker {
  int made = 0;
  List<YearPageData> lastPages = const [];

  @override
  Future<Uint8List> make(List<YearPageData> pages, Fmt fmt) async {
    made++;
    lastPages = pages;
    return Uint8List.fromList('%PDF-1.4 fake'.codeUnits);
  }
}

/// A store with [vendors] already set up (setup done, language [lang]).
MemoryRegisterStore seededStore({
  String? lang = 'en',
  bool setupDone = true,
  List<Vendor>? vendors,
  Map<String, String> settings = const {},
}) {
  final store = MemoryRegisterStore();
  store.settings = {'language': ?lang, 'setupDone': '$setupDone', ...settings};
  for (final v in vendors ?? standardVendors()) {
    store.vendors[v.id] = v;
    store.rates[(v.id, v.start.key)] = RateChange(
      vendorId: v.id,
      from: v.start,
      rate: switch (v.presetKey) {
        'doodh' => 64,
        'akhbaar' => 6,
        'bai' => 3000,
        _ => 10,
      },
    );
  }
  return store;
}

Vendor vendor(
  int id,
  String preset,
  String name,
  ServiceShape shape, {
  double usual = 1,
  String unit = '',
  int freeLeaves = 0,
  Day start = const Day(2026, 11, 1),
}) => Vendor(
  id: id,
  presetKey: preset,
  name: name,
  shape: shape,
  usual: usual,
  unit: unit,
  freeLeaves: freeLeaves,
  noDeduction: false,
  note: '',
  start: start,
  order: id,
);

/// Milk 1 L at ₹64, newspaper 1 copy at ₹6, help at ₹3000/month.
List<Vendor> standardVendors() => [
  vendor(1, 'doodh', 'Doodh', ServiceShape.quantity, unit: 'L'),
  vendor(2, 'akhbaar', 'Akhbaar', ServiceShape.count, unit: 'copy'),
  vendor(3, 'bai', 'Bai', ServiceShape.presence, freeLeaves: 2),
];

class TestApp {
  TestApp({
    required this.services,
    required this.store,
    required this.reminders,
    required this.sharer,
    required this.pdf,
  });

  final StudioServices services;
  final MemoryRegisterStore store;
  final FakeReminders reminders;
  final FakeSharer sharer;
  final FakePdfMaker pdf;

  FakeAdsService get ads => services.ads as FakeAdsService;
}

/// Pumps the app like main.dart (UI first), optionally running bootstrap.
Future<TestApp> pumpApp(
  WidgetTester tester, {
  MemoryRegisterStore? store,
  bool firstSession = false,
  bool adsReady = true,
  bool allowAds = true,
  String deviceLanguage = 'en',
  Size viewSize = const Size(412, 915),
}) async {
  tester.view.physicalSize = viewSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final services = fakeStudioServices(
    firstSession: firstSession,
    allowAds: allowAds,
  );
  if (adsReady && allowAds) await services.ads.initialize();
  final app = TestApp(
    services: services,
    store: store ?? seededStore(),
    reminders: FakeReminders(),
    sharer: FakeSharer(),
    pdf: FakePdfMaker(),
  );
  final cache = Directory.systemTemp.createTempSync('gr_cache');
  addTearDown(() {
    if (cache.existsSync()) cache.deleteSync(recursive: true);
  });
  await tester.pumpWidget(
    StudioApp(
      services: services,
      store: app.store,
      clock: () => testNow,
      reminders: app.reminders,
      sharer: app.sharer,
      cacheDir: () async => cache,
      yearPdf: app.pdf,
      deviceLanguage: deviceLanguage,
    ),
  );
  await settle(tester);
  return app;
}

/// pumpAndSettle with real async in between, so asset loads complete.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }
}

/// Scrolls [key] into view (building lazy list items) and taps it.
Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  final scrollable = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (final delta in [150.0, -150.0]) {
    if (f.evaluate().isNotEmpty) break;
    try {
      await tester.scrollUntilVisible(
        f,
        delta,
        scrollable: scrollable.last,
        maxScrolls: 40,
      );
    } on StateError {
      // Not that way: try the other direction.
    }
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Runs real async work (file IO, image encoding) until [done] is true.
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await tester.pump();
    }
  });
  await tester.pumpAndSettle();
}
