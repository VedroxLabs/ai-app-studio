import 'day.dart';

/// How a doorstep service is counted.
enum ServiceShape {
  /// A quantity every day (milk in litres, curd in kg). Rate is per unit.
  quantity,

  /// A count per visit (clothes ironed, water cans). Rate is per piece.
  count,

  /// Presence per day (help, cook, driver). Rate is a monthly amount.
  presence,
}

/// A day that differs from the usual entry. A day with no [Entry] is usual.
enum DayMark {
  /// A changed quantity or count (see [Entry.qty]).
  changed,

  /// "नहीं आया / Didn't come".
  absent,

  /// "छुट्टी / Leave" (also what range marking writes).
  leave,
}

/// One household vendor or helper. Fields are limited by compliance GR-3:
/// name, shape, usual quantity, unit, rate, free leave days, a short note.
class Vendor {
  const Vendor({
    required this.id,
    required this.presetKey,
    required this.name,
    required this.shape,
    required this.usual,
    required this.unit,
    required this.freeLeaves,
    required this.noDeduction,
    required this.note,
    required this.start,
    required this.order,
  });

  final int id;
  final String presetKey;
  final String name;
  final ServiceShape shape;

  /// Usual quantity or count per day. Ignored for [ServiceShape.presence].
  final double usual;
  final String unit;

  /// Leave days per month that are not deducted (presence only).
  final int freeLeaves;

  /// Presence only: never deduct leave days.
  final bool noDeduction;
  final String note;

  /// Every day from here counts as the usual entry unless marked.
  final Day start;
  final int order;

  /// Longest note allowed (GR-3: short free text).
  static const int maxNote = 40;

  Vendor copyWith({
    int? id,
    String? name,
    ServiceShape? shape,
    double? usual,
    String? unit,
    int? freeLeaves,
    bool? noDeduction,
    String? note,
    Day? start,
    int? order,
  }) => Vendor(
    id: id ?? this.id,
    presetKey: presetKey,
    name: name ?? this.name,
    shape: shape ?? this.shape,
    usual: usual ?? this.usual,
    unit: unit ?? this.unit,
    freeLeaves: freeLeaves ?? this.freeLeaves,
    noDeduction: noDeduction ?? this.noDeduction,
    note: note ?? this.note,
    start: start ?? this.start,
    order: order ?? this.order,
  );
}

/// A rate that applies from [from] until the next change. The first rate of
/// a vendor starts on its start day.
class RateChange {
  const RateChange({
    required this.vendorId,
    required this.from,
    required this.rate,
  });

  final int vendorId;
  final Day from;

  /// ₹ per unit (quantity/count) or ₹ per month (presence).
  final double rate;
}

/// A non-usual day.
class Entry {
  const Entry({
    required this.vendorId,
    required this.day,
    required this.mark,
    this.qty = 0,
  });

  final int vendorId;
  final Day day;
  final DayMark mark;

  /// Only for [DayMark.changed].
  final double qty;
}

/// A month the user checked and settled with a vendor. "Paid ✓" is only the
/// user's own label (compliance GR-2): no running totals, no dues.
class Settlement {
  const Settlement({
    required this.vendorId,
    required this.month,
    required this.asked,
    required this.register,
    required this.paid,
  });

  final int vendorId;
  final Month month;
  final double asked;
  final double register;
  final bool paid;

  Settlement copyWith({bool? paid}) => Settlement(
    vendorId: vendorId,
    month: month,
    asked: asked,
    register: register,
    paid: paid ?? this.paid,
  );
}

/// App settings, stored locally next to the register.
class AppSettings {
  const AppSettings({
    this.language,
    this.hindiNumerals = false,
    this.reminderOn = false,
    this.reminderMinutes = 8 * 60,
    this.householdName = '',
    this.setupDone = false,
  });

  /// 'hi', 'en' or null (not chosen yet).
  final String? language;
  final bool hindiNumerals;

  /// Off by default (compliance GR-9).
  final bool reminderOn;
  final int reminderMinutes;

  /// Optional, shown only on the Hisaab card.
  final String householdName;
  final bool setupDone;

  AppSettings copyWith({
    String? language,
    bool? hindiNumerals,
    bool? reminderOn,
    int? reminderMinutes,
    String? householdName,
    bool? setupDone,
  }) => AppSettings(
    language: language ?? this.language,
    hindiNumerals: hindiNumerals ?? this.hindiNumerals,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    householdName: householdName ?? this.householdName,
    setupDone: setupDone ?? this.setupDone,
  );

  Map<String, String> toMap() => {
    'language': ?language,
    'hindiNumerals': '$hindiNumerals',
    'reminderOn': '$reminderOn',
    'reminderMinutes': '$reminderMinutes',
    'householdName': householdName,
    'setupDone': '$setupDone',
  };

  factory AppSettings.fromMap(Map<String, String> m) => AppSettings(
    language: m['language'],
    hindiNumerals: m['hindiNumerals'] == 'true',
    reminderOn: m['reminderOn'] == 'true',
    reminderMinutes: int.tryParse(m['reminderMinutes'] ?? '') ?? 8 * 60,
    householdName: m['householdName'] ?? '',
    setupDone: m['setupDone'] == 'true',
  );
}
