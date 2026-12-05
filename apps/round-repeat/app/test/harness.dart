import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/app/studio_app.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// Records PNGs handed to the share sheet.
class ShareLog {
  final List<(Uint8List, String)> shared = [];

  Future<void> call(Uint8List png, String name) async =>
      shared.add((png, name));
}

/// Width and height from a PNG's IHDR chunk.
(int, int) pngSize(Uint8List png) {
  expect(png.sublist(1, 4), 'PNG'.codeUnits);
  final b = ByteData.sublistView(png);
  return (b.getUint32(16), b.getUint32(20));
}

void seed(List<Design> designs) {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    if (designs.isNotEmpty)
      'round_repeat.designs': jsonEncode([for (final d in designs) d.toJson()]),
  });
}

Future<StudioServices> readyServices({
  bool firstSession = false,
  InterstitialPacer? pacer,
}) async {
  final services = StudioServices(
    consent: FakeConsentService(),
    ads: FakeAdsService(pacer: pacer),
    analytics: RecordingAnalyticsService(),
    session: FakeSessionTracker(firstSession: firstSession),
    privacyPolicyUrl: 'https://example.com/privacy',
  );
  await services.ads.initialize();
  return services;
}

FakeAdsService adsOf(StudioServices s) => s.ads as FakeAdsService;

Future<StudioServices> boot(
  WidgetTester tester, {
  StudioServices? services,
  ShareLog? share,
}) async {
  final s = services ?? await readyServices();
  await tester.pumpWidget(StudioApp(services: s, share: share?.call));
  await tester.pumpAndSettle();
  return s;
}

/// Sets a phone of [w] × [h] dp (and optional text scale / bottom inset).
void phone(
  WidgetTester tester,
  double w,
  double h, {
  double textScale = 1,
  double bottomInset = 0,
}) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = Size(w * 3, h * 3);
  if (bottomInset > 0) {
    tester.view.padding = FakeViewPadding(bottom: bottomInset * 3);
    tester.view.viewPadding = FakeViewPadding(bottom: bottomInset * 3);
  }
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Builds and scrolls to [finder], which may sit lower in a lazy list.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) await toTop(tester);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) =>
    tapFinder(tester, find.byKey(Key(key)));

Future<void> tapText(WidgetTester tester, String text) =>
    tapFinder(tester, find.text(text));

Future<void> enter(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key));
  await reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

/// Opens the first saved design.
Future<void> openFirstDesign(WidgetTester tester, String name) =>
    tapText(tester, name);

/// Scrolls the first vertical list back to the top.
Future<void> toTop(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  tester.state<ScrollableState>(list).position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// Seam view → Export → [mode] ('export-full' or 'export-repeats'), waiting
/// for the engine to encode the PNG.
Future<void> exportPng(WidgetTester tester, String mode, ShareLog share) async {
  final before = share.shared.length;
  await tapKey(tester, 'export');
  await tester.tap(find.byKey(Key(mode)));
  await tester.pump();
  for (var i = 0; i < 300 && share.shared.length == before; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(share.shared.length, before + 1, reason: 'export did not finish');
}
