/// Number parsing and formatting shared by the engine and the screens.
/// Quantities are kept as integers in fixed units (hundredths of a roll,
/// tenths of a second, tenths of a percent) so the rule maths is exact.
library;

/// `m:ss`, e.g. 398 → `6:38`.
String formatSeconds(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Tenths of a second, e.g. 553 → `55.3`.
String formatTenths(int tenths) =>
    '${tenths ~/ 10}.${(tenths % 10).toString()}';

/// Parses `m:ss` (`6:30`) or whole minutes (`6`). Returns seconds, or null.
int? parseMinSec(String text) {
  final t = text.trim();
  final colon = RegExp(r'^(\d{1,3}):([0-5]\d)$').firstMatch(t);
  if (colon != null) {
    return int.parse(colon.group(1)!) * 60 + int.parse(colon.group(2)!);
  }
  if (RegExp(r'^\d{1,3}$').hasMatch(t)) return int.parse(t) * 60;
  return null;
}

/// Parses a non-negative decimal with at most [decimals] digits after the
/// point (`,` is accepted as the point) into an integer scaled by
/// 10^[decimals]: `parseScaled('0.67', 2)` → 67. Null if invalid.
int? parseScaled(String text, int decimals) {
  final t = text.trim().replaceAll(',', '.');
  final m = RegExp(r'^(\d{1,6})(?:\.(\d*))?$').firstMatch(t);
  if (m == null) return null;
  final frac = m.group(2) ?? '';
  if (frac.length > decimals) return null;
  var scale = 1;
  for (var i = 0; i < decimals; i++) {
    scale *= 10;
  }
  final fracValue = frac.isEmpty ? 0 : int.parse(frac.padRight(decimals, '0'));
  return int.parse(m.group(1)!) * scale + fracValue;
}

/// Whole non-negative integer, or null.
int? parseWhole(String text) {
  final t = text.trim();
  if (!RegExp(r'^\d{1,7}$').hasMatch(t)) return null;
  return int.parse(t);
}

/// A scaled integer as a short decimal: `formatScaled(1600, 2)` → `16`,
/// `formatScaled(750, 2)` → `7.5`, `formatScaled(67, 2)` → `0.67`.
String formatScaled(int value, int decimals) {
  var scale = 1;
  for (var i = 0; i < decimals; i++) {
    scale *= 10;
  }
  final whole = value ~/ scale;
  var frac = (value % scale).toString().padLeft(decimals, '0');
  while (frac.endsWith('0')) {
    frac = frac.substring(0, frac.length - 1);
  }
  return frac.isEmpty ? '$whole' : '$whole.$frac';
}

/// Hundredths of a roll to one decimal, rounded half up: 300 → `3.0`.
String formatRolls(int centi) {
  final tenths = (centi + 5) ~/ 10;
  return '${tenths ~/ 10}.${tenths % 10}';
}

/// Integer division rounded half up (both arguments non-negative).
int divRound(int numerator, int denominator) =>
    (2 * numerator + denominator) ~/ (2 * denominator);
