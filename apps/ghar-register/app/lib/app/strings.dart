/// All user-facing strings live in one place: the ARB files in `lib/l10n/`
/// (Hindi `app_hi.arb`, English `app_en.arb`, spec "Content set"), generated
/// into [AppLocalizations]. This file re-exports them and holds the few
/// fixed tables gen-l10n cannot express (month and weekday names) plus
/// number formatting with optional Hindi numerals.
library;

import '../features/register/day.dart';

export '../l10n/app_localizations.dart';

/// Notification text (compliance GR-9): fixed, bilingual, never a name or
/// an amount.
abstract final class ReminderText {
  static const String title = 'आज का रजिस्टर';
  static const String body = 'Aaj ka register';
  static const String channel = 'आज का रजिस्टर / Daily register';
}

/// Strings that are the same in both languages.
abstract final class FixedText {
  static const String appName = 'Ghar Register';
  static const String appNameHi = 'घर रजिस्टर';
  static const String hindi = 'हिन्दी';
  static const String english = 'English';
  static const String rupee = '₹';
}

abstract final class CalendarNames {
  static const List<String> monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> monthsHi = [
    'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', 'जुलाई', //
    'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर',
  ];
  static const List<String> monthsShortEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Monday first.
  static const List<String> weekdaysEn = [
    'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su', //
  ];
  static const List<String> weekdaysHi = [
    'सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि', //
  ];
}

/// Formats numbers, money and dates for the current language. With
/// [hindiDigits] every digit is written as a Devanagari numeral (०–९).
class Fmt {
  const Fmt({required this.hindi, required this.hindiDigits});

  final bool hindi;
  final bool hindiDigits;

  static const String _devanagari = '०१२३४५६७८९';

  /// Replaces ASCII digits when Hindi numerals are on.
  String digits(String s) {
    if (!hindiDigits) return s;
    final b = StringBuffer();
    for (final c in s.codeUnits) {
      b.write(
        c >= 48 && c <= 57 ? _devanagari[c - 48] : String.fromCharCode(c),
      );
    }
    return b.toString();
  }

  /// 1.5 → "1.5", 2.0 → "2", 0.25 → "0.25".
  String qty(double v) {
    final s = v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
    return digits(s);
  }

  /// Whole rupees with Indian grouping: 268800 → "₹ 2,68,800".
  String rupees(double v, {bool signed = false}) {
    final r = v.round();
    final sign = r < 0 ? '−' : (signed && r > 0 ? '+' : '');
    return '$sign${FixedText.rupee} ${digits(_group(r.abs()))}';
  }

  /// Rates may have paise: 64 → "₹ 64", 62.5 → "₹ 62.5".
  String rate(double v) => '${FixedText.rupee} ${qty(v)}';

  static String _group(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$last3';
  }

  String monthName(int month) =>
      (hindi ? CalendarNames.monthsHi : CalendarNames.monthsEn)[month - 1];

  /// "दिसंबर 2026" / "December 2026".
  String month(Month m) => '${monthName(m.month)} ${digits('${m.year}')}';

  /// Both languages, for the Hisaab card: "दिसंबर 2026 · December 2026".
  String monthBoth(Month m) =>
      '${CalendarNames.monthsHi[m.month - 1]} ${digits('${m.year}')} · '
      '${CalendarNames.monthsEn[m.month - 1]} ${digits('${m.year}')}';

  /// "12 दिसंबर" / "12 Dec".
  String dayMonth(Day d) => hindi
      ? '${digits('${d.day}')} ${CalendarNames.monthsHi[d.month - 1]}'
      : '${digits('${d.day}')} ${CalendarNames.monthsShortEn[d.month - 1]}';

  String weekday(Day d) => (hindi
      ? CalendarNames.weekdaysHi
      : CalendarNames.weekdaysEn)[d.weekday - 1];

  String time(int minutes) => digits(
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}',
  );
}
