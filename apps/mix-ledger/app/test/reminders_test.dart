// AC9: dump reminders (logic with a fake scheduler) and manifest permissions.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/app_config.dart';

import 'support/harness.dart';

Future<void> newBatchWithReminder(
  WidgetTester tester, {
  String label = 'Dev A',
  String shelf = '60',
}) async {
  await tapKey(tester, 'mix-batch');
  await enter(tester, 'field-label', label);
  await enter(tester, 'field-base', '6:30');
  await tapKey(tester, 'rule-fixed');
  await enter(tester, 'field-shelf', shelf);
  await tapKey(tester, 'reminder-toggle');
  await tapKey(tester, 'save-batch');
}

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  testWidgets('turning a reminder on asks once and schedules mixed date + '
      'shelf life at 09:00', (tester) async {
    final scheduler = FakeReminderScheduler();
    await boot(tester, null, scheduler);
    await newBatchWithReminder(tester);
    expect(scheduler.permissionRequests, 1);
    expect(scheduler.scheduled[1]!.at, DateTime(2027, 2, 3, 9));
    expect(scheduler.scheduled[1]!.body, contains('Dev A'));

    await newBatchWithReminder(tester, label: 'Dev B', shelf: '10');
    expect(scheduler.permissionRequests, 1, reason: 'asked once only');
    expect(scheduler.scheduled[2]!.at, DateTime(2026, 12, 15, 9));
  });

  testWidgets('Dump and Delete cancel the reminder', (tester) async {
    final scheduler = FakeReminderScheduler();
    await boot(tester, null, scheduler);
    await newBatchWithReminder(tester);
    await newBatchWithReminder(tester, label: 'Dev B');
    expect(scheduler.scheduled.keys, {1, 2});

    await openBatch(tester, 1);
    await tapKey(tester, 'mark-dumped');
    await tapKey(tester, 'confirm-ok');
    expect(scheduler.scheduled.keys, {2});
    await back(tester);

    await openBatch(tester, 2);
    await tester.tap(find.byKey(const Key('delete-batch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-ok')));
    await tester.pumpAndSettle();
    expect(scheduler.scheduled, isEmpty);
    expect(scheduler.cancelled, containsAll([1, 2]));
  });

  testWidgets('permission denied: the switch stays off, nothing scheduled', (
    tester,
  ) async {
    final scheduler = FakeReminderScheduler(grant: false);
    await boot(tester, null, scheduler);
    await newBatchWithReminder(tester);
    expect(scheduler.scheduled, isEmpty);
  });

  testWidgets('the switch needs a shelf life', (tester) async {
    await boot(tester, null, FakeReminderScheduler());
    await tapKey(tester, 'mix-batch');
    final toggle = find.byKey(const Key('reminder-toggle'));
    await reveal(tester, toggle);
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNull);
  });

  testWidgets('without a scheduler (production today) there is no switch', (
    tester,
  ) async {
    expect(AppConfig.dumpRemindersEnabled, isFalse);
    await boot(tester);
    await tapKey(tester, 'mix-batch');
    await enter(tester, 'field-shelf', '60');
    expect(find.byKey(const Key('reminder-toggle')), findsNothing);
  });

  group('manifest', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final declared = RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(manifest)
        .map((m) => m.group(1))
        .toSet();

    test('the app declares only permissions the spec allows', () {
      expect(
        declared.difference({
          'android.permission.POST_NOTIFICATIONS',
          'android.permission.RECEIVE_BOOT_COMPLETED',
        }),
        isEmpty,
      );
    });

    test('no exact-alarm, camera, mic, location or storage permission', () {
      for (final p in [
        'SCHEDULE_EXACT_ALARM',
        'USE_EXACT_ALARM',
        'CAMERA',
        'RECORD_AUDIO',
        'ACCESS_FINE_LOCATION',
        'ACCESS_COARSE_LOCATION',
        'READ_EXTERNAL_STORAGE',
        'WRITE_EXTERNAL_STORAGE',
        'MANAGE_EXTERNAL_STORAGE',
        'READ_MEDIA_IMAGES',
      ]) {
        expect(manifest, isNot(contains(p)));
      }
    });

    test('reminders are off until the manifest has their permissions', () {
      // Guard: the feature flag and the manifest change together.
      expect(
        AppConfig.dumpRemindersEnabled,
        declared.contains('android.permission.POST_NOTIFICATIONS'),
      );
    });
  });
}
