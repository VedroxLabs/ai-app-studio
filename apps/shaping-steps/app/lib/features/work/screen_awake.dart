import 'package:flutter/services.dart';

/// Keeps the screen on while Work mode is open.
///
/// Uses a one-method channel handled in `MainActivity.kt`, which sets the
/// window's FLAG_KEEP_SCREEN_ON. That needs no Android permission and no
/// extra package. Failures (tests, other platforms) are ignored.
class ScreenAwake {
  static const _channel = MethodChannel('shaping_steps/screen');

  static Future<void> set(bool on) async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', on);
    } on MissingPluginException {
      // Not available on this platform.
    } on PlatformException {
      // Never let this crash Work mode.
    }
  }
}
