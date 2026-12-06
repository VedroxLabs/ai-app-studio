import 'day.dart';
import 'models.dart';

/// One counted day of a vendor's month.
class BillDay {
  const BillDay({
    required this.day,
    required this.mark,
    required this.qty,
    required this.rate,
    required this.amount,
    required this.effect,
    this.freeLeave = false,
  });

  final Day day;

  /// Null for a usual day.
  final DayMark? mark;

  /// Quantity or count that day (0 for absent/leave). Presence: 1 or 0.
  final double qty;

  /// Rate in force that day.
  final double rate;

  /// ₹ for the day. Presence: monthly rate ÷ days in month, minus deduction.
  final double amount;

  /// ₹ difference against a usual day at the same rate.
  final double effect;

  /// Presence: an off day covered by the free leave allowance (or by the
  /// "no deduction" switch).
  final bool freeLeave;

  bool get isUsual => mark == null;
}

/// A rate change inside the month and what it added or removed, assuming
/// usual days from its date to the month end.
class BillRateChange {
  const BillRateChange({
    required this.from,
    required this.oldRate,
    required this.newRate,
    required this.effect,
  });

  final Day from;
  final double oldRate;
  final double newRate;
  final double effect;
}

/// One vendor's month, worked out from the register.
///
/// Rules (spec "Core loop"):
/// - Every day from the vendor's start counts as usual unless marked.
/// - Quantity/count: amount = quantity × rate of that day.
/// - Presence: each counted day is worth monthly rate ÷ days in month. Off
///   days (didn't come or leave), in date order, are free up to the free
///   leave allowance; each further one deducts that day's worth, unless the
///   vendor has "no deduction".
/// - A rate change applies from its date, so the bill splits by period.
///
/// Explanation identity: [total] − (all usual days at the month's opening
/// rate) = Σ [nonUsual] effects + Σ [rateChanges] effects.
class MonthBill {
  MonthBill._({
    required this.vendor,
    required this.month,
    required this.days,
    required this.rateChanges,
    required this.total,
    required this.allUsualTotal,
    required this.openingRate,
    required this._rates,
    required this._marks,
    required this._qtys,
  });

  final Vendor vendor;
  final Month month;

  /// Counted days (from the vendor's start), in order.
  final List<BillDay> days;
  final List<BillRateChange> rateChanges;

  /// Register total in ₹ (not rounded).
  final double total;

  /// What the month would cost if every day was usual (same rate periods).
  final double allUsualTotal;
  final double openingRate;
  final List<double> _rates;
  final Map<Day, DayMark?> _marks;
  final Map<Day, double> _qtys;

  List<BillDay> get nonUsual => [
    for (final d in days)
      if (!d.isUsual) d,
  ];

  int get usualDays => days.where((d) => d.isUsual).length;
  int get changedDays => days.length - usualDays;

  /// Distinct rates in force during the month, in date order.
  List<double> get ratesInMonth => List.unmodifiable(_rates);

  /// The total if [rate] had applied to the whole month (same marks).
  double singleRateTotal(double rate) => _compute(
    vendor: vendor,
    month: month,
    rateOn: (_) => rate,
    marks: _marks,
    qtys: _qtys,
  ).$1;

  static MonthBill compute({
    required Vendor vendor,
    required List<RateChange> rates,
    required Map<Day, Entry> entries,
    required Month month,
  }) {
    final sorted = [...rates]..sort((a, b) => a.from.compareTo(b.from));
    double rateOn(Day d) {
      var r = sorted.isEmpty ? 0.0 : sorted.first.rate;
      for (final c in sorted) {
        if (c.from.isAfter(d)) break;
        r = c.rate;
      }
      return r;
    }

    final counted = [
      for (final d in Day.monthDays(month.year, month.month))
        if (!d.isBefore(vendor.start)) d,
    ];
    final marks = <Day, DayMark?>{};
    final qtys = <Day, double>{};
    for (final d in counted) {
      final e = entries[d];
      marks[d] = e?.mark;
      qtys[d] = switch (e?.mark) {
        null => vendor.usual,
        DayMark.changed => e!.qty,
        DayMark.absent || DayMark.leave => 0,
      };
    }
    final (total, days) = _compute(
      vendor: vendor,
      month: month,
      rateOn: rateOn,
      marks: marks,
      qtys: qtys,
    );
    final allUsual = _compute(
      vendor: vendor,
      month: month,
      rateOn: rateOn,
      marks: {for (final d in counted) d: null},
      qtys: {for (final d in counted) d: vendor.usual},
    ).$1;

    final opening = counted.isEmpty
        ? rateOn(month.first)
        : rateOn(counted.first);
    final changes = <BillRateChange>[];
    final rateList = <double>[];
    if (counted.isNotEmpty) {
      var prev = opening;
      rateList.add(opening);
      for (final d in counted.skip(1)) {
        final r = rateOn(d);
        if (r != prev) {
          final remaining = d.daysUntil(counted.last) + 1;
          final perDay = vendor.shape == ServiceShape.presence
              ? (r - prev) / month.length
              : vendor.usual * (r - prev);
          changes.add(
            BillRateChange(
              from: d,
              oldRate: prev,
              newRate: r,
              effect: perDay * remaining,
            ),
          );
          if (!rateList.contains(r)) rateList.add(r);
          prev = r;
        }
      }
    }
    return MonthBill._(
      vendor: vendor,
      month: month,
      days: days,
      rateChanges: changes,
      total: total,
      allUsualTotal: allUsual,
      openingRate: opening,
      rates: rateList,
      marks: marks,
      qtys: qtys,
    );
  }

  static (double, List<BillDay>) _compute({
    required Vendor vendor,
    required Month month,
    required double Function(Day) rateOn,
    required Map<Day, DayMark?> marks,
    required Map<Day, double> qtys,
  }) {
    final days = <BillDay>[];
    var total = 0.0;
    var offSoFar = 0;
    final keys = marks.keys.toList()..sort();
    for (final d in keys) {
      final mark = marks[d];
      final rate = rateOn(d);
      if (vendor.shape == ServiceShape.presence) {
        final worth = rate / month.length;
        final off = mark == DayMark.absent || mark == DayMark.leave;
        var amount = worth;
        var effect = 0.0;
        var free = false;
        if (off) {
          offSoFar++;
          if (vendor.noDeduction || offSoFar <= vendor.freeLeaves) {
            free = true;
          } else {
            amount = 0;
            effect = -worth;
          }
        }
        total += amount;
        days.add(
          BillDay(
            day: d,
            mark: off ? mark : null,
            qty: off ? 0 : 1,
            rate: rate,
            amount: amount,
            effect: effect,
            freeLeave: free,
          ),
        );
      } else {
        final qty = qtys[d] ?? vendor.usual;
        final amount = qty * rate;
        total += amount;
        days.add(
          BillDay(
            day: d,
            mark: mark,
            qty: qty,
            rate: rate,
            amount: amount,
            effect: (qty - vendor.usual) * rate,
          ),
        );
      }
    }
    return (total, days);
  }
}

/// Result of comparing the vendor's figure with the register.
class HisaabCheck {
  HisaabCheck(this.bill, this.asked);

  final MonthBill bill;
  final double asked;

  /// Whole rupees, as vendors ask.
  double get register => bill.total.roundToDouble();

  /// Vendor's figure minus the register (positive: vendor asks more).
  double get difference => asked - register;

  bool get matches => difference.abs() < 0.5;

  /// "Vendor counted every day as usual": the figure equals the all-usual
  /// total while the register differs.
  bool get countedAllUsual =>
      !matches && (asked - bill.allUsualTotal.roundToDouble()).abs() < 0.5;

  /// "Vendor used ₹X for the whole month": the figure equals the total at a
  /// single rate X that was in force during the month (only when the rate
  /// changed). Null otherwise.
  double? get singleRateUsed {
    if (matches || bill.ratesInMonth.length < 2) return null;
    for (final r in bill.ratesInMonth) {
      if ((asked - bill.singleRateTotal(r).roundToDouble()).abs() < 0.5) {
        return r;
      }
    }
    return null;
  }
}
