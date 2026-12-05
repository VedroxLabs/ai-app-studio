import '../../app/strings.dart';
import '../platform/device.dart';
import '../storage/models.dart';

/// Applies a card's reminder state: one notification at 09:00 on the
/// planned end date while the switch is on, none otherwise.
Future<void> syncReminder(
  SolarCard card,
  ReminderScheduler scheduler,
  DateTime now,
) async {
  final id = reminderId(card.id);
  final end = card.end;
  if (!scheduler.isAvailable) return;
  await scheduler.cancel(id);
  if (!card.reminder || end == null) return;
  final at = reminderTime(end);
  if (!at.isAfter(now)) return;
  await scheduler.schedule(
    id: id,
    at: at,
    title: Strings.reminderTitle(card.label),
    body: Strings.reminderBody,
  );
}
