// Screens 1, 2, 5 and the play screen's pause / background handling.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/game_context.dart';
import 'package:flyaway_ticket/features/common/pixel_widgets.dart';
import 'package:flyaway_ticket/features/map/district_map_screen.dart';
import 'package:flyaway_ticket/features/play/play_screen.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:flyaway_ticket/features/settings/settings_screen.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/testing.dart';

import '../disk.dart';
import '../helpers.dart';
import '../recording_audio.dart';

Future<GameContext> ctxWithAudio(RecordingAudio audio) async {
  final ads = FakeAdsService();
  await ads.initialize();
  return GameContext(
    services: servicesWith(ads),
    store: await ProgressStore.load(),
    content: diskContent,
    audio: audio,
    clock: () => DateTime(2026, 12, 7, 12),
  );
}

void main() {
  setUp(freshPrefs);

  testWidgets('Title: Chase, District map, Settings; no Daily Wind yet', (
    tester,
  ) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    expect(find.text('Chase · Chase 1'), findsOneWidget);
    expect(find.byKey(const Key('district-map')), findsOneWidget);
    expect(find.byKey(const Key('settings')), findsOneWidget);
    expect(find.byKey(const Key('daily')), findsNothing);
  });

  testWidgets('Title: the tilted ticket art clears the logo and tagline', (
    tester,
  ) async {
    for (final size in const [Size(731, 411), Size(640, 360), Size(914, 411)]) {
      landscape(tester, size: size);
      final ctx = await makeCtx();
      await pumpTitle(tester, ctx);
      final art = tester.getRect(find.byKey(const Key('ticket-art')));
      // The rotated card's painted bounds stay inside the reserved box.
      final card = tester.getRect(find.byType(TicketCard));
      expect(art.inflate(0.5).contains(card.topLeft), isTrue, reason: '$size');
      expect(
        art.inflate(0.5).contains(card.bottomRight),
        isTrue,
        reason: '$size',
      );
      for (final k in ['tagline', 'logo']) {
        final r = tester.getRect(find.byKey(Key(k)));
        expect(art.overlaps(r), isFalse, reason: '$k at $size');
      }
    }
  });

  testWidgets('Title: Daily Wind after chase 6; Chase goes to chase 7', (
    tester,
  ) async {
    landscape(tester);
    freshPrefs(starsUpTo(6, 2));
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    expect(find.text('Chase · Chase 7'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('daily')));
    final sim = gameOf(tester).sim;
    expect(find.byType(PlayScreen), findsOneWidget);
    final today = ctx.content.daily(ctx.clock());
    expect(sim.chase.seed, today.seed);
    await pumpFor(tester, const Duration(seconds: 1));
  });

  testWidgets('District map: 5 districts x 6, locks, stars, best time', (
    tester,
  ) async {
    landscape(tester);
    freshPrefs({...starsUpTo(2, 3), 'flyaway_ticket.best_time': '{"1":412}'});
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, DistrictMapScreen(ctx: ctx));
    for (final d in District.values) {
      await tester.scrollUntilVisible(
        find.text(d.title),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(d.title), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('chase-1')),
      -100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('41.2 s'), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(const Key('chase-3'))).onTap,
      isNotNull,
    );
    expect(
      tester.widget<InkWell>(find.byKey(const Key('chase-4'))).onTap,
      isNull,
    );
    await tapAndWait(tester, find.byKey(const Key('chase-3')));
    expect(gameOf(tester).sim.chase.id, 3);
    await pumpFor(tester, const Duration(seconds: 1));
  });

  testWidgets('Settings: toggles persist; Music off stops the music; '
      'credits name Tove Rundle; studio tiles present', (tester) async {
    landscape(tester);
    final audio = RecordingAudio();
    final ctx = await ctxWithAudio(audio);
    await pumpTitle(tester, ctx);
    await push(tester, SettingsScreen(ctx: ctx));
    await tester.tap(find.byKey(const Key('set-music')));
    await tester.pumpAndSettle();
    expect(ctx.store.music, isFalse);
    expect(audio.calls, contains('stopMusic'));
    await tester.tap(find.byKey(const Key('set-sfx')));
    await tester.tap(find.byKey(const Key('set-haptics')));
    await tester.tap(find.byKey(const Key('set-particles')));
    await tester.pumpAndSettle();
    expect(ctx.store.sfx, isFalse);
    expect(ctx.store.haptics, isFalse);
    expect(ctx.store.reduceParticles, isTrue);
    expect(find.text('Privacy policy'), findsOneWidget);
    await tester.dragUntilVisible(
      find.byKey(const Key('credits-tile')),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('credits-tile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('credits')), findsOneWidget);
    expect(find.textContaining('Tove Rundle'), findsOneWidget);
    // legal D1
    expect(
      find.textContaining('Material Icons by Google (CC BY 4.0)'),
      findsOneWidget,
    );
  });

  testWidgets('Settings: reset progress after confirming', (tester) async {
    landscape(tester);
    freshPrefs(starsUpTo(4));
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, SettingsScreen(ctx: ctx));
    await tester.tap(find.byKey(const Key('reset-progress')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-reset')));
    await tester.pumpAndSettle();
    expect(ctx.store.stars(1), 0);
    expect(find.text('Progress reset'), findsOneWidget);
  });

  testWidgets('chase: pause halts the sim; background pauses the music', (
    tester,
  ) async {
    landscape(tester);
    final audio = RecordingAudio();
    final ctx = await ctxWithAudio(audio);
    await pumpTitle(tester, ctx);
    await push(tester, PlayScreen.chase(ctx: ctx, id: 2));
    expect(audio.calls, contains('startMusic'));
    final sim = gameOf(tester).sim;
    await pumpFor(tester, const Duration(seconds: 4));
    expect(sim.state, ChaseState.running);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(audio.calls.last, 'pauseMusic');
    expect(find.byKey(const Key('pause-panel')), findsOneWidget);
    final t = sim.time;
    await pumpFor(tester, const Duration(seconds: 2));
    expect(sim.time, t, reason: 'halted while paused');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tapAndWait(tester, find.byKey(const Key('resume')));
    expect(audio.calls, contains('resumeMusic'));
    expect(sim.time, greaterThan(t));
    // Leave the chase from the pause menu.
    await tapAndWait(tester, find.byKey(const Key('btn-pause')));
    await tapAndWait(tester, find.byKey(const Key('quit')));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.byType(PlayScreen), findsNothing);
    expect(audio.calls.last, anyOf('stopMusic', 'play:uiTap'));
  });

  testWidgets('touch controls drive the sim (hold buttons)', (tester) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, PlayScreen.chase(ctx: ctx, id: 2));
    final sim = gameOf(tester).sim;
    await tester.tap(find.byKey(const Key('btn-skip')));
    await tester.pump();
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('btn-sprint'))),
    );
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(sim.controls.right, isTrue);
    expect(sim.speed, greaterThan(70));
    await g.up();
    await tester.pump();
    expect(sim.controls.right, isFalse);
    final l = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('btn-lunge'))),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(sim.action, anyOf(ToveAction.lunge, ToveAction.recover));
    await l.up();
    await pumpFor(tester, const Duration(seconds: 1));
  });
}
