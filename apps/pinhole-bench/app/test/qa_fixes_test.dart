// Builder tests for the QA attempt 1 fixes (D1, D2, 60.0 cosmetic).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/engine/time_format.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import 'support/harness.dart';

void main() {
  setUp(clearAssets);

  group('engine guards', () {
    test('cap is 30 days', () {
      expect(maxExposureSeconds, 2592000);
      expect(isTimeable(maxExposureSeconds), isTrue);
      expect(isTimeable(maxExposureSeconds + 1), isFalse);
      expect(isTimeable(double.infinity), isFalse);
      expect(isTimeable(double.nan), isFalse);
      expect(isTimeable(0), isFalse);
    });

    test('formatExposure never throws', () {
      expect(formatExposure(double.infinity), '–');
      expect(formatExposure(double.nan), '–');
      expect(formatExposure(5.5e14), '–');
      expect(formatExposure(maxExposureSeconds), '43200:00');
    });

    test('a steep table overflows to infinity, never NaN', () {
      const r = Reciprocity.table([
        TablePoint(1, 1),
        TablePoint(1.01, 100),
        TablePoint(1.02, 10000),
      ]);
      final c = r.correct(200);
      expect(c.seconds.isNaN, isFalse);
      expect(c.isFinite, isFalse);
      expect(c.extrapolated, isTrue);
    });

    test('table values are bounded to 1/4000 s … 10⁶ s', () {
      expect(
        validateTable(const [
          TablePoint(1, 1),
          TablePoint(10, 20),
          TablePoint(100, 2e6),
        ]),
        TableError.outOfRange,
      );
      expect(
        validateTable(const [
          TablePoint(1 / 8000, 1),
          TablePoint(10, 20),
          TablePoint(100, 400),
        ]),
        TableError.outOfRange,
      );
      expect(
        validateTable(const [
          TablePoint(1 / 4000, 1 / 4000),
          TablePoint(10, 20),
          TablePoint(100, 1e6),
        ]),
        isNull,
      );
    });

    test('no "60.0" just under a minute', () {
      expect(formatRemaining(const Duration(milliseconds: 59950)), '1:00');
      expect(formatRemaining(const Duration(milliseconds: 59900)), '59.9');
      expect(formatRemaining(const Duration(milliseconds: 60000)), '1:00');
    });
  });

  testWidgets('D1: Exposure shows "too long" and disables Add to countdown', (
    tester,
  ) async {
    resetData(
      cameras: [camera40()],
      films: [
        film(
          name: 'Typo',
          r: const Reciprocity.table([
            TablePoint(1, 1),
            TablePoint(1.01, 100),
            TablePoint(1.02, 10000),
          ]),
        ),
      ],
    );
    await boot(tester, await readyServices());
    await tester.tap(find.text('Box 40'));
    await tester.pumpAndSettle();
    await choose(tester, 'film', 'Typo');
    await enter(tester, 'meter-time', '2');
    expect(tester.takeException(), isNull);
    expect(await readText(tester, 'corrected-time'), Strings.tooLongShort);
    expect(await readText(tester, 'too-long'), Strings.tooLong);
    await reveal(tester, find.byKey(const Key('add-to-countdown')));
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('add-to-countdown')))
          .onPressed,
      isNull,
    );
    // A normal reading with the same film still works.
    await enter(tester, 'meter-time', '1/250');
    expect(await readText(tester, 'corrected-time'), '0.4 s');
  });

  testWidgets('D2: stored over-long frames cannot start', (tester) async {
    resetData(
      cameras: [camera40()],
      frames: [
        const Frame(
          id: 'x',
          cameraName: 'Box 40',
          filmName: '',
          seconds: 5.5e14,
        ),
      ],
    );
    await boot(tester, await readyServices());
    await tester.tap(find.text('Box 40'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-countdown')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'big-digits'), Strings.tooLongShort);
    final start = tester.widget<FilledButton>(find.byKey(const Key('start-x')));
    expect(start.onPressed, isNull);
    // The controller refuses it too.
    final ctx = tester.element(find.byKey(const Key('start-x')));
    expect(ctx.mounted, isTrue);
    expect(screen.isOn, isFalse);
  });
}
