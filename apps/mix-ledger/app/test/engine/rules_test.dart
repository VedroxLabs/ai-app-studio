// AC3: reuse-rule maths, each case from spec.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/engine/numbers.dart';
import 'package:mix_ledger/features/engine/rules.dart';

int u(double rolls) => (rolls * 100).round();

void main() {
  group('Rule A: base 6:30, +2 % per roll after roll 8', () {
    const rule = ReuseRule.percent(xTenths: 20, n: 8);
    const base = 390;
    test('u = 0 → 6:30', () {
      expect(formatSeconds(rule.timeFor(base, u(0))), '6:30');
    });
    test('u = 8 → 6:38', () {
      expect(formatSeconds(rule.timeFor(base, u(8))), '6:38');
    });
    test('u = 8.5 → 6:38', () {
      expect(formatSeconds(rule.timeFor(base, u(8.5))), '6:38');
    });
    test('u = 11 → 7:01', () {
      expect(formatSeconds(rule.timeFor(base, u(11))), '7:01');
    });
    test('spelled out', () {
      expect(Strings.ruleSpelled(rule), '+2 % per roll after roll 8, linear');
    });
  });

  test('Rule B: base 5:00, +15 s after roll 4, u = 6 → 5:45', () {
    const rule = ReuseRule.seconds(y: 15, n: 4);
    expect(formatSeconds(rule.timeFor(300, u(6))), '5:45');
    expect(formatSeconds(rule.timeFor(300, u(0))), '5:00');
  });

  test('Rule C stays at base', () {
    const rule = ReuseRule.fixed();
    for (final used in [0, 100, 850, 4000]) {
      expect(rule.timeFor(390, used), 390);
    }
  });

  test('Rule D: z = 10, a run of 3 rolls → "replenish 30 ml"', () {
    const rule = ReuseRule.replenish(z: 10);
    expect(rule.timeFor(390, u(12)), 390);
    expect(Strings.replenish(rule.replenishCentiMl(u(3))), 'replenish 30 ml');
    expect(Strings.replenish(rule.replenishCentiMl(u(2.8))), 'replenish 28 ml');
  });

  test('roll number r = floor(u) + 1', () {
    expect(ReuseRule.rollNumber(0), 1);
    expect(ReuseRule.rollNumber(850), 9);
    expect(ReuseRule.rollNumber(899), 9);
    expect(ReuseRule.rollNumber(900), 10);
  });

  test('times round to the nearest second', () {
    // 100 s × (1 + 0.5 % × 1) = 100.5 → 101.
    const rule = ReuseRule.percent(xTenths: 5, n: 0);
    expect(rule.timeFor(100, 0), 101);
  });

  test('rules survive JSON', () {
    for (final r in const [
      ReuseRule.percent(xTenths: 25, n: 3),
      ReuseRule.seconds(y: 15, n: 4),
      ReuseRule.fixed(),
      ReuseRule.replenish(z: 10),
    ]) {
      final back = ReuseRule.tryFromJson(r.toJson())!;
      expect(back.shape, r.shape);
      expect(back.timeFor(390, 1100), r.timeFor(390, 1100));
    }
  });
}
