import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/strings.dart';
import 'package:ghar_register/features/export/year_pdf.dart';
import 'package:ghar_register/features/hisaab/hisaab_card.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/register_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// AC11: no overflow at 1.3× font scale on a 360 × 640 dp phone.
Future<void> visitAll(WidgetTester tester) async {
  void clean(String where) =>
      expect(tester.takeException(), isNull, reason: where);
  clean('aaj');
  await tapKey(tester, 'away');
  clean('away');
  await tapKey(tester, 'away-mark');
  // Let the undo snackbar show, time out and leave.
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  await tapKey(tester, 'tab-vendors');
  clean('vendors');
  await tapKey(tester, 'vendor-1');
  clean('vendor form');
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
  await tapKey(tester, 'add-vendor');
  clean('add vendors');
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
  await tapKey(tester, 'tab-hisaab');
  clean('hisaab list');
  await tapKey(tester, 'hisaab-vendor-1');
  await tester.enterText(find.byKey(const Key('asked-field')), '99999');
  await tester.pumpAndSettle();
  clean('hisaab check');
  await tapKey(tester, 'settle');
  await settle(tester);
  clean('card');
  await tapKey(tester, 'card-done');
  await tapKey(tester, 'tab-settings');
  clean('settings');
}

void main() {
  setUp(rootBundle.clear);

  for (final lang in ['hi', 'en']) {
    testWidgets('$lang at 1.3× on 360 × 640 has no overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = seededStore(
        lang: lang,
        settings: {'hindiNumerals': 'true'},
        vendors: [
          ...standardVendors(),
          vendor(
            4,
            'paani',
            'A very long vendor name for the water can',
            ServiceShape.count,
            unit: 'can',
          ),
        ],
      );
      store.entries[(1, testToday.key)] = Entry(
        vendorId: 1,
        day: testToday,
        mark: DayMark.changed,
        qty: 12.25,
      );
      await pumpApp(
        tester,
        store: store,
        viewSize: const Size(360, 640),
        deviceLanguage: lang,
      );
      await visitAll(tester);
    });

    testWidgets('$lang language picker and setup at 1.3×', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        store: seededStore(lang: null, setupDone: false, vendors: []),
        viewSize: const Size(360, 640),
        firstSession: true,
      );
      expect(tester.takeException(), isNull);
      await tapKey(tester, lang == 'hi' ? 'lang-hi' : 'lang-en');
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'preset-khana');
      expect(tester.takeException(), isNull);
    });
  }

  group('AC6 card and PDF render from widgets', () {
    Future<RegisterController> reg() async {
      final r = RegisterController(
        store: seededStore(),
        clock: () => testNow,
        presets: const [],
      );
      await r.load();
      await r.toggleMark(r.vendor(1)!, const Day(2026, 12, 5), DayMark.leave);
      await r.toggleMark(r.vendor(1)!, const Day(2026, 12, 6), DayMark.absent);
      await r.setQty(r.vendor(1)!, const Day(2026, 12, 7), 2);
      await r.settle(r.vendor(1)!, const Month(2026, 12), 1984);
      return r;
    }

    testWidgets('card paints to a 1080 × 1350 PNG in both scripts', (
      tester,
    ) async {
      final r = await reg();
      for (final digits in [false, true]) {
        final data = HisaabCardData(
          bill: r.bill(r.vendor(1)!, const Month(2026, 12)),
          title: 'दूध · Doodh',
          subtitle: 'Sharma ghar · 1 L रोज़',
          asked: 1984,
          paid: true,
          fmt: Fmt(hindi: true, hindiDigits: digits),
        );
        final png = await tester.runAsync(
          () =>
              renderPng(HisaabCardPainter(data), HisaabCardPainter.canvasSize),
        );
        expect(png!.sublist(1, 4), utf8.encode('PNG'));
        // Width and height from the IHDR chunk.
        final bd = ByteData.sublistView(png);
        expect(bd.getUint32(16), 1080);
        expect(bd.getUint32(20), 1350);
      }
    });

    testWidgets('year PDF is rasterised pages, one per vendor', (tester) async {
      final r = await reg();
      final pages = YearPageData.fromRegister(
        r,
        2026,
        title: (v) => v.name,
        subtitle: 'year register',
      );
      expect(pages, hasLength(3));
      expect(pages.first.rows, hasLength(12));
      expect(pages.first.rows[11].settled, isTrue);
      expect(pages.first.rows[11].changed, 3);
      expect(pages.first.rows[9].counted, isFalse, reason: 'before start');
      final bytes = await tester.runAsync(
        () => RasterYearPdfMaker().make(
          pages,
          const Fmt(hindi: false, hindiDigits: false),
        ),
      );
      final text = latin1.decode(bytes!);
      expect(text, startsWith('%PDF-1.4'));
      expect(text, contains('/Count 3'));
      expect(text, contains('/Width 1240 /Height 1754'));
      expect(text.contains('/Font'), isFalse, reason: 'no PDF text shaping');
    });
  });
}
