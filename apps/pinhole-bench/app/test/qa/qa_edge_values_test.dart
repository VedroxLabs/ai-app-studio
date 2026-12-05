// QA: the longest accepted f-number with the strongest power law computes
// and starts without an exception, and the time display switches format
// exactly at 60 s. (Defects D1/D2 are reproduced in gates/qa.md.)
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/engine/time_format.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import '../support/harness.dart';

/// The longest f-number the Designer accepts: f = 500 mm, measured Ø 0.05 mm.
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

Future<void> openExposure(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
  expect(find.byType(ExposureScreen), findsOneWidget);
}

Future<void> pickFilm(WidgetTester tester, String name) async {
  await tapKey(tester, 'film');
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(clearAssets);

  testWidgets('longest f-number, f/16 at 60 s, power p = 2.0: result shows, '
      'frame can be added and started without an exception', (tester) async {
    resetData(
      cameras: [extremeCamera],
      films: [film(name: 'Slow', r: const Reciprocity.power(2))],
    );
    await boot(tester, await readyServices());
    await openExposure(tester, 'Extreme');
    await pickFilm(tester, 'Slow');
    await choose(tester, 'meter-aperture', 'f/16');
    await enter(tester, 'meter-time', '60'); // t_p ≈ 2.3e7 s, t_c ≈ 5.5e14 s
    expect(tester.takeException(), isNull);
    expect(await readText(tester, 'corrected-time'), isNot('–'));
    await tapKey(tester, 'add-to-countdown');
    await tapKey(tester, 'go-countdown');
    expect(find.byType(CountdownScreen), findsOneWidget);
    final start = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('start-'),
    );
    await tester.tap(start.first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    // ignore: avoid_print
    print(
      'QA-PROBE digits=${textOf(tester, 'big-digits')} sub=${textOf(tester, 'big-sub')} cues=${haptics.cues.length}',
    );
  });

  test('display switches to m:ss exactly at 60 s', () {
    expect(formatExposure(59.9), '59.9 s');
    expect(formatExposure(60), '1:00');
    expect(formatExposure(986.3), '16:26');
    expect(formatExposure(4512), '75:12');
    expect(formatRemaining(const Duration(seconds: 60)), '1:00');
    expect(formatRemaining(const Duration(milliseconds: 59000)), '59.0');
    expect(formatRemaining(const Duration(milliseconds: 60001)), '1:01');
  });
}
