// QA: solargraphy reminder edge cases — moving the end date moves the one
// reminder, an end date of today after 09:00 cannot be reminded, and a
// restart does not duplicate or drop the schedule.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/platform/device.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import '../support/harness.dart';

Future<void> openSolar(WidgetTester tester) async {
  await tester.tap(find.byTooltip(Strings.solarTitle));
  await tester.pumpAndSettle();
}

Future<void> pickEndDay(WidgetTester tester, int day) async {
  await tapKey(tester, 'end-date');
  await tester.tap(find.text('$day'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    resetData(cameras: [camera40()]);
    clearAssets();
  });

  testWidgets('moving the end date moves the single reminder', (tester) async {
    await boot(tester, await readyServices()); // 5 Dec 2026 10:00
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 7');
    await pickEndDay(tester, 20);
    await tapKey(tester, 'reminder');
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled.values.toList(), [DateTime(2026, 12, 20, 9)]);
    await tester.tap(find.text('Can 7'));
    await tester.pumpAndSettle();
    await pickEndDay(tester, 27);
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled.values.toList(), [DateTime(2026, 12, 27, 9)]);
    expect(reminderTime(DateTime(2026, 12, 27)), DateTime(2026, 12, 27, 9));
  });

  testWidgets('end date today after 09:00: switch blocked, nothing scheduled', (
    tester,
  ) async {
    await boot(tester, await readyServices()); // 10:00
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 8');
    await pickEndDay(tester, 5);
    expect(find.text(Strings.reminderPast), findsOneWidget);
    final sw = tester.widget<SwitchListTile>(find.byKey(const Key('reminder')));
    expect(sw.onChanged, isNull);
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled, isEmpty);
  });

  testWidgets('a reminder card survives restart without a second schedule', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 9');
    await pickEndDay(tester, 24);
    await tapKey(tester, 'reminder');
    await tapKey(tester, 'save-card');
    final before = List.of(reminders.log);
    await restart(tester);
    expect(reminders.log, before, reason: 'no scheduling on cold start');
    await openSolar(tester);
    expect(find.text('Can 9'), findsOneWidget);
    expect(find.textContaining(Strings.reminderOn), findsOneWidget);
    expect(
      SolarCard.fromJson(
        SolarCard(
          id: 'x',
          label: 'l',
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 24),
          reminder: true,
        ).toJson(),
      ).reminder,
      isTrue,
    );
  });
}
