import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/gauge.dart';

import '../helpers.dart';

void main() {
  test('AC3: 56 cm at 22 sts / 10 cm gives T = 123', () {
    expect(targetFromCircumference(56, 22), 123);
  });

  test('AC3: 22.05 in gives the same T', () {
    expect(targetFromCircumference(inchesToCm(22.05), 22), 123);
  });

  test('AC3: 22 sts and 28 rows give a 28:22 cell (±1 %)', () {
    final a = cellAspect(stsPer10: 22, rowsPer10: 28);
    expect(a, closeTo(28 / 22, 28 / 22 * 0.01));
  });

  test('square gauge gives square cells', () {
    expect(cellAspect(stsPer10: 20, rowsPer10: 20), 1);
  });

  test('halves round up', () {
    expect(targetFromCircumference(10.25, 20), 21);
    expect(targetFromCircumference(25, 20), 50);
  });

  test('inch conversion both ways', () {
    expect(inchesToCm(1), 2.54);
    expect(cmToInches(2.54), closeTo(1, 1e-12));
  });

  test('decimal comma is accepted', () {
    expect(parseDecimal('22,5'), 22.5);
    expect(parseDecimal(' 28 '), 28);
    expect(parseDecimal(''), isNull);
  });

  test('target range 24–600, whole numbers', () {
    expect(checkTarget('24'), isNull);
    expect(checkTarget('600'), isNull);
    expect(checkTarget('23'), InputError.tooLow);
    expect(checkTarget('601'), InputError.tooHigh);
    expect(checkTarget('12.5'), InputError.notNumber);
    expect(checkTarget('abc'), InputError.notNumber);
    expect(checkTarget(''), InputError.missing);
  });

  test('circumference range 10–200 cm', () {
    expect(checkCircumference('10', LengthUnit.cm), isNull);
    expect(checkCircumference('200', LengthUnit.cm), isNull);
    expect(checkCircumference('9.9', LengthUnit.cm), InputError.tooLow);
    expect(checkCircumference('201', LengthUnit.cm), InputError.tooHigh);
  });

  test('circumference range 4–80 in', () {
    expect(checkCircumference('4', LengthUnit.inches), isNull);
    expect(checkCircumference('80', LengthUnit.inches), isNull);
    expect(checkCircumference('3.9', LengthUnit.inches), InputError.tooLow);
    expect(checkCircumference('80.1', LengthUnit.inches), InputError.tooHigh);
  });

  test('gauge ranges: 5–60 sts, 5–80 rows', () {
    expect(checkSts('5'), isNull);
    expect(checkSts('60'), isNull);
    expect(checkSts('4.9'), InputError.tooLow);
    expect(checkSts('60.5'), InputError.tooHigh);
    expect(checkRows('80'), isNull);
    expect(checkRows('81'), InputError.tooHigh);
    expect(checkRows('4'), InputError.tooLow);
  });

  test('a computed target is range-checked too', () {
    expect(checkComputedTarget(23), InputError.tooLow);
    expect(checkComputedTarget(601), InputError.tooHigh);
    expect(checkComputedTarget(123), isNull);
  });

  test('design target in circumference mode', () {
    final d = testDesign([6]).copyWith(
      targetMode: TargetMode.circumference,
      circumferenceCm: 56,
      stsPer10: 22,
    );
    expect(d.target, 123);
    expect(d.aspect, closeTo(28 / 22, 1e-9));
  });
}
