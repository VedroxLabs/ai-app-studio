import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import 'services.dart';

/// `record` plugin: AAC-LC, mono, 64 kbps, file output only.
class RecordVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  final StreamController<void> _interruptions = StreamController.broadcast();
  StreamSubscription<RecordState>? _sub;
  bool _active = false;

  @override
  Stream<void> get interruptions => _interruptions.stream;

  @override
  Future<void> start(String path) async {
    _sub ??= _recorder.onStateChanged().listen((state) {
      // We never pause ourselves: a pause comes from audio-focus loss.
      if (_active && state == RecordState.pause) _interruptions.add(null);
    });
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: AppConfig.bitRate,
        sampleRate: AppConfig.sampleRate,
        numChannels: 1,
        // Pause on focus loss (calls); the screen then stops and saves.
        audioInterruption: AudioInterruptionMode.pause,
        androidConfig: AndroidRecordConfig(manageBluetooth: false),
      ),
      path: path,
    );
    _active = true;
  }

  @override
  Future<String?> stop() async {
    _active = false;
    return _recorder.stop();
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _recorder.dispose();
  }
}

class AudioStoryPlayer implements StoryPlayer {
  AudioStoryPlayer() {
    _player.onPlayerComplete.listen((_) => _playing.value = null);
  }

  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<String?> _playing = ValueNotifier(null);

  @override
  ValueListenable<String?> get playing => _playing;

  @override
  Future<void> play(String path) async {
    await _player.stop();
    _playing.value = path;
    await _player.play(DeviceFileSource(path));
  }

  @override
  Future<void> stop() async {
    _playing.value = null;
    await _player.stop();
  }
}

class TtsQuestionSpeaker implements QuestionSpeaker {
  final FlutterTts _tts = FlutterTts();

  @override
  Future<void> speak(String text, AppLang lang) async {
    await _tts.stop();
    await _tts.setLanguage(lang.ttsCode);
    await _tts.setSpeechRate(0.42);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}

/// Runtime permissions through `MainActivity.kt` (no plugin).
class _PermissionChannel {
  static const channel = MethodChannel('baithak_voice/permissions');

  static MicStatus map(String? s) => switch (s) {
    'granted' => MicStatus.granted,
    'permanentlyDenied' => MicStatus.permanentlyDenied,
    _ => MicStatus.denied,
  };

  static Future<MicStatus> call(String method, String name) async =>
      map(await channel.invokeMethod<String>(method, {'name': name}));
}

class ChannelMicPermission implements MicPermission {
  @override
  Future<MicStatus> status() => _PermissionChannel.call('status', 'microphone');

  @override
  Future<MicStatus> request() =>
      _PermissionChannel.call('request', 'microphone');

  @override
  Future<void> openSettings() =>
      _PermissionChannel.channel.invokeMethod<void>('openSettings');
}

class ChannelNotificationPermission implements NotificationPermission {
  @override
  Future<bool> request() async =>
      await _PermissionChannel.call('request', 'notification') ==
      MicStatus.granted;
}

/// Talks to `MainActivity.kt` (AlarmManager, inexact, no exact alarms).
class ChannelReminderScheduler implements ReminderScheduler {
  static const _channel = MethodChannel('baithak_voice/reminder');

  @override
  Future<void> schedule({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) => _channel.invokeMethod<void>('schedule', {
    'hour': hour,
    'minute': minute,
    'title': title,
    'body': body,
  });

  @override
  Future<void> cancel() => _channel.invokeMethod<void>('cancel');
}

class SharePlusSharer implements Sharer {
  @override
  Future<void> share(List<ShareFile> files, {String? text}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [for (final f in files) XFile(f.path, mimeType: f.mimeType)],
        text: text,
      ),
    );
  }
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> enable() => WakelockPlus.enable();

  @override
  Future<void> disable() => WakelockPlus.disable();
}
