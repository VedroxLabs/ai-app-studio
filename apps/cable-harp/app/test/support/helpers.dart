import 'dart:convert';
import 'dart:io';

import 'package:cable_harp/app/game_context.dart';
import 'package:cable_harp/app/share.dart';
import 'package:cable_harp/app/theme.dart';
import 'package:cable_harp/features/progress/progress_store.dart';
import 'package:cable_harp/features/title/title_screen.dart';
import 'package:cable_harp/game/audio/game_audio.dart';
import 'package:cable_harp/game/content.dart';
import 'package:cable_harp/game/engine/long_span.dart';
import 'package:cable_harp/game/engine/melody.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:cable_harp/game/engine/span.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// The shipped spans, read straight from disk.
final Content diskContent = Content(
  [
    for (var id = 1; id <= Content.spanCount; id++)
      Span.fromJson(
        jsonDecode(File(Content.fileFor(id)).readAsStringSync())
            as Map<String, dynamic>,
      ),
  ],
  LongSpanRules.fromJson(
    jsonDecode(File('assets/levels/long_span.json').readAsStringSync())
        as Map<String, dynamic>,
  ),
);

/// Records every call so tests can check what would have sounded.
class RecordingAudio implements GameAudio {
  final List<(ScaleMode, int, bool)> plucks = [];
  final List<Sfx> sfx = [];
  final List<int> whistles = [];
  final List<String> music = [];
  final List<ScaleMode> prepared = [];

  @override
  Future<void> preload() async {}
  @override
  Future<void> prepareMode(ScaleMode mode) async => prepared.add(mode);
  @override
  void pluck(ScaleMode mode, int degree, {bool chord = false}) =>
      plucks.add((mode, degree, chord));
  @override
  void whistle(int index) => whistles.add(index);
  @override
  void play(Sfx s) => sfx.add(s);
  @override
  void startLoop(ScaleMode mode) => music.add('start ${mode.code}');
  @override
  void stopMusic() => music.add('stop');
  @override
  void pauseMusic() => music.add('pause');
  @override
  void resumeMusic() => music.add('resume');
}

class FakeSharer implements MelodySharer {
  final List<Melody> shared = [];
  @override
  Future<bool> share(Melody m) async {
    shared.add(m);
    return true;
  }
}

StudioServices servicesWith(
  FakeAdsService ads, {
  bool firstSession = false,
  RecordingAnalyticsService? analytics,
}) => StudioServices(
  consent: FakeConsentService(),
  ads: ads,
  analytics: analytics ?? RecordingAnalyticsService(),
  session: FakeSessionTracker(firstSession: firstSession),
  privacyPolicyUrl: 'https://example.com/privacy',
);

void freshPrefs([Map<String, Object> values = const {}]) {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(values);
}

/// Prefs with [stars] on spans 1..[upTo].
Map<String, Object> starsUpTo(int upTo, [int stars = 3]) => {
  'cable_harp.stars':
      '{${[for (var i = 1; i <= upTo; i++) '"$i":$stars'].join(',')}}',
};

Future<GameContext> makeCtx({
  FakeAdsService? ads,
  bool firstSession = false,
  DateTime Function()? clock,
  GameAudio? audio,
  MelodySharer? sharer,
}) async {
  final a = ads ?? FakeAdsService();
  if (!a.isReady) await a.initialize();
  return GameContext(
    services: servicesWith(a, firstSession: firstSession),
    store: await ProgressStore.load(),
    content: diskContent,
    audio: audio,
    sharer: sharer ?? FakeSharer(),
    clock: clock,
  );
}

/// Landscape phone, 2.625 dpr (a common 1080 x 2400 panel).
void landscape(WidgetTester tester, {Size size = const Size(914, 411)}) {
  tester.view.physicalSize = size * 2.625;
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Pumps [d] in 50 ms steps (the Flame loop keeps running, so
/// pumpAndSettle cannot be used while a GameWidget is on screen).
Future<void> pumpFor(WidgetTester tester, Duration d) async {
  var left = d;
  const step = Duration(milliseconds: 50);
  while (left > Duration.zero) {
    final s = left < step ? left : step;
    await tester.pump(s);
    left -= s;
  }
}

Future<void> tapAndWait(
  WidgetTester tester,
  Finder finder, [
  Duration after = const Duration(milliseconds: 500),
]) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await pumpFor(tester, after);
}

Future<void> pumpTitle(WidgetTester tester, GameContext ctx) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: TitleScreen(ctx: ctx),
    ),
  );
  await tester.pump();
}

Future<void> push(WidgetTester tester, Widget screen) async {
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(builder: (_) => screen));
  await pumpFor(tester, const Duration(milliseconds: 600));
}

/// A short melody for card and library tests.
Melody sampleMelody([String name = 'Test tune']) => Melody(
  mode: ScaleMode.pentatonic,
  name: name,
  spanId: 1,
  notes: const [
    NoteEvent(t: 1.0, degree: 4),
    NoteEvent(t: 1.65, degree: 6, clean: true),
    NoteEvent.rest(2.4),
    NoteEvent(t: 3.0, degree: 9),
  ],
);
