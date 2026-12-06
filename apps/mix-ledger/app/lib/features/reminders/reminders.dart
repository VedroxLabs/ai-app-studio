import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../engine/batch.dart';
import '../storage/app_settings.dart';

/// Platform side of the dump reminder: one local, inexact notification.
/// Not wired in production until compliance pre-approves the notification
/// permissions (see [AppConfig.dumpRemindersEnabled]).
abstract class ReminderScheduler {
  /// Asks the OS for permission to post notifications. True if granted.
  Future<bool> requestPermission();

  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);
}

/// The reminder rules: ask for notifications once, schedule at
/// mixed date + shelf life at 09:00, cancel on dump or delete.
class Reminders {
  Reminders(this.scheduler, this.settings, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ReminderScheduler scheduler;
  final AppSettings settings;
  final DateTime Function() _clock;

  /// Called when the user turns the switch on. Asks for permission the first
  /// time only. Returns whether the switch may stay on.
  Future<bool> enable() async {
    if (settings.notificationsAsked) return true;
    await settings.markNotificationsAsked();
    return scheduler.requestPermission();
  }

  /// Brings the OS in line with [batch]: scheduled if the reminder is on,
  /// the batch is not dumped and the date is still ahead; cancelled
  /// otherwise.
  Future<void> sync(Batch batch) async {
    final at = batch.shelfEnd(AppConfig.reminderHour);
    if (!batch.reminder || batch.isDumped || at == null) {
      await scheduler.cancel(batch.id);
      return;
    }
    if (!at.isAfter(_clock())) {
      await scheduler.cancel(batch.id);
      return;
    }
    await scheduler.schedule(
      id: batch.id,
      at: at,
      title: AppConfig.appName,
      body: Strings.reminderBody(batch.label),
    );
  }

  Future<void> cancel(Batch batch) => scheduler.cancel(batch.id);
}
