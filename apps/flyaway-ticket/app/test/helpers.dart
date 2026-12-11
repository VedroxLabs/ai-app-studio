import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/game_context.dart';
import 'package:flyaway_ticket/app/theme.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:flyaway_ticket/features/title/title_screen.dart';
import 'package:flyaway_ticket/game/flyaway_game.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'disk.dart';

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

/// Prefs with [stars] on chases 1..[upTo].
Map<String, Object> starsUpTo(int upTo, [int stars = 3]) => {
  'flyaway_ticket.stars':
      '{${[for (var i = 1; i <= upTo; i++) '"$i":$stars'].join(',')}}',
};

Future<GameContext> makeCtx({
  FakeAdsService? ads,
  bool firstSession = false,
  DateTime Function()? clock,
}) async {
  final a = ads ?? FakeAdsService();
  if (!a.isReady) await a.initialize();
  return GameContext(
    services: servicesWith(a, firstSession: firstSession),
    store: await ProgressStore.load(),
    content: diskContent,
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

FlyawayGame gameOf(WidgetTester tester) => tester
    .widget<GameWidget<FlyawayGame>>(find.byType(GameWidget<FlyawayGame>))
    .game!;
