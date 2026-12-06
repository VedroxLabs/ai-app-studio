// QA checklist: boots to Title; every screen in spec.md is reachable;
// Results ignores input for 600 ms; Settings has the studio tiles.
import 'package:boiler_shift/app/boiler_shift_app.dart';
import 'package:boiler_shift/app/strings.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/progress/progress_store.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/features/settings/settings_screen.dart';
import 'package:boiler_shift/features/shifts/shift_select_screen.dart';
import 'package:boiler_shift/game/audio/game_audio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/testing.dart';

import '../disk.dart';
import '../helpers.dart';
import 'ads_policy_test.dart' show won;

void main() {
  setUp(freshPrefs);

  testWidgets('app boots to the Title screen', (tester) async {
    landscape(tester);
    await tester.pumpWidget(
      BoilerShiftApp(
        services: fakeStudioServices(),
        store: await ProgressStore.load(),
        content: diskContent,
        audio: const SilentAudio(),
      ),
    );
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(find.byKey(const Key('clock-in')), findsOneWidget);
    expect(find.text(Strings.shifts), findsOneWidget);
    expect(find.text(Strings.settings), findsOneWidget);
  });

  testWidgets('Title -> Shifts -> briefing -> shift -> pause -> leave', (
    tester,
  ) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await tapAndWait(tester, find.byKey(const Key('shifts')));
    expect(find.byType(ShiftSelectScreen), findsOneWidget);
    // Shift 2 is locked until shift 1 has a star.
    await tapAndWait(tester, find.byKey(const Key('shift-2')));
    expect(find.byKey(const Key('briefing')), findsNothing);
    await tapAndWait(tester, find.byKey(const Key('shift-1')));
    expect(find.byKey(const Key('briefing')), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('start')));
    expect(find.byType(PlayScreen), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('btn-pause')));
    expect(find.byKey(const Key('pause-panel')), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('resume')));
    expect(find.byKey(const Key('pause-panel')), findsNothing);
    // System back pauses instead of leaving mid-shift.
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(find.byKey(const Key('pause-panel')), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('quit')));
    await pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.byType(ShiftSelectScreen), findsOneWidget);
  });

  testWidgets('Overtime is locked until shift 10, then reachable', (
    tester,
  ) async {
    landscape(tester);
    var ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    final locked = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('overtime')),
    );
    expect(locked.onPressed, isNull);
    expect(find.text(Strings.overtimeLocked), findsWidgets);

    freshPrefs(starsUpTo(10, 1));
    ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await tapAndWait(tester, find.byKey(const Key('overtime')));
    expect(find.byType(PlayScreen), findsOneWidget);
  });

  testWidgets('Clock in goes straight to the next shift', (tester) async {
    landscape(tester);
    freshPrefs(starsUpTo(6, 2));
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    expect(find.textContaining('Shift 7'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('clock-in')));
    expect(find.text('SHIFT 07'), findsNothing); // drawn in the field
    expect(find.byType(PlayScreen), findsOneWidget);
  });

  testWidgets('Results: input ignored for the first 600 ms', (tester) async {
    landscape(tester);
    freshPrefs(starsUpTo(4));
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, ResultsScreen(ctx: ctx, outcome: won(4)));
    // push() pumped 600 ms already: build a fresh card to test the gate.
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => ResultsScreen(ctx: ctx, outcome: won(4)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final gate = tester.widget<IgnorePointer>(
      find.byKey(const Key('results-input-gate')).last,
    );
    expect(gate.ignoring, isTrue);
    await tester.pump(const Duration(milliseconds: 550));
    expect(
      tester
          .widget<IgnorePointer>(
            find.byKey(const Key('results-input-gate')).last,
          )
          .ignoring,
      isFalse,
    );
    expect(find.text('Shift 4 complete'.toUpperCase()), findsOneWidget);
    expect(find.text('Bleeds: 5'), findsOneWidget);
    expect(find.text('Peak pressure: 60 %'), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 3 stars'), findsOneWidget);
    expect(find.byKey(const Key('results-next')), findsOneWidget);
    expect(find.byKey(const Key('results-retry')), findsOneWidget);
    expect(find.byKey(const Key('results-menu')), findsOneWidget);
  });

  testWidgets('Settings: toggles, studio tiles, credits name Ebba Fenwick', (
    tester,
  ) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await tapAndWait(tester, find.byKey(const Key('settings')));
    expect(find.byType(SettingsScreen), findsOneWidget);
    for (final t in [
      Strings.music,
      Strings.sfx,
      Strings.scanlines,
      Strings.haptics,
      Strings.resetProgress,
      'Privacy policy',
      'Open-source licences',
    ]) {
      await tester.scrollUntilVisible(
        find.text(t),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(t), findsOneWidget);
    }
    expect(ctx.store.scanlines, isTrue, reason: 'scanlines default on');
    await tester.scrollUntilVisible(
      find.text(Strings.scanlines),
      -100,
      scrollable: find.byType(Scrollable).last,
    );
    await tapAndWait(tester, find.text(Strings.scanlines));
    expect(ctx.store.scanlines, isFalse);
    await tester.scrollUntilVisible(
      find.byKey(const Key('credits-tile')),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tapAndWait(tester, find.byKey(const Key('credits-tile')));
    expect(find.textContaining('Ebba Fenwick'), findsOneWidget);
  });

  testWidgets('Reset progress clears stars after confirming', (tester) async {
    landscape(tester);
    freshPrefs(starsUpTo(3));
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, SettingsScreen(ctx: ctx));
    await tester.scrollUntilVisible(
      find.byKey(const Key('reset-progress')),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tapAndWait(tester, find.byKey(const Key('reset-progress')));
    await tapAndWait(tester, find.byKey(const Key('confirm-reset')));
    expect(ctx.store.stars(1), 0);
    expect(ctx.store.unlocked(2), isFalse);
  });
}
