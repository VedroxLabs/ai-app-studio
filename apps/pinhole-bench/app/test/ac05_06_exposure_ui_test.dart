// AC 4–6 on screen: meter transfer, reciprocity and the extrapolated badge.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import 'support/harness.dart';

const table = Reciprocity.table([
  TablePoint(1, 1),
  TablePoint(10, 20),
  TablePoint(100, 400),
]);

Future<void> openExposure(WidgetTester tester, String cameraName) async {
  await tester.tap(find.text(cameraName));
  await tester.pumpAndSettle();
  expect(find.byType(ExposureScreen), findsOneWidget);
}

void main() {
  setUp(() {
    resetData(
      cameras: [camera40()],
      films: [
        film(id: 'p', name: 'Power film', r: const Reciprocity.power(1.5)),
        film(id: 't', name: 'Table film', r: table),
      ],
    );
    clearAssets();
  });

  testWidgets('AC 5: f/160, meter f/16 at 1/25 s → 4.0 s; 1/250 → 0.4 s', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await openExposure(tester, 'Box 40');
    expect(textOf(tester, 'camera-summary'), 'Box 40 · f/160');
    await enter(tester, 'meter-time', '1/25');
    expect(textOf(tester, 'pinhole-time'), '4.0 s');
    expect(textOf(tester, 'corrected-time'), '4.0 s');
    await enter(tester, 'meter-time', '1/250');
    expect(textOf(tester, 'pinhole-time'), '0.4 s');
    expect(textOf(tester, 'corrected-time'), '0.4 s');
    await choose(tester, 'film', 'Table film');
    expect(textOf(tester, 'corrected-time'), '0.4 s', reason: 'no correction');
  });

  testWidgets('AC 6: power 1.5 → 8.0 s; table → 6.1 s; f/16 at 2 s → '
      '16:26 extrapolated', (tester) async {
    await boot(tester, await readyServices());
    await openExposure(tester, 'Box 40');
    await enter(tester, 'meter-time', '1/25');
    await choose(tester, 'film', 'Power film');
    expect(textOf(tester, 'corrected-time'), '8.0 s');
    await choose(tester, 'film', 'Table film');
    expect(textOf(tester, 'corrected-time'), '6.1 s');
    expect(find.byKey(const Key('extrapolated')), findsNothing);
    await enter(tester, 'meter-time', '2');
    expect(textOf(tester, 'pinhole-time'), '3:20');
    expect(textOf(tester, 'corrected-time'), '16:26');
    expect(find.byKey(const Key('extrapolated')), findsOneWidget);
    expect(find.text(Strings.extrapolated), findsOneWidget);
  });

  testWidgets('AC 4: exposure uses the measured f/125, not the optimal '
      'f/159', (tester) async {
    resetData(
      cameras: [
        const Camera(
          id: 'm',
          name: 'Measured 50',
          focalMm: 50,
          formatId: '135',
          widthMm: 36,
          heightMm: 24,
          constantKind: ConstantKind.rayleigh,
          constant: 1.9,
          mode: HoleMode.measured,
          measuredMm: 0.40,
        ),
      ],
    );
    await boot(tester, await readyServices());
    await openExposure(tester, 'Measured 50');
    expect(textOf(tester, 'camera-summary'), 'Measured 50 · f/125');
    await choose(tester, 'meter-aperture', 'f/16');
    await enter(tester, 'meter-time', '1/25');
    // (125/16)² × 0.04 = 2.44 s; with 159 it would be 3.95 s.
    expect(textOf(tester, 'pinhole-time'), '2.4 s');
  });

  testWidgets('meter time from the ⅓-stop list and inline range error', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await openExposure(tester, 'Box 40');
    await tapKey(tester, 'pick-time');
    await tester.scrollUntilVisible(
      find.text('1/25 s'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('1/25 s'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1/25 s'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'pinhole-time'), '4.0 s');
    await enter(tester, 'meter-time', '90');
    expect(find.text(Strings.meterTimeRange), findsOneWidget);
    expect(textOf(tester, 'pinhole-time'), '–');
  });

  testWidgets('"No meter? pick light" is a plain text list that fills in '
      'f/16 at 1/ISO', (tester) async {
    await boot(tester, await readyServices());
    await openExposure(tester, 'Box 40');
    await tapKey(tester, 'no-meter');
    for (final id in [
      'snow',
      'sun',
      'slightOvercast',
      'overcast',
      'heavyOvercast',
      'shade',
    ]) {
      expect(find.byKey(Key('light-$id')), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byKey(const Key('no-meter')),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    await tapKey(tester, 'light-sun');
    await reveal(tester, find.byKey(const Key('meter-time')));
    final field = tester.widget<TextField>(find.byKey(const Key('meter-time')));
    expect(field.controller!.text, '1/100');
    // (160/16)² / 100 = 1.0 s
    expect(await readText(tester, 'pinhole-time'), '1.0 s');
  });

  testWidgets('add to countdown; queue limit 36 is enforced inline', (
    tester,
  ) async {
    resetData(
      cameras: [camera40()],
      frames: [
        for (var i = 0; i < maxFrames - 1; i++)
          Frame(id: 'f$i', cameraName: 'Box 40', filmName: '', seconds: 4),
      ],
    );
    await boot(tester, await readyServices());
    await openExposure(tester, 'Box 40');
    await enter(tester, 'meter-time', '1/25');
    await tapKey(tester, 'add-to-countdown');
    expect(textOf(tester, 'exposure-message'), Strings.added);
    await tapKey(tester, 'add-to-countdown');
    expect(textOf(tester, 'exposure-message'), Strings.queueFull);
  });
}
