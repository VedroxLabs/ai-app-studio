import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/strings.dart';

/// Daily register reminder (compliance GR-9): off by default, permission
/// asked only from the Settings toggle, inexact schedule only, generic text
/// with no names or amounts.
abstract class ReminderScheduler {
  /// Asks for POST_NOTIFICATIONS. Only the reminder toggle calls this.
  Future<bool> requestPermission();

  /// Schedules the daily reminder at [hour]:[minute] local time, replacing
  /// any earlier one.
  Future<void> scheduleDaily({required int hour, required int minute});

  Future<void> cancel();
}

/// flutter_local_notifications with `inexactAllowWhileIdle` (no exact-alarm
/// permission). The plugin's boot receiver (RECEIVE_BOOT_COMPLETED) restores
/// it after a reboot.
class LocalReminderScheduler implements ReminderScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  static const int _id = 1;
  static const String _channelId = 'daily_register';

  bool get _available => !kIsWeb && Platform.isAndroid;

  Future<bool> _init() => _ready ??= () async {
    try {
      final ok = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(
            '@mipmap/ic_launcher_foreground',
          ),
        ),
      );
      return ok ?? false;
    } catch (e) {
      debugPrint('Notifications init failed: $e');
      return false;
    }
  }();

  @override
  Future<bool> requestPermission() async {
    if (!_available || !await _init()) return false;
    try {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    } catch (e) {
      debugPrint('Notification permission failed: $e');
      return false;
    }
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    if (!_available || !await _init()) return;
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    try {
      await _plugin.zonedSchedule(
        id: _id,
        // The instant of the next local reminder, in UTC, repeating daily at
        // that time (India has no daylight saving).
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            ReminderText.channel,
            visibility: NotificationVisibility.public,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        title: ReminderText.title,
        body: ReminderText.body,
      );
    } catch (e) {
      debugPrint('Reminder schedule failed: $e');
    }
  }

  @override
  Future<void> cancel() async {
    if (!_available || !await _init()) return;
    try {
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('Reminder cancel failed: $e');
    }
  }
}
