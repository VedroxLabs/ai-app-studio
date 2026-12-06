import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/register/bill.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';

import 'helpers.dart';

MonthBill bill(
  Vendor v,
  Month m, {
  List<RateChange>? rates,
  List<Entry> entries = const [],
  double rate = 10,
}) => MonthBill.compute(
  vendor: v,
  rates: rates ?? [RateChange(vendorId: v.id, from: v.start, rate: rate)],
  entries: {for (final e in entries) e.day: e},
  month: m,
);

Entry off(int id, Day d, [DayMark m = DayMark.leave]) =>
    Entry(vendorId: id, day: d, mark: m);

void main() {
  const dec = Month(2026, 12);
  final milk = vendor(1, 'doodh', 'Doodh', ServiceShape.quantity, unit: 'L');

  group('AC4 bill maths', () {
    test('quantity with a mid-month rate change from the 10th', () {
      final b = bill(
        milk,
        dec,
        rates: [
          RateChange(vendorId: 1, from: milk.start, rate: 60),
          const RateChange(vendorId: 1, from: Day(2026, 12, 10), rate: 64),
        ],
      );
      // 1st–9th at ₹60, 10th–31st (22 days) at ₹64.
      expect(b.total, 9 * 60 + 22 * 64);
      expect(b.rateChanges, hasLength(1));
      expect(b.rateChanges.single.from, const Day(2026, 12, 10));
      expect(b.rateChanges.single.effect, 22 * 4);
      expect(b.ratesInMonth, [60, 64]);
    });

    test('changed quantities are charged at the rate of their day', () {
      final b = bill(
        milk,
        dec,
        rates: [
          RateChange(vendorId: 1, from: milk.start, rate: 60),
          const RateChange(vendorId: 1, from: Day(2026, 12, 10), rate: 64),
        ],
        entries: [
          const Entry(
            vendorId: 1,
            day: Day(2026, 12, 5),
            mark: DayMark.changed,
            qty: 2,
          ),
          const Entry(
            vendorId: 1,
            day: Day(2026, 12, 20),
            mark: DayMark.changed,
            qty: 0.5,
          ),
        ],
      );
      expect(b.total, 9 * 60 + 22 * 64 + 60 - 32);
      expect(b.nonUsual.map((d) => d.effect), [60, -32]);
    });

    test('count per visit', () {
      final press = vendor(
        2,
        'press',
        'Press',
        ServiceShape.count,
        usual: 0,
        unit: 'pcs',
      );
      final b = bill(
        press,
        dec,
        entries: [
          for (final d in [3, 10, 17])
            Entry(
              vendorId: 2,
              day: Day(2026, 12, d),
              mark: DayMark.changed,
              qty: 12,
            ),
        ],
      );
      expect(b.total, 3 * 12 * 10);
      expect(b.changedDays, 3);
    });

    test('presence: 2 free leave days and 3 taken deduct one day', () {
      final bai = vendor(3, 'bai', 'Bai', ServiceShape.presence, freeLeaves: 2);
      final b = bill(
        bai,
        dec,
        rate: 3100,
        entries: [
          off(3, const Day(2026, 12, 4)),
          off(3, const Day(2026, 12, 11), DayMark.absent),
          off(3, const Day(2026, 12, 18)),
        ],
      );
      expect(b.total, closeTo(3100 - 100, 1e-9));
      expect(b.nonUsual.map((d) => d.freeLeave), [true, true, false]);
      expect(b.nonUsual.last.effect, closeTo(-100, 1e-9));
      expect(b.allUsualTotal, closeTo(3100, 1e-9));
    });

    test('presence with the "no deduction" switch', () {
      final bai = vendor(
        3,
        'bai',
        'Bai',
        ServiceShape.presence,
      ).copyWith(noDeduction: true);
      final b = bill(
        bai,
        dec,
        rate: 3100,
        entries: [
          for (final d in [1, 2, 3, 4, 5]) off(3, Day(2026, 12, d)),
        ],
      );
      expect(b.total, closeTo(3100, 1e-9));
    });

    test('February: 28 days, and 29 in a leap year', () {
      final bai = vendor(
        3,
        'bai',
        'Bai',
        ServiceShape.presence,
        start: const Day(2026, 1, 1),
      );
      final feb = bill(
        bai,
        const Month(2027, 2),
        rate: 2800,
        entries: [
          for (final d in [1, 2, 3]) off(3, Day(2027, 2, d)),
        ],
      );
      expect(feb.days, hasLength(28));
      expect(feb.total, closeTo(2800 - 3 * 100, 1e-9));

      final leap = bill(milk, const Month(2028, 2), rate: 50);
      expect(leap.days, hasLength(29));
      expect(leap.total, 29 * 50);
    });

    test('31-day month and a vendor starting mid-month', () {
      final jan = bill(milk, const Month(2027, 1), rate: 50);
      expect(jan.total, 31 * 50);
      final late = vendor(
        4,
        'doodh',
        'Doodh',
        ServiceShape.quantity,
        start: const Day(2026, 12, 20),
      );
      expect(bill(late, dec, rate: 50).total, 12 * 50);
    });

    test('explanations add up to the difference from an all-usual month', () {
      final b = bill(
        milk,
        dec,
        rates: [
          RateChange(vendorId: 1, from: milk.start, rate: 60),
          const RateChange(vendorId: 1, from: Day(2026, 12, 10), rate: 64),
          const RateChange(vendorId: 1, from: Day(2026, 12, 25), rate: 66),
        ],
        entries: [
          off(1, const Day(2026, 12, 3)),
          off(1, const Day(2026, 12, 12), DayMark.absent),
          const Entry(
            vendorId: 1,
            day: Day(2026, 12, 28),
            mark: DayMark.changed,
            qty: 2,
          ),
        ],
      );
      final baseline = 31 * 60.0;
      final explained =
          b.nonUsual.fold(0.0, (s, d) => s + d.effect) +
          b.rateChanges.fold(0.0, (s, r) => s + r.effect);
      expect(b.total - baseline, closeTo(explained, 1e-9));
    });
  });

  group('AC5 Hisaab check hints', () {
    test('difference and "vendor counted every day as usual"', () {
      final b = bill(
        milk,
        dec,
        rate: 64,
        entries: [
          off(1, const Day(2026, 12, 5), DayMark.absent),
          off(1, const Day(2026, 12, 6), DayMark.absent),
        ],
      );
      final check = HisaabCheck(b, 31 * 64);
      expect(check.register, 29 * 64);
      expect(check.difference, 128);
      expect(check.countedAllUsual, isTrue);
      expect(check.singleRateUsed, isNull);
    });

    test('"vendor used ₹X for the whole month"', () {
      final b = bill(
        milk,
        dec,
        rates: [
          RateChange(vendorId: 1, from: milk.start, rate: 60),
          const RateChange(vendorId: 1, from: Day(2026, 12, 10), rate: 64),
        ],
      );
      final check = HisaabCheck(b, 31 * 64);
      expect(check.matches, isFalse);
      expect(check.singleRateUsed, 64);
      expect(check.countedAllUsual, isFalse);
    });

    test('no hints when the figure matches', () {
      final b = bill(milk, dec, rate: 64);
      final check = HisaabCheck(b, 31 * 64);
      expect(check.matches, isTrue);
      expect(check.countedAllUsual, isFalse);
      expect(check.singleRateUsed, isNull);
    });
  });
}
