// AC7 (engine part): mix calculator.
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/features/engine/calculator.dart';

void main() {
  void check(double n, double v, String stock, String water) {
    final r = mixFor(volumeMl: v, n: n);
    expect(formatMl(r.stockMl), stock);
    expect(formatMl(r.waterMl), water);
  }

  test('1 + 9, 500 ml → 50.0 + 450.0', () => check(9, 500, '50.0', '450.0'));
  test('1 + 4, 300 ml → 60.0 + 240.0', () => check(4, 300, '60.0', '240.0'));
  test('1 + 0, 250 ml → 250.0 + 0.0', () => check(0, 250, '250.0', '0.0'));
  test('decimal n', () => check(1.5, 500, '200.0', '300.0'));
}
