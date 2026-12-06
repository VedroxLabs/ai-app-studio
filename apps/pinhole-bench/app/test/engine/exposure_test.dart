// AC 5, 6: meter transfer and reciprocity (unit tests, ±0.5 %).
import 'package:flutter_test/flutter_test.dart';
import 'package:pinhole_bench/features/engine/exposure.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/engine/time_format.dart';

Matcher within(double expected, [double tol = 0.005]) =>
    closeTo(expected, expected.abs() * tol);

void main() {
  final n160 = fNumber(40, 0.25);

  group('AC 5: meter transfer', () {
    test('f/160 camera, meter f/16 at 1/25 s → 4.0 s', () {
      expect(n160, 160);
      final t = transferTime(
        meterSeconds: 1 / 25,
        meterAperture: 16,
        pinholeFNumber: n160,
      );
      expect(t, within(4.0));
      expect(formatExposure(t), '4.0 s');
    });

    test('f/16 at 1/250 s → 0.4 s, no correction from any model', () {
      final t = transferTime(
        meterSeconds: 1 / 250,
        meterAperture: 16,
        pinholeFNumber: n160,
      );
      expect(t, within(0.4));
      expect(formatExposure(t), '0.4 s');
      expect(const Reciprocity.power(1.5).correct(t).seconds, t);
      final table = const Reciprocity.table([
        TablePoint(1, 1),
        TablePoint(10, 20),
        TablePoint(100, 400),
      ]);
      expect(table.correct(t).seconds, t);
      expect(table.correct(t).extrapolated, isFalse);
    });

    test('meter lists cover f/1.4–f/32 and 1/4000–60 s in ⅓ stops', () {
      expect(meterApertures.first, 1.4);
      expect(meterApertures.last, 32);
      expect(meterApertures, contains(16));
      expect(meterApertures, hasLength(28));
      expect(parseSeconds(meterTimeLabels.first), 1 / 4000);
      expect(parseSeconds(meterTimeLabels.last), 60);
      expect(meterTimeLabels, contains('1/25'));
      expect(meterTimeLabels, contains('1/250'));
    });

    test('typed times parse', () {
      expect(parseSeconds('1/25'), 0.04);
      expect(parseSeconds(' 1/250 s'), 0.004);
      expect(parseSeconds('2'), 2);
      expect(parseSeconds('2,5s'), 2.5);
      expect(parseSeconds('0'), isNull);
      expect(parseSeconds('abc'), isNull);
      expect(parseSeconds('1/0'), isNull);
      expect(parseSeconds(''), isNull);
    });

    test('light rows: six plain Sunny 16 rows', () {
      expect(lightRows, hasLength(6));
      final sun = lightRows.firstWhere((r) => r.id == 'sun');
      expect(sun.secondsAtF16(100), within(0.01));
      final overcast = lightRows.firstWhere((r) => r.id == 'overcast');
      expect(overcast.secondsAtF16(100), within(0.04));
    });
  });

  group('AC 6: reciprocity', () {
    final table = const Reciprocity.table([
      TablePoint(1, 1),
      TablePoint(10, 20),
      TablePoint(100, 400),
    ]);

    test('power p = 1.5 on 4.0 s → 8.0 s', () {
      final c = const Reciprocity.power(1.5).correct(4);
      expect(c.seconds, within(8));
      expect(formatExposure(c.seconds), '8.0 s');
      expect(c.extrapolated, isFalse);
    });

    test('power law leaves times ≤ 1 s alone', () {
      expect(const Reciprocity.power(1.5).correct(1).seconds, 1);
      expect(const Reciprocity.power(1.5).correct(0.5).seconds, 0.5);
    });

    test('table (1→1, 10→20, 100→400) on 4.0 s → 6.1 s', () {
      final c = table.correct(4);
      expect(c.seconds, within(6.07));
      expect(formatExposure(c.seconds), '6.1 s');
      expect(c.extrapolated, isFalse);
    });

    test('meter f/16 at 2 s → 200 s → 16:26, extrapolated', () {
      final tp = transferTime(
        meterSeconds: 2,
        meterAperture: 16,
        pinholeFNumber: n160,
      );
      expect(tp, within(200));
      final c = table.correct(tp);
      expect(c.extrapolated, isTrue);
      expect(c.seconds, within(985.6));
      expect(formatExposure(c.seconds), '16:26');
    });

    test('below the first point: uncorrected', () {
      final t = const Reciprocity.table([
        TablePoint(2, 3),
        TablePoint(10, 20),
        TablePoint(100, 400),
      ]);
      expect(t.correct(1.5).seconds, 1.5);
      expect(t.correct(1.5).extrapolated, isFalse);
    });

    test('table points hit exactly', () {
      expect(table.correct(10).seconds, within(20));
      expect(table.correct(100).seconds, within(400));
      expect(table.correct(100).extrapolated, isFalse);
    });

    test('a table with 2 points or falling values cannot be saved', () {
      expect(
        validateTable(const [TablePoint(1, 1), TablePoint(10, 20)]),
        TableError.count,
      );
      expect(
        validateTable(const [
          TablePoint(1, 1),
          TablePoint(10, 20),
          TablePoint(100, 15),
        ]),
        TableError.notRising,
      );
      expect(
        validateTable(const [
          TablePoint(1, 1),
          TablePoint(10, 20),
          TablePoint(5, 400),
        ]),
        TableError.notRising,
      );
      expect(
        validateTable(const [
          TablePoint(1, 1),
          TablePoint(10, 20),
          TablePoint(100, 400),
          TablePoint(200, 1000),
          TablePoint(300, 2000),
          TablePoint(400, 3000),
        ]),
        TableError.count,
      );
      expect(validateTable(table.points), isNull);
    });

    test('models round-trip through JSON', () {
      for (final r in [
        const Reciprocity.none(),
        const Reciprocity.power(1.31),
        table,
      ]) {
        final back = Reciprocity.fromJson(r.toJson());
        expect(back.kind, r.kind);
        expect(back.correct(200).seconds, r.correct(200).seconds);
      }
    });
  });

  group('time display', () {
    test('≥ 60 s as m:ss, under 60 s one decimal', () {
      expect(formatExposure(59.9), '59.9 s');
      expect(formatExposure(60), '1:00');
      expect(formatExposure(220), '3:40');
      expect(formatExposure(4512), '75:12');
      expect(formatRemaining(const Duration(seconds: 61)), '1:01');
      expect(formatRemaining(const Duration(milliseconds: 4210)), '4.3');
      expect(formatRemaining(Duration.zero), '0.0');
    });
  });
}
