import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'device.dart';

/// Solargraphy reminders with flutter_local_notifications: one inexact
/// notification (no exact-alarm permission) per card, rescheduled after a
/// reboot by the plugin's boot receiver (RECEIVE_BOOT_COMPLETED). Permissions
/// approved 2026-12-05 (studio/decisions/log.md, matrix row 13).
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  static const _channelId = 'solargraphy';
  static const _channelName = 'Solargraphy reminders';

  @override
  bool get isAvailable => !kIsWeb && Platform.isAndroid;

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

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    if (!isAvailable || !await _init()) return false;
    try {
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('Notification permission failed: $e');
      return false;
    }
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    if (!isAvailable || !await _init()) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        // The exact instant of 09:00 local time, expressed in UTC, so no
        // time-zone database lookup of the device zone is needed.
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(_channelId, _channelName),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    } catch (e) {
      debugPrint('Reminder schedule failed: $e');
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (!isAvailable || !await _init()) return;
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('Reminder cancel failed: $e');
    }
  }
}
