/// Weight and length units. Pure Dart.
///
/// Everything is stored in grams and centimetres; these helpers convert for
/// display and input only.
library;

enum WeightUnit { grams, ounces }

enum LengthUnit { cm, inches }

const double gramsPerOunce = 28.349523125;
const double cmPerInch = 2.54;

double toGrams(double value, WeightUnit unit) =>
    unit == WeightUnit.grams ? value : value * gramsPerOunce;

double fromGrams(double grams, WeightUnit unit) =>
    unit == WeightUnit.grams ? grams : grams / gramsPerOunce;

double toCm(double value, LengthUnit unit) =>
    unit == LengthUnit.cm ? value : value * cmPerInch;

double fromCm(double cm, LengthUnit unit) =>
    unit == LengthUnit.cm ? cm : cm / cmPerInch;

String weightSymbol(WeightUnit unit) => unit == WeightUnit.grams ? 'g' : 'oz';

String lengthSymbol(LengthUnit unit) => unit == LengthUnit.cm ? 'cm' : 'in';

/// Up to [decimals] decimals, trailing zeros removed ("47.6", "50").
String trimNumber(double value, int decimals) {
  var s = value.toStringAsFixed(decimals);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s == '-0' ? '0' : s;
}

/// Weight given in grams, shown in [unit] ("47.6 g", "1.68 oz").
String formatWeight(double grams, WeightUnit unit) {
  final v = fromGrams(grams, unit);
  final decimals = unit == WeightUnit.grams ? (v.abs() >= 100 ? 0 : 1) : 2;
  return '${trimNumber(v, decimals)} ${weightSymbol(unit)}';
}

/// Value for an input field (no unit symbol).
String weightFieldText(double grams, WeightUnit unit) =>
    trimNumber(fromGrams(grams, unit), unit == WeightUnit.grams ? 2 : 3);

/// Parses "47.6" or "47,6". Returns null for anything else.
double? parseNumber(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  return v == null || v.isNaN || v.isInfinite ? null : v;
}

/// Parses a whole number, allowing a leading + or −.
int? parseWhole(String text) {
  final t = text.trim().replaceAll('−', '-').replaceFirst(RegExp(r'^\+'), '');
  if (t.isEmpty) return null;
  return int.tryParse(t);
}
