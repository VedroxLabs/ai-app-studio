// AC 9: solargraphy cards, the 09:00 reminder, the sun line, no eclipse.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/platform/device.dart';
import 'package:pinhole_bench/features/solargraphy/solargraphy_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import 'support/harness.dart';

Future<void> openSolar(WidgetTester tester) async {
  await tester.tap(find.byTooltip(Strings.solarTitle));
  await tester.pumpAndSettle();
  expect(find.byType(SolargraphyScreen), findsOneWidget);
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

  testWidgets('reminder on schedules one notification at 09:00 on the end '
      'date; off cancels it', (tester) async {
    await boot(tester, await readyServices()); // clock: 5 Dec 2026 10:00
    await openSolar(tester);
    expect(find.text(Strings.sunLine), findsOneWidget);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 3');
    await enter(tester, 'card-place', 'north fence');
    await pickEndDay(tester, 20);
    await tapKey(tester, 'reminder');
    await tapKey(tester, 'save-card');
    expect(find.text('Can 3'), findsOneWidget);
    expect(reminders.scheduled, hasLength(1));
    expect(reminders.scheduled.values.single, DateTime(2026, 12, 20, 9));

    // Turn it off.
    await tester.tap(find.text('Can 3'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'reminder');
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled, isEmpty);
  });

  testWidgets('turning a reminder on asks for notification permission; a '
      'refusal keeps it off', (tester) async {
    await boot(tester, await readyServices());
    reminders.grant = false;
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 6');
    await pickEndDay(tester, 22);
    expect(reminders.permissionRequests, 0, reason: 'not before the toggle');
    await tapKey(tester, 'reminder');
    expect(reminders.permissionRequests, 1);
    expect(
      tester.widget<SwitchListTile>(find.byKey(const Key('reminder'))).value,
      isFalse,
    );
    expect(find.text(Strings.reminderDenied), findsOneWidget);
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled, isEmpty);
  });

  testWidgets('deleting a card cancels its reminder', (tester) async {
    await boot(tester, await readyServices());
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 4');
    await pickEndDay(tester, 21);
    await tapKey(tester, 'reminder');
    await tapKey(tester, 'save-card');
    expect(reminders.scheduled, hasLength(1));
    await tester.tap(find.text('Can 4'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'delete-card');
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await tester.pumpAndSettle();
    expect(reminders.scheduled, isEmpty);
    expect(find.text('Can 4'), findsNothing);
  });

  testWidgets('the switch needs an end date', (tester) async {
    await boot(tester, await readyServices());
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    expect(find.text(Strings.reminderNeedsEnd), findsOneWidget);
    final sw = tester.widget<SwitchListTile>(find.byKey(const Key('reminder')));
    expect(sw.onChanged, isNull);
  });

  testWidgets('without notification support the switch is hidden', (
    tester,
  ) async {
    await boot(
      tester,
      await readyServices(),
      reminderScheduler: const UnavailableReminderScheduler(),
    );
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    expect(find.byKey(const Key('reminder')), findsNothing);
  });

  testWidgets('cards persist and the place is typed text', (tester) async {
    await boot(tester, await readyServices());
    await openSolar(tester);
    await tapKey(tester, 'add-card');
    await enter(tester, 'card-label', 'Can 5');
    await enter(tester, 'card-place', 'garden');
    await enter(tester, 'card-note', 'beer can, paper');
    await tapKey(tester, 'save-card');
    await restart(tester);
    await openSolar(tester);
    expect(find.text('Can 5'), findsOneWidget);
    expect(find.textContaining('garden'), findsOneWidget);
    expect(find.textContaining('beer can, paper'), findsOneWidget);
  });

  test('reminder ids are stable per card', () {
    expect(reminderId('abc'), reminderId('abc'));
    expect(reminderId('abc'), isNot(reminderId('abd')));
    expect(reminderTime(DateTime(2026, 12, 20, 18)), DateTime(2026, 12, 20, 9));
  });

  test('no eclipse wording anywhere in the app', () {
    for (final f in [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('assets').listSync(recursive: true),
    ].whereType<File>()) {
      if (f.path.endsWith('.png')) continue;
      expect(
        f.readAsStringSync().toLowerCase(),
        isNot(contains('eclipse')),
        reason: f.path,
      );
    }
    expect(Strings.sunLine, 'Never look at the sun through any device.');
  });

  test('solar card limit is 50', () => expect(maxSolarCards, 50));
}
