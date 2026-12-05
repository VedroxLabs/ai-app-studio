import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

/// Every unambiguous Stitches/Other form that pairs one-to-one, as
/// (uk, us).
List<(String, String)> pairedForms() => [
  for (final e in table.entries)
    if (e.convert &&
        e.ambiguous == null &&
        (e.category == TermCategory.stitches ||
            e.category == TermCategory.other))
      for (var i = 0; i < e.pairedCount; i++) (e.uk[i], e.us[i]),
];

String caseStyle(String s, int style) => switch (style) {
  1 => s[0].toUpperCase() + s.substring(1),
  2 => s.toUpperCase(),
  _ => s,
};

void main() {
  final pairs = pairedForms();

  test('there are paired forms to test', () {
    expect(pairs.length, greaterThanOrEqualTo(20));
  });

  test('every unambiguous Stitches/Other entry round-trips (UK → US → UK)', () {
    for (final (uk, us) in pairs) {
      expect(toUs(uk), us, reason: 'UK $uk');
      expect(toUk(toUs(uk)), uk, reason: 'UK $uk');
    }
  });

  test('every unambiguous Stitches/Other entry round-trips (US → UK → US)', () {
    for (final (uk, us) in pairs) {
      expect(toUk(us), uk, reason: 'US $us');
      expect(toUs(toUk(us)), us, reason: 'US $us');
    }
  });

  test('500 random strings round-trip in both directions', () {
    final rnd = Random(20261203);
    const glue = [', ', ' ', '; ', ' * ', ' [', '] x3 ', ' (', ') ', '\n'];
    const decor = ['2tog', '3tog'];
    String randomText(bool uk) {
      final b = StringBuffer();
      final parts = 3 + rnd.nextInt(12);
      for (var p = 0; p < parts; p++) {
        switch (rnd.nextInt(5)) {
          case 0:
            b.write('${rnd.nextInt(40)}');
          case 1:
            b.write(
              ['ch', 'st', 'sts', 'ss', 'sl st', 'rep', 'rnd'][rnd.nextInt(7)],
            );
          default:
            final (ukForm, usForm) = pairs[rnd.nextInt(pairs.length)];
            final form = caseStyle(uk ? ukForm : usForm, rnd.nextInt(3));
            final prefix = rnd.nextInt(8) == 0 && !form.contains(' ')
                ? (rnd.nextBool() ? 'FP' : 'BP')
                : '';
            final suffix = rnd.nextInt(8) == 0 && !form.contains(' ')
                ? decor[rnd.nextInt(decor.length)]
                : '';
            b.write('$prefix$form$suffix');
        }
        b.write(glue[rnd.nextInt(glue.length)]);
      }
      return b.toString();
    }

    for (var k = 0; k < 500; k++) {
      final uk = randomText(true);
      expect(toUk(toUs(uk)), uk, reason: 'UK sample $k: $uk');
      final us = randomText(false);
      expect(toUs(toUk(us)), us, reason: 'US sample $k: $us');
    }
  });

  test('the converted example pattern converts back to the original', () {
    final uk = examplePattern();
    expect(toUk(toUs(uk)), uk);
  });
}
