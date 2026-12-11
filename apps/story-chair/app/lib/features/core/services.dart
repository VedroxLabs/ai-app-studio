import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../app/strings.dart';
import '../stories/send.dart' show ZipJob, zipInBackground;
import '../stories/story_store.dart';

/// Microphone permission state, as the app needs it.
enum MicStatus { granted, denied, permanentlyDenied }

/// The recorder [SC-3]. Runs only between [start] and [stop], in the
/// foreground. No streaming, no analysis: it writes one .m4a file.
abstract class VoiceRecorder {
  Future<void> start(String path);

  /// Stops and returns the file path (null if nothing was recorded).
  Future<String?> stop();

  /// Fires when the system takes the microphone away (a call, another app
  /// taking audio focus). The recording screen then stops and saves.
  Stream<void> get interruptions;

  Future<void> dispose();
}

/// Plays saved recordings.
abstract class StoryPlayer {
  /// Path of the file playing now, or null.
  ValueListenable<String?> get playing;

  Future<void> play(String path);
  Future<void> stop();
}

/// Reads the question aloud with the device's system TTS engine.
abstract class QuestionSpeaker {
  Future<void> speak(String text, AppLang lang);
  Future<void> stop();
}

abstract class MicPermission {
  Future<MicStatus> status();

  /// Shows the system dialog (Android may skip it after "don't ask again").
  Future<MicStatus> request();
  Future<void> openSettings();
}

abstract class NotificationPermission {
  /// Asks for POST_NOTIFICATIONS (Android 13+). True if allowed.
  Future<bool> request();
}

/// Daily inexact reminder [SC-9]. Implemented natively in `MainActivity.kt`
/// with `AlarmManager.setInexactRepeating`; rescheduled after reboot.
abstract class ReminderScheduler {
  Future<void> schedule({
    required int hour,
    required int minute,
    required String title,
    required String body,
  });
  Future<void> cancel();
}

/// Opens the system share sheet [SC-6]. Only ever called from a user tap.
abstract class Sharer {
  Future<void> share(List<ShareFile> files, {String? text});
}

class ShareFile {
  const ShareFile(this.path, this.mimeType);

  final String path;
  final String mimeType;
}

/// Data printed on the picture card.
class CardData {
  const CardData({
    required this.question,
    required this.otherQuestion,
    required this.date,
    required this.name,
  });

  final String question;
  final String otherQuestion;
  final String date;
  final String name;
}

abstract class CardRenderer {
  Future<Uint8List> render(CardData data);
}

/// Keeps the screen on with the window flag (no WAKE_LOCK) [SC-3].
abstract class ScreenAwake {
  Future<void> enable();
  Future<void> disable();
}

/// Platform services the screens use, injected so tests can fake them.
class AppDeps {
  AppDeps({
    required this.stories,
    required this.recorder,
    required this.player,
    required this.speaker,
    required this.mic,
    required this.notifications,
    required this.reminders,
    required this.sharer,
    required this.cards,
    required this.screenAwake,
    required this.cacheDir,
    DateTime Function()? clock,
    this.haptic,
    Future<String> Function(ZipJob job)? runZip,
  }) : clock = clock ?? DateTime.now,
       runZip = runZip ?? zipInBackground;

  final StoryStore stories;
  final VoiceRecorder recorder;
  final StoryPlayer player;
  final QuestionSpeaker speaker;
  final MicPermission mic;
  final NotificationPermission notifications;
  final ReminderScheduler reminders;
  final Sharer sharer;
  final CardRenderer cards;
  final ScreenAwake screenAwake;

  /// App cache, for the temporary "Send all" zip [SC-5].
  final Directory cacheDir;
  final DateTime Function() clock;

  /// Writes the "Send all" zip; defaults to a background isolate.
  final Future<String> Function(ZipJob job) runZip;

  /// Haptic on save. Null uses the platform default.
  final Future<void> Function()? haptic;
}
