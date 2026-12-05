import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Wall clock. Tests pass a fake.
typedef Clock = DateTime Function();

/// Vibration cue for the countdown.
abstract class Haptics {
  Future<void> cue();
}

/// A 400 ms vibration through MainActivity (Vibrator service, VIBRATE
/// permission approved 2026-12-05, matrix row 13). Falls back to the
/// system haptic call off Android.
class SystemHaptics implements Haptics {
  const SystemHaptics();

  @override
  Future<void> cue() async {
    try {
      await PlatformScreenAwake.channel.invokeMethod<void>('vibrate', 400);
    } on MissingPluginException {
      await HapticFeedback.vibrate();
    } on PlatformException {
      await HapticFeedback.vibrate();
    }
  }
}

/// Keeps the screen on with the window flag (FLAG_KEEP_SCREEN_ON), not a
/// wake lock, so no permission is needed. See MainActivity.kt.
abstract class ScreenAwake {
  Future<void> keepOn(bool on);
}

class PlatformScreenAwake implements ScreenAwake {
  const PlatformScreenAwake();

  static const MethodChannel channel = MethodChannel('needle_hour/screen');

  @override
  Future<void> keepOn(bool on) async {
    try {
      await channel.invokeMethod<void>('keepOn', on);
    } on MissingPluginException {
      // Not on Android (tests, desktop).
    } on PlatformException catch (e) {
      debugPrint('keepOn failed: $e');
    }
  }
}

/// Local reminders for solargraphy cards (one notification at 09:00 on the
/// planned end date).
abstract class ReminderScheduler {
  /// False when the build has no notification support. The reminder switch
  /// is hidden then.
  bool get isAvailable;

  /// Asks for notification permission (Android 13+) when the user first
  /// turns a reminder on. True when notifications may be shown.
  Future<bool> requestPermission();

  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);
}

/// No notification support (tests, non-Android). The reminder switch is
/// hidden and nothing is scheduled.
class UnavailableReminderScheduler implements ReminderScheduler {
  const UnavailableReminderScheduler();

  @override
  bool get isAvailable => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}

/// 09:00 local time on [day].
DateTime reminderTime(DateTime day) =>
    DateTime(day.year, day.month, day.day, 9);

/// Stable notification id for a card id.
/// FNV-1a over the code units, kept to 31 bits.
int reminderId(String cardId) {
  var h = 0x811c9dc5;
  for (final c in cardId.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}
