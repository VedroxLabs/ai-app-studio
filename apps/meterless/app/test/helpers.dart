import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/home/home_screen.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/game/engine/roll_session.dart';
import 'package:meterless/game/engine/rolls.dart';
import 'package:meterless/app/theme.dart';

import 'package:meterless/app/game_context.dart';
import 'package:meterless/features/progress/progress_store.dart';
import 'package:meterless/game/content.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// The shipped content, read from disk (no asset bundle needed).
Content loadContentFromDisk() => Content.fromJsonStrings(
  scenes: File(Content.scenesPath).readAsStringSync(),
  rolls: File(Content.rollsPath).readAsStringSync(),
  notes: File(Content.notesPath).readAsStringSync(),
);

final Content content = loadContentFromDisk();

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

/// Prefs with stars on rolls 1..[upTo].
Map<String, Object> starsUpTo(int upTo, [int stars = 3]) => {
  'meterless.stars':
      '{${[for (var i = 1; i <= upTo; i++) '"$i":$stars'].join(',')}}',
};

Future<GameContext> makeCtx({
  FakeAdsService? ads,
  bool firstSession = false,
  DateTime Function()? clock,
}) async => GameContext(
  services: servicesWith(ads ?? FakeAdsService(), firstSession: firstSession),
  store: await ProgressStore.load(),
  content: content,
  clock: clock ?? () => DateTime(2026, 12, 5, 9),
);

/// Simulates an app restart: a new SharedPreferences instance over the same
/// stored values.
Future<ProgressStore> reloadStore() async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  return ProgressStore.load();
}

/// Pumps [d] in 100 ms steps (the Flame loop and animations keep running,
/// so pumpAndSettle cannot be used while a GameWidget is on screen).
Future<void> pumpFor(WidgetTester tester, Duration d) async {
  var left = d;
  const step = Duration(milliseconds: 100);
  while (left > Duration.zero) {
    final s = left < step ? left : step;
    await tester.pump(s);
    left -= s;
  }
}

/// Taps [finder] and pumps [after].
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

/// Home with [ctx], ready for pushes.
Future<void> pumpHome(WidgetTester tester, GameContext ctx) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: HomeScreen(ctx: ctx),
    ),
  );
  await tester.pump();
}

Future<void> push(WidgetTester tester, Widget screen) async {
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(builder: (_) => screen));
  await pumpFor(tester, const Duration(milliseconds: 1000));
}

/// A finished session of [roll], every frame shot at [av]/[tv] (or the
/// target itself when [perfect]).
RollSession finishedSession(
  RollSpec roll, {
  int? av,
  int? tv,
  bool perfect = false,
}) {
  final s = RollSession(roll, content.framesFor(roll));
  while (!s.done) {
    if (perfect) {
      final target = s.current.targetThirds(s.film);
      // Find any setting on the grid that hits the target.
      outer:
      for (var a = s.camera.minAv; a <= s.camera.maxAv; a++) {
        for (var t = s.camera.minTv; t <= s.camera.maxTv; t++) {
          if (a % s.step == 0 && t % s.step == 0 && a + t == target) {
            s.setDials(a, t);
            break outer;
          }
        }
      }
    } else if (av != null && tv != null) {
      s.setDials(av, tv);
    }
    s.shoot();
  }
  return s;
}

/// Pushes the contact sheet for [session] over Home.
Future<void> pumpSheet(
  WidgetTester tester,
  GameContext ctx,
  RollSession session,
) async {
  await pumpHome(tester, ctx);
  await push(tester, ContactSheetScreen(ctx: ctx, session: session));
  await pumpFor(tester, ContactSheetScreen.developTime);
}

/// Pushes [screen] over Home (Shoot, Settings…).
Future<void> pumpOverHome(
  WidgetTester tester,
  GameContext ctx,
  Widget screen,
) async {
  await pumpHome(tester, ctx);
  await push(tester, screen);
}

/// Taps [finder]; if that opens the rewarded offer sheet, chooses
/// "Watch ad" (explicit opt-in) and pumps [after].
Future<void> tapRewarded(
  WidgetTester tester,
  Finder finder, [
  Duration after = const Duration(milliseconds: 500),
]) async {
  await tapAndWait(tester, finder);
  final watch = find.byKey(const Key('watch-ad'));
  if (watch.evaluate().isNotEmpty) await tapAndWait(tester, watch, after);
}
