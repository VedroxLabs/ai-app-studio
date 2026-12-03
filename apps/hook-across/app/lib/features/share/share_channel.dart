import 'dart:async';

import 'package:flutter/services.dart';

/// Text in (Android share intent) and out (share sheet), over one method
/// channel handled in `MainActivity.kt`.
///
/// Intake is an `ACTION_SEND` `text/plain` intent filter, and export is an
/// `ACTION_SEND` chooser. Neither needs an Android permission or a plugin.
abstract class ShareChannel {
  /// Text shared into the app and not yet shown, consumed once.
  Future<String?> takePendingText();

  /// Fires when new shared text is waiting (app already running).
  Stream<void> get pendingTextReady;

  /// Opens the system share sheet with [text]. Returns false if it could
  /// not be opened.
  Future<bool> shareText(String text);
}

class PlatformShareChannel implements ShareChannel {
  PlatformShareChannel() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'sharedTextReady') _ready.add(null);
      return null;
    });
  }

  static const _channel = MethodChannel('hook_across/share');
  final _ready = StreamController<void>.broadcast();

  @override
  Stream<void> get pendingTextReady => _ready.stream;

  @override
  Future<String?> takePendingText() async {
    try {
      return await _channel.invokeMethod<String>('takePendingText');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> shareText(String text) async {
    try {
      return await _channel.invokeMethod<bool>('shareText', text) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
