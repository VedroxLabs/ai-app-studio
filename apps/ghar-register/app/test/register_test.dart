import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/strings.dart';
import 'package:ghar_register/features/export/pdf_writer.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/register_controller.dart';

import 'helpers.dart';

Future<RegisterController> loaded([DateTime? now]) async {
  final reg = RegisterController(
    store: seededStore(),
    clock: () => now ?? testNow,
    presets: const [],
  );
  await reg.load();
  return reg;
}

void main() {
  group('AC1 zero-tap day', () {
    test('unopened days count as usual in the month total', () async {
      final reg = await loaded();
      expect(reg.vendors, hasLength(3));
      expect(reg.entryCount, 0);
      const dec = Month(2026, 12);
      final milk = reg.vendor(1)!;
      expect(reg.bill(milk, dec).total, 31 * 64);
      expect(reg.bill(reg.vendor(2)!, dec).total, 31 * 6);
      expect(reg.bill(reg.vendor(3)!, dec).total, closeTo(3000, 1e-9));
    });

    test('a new vendor starts on the 1st of the current month', () async {
      final reg = await loaded();
      final v = await reg.addVendor(
        presetKey: 'paani',
        name: 'Paani',
        shape: ServiceShape.count,
        usual: 1,
        unit: 'can',
        rate: 40,
        freeLeaves: 0,
        noDeduction: false,
        note: 'a very long note that is longer than forty characters total',
      );
      expect(v.start, const Day(2026, 12, 1));
      expect(v.note.length, Vendor.maxNote);
      expect(reg.bill(v, const Month(2026, 12)).total, 31 * 40);
    });
  });

  group('AC2 exceptions are one action and undoable', () {
    test('toggle, quantity and undo', () async {
      final reg = await loaded();
      final milk = reg.vendor(1)!;
      final d = testToday;
      final u1 = await reg.toggleMark(milk, d, DayMark.absent);
      expect(reg.entryOn(1, d)?.mark, DayMark.absent);
      await reg.undo(u1);
      expect(reg.entryOn(1, d), isNull);

      await reg.toggleMark(milk, d, DayMark.leave);
      await reg.toggleMark(milk, d, DayMark.leave);
      expect(reg.entryOn(1, d), isNull, reason: 'second tap = usual again');

      await reg.setQty(milk, d, 1.5);
      expect(reg.qtyOn(milk, d), 1.5);
      await reg.setQty(milk, d, 1);
      expect(reg.entryOn(1, d), isNull, reason: 'back to usual');
    });
  });

  group('AC3 range marking', () {
    test(
      '12–20 Dec for 2 of 3 vendors writes 18 entries in one action',
      () async {
        final reg = await loaded(DateTime(2026, 12, 11));
        final undo = await reg.markRange(
          [1, 3],
          const Day(2026, 12, 12),
          const Day(2026, 12, 20),
        );
        expect(reg.entryCount, 18);
        expect(undo.length, 18);
        expect(reg.entryOn(2, const Day(2026, 12, 15)), isNull);
        expect(reg.entryOn(1, const Day(2026, 12, 20))?.mark, DayMark.leave);
        await reg.undo(undo);
        expect(reg.entryCount, 0);
      },
    );

    test('undo restores earlier marks inside the range', () async {
      final reg = await loaded();
      final milk = reg.vendor(1)!;
      await reg.setQty(milk, const Day(2026, 12, 13), 2);
      final undo = await reg.markRange(
        [1],
        const Day(2026, 12, 12),
        const Day(2026, 12, 14),
      );
      expect(reg.entryOn(1, const Day(2026, 12, 13))?.mark, DayMark.leave);
      await reg.undo(undo);
      expect(reg.qtyOn(milk, const Day(2026, 12, 13)), 2);
      expect(reg.entryCount, 1);
    });
  });

  group('storage', () {
    test('everything survives a reload', () async {
      final store = seededStore();
      final reg = RegisterController(
        store: store,
        clock: () => testNow,
        presets: const [],
      );
      await reg.load();
      final milk = reg.vendor(1)!;
      await reg.addRateChange(1, const Day(2026, 12, 10), 70);
      await reg.toggleMark(milk, testToday, DayMark.absent);
      await reg.settle(milk, const Month(2026, 11), 1920);
      await reg.setPaid(1, const Month(2026, 11), true);
      await reg.updateSettings(reg.settings.copyWith(hindiNumerals: true));

      final again = RegisterController(
        store: store,
        clock: () => testNow,
        presets: const [],
      );
      await again.load();
      expect(again.rateOn(1, const Day(2026, 12, 12)), 70);
      expect(again.entryOn(1, testToday)?.mark, DayMark.absent);
      expect(again.settlement(1, const Month(2026, 11))?.paid, isTrue);
      expect(again.settings.hindiNumerals, isTrue);
      expect(again.settledStreak, 1);
    });

    test('delete month, vendor and all', () async {
      final reg = await loaded();
      final milk = reg.vendor(1)!;
      await reg.toggleMark(milk, testToday, DayMark.absent);
      await reg.toggleMark(milk, const Day(2026, 11, 3), DayMark.absent);
      await reg.deleteMonth(const Month(2026, 12));
      expect(reg.entryCount, 1);
      await reg.deleteVendor(1);
      expect(reg.vendors, hasLength(2));
      expect(reg.entryCount, 0);
      await reg.deleteAll();
      expect(reg.vendors, isEmpty);
      expect(reg.settings.setupDone, isFalse);
      expect(reg.settings.language, 'en', reason: 'language is kept');
    });

    test('months settled streak counts consecutive months', () async {
      final reg = await loaded();
      final milk = reg.vendor(1)!;
      await reg.settle(milk, const Month(2026, 9), 1);
      await reg.settle(milk, const Month(2026, 11), 1);
      expect(reg.settledStreak, 1);
      await reg.settle(milk, const Month(2026, 10), 1);
      expect(reg.settledStreak, 3);
    });
  });

  group('formatting', () {
    test('Indian grouping and Hindi numerals', () {
      const en = Fmt(hindi: false, hindiDigits: false);
      expect(en.rupees(268800), '₹ 2,68,800');
      expect(en.rupees(2688), '₹ 2,688');
      expect(en.rupees(-64), '−₹ 64');
      expect(en.rupees(64, signed: true), '+₹ 64');
      expect(en.qty(1.5), '1.5');
      expect(en.qty(2), '2');
      const hi = Fmt(hindi: true, hindiDigits: true);
      expect(hi.rupees(2688), '₹ २,६८८');
      expect(hi.month(const Month(2026, 12)), 'दिसंबर २०२६');
    });
  });

  group('year PDF writer', () {
    test('writes a valid PDF with one image page per vendor', () {
      final page = RasterPage.fromRgba(
        2,
        2,
        Uint8List.fromList(List.filled(16, 255)),
      );
      expect(page.rgb, hasLength(12));
      final bytes = PdfWriter.build([page, page, page]);
      final text = latin1.decode(bytes);
      expect(text, startsWith('%PDF-1.4'));
      expect(text.trimRight(), endsWith('%%EOF'));
      expect(text, contains('/Count 3'));
      expect(RegExp(r'/Subtype /Image').allMatches(text), hasLength(3));
      // Every xref offset points at its object.
      final xrefAt = int.parse(
        RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!,
      );
      expect(text.substring(xrefAt), startsWith('xref'));
      final offsets = RegExp(r'(\d{10}) 00000 n')
          .allMatches(text)
          .map((m) => int.parse(m.group(1)!))
          .toList();
      for (var i = 0; i < offsets.length; i++) {
        expect(text.substring(offsets[i]), startsWith('${i + 1} 0 obj'));
      }
    });
  });
}
