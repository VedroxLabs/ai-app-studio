/// Gauge maths (spec "Rules" and AC3). Pure Dart.
library;

import 'limits.dart';

enum LengthUnit { cm, inches }

const double cmPerInch = 2.54;

double inchesToCm(double inches) => inches * cmPerInch;
double cmToInches(double cm) => cm / cmPerInch;

/// T = round(circumference × sts per 10 cm ÷ 10).
int targetFromCircumference(double circumferenceCm, double stsPer10) =>
    (circumferenceCm * stsPer10 / 10).round();

/// Seam view cell shape: width ÷ height = rows per 10 cm ÷ sts per 10 cm.
double cellAspect({required double stsPer10, required double rowsPer10}) =>
    rowsPer10 / stsPer10;

enum InputError { missing, notNumber, tooLow, tooHigh }

/// Parses a decimal typed by the user ("22", "22.5" or "22,5").
double? parseDecimal(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

/// Validates [text] as a number in [min]..[max] (inclusive).
InputError? checkRange(
  String text,
  double min,
  double max, {
  bool wholeNumber = false,
}) {
  if (text.trim().isEmpty) return InputError.missing;
  final v = parseDecimal(text);
  if (v == null || !v.isFinite) return InputError.notNumber;
  if (wholeNumber && v != v.roundToDouble()) return InputError.notNumber;
  if (v < min) return InputError.tooLow;
  if (v > max) return InputError.tooHigh;
  return null;
}

InputError? checkTarget(String text) => checkRange(
  text,
  minTarget.toDouble(),
  maxTarget.toDouble(),
  wholeNumber: true,
);

InputError? checkCircumference(String text, LengthUnit unit) =>
    unit == LengthUnit.cm
    ? checkRange(text, minCircumferenceCm, maxCircumferenceCm)
    : checkRange(text, minCircumferenceIn, maxCircumferenceIn);

InputError? checkSts(String text) => checkRange(text, minStsPer10, maxStsPer10);

InputError? checkRows(String text) =>
    checkRange(text, minRowsPer10, maxRowsPer10);

/// Checks a target that came from a circumference.
InputError? checkComputedTarget(int target) {
  if (target < minTarget) return InputError.tooLow;
  if (target > maxTarget) return InputError.tooHigh;
  return null;
}
