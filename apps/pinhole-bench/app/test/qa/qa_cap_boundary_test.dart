// QA attempt 2: the 30-day timing cap (D1/D2 fix) at its boundary, the
// controller-level refusal, and the film editor's new table range message.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/engine/time_format.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import '../support/harness.dart';

Frame frame(String id, double s) =>
    Frame(id: id, cameraName: 'Box 40', filmName: '', seconds: s);

Future<void> toCountdown(WidgetTester tester) async {
  await tester.tap(find.text('Box 40'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open-countdown')));
  await tester.pumpAndSettle();
  expect(find.byType(CountdownScreen), findsOneWidget);
}

void main() {
  setUp(clearAssets);

  test('cap boundary: exactly 30 days is timeable, one second more is not', () {
    expect(isTimeable(maxExposureSeconds), isTrue);
    expect(isTimeable(maxExposureSeconds + 1), isFalse);
    expect(isTimeable(double.nan), isFalse);
    expect(isTimeable(0), isFalse);
    expect(formatExposure(maxExposureSeconds), '43200:00');
    expect(formatExposure(double.nan), '–');
    expect(formatExposure(double.infinity), '–');
  });

  testWidgets('a 30-day frame starts, keeps the screen on and shows the '
      'remainder; a frame one second longer is refused by UI and controller', (
    tester,
  ) async {
    resetData(
      cameras: [camera40()],
      frames: [
        frame('ok', maxExposureSeconds),
        frame('no', maxExposureSeconds + 1),
      ],
    );
    await boot(tester, await readyServices());
    await toCountdown(tester);
    final noBtn = tester.widget<FilledButton>(
      find.byKey(const Key('start-no')),
    );
    expect(noBtn.onPressed, isNull);
    final controller = tester
        .widget<CountdownScreen>(find.byType(CountdownScreen))
        .scope
        .countdown;
    await controller.start('no');
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.isRunning, isFalse);
    expect(screen.isOn, isFalse);

    await tester.tap(find.byKey(const Key('start-ok')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.isRunning, isTrue);
    expect(screen.isOn, isTrue);
    expect(textOf(tester, 'big-digits'), '43200:00');
    clock.advance(const Duration(days: 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(textOf(tester, 'big-digits'), '41760:00');
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('stop-ok')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(screen.isOn, isFalse);
  });

  testWidgets('film editor: a table value over 10⁶ s shows the range message '
      'and cannot be saved; 10⁶ s itself can', (tester) async {
    resetData(cameras: [camera40()]);
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.filmsTitle));
    await tester.pumpAndSettle();
    await tapKey(tester, 'add-film');
    await enter(tester, 'film-name', 'Range');
    await enter(tester, 'film-iso', '100');
    await tapFinder(tester, find.text(Strings.model(ReciprocityKind.table)));
    bool canSave() =>
        tester.widget<FilledButton>(find.byKey(const Key('save-film'))).enabled;
    await enter(tester, 'metered-0', '1');
    await enter(tester, 'corrected-0', '1');
    await enter(tester, 'metered-1', '10');
    await enter(tester, 'corrected-1', '20');
    await enter(tester, 'metered-2', '100');
    await enter(tester, 'corrected-2', '2000000');
    expect(canSave(), isFalse);
    expect(
      await readText(tester, 'table-error'),
      Strings.tableError(TableError.outOfRange),
    );
    await enter(tester, 'corrected-2', '1000000');
    expect(canSave(), isTrue);
    await tapKey(tester, 'save-film');
    expect(find.text('Range'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
