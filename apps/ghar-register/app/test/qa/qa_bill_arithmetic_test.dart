// QA (attempt 1): independent hand-worked bill arithmetic, range marking and
// Hisaab check figures. Every expected number is worked out in the comment
// above it, not taken from the implementation.
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/register/bill.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/register_controller.dart';

import '../helpers.dart';

MonthBill compute(Vendor v, Month m, List<RateChange> rates, List<Entry> es) =>
    MonthBill.compute(
      vendor: v,
      rates: rates,
      entries: {for (final e in es) e.day: e},
      month: m,
    );

Entry mark(int id, Day d, DayMark m, [double qty = 0]) =>
    Entry(vendorId: id, day: d, mark: m, qty: qty);

Day dec(int d) => Day(2026, 12, d);

void main() {
  const december = Month(2026, 12);

  group('QA quantity vendor: 1.5 L, ₹60 → ₹64 from the 10th', () {
    final milk = vendor(
      1,
      'doodh',
      'Doodh',
      ServiceShape.quantity,
      usual: 1.5,
      unit: 'L',
    );
    final rates = [
      RateChange(vendorId: 1, from: milk.start, rate: 60),
      RateChange(vendorId: 1, from: dec(10), rate: 64),
    ];
    final marks = [
      mark(1, dec(3), DayMark.absent),
      mark(1, dec(12), DayMark.changed, 2),
      mark(1, dec(20), DayMark.leave),
    ];
    final b = compute(milk, december, rates, marks);

    test('total', () {
      // 1st–9th: 8 days × 1.5 L × ₹60 = 720 (3rd absent).
      // 10th–31st: 20 × 1.5 + 2 (12th) + 0 (20th) = 32 L × ₹64 = 2048.
      expect(b.total, closeTo(2768, 1e-9));
      // All usual: 9 × 1.5 × 60 + 22 × 1.5 × 64 = 810 + 2112.
      expect(b.allUsualTotal, closeTo(2922, 1e-9));
    });

    test('explanation lines and their ₹ effect', () {
      final effects = {for (final d in b.nonUsual) d.day.day: d.effect};
      expect(effects.keys, unorderedEquals([3, 12, 20]));
      expect(effects[3], closeTo(-90, 1e-9)); // −1.5 × 60
      expect(effects[12], closeTo(32, 1e-9)); // +0.5 × 64
      expect(effects[20], closeTo(-96, 1e-9)); // −1.5 × 64
      expect(b.rateChanges.single.from, dec(10));
      expect(b.rateChanges.single.effect, closeTo(132, 1e-9)); // 1.5×4×22
      // 31 × 1.5 × 60 = 2790 opening; 2790 − 90 + 32 − 96 + 132 = 2768.
      final sum =
          b.nonUsual.fold(0.0, (s, d) => s + d.effect) +
          b.rateChanges.fold(0.0, (s, r) => s + r.effect);
      expect(2790 + sum, closeTo(b.total, 1e-9));
    });

    test('Hisaab check: difference and both hints', () {
      final allUsual = HisaabCheck(b, 2922);
      expect(allUsual.difference, 154);
      expect(allUsual.countedAllUsual, isTrue);
      // Same marks, ₹64 all month: 44 L × 64 = 2816.
      final single = HisaabCheck(b, 2816);
      expect(single.difference, 48);
      expect(single.singleRateUsed, 64);
      expect(single.countedAllUsual, isFalse);
      // 44 L × 60 = 2640.
      expect(HisaabCheck(b, 2640).singleRateUsed, 60);
      final match = HisaabCheck(b, 2768);
      expect(match.matches, isTrue);
      expect(match.singleRateUsed, isNull);
      expect(match.countedAllUsual, isFalse);
      final other = HisaabCheck(b, 2700);
      expect(other.difference, -68);
      expect(other.singleRateUsed, isNull);
      expect(other.countedAllUsual, isFalse);
    });
  });

  test('QA count vendor in February 2027 (28 days)', () {
    final paper = vendor(
      2,
      'akhbaar',
      'Akhbaar',
      ServiceShape.count,
      start: const Day(2027, 2, 1),
    );
    final b = compute(
      paper,
      const Month(2027, 2),
      [RateChange(vendorId: 2, from: paper.start, rate: 6)],
      [
        for (var d = 1; d <= 7; d++) mark(2, Day(2027, 2, d), DayMark.leave),
        mark(2, const Day(2027, 2, 14), DayMark.changed, 3),
      ],
    );
    // 20 usual × 6 + 3 copies × 6 on the 14th = 120 + 18.
    expect(b.total, closeTo(138, 1e-9));
    expect(b.days, hasLength(28));
  });

  group('QA presence vendor: ₹3000/month, 2 free leaves', () {
    final bai = vendor(3, 'bai', 'Bai', ServiceShape.presence, freeLeaves: 2);
    const nov = Month(2026, 11); // 30 days: ₹100 a day.
    final offs = [
      mark(3, const Day(2026, 11, 4), DayMark.absent),
      mark(3, const Day(2026, 11, 10), DayMark.leave),
      mark(3, const Day(2026, 11, 11), DayMark.leave),
      mark(3, const Day(2026, 11, 25), DayMark.absent),
    ];
    final rates = [RateChange(vendorId: 3, from: bai.start, rate: 3000)];

    test('4 off days, first 2 free, 2 deducted', () {
      final b = compute(bai, nov, rates, offs);
      expect(b.total, closeTo(2800, 1e-9));
      final free = {
        for (final d in b.nonUsual) d.day.day: (d.freeLeave, d.effect),
      };
      expect(free[4], (true, 0.0));
      expect(free[10], (true, 0.0));
      expect(free[11]!.$1, isFalse);
      expect(free[11]!.$2, closeTo(-100, 1e-9));
      expect(free[25]!.$2, closeTo(-100, 1e-9));
      expect(
        HisaabCheck(compute(bai, nov, rates, offs), 3000).countedAllUsual,
        isTrue,
      );
    });

    test('"no deduction" keeps the full month', () {
      final b = compute(bai.copyWith(noDeduction: true), nov, rates, offs);
      expect(b.total, closeTo(3000, 1e-9));
    });

    test('leap February 2028: ₹2900 / 29 days, 1 leave, no free leave', () {
      final v = bai.copyWith(freeLeaves: 0, start: const Day(2028, 2, 1));
      final b = compute(
        v,
        const Month(2028, 2),
        [RateChange(vendorId: 3, from: v.start, rate: 2900)],
        [mark(3, const Day(2028, 2, 29), DayMark.leave)],
      );
      expect(b.total, closeTo(2800, 1e-9));
    });

    test('rate change ₹3100 → ₹3410 from the 16th of a 31-day month', () {
      final v = bai.copyWith(freeLeaves: 0);
      final b = compute(
        v,
        december,
        [
          RateChange(vendorId: 3, from: v.start, rate: 3100),
          RateChange(vendorId: 3, from: dec(16), rate: 3410),
        ],
        [mark(3, dec(20), DayMark.leave)],
      );
      // 15 × 100 + 16 × 110 − 110 (20th) = 1500 + 1760 − 110.
      expect(b.total, closeTo(3150, 1e-9));
      expect(b.rateChanges.single.effect, closeTo(160, 1e-9));
      expect(b.nonUsual.single.effect, closeTo(-110, 1e-9));
    });
  });

  group('QA range marking through the controller', () {
    Future<RegisterController> reg() async {
      final r = RegisterController(
        store: seededStore(
          vendors: [
            vendor(1, 'doodh', 'Doodh', ServiceShape.quantity, unit: 'L'),
            vendor(2, 'akhbaar', 'Akhbaar', ServiceShape.count),
            vendor(
              3,
              'bai',
              'Bai',
              ServiceShape.presence,
              freeLeaves: 2,
              start: dec(1),
            ),
          ],
        ),
        clock: () => DateTime(2026, 12, 11, 8),
        presets: const [],
      );
      await r.load();
      return r;
    }

    test('12–20 Dec, 2 of 3 vendors, given in reverse order → 18', () async {
      final r = await reg();
      final u = await r.markRange([1, 3], dec(20), dec(12));
      expect(r.entryCount, 18);
      expect(u.length, 18);
      // Milk: 31 − 9 = 22 days × ₹64.
      expect(r.bill(r.vendor(1)!, december).total, closeTo(22 * 64, 1e-9));
      // Bai: 9 off, 2 free, 7 × 3000/31 deducted → 2322.58 → ₹2323.
      final bai = r.bill(r.vendor(3)!, december);
      expect(bai.total, closeTo(3000 - 7 * 3000 / 31, 1e-9));
      expect(HisaabCheck(bai, 3000).register, 2323);
      expect(HisaabCheck(bai, 3000).difference, 677);
      expect(r.bill(r.vendor(2)!, december).total, closeTo(31 * 6, 1e-9));
    });

    test('range across the year end and before a vendor start', () async {
      final r = await reg();
      await r.markRange([1, 3], const Day(2026, 11, 28), const Day(2027, 1, 3));
      // Milk (from 1 Nov): 3 + 31 + 3 = 37 days. Bai starts 1 Dec: 34.
      expect(r.entriesOf(1), hasLength(37));
      expect(r.entriesOf(3), hasLength(34));
      expect(r.entryOn(3, const Day(2026, 11, 30)), isNull);
    });

    test('range overwrites a changed day and undo restores it', () async {
      final r = await reg();
      final milk = r.vendor(1)!;
      await r.setQty(milk, dec(14), 2);
      final u = await r.markRange([1], dec(13), dec(15));
      expect(r.entryOn(1, dec(14))!.mark, DayMark.leave);
      await r.undo(u);
      expect(r.entryOn(1, dec(14))!.mark, DayMark.changed);
      expect(r.entryOn(1, dec(14))!.qty, 2);
      expect(r.entryCount, 1);
    });
  });
}
