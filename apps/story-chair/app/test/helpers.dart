import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:baithak_voice/app/strings.dart';
import 'package:baithak_voice/app/studio_app.dart';
import 'package:baithak_voice/features/core/app_controller.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/questions/question.dart';
import 'package:baithak_voice/features/stories/send.dart';
import 'package:baithak_voice/features/stories/story_store.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

QuestionBank? _bank;

/// The real bundled decks, read from disk (tests run in the app folder).
QuestionBank loadBank() => _bank ??= QuestionBank.parse(
  en: File('assets/questions/en.json').readAsStringSync(),
  hi: File('assets/questions/hi.json').readAsStringSync(),
);

class FakeRecorder implements VoiceRecorder {
  final StreamController<void> _interruptions = StreamController.broadcast();
  final List<String> started = [];
  int stops = 0;
  bool isOpen = false;
  bool failStart = false;
  String? _path;

  @override
  Stream<void> get interruptions => _interruptions.stream;

  /// Simulates audio-focus loss (an incoming call).
  void interrupt() => _interruptions.add(null);

  @override
  Future<void> start(String path) async {
    if (failStart) throw Exception('no mic');
    started.add(path);
    _path = path;
    isOpen = true;
    File(path).writeAsBytesSync([0, 0, 0, 24, 102, 116, 121, 112]);
  }

  @override
  Future<String?> stop() async {
    stops++;
    isOpen = false;
    return _path;
  }

  @override
  Future<void> dispose() async {}
}

class FakePlayer implements StoryPlayer {
  final ValueNotifier<String?> _playing = ValueNotifier(null);
  final List<String> played = [];

  @override
  ValueListenable<String?> get playing => _playing;

  @override
  Future<void> play(String path) async {
    played.add(path);
    _playing.value = path;
  }

  @override
  Future<void> stop() async => _playing.value = null;
}

class FakeSpeaker implements QuestionSpeaker {
  final List<(String, AppLang)> spoken = [];

  @override
  Future<void> speak(String text, AppLang lang) async =>
      spoken.add((text, lang));

  @override
  Future<void> stop() async {}
}

class FakeMic implements MicPermission {
  FakeMic({
    this.current = MicStatus.denied,
    this.onRequest = MicStatus.granted,
  });

  MicStatus current;
  MicStatus onRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<MicStatus> status() async => current;

  @override
  Future<MicStatus> request() async {
    requests++;
    current = onRequest;
    return current;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class FakeNotifications implements NotificationPermission {
  FakeNotifications({this.allow = true});

  bool allow;
  int requests = 0;

  @override
  Future<bool> request() async {
    requests++;
    return allow;
  }
}

class FakeReminders implements ReminderScheduler {
  final List<Map<String, Object>> scheduled = [];
  int cancels = 0;

  @override
  Future<void> schedule({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async => scheduled.add({
    'hour': hour,
    'minute': minute,
    'title': title,
    'body': body,
  });

  @override
  Future<void> cancel() async => cancels++;
}

class FakeSharer implements Sharer {
  final List<List<ShareFile>> shares = [];

  /// Whether each shared file existed at the moment of sharing.
  final List<bool> existedAtShare = [];

  @override
  Future<void> share(List<ShareFile> files, {String? text}) async {
    shares.add(files);
    existedAtShare.add(files.every((f) => File(f.path).existsSync()));
  }
}

class FakeCards implements CardRenderer {
  int renders = 0;

  @override
  Future<Uint8List> render(CardData data) async {
    renders++;
    return Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
  }
}

class FakeAwake implements ScreenAwake {
  bool on = false;

  @override
  Future<void> enable() async => on = true;

  @override
  Future<void> disable() async => on = false;
}

/// Everything a widget test needs, with fakes in place of plugins.
class Harness {
  Harness({
    MicStatus mic = MicStatus.denied,
    MicStatus onRequest = MicStatus.granted,
    bool firstSession = false,
    this.now,
  }) : root = Directory.systemTemp.createTempSync('bv_test'),
       mic = FakeMic(current: mic, onRequest: onRequest),
       services = fakeStudioServices(firstSession: firstSession);

  final Directory root;
  final FakeRecorder recorder = FakeRecorder();
  final FakePlayer player = FakePlayer();
  final FakeSpeaker speaker = FakeSpeaker();
  final FakeMic mic;
  final FakeNotifications notifications = FakeNotifications();
  final FakeReminders reminders = FakeReminders();
  final FakeSharer sharer = FakeSharer();
  final FakeCards cards = FakeCards();
  final FakeAwake awake = FakeAwake();
  final StudioServices services;
  DateTime? now;
  bool haptics = false;

  late final StoryStore stories = StoryStore(Directory('${root.path}/support'));
  late final Directory cacheDir = Directory('${root.path}/cache')
    ..createSync(recursive: true);
  late AppController controller;

  FakeAdsService get ads => services.ads as FakeAdsService;

  late final AppDeps deps = AppDeps(
    stories: stories,
    recorder: recorder,
    player: player,
    speaker: speaker,
    mic: mic,
    notifications: notifications,
    reminders: reminders,
    sharer: sharer,
    cards: cards,
    screenAwake: awake,
    cacheDir: cacheDir,
    clock: () => now ?? DateTime(2026, 12, 7, 9),
    haptic: () async => haptics = true,
    // Synchronous in tests: a real isolate never finishes in fake time.
    runZip: (job) async => writeZip(job),
  );

  /// Prefs for a returning user who has finished first run.
  static Map<String, Object> returning({
    String lang = 'en',
    bool micExplained = true,
  }) => {
    'bv.lang': lang,
    'bv.lang_chosen': true,
    'bv.setup_done': true,
    'bv.mic_explained': micExplained,
  };

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    AppLang deviceLang = AppLang.en,
    bool adsReady = true,
  }) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(prefs);
    controller = await AppController.load(
      bank: loadBank(),
      deviceLang: deviceLang,
    );
    if (adsReady) await services.ads.initialize();
    await tester.pumpWidget(
      StudioApp(services: services, controller: controller, deps: deps),
    );
    await tester.pumpAndSettle();
  }

  void dispose() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

const Strings en = Strings(AppLang.en);
const Strings hi = Strings(AppLang.hi);
