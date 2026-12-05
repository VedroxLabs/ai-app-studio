// AC6 (engine part): clip-test maths and the stopwatch.
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/clip_test/clip_stopwatch.dart';
import 'package:mix_ledger/features/engine/clip.dart';
import 'package:mix_ledger/features/engine/numbers.dart';

void main() {
  test('fresh 30 s → Fix for 1:00; 3× → 1:30', () {
    expect(Strings.fixFor(ClipRule.fixSeconds(300, 20)), 'Fix for 1:00');
    expect(Strings.fixFor(ClipRule.fixSeconds(300, 30)), 'Fix for 1:30');
  });

  test('55 s vs fresh 30 s: not exhausted, 1.8× fresh', () {
    expect(ClipRule.exhausted(550, 300), isFalse);
    expect(Strings.timesFresh(ClipRule.ratio(550, 300)), '1.8× fresh');
  });

  test('60 s vs fresh 30 s: exhausted', () {
    expect(ClipRule.exhausted(600, 300), isTrue);
    expect(ClipRule.exhausted(599, 300), isFalse);
  });

  test('stopwatch stays within ±0.1 s of a fake clock over 120 s', () {
    var now = Duration.zero;
    final w = ClipStopwatch(() => now)..start();
    // Uneven ticks, as a real frame clock delivers them.
    var step = 0;
    while (now < const Duration(seconds: 120)) {
      now += Duration(milliseconds: 16 + (step++ % 7));
      final shown = w.tenths / 10;
      final real = now.inMicroseconds / 1e6;
      expect((shown - real).abs(), lessThanOrEqualTo(0.1));
    }
    now = const Duration(seconds: 120);
    w.stop();
    now += const Duration(seconds: 30); // stopped: no drift
    expect(formatTenths(w.tenths), '120.0');
    w.clear();
    expect(w.tenths, 0);
  });

  test('stop and start again keeps the held time', () {
    var now = Duration.zero;
    final w = ClipStopwatch(() => now)..start();
    now = const Duration(seconds: 10);
    w.stop();
    now = const Duration(seconds: 50);
    w.start();
    now = const Duration(seconds: 55, milliseconds: 300);
    expect(w.tenths, 153);
  });
}
