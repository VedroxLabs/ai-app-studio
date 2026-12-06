import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_controller.dart';
import '../core/app_scope.dart';

/// Sets a daily reminder [SC-9]: pick a time, read a short explanation, then
/// (only then) the system asks for POST_NOTIFICATIONS. Daily, inexact.
Future<void> chooseReminder(BuildContext context) async {
  final ctrl = AppScope.read(context);
  final deps = AppScope.depsOf(context);
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(
      hour: ctrl.reminderHour,
      minute: ctrl.reminderMinute,
    ),
    initialEntryMode: TimePickerEntryMode.dial,
  );
  if (time == null || !context.mounted) return;
  final s = ctrl.strings;
  if (!ctrl.reminderOn) {
    final go = await confirm(
      context,
      title: s.notifyExplainTitle,
      body: s.notifyExplainBody,
      confirmLabel: s.continueLabel,
      cancelLabel: s.notNow,
    );
    if (!go) return;
  }
  final allowed = await deps.notifications.request();
  if (!allowed) {
    await deps.reminders.cancel();
    await ctrl.setReminder(on: false);
    if (context.mounted) showNotice(context, s.notifyDenied);
    return;
  }
  await deps.reminders.schedule(
    hour: time.hour,
    minute: time.minute,
    title: s.appTitle,
    body: s.notificationBody,
  );
  await ctrl.setReminder(on: true, hour: time.hour, minute: time.minute);
}

/// The off switch [SC-9].
Future<void> turnReminderOff(BuildContext context) async {
  final ctrl = AppScope.read(context);
  await AppScope.depsOf(context).reminders.cancel();
  await ctrl.setReminder(on: false);
}

/// Re-schedules with the current language's text (after a language change).
Future<void> refreshReminderText(BuildContext context) async {
  final ctrl = AppScope.read(context);
  if (!ctrl.reminderOn) return;
  final s = ctrl.strings;
  await AppScope.depsOf(context).reminders.schedule(
    hour: ctrl.reminderHour,
    minute: ctrl.reminderMinute,
    title: s.appTitle,
    body: s.notificationBody,
  );
}

/// Status line plus "Set a reminder time" / "Turn reminder off".
class ReminderControls extends StatelessWidget {
  const ReminderControls({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final on = controller.reminderOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          on
              ? s.reminderAt(
                  s.formatTime(
                    controller.reminderHour,
                    controller.reminderMinute,
                  ),
                )
              : s.reminderOff,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        BigButton(
          label: s.setReminder,
          onPressed: () => chooseReminder(context),
        ),
        if (on) ...[
          const SizedBox(height: 12),
          BigButton(
            label: s.turnReminderOff,
            onPressed: () => turnReminderOff(context),
          ),
        ],
      ],
    );
  }
}
