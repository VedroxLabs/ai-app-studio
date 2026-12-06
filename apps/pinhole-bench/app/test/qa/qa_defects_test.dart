// QA attempt 1 reproductions for D1 and D2 (gates/qa.md), verbatim.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import '../support/harness.dart';

const Camera extremeCamera = Camera(
  id: 'cx',
  name: 'Extreme',
  focalMm: maxFocalMm,
  formatId: '4x5',
  widthMm: 96,
  heightMm: 120,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.measured,
  measuredMm: minHoleMm,
);

Future<void> pickFilm(WidgetTester tester, String name) async {
  await tapKey(tester, 'film');
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(clearAssets);

  testWidgets('D1: a valid table with close metered points (1, 1.01, 1.02 s) '
      'does not crash Exposure on a 200 s reading', (tester) async {
    const pts = [
      TablePoint(1, 1),
      TablePoint(1.01, 100),
      TablePoint(1.02, 10000),
    ];
    expect(validateTable(pts), isNull, reason: 'the film editor saves it');
    resetData(
      cameras: [camera40()],
      films: [film(name: 'Typo', r: const Reciprocity.table(pts))],
    );
    await boot(tester, await readyServices());
    await tester.tap(find.text('Box 40'));
    await tester.pumpAndSettle();
    expect(find.byType(ExposureScreen), findsOneWidget);
    await pickFilm(tester, 'Typo');
    await enter(tester, 'meter-time', '2'); // f/16 → t_p = 200 s
    expect(tester.takeException(), isNull);
  });

  testWidgets('D2: an over-long corrected time is refused or runs; it never '
      'ends the instant it starts', (tester) async {
    resetData(
      cameras: [extremeCamera],
      films: [film(name: 'Slow', r: const Reciprocity.power(2))],
    );
    await boot(tester, await readyServices());
    await tester.tap(find.text('Extreme'));
    await tester.pumpAndSettle();
    await pickFilm(tester, 'Slow');
    await enter(tester, 'meter-time', '60'); // t_c ≈ 5.5e14 s
    final add = tester.widget<FilledButton>(
      find.byKey(const Key('add-to-countdown')),
    );
    if (add.onPressed == null) return; // refused: fine
    await tapKey(tester, 'add-to-countdown');
    await tapKey(tester, 'go-countdown');
    final start = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('start-'),
    );
    await tester.tap(start.first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(textOf(tester, 'big-sub'), isNot(contains('ago')));
  });
}
