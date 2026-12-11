// QA checklist: boots to Home, every spec screen reachable, back behaviour.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/app/meterless_app.dart';
import 'package:meterless/features/audio/sfx.dart';
import 'package:meterless/features/progress/progress_store.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  testWidgets('boots to Home with real assets (cold start)', (tester) async {
    freshPrefs();
    await tester.pumpWidget(
      MeterlessApp(services: fakeStudioServices(), sfx: const SilentSfx()),
    );
    // Assets and prefs load outside fake async.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('load-film')), findsOneWidget);
    expect(find.text('Roll 1 · Test strip'), findsOneWidget);
  });

  testWidgets('every screen is reachable from Home; back returns', (
    tester,
  ) async {
    freshPrefs(starsUpTo(10));
    final ctx = await makeCtx();
    await pumpHome(tester, ctx);

    Future<void> openAndBack(String key, String expectText) async {
      await tapAndWait(
        tester,
        find.byKey(Key(key)),
        const Duration(seconds: 1),
      );
      expect(find.text(expectText), findsWidgets, reason: key);
      await tester.pageBack();
      await pumpFor(tester, const Duration(seconds: 1));
      expect(find.byKey(const Key('load-film')), findsOneWidget);
    }

    await openAndBack('all-rolls', 'Rolls');
    await openAndBack('field-notes', 'Field notes');
    await openAndBack('open-settings', 'Settings');

    // Daily roll and free play open Shoot (back on frame 1 leaves directly).
    for (final k in ['daily-roll', 'free-play', 'load-film']) {
      await tapAndWait(tester, find.byKey(Key(k)), const Duration(seconds: 1));
      expect(find.byType(ShootScreen), findsOneWidget, reason: k);
      await tester.pageBack();
      await pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(ShootScreen), findsNothing, reason: k);
    }

    // Roll select opens an unlocked roll; locked rolls do nothing.
    await tapAndWait(
      tester,
      find.byKey(const Key('all-rolls')),
      const Duration(seconds: 1),
    );
    await tester.scrollUntilVisible(find.byKey(const Key('roll-11')), 200);
    await tapAndWait(
      tester,
      find.byKey(const Key('roll-11')),
      const Duration(seconds: 1),
    );
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(find.text('Roll 11 · Long shadows'), findsOneWidget);
    await tester.pageBack();
    await pumpFor(tester, const Duration(seconds: 1));
    await tester.scrollUntilVisible(find.byKey(const Key('roll-12')), 200);
    await tapAndWait(
      tester,
      find.byKey(const Key('roll-12')),
      const Duration(seconds: 1),
    );
    expect(find.byType(ShootScreen), findsNothing);
    expect(find.text('Locked: get a star on roll 11'), findsOneWidget);
  });

  testWidgets('daily and free play are locked before R5 / R10', (tester) async {
    freshPrefs(starsUpTo(4));
    final ctx = await makeCtx();
    await pumpHome(tester, ctx);
    expect(find.text('Unlocks after roll 5'), findsOneWidget);
    expect(find.text('Unlocks after roll 10'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('daily-roll')));
    expect(find.byType(ShootScreen), findsNothing);
  });

  testWidgets('settings: sound, haptics, reset, studio tiles', (tester) async {
    freshPrefs(starsUpTo(3));
    final ctx = await makeCtx();
    await pumpHome(tester, ctx);
    await tapAndWait(
      tester,
      find.byKey(const Key('open-settings')),
      const Duration(seconds: 1),
    );
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('sound')));
    expect(ctx.store.sound, isFalse);
    await tapAndWait(tester, find.byKey(const Key('haptics')));
    expect(ctx.store.haptics, isFalse);
    await tapAndWait(tester, find.byKey(const Key('reset')));
    await tapAndWait(tester, find.byKey(const Key('reset-confirm')));
    expect(ctx.store.totalStars, 0);
    final restarted = await ProgressStore.load();
    expect(restarted.totalStars, 0);
  });

  testWidgets('mid-roll back asks before leaving', (tester) async {
    freshPrefs();
    final ctx = await makeCtx();
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(1)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    await tester.pageBack();
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tapAndWait(tester, find.text('Keep shooting'));
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(find.text('2 / 4'), findsOneWidget);
  });

  testWidgets('dial drag steps the dial; haptic tick when enabled', (
    tester,
  ) async {
    freshPrefs();
    final ctx = await makeCtx();
    final haptics = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') haptics.add(c);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(1)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    await tester.drag(
      find.byKey(const Key('aperture-value')),
      const Offset(70, 0),
    );
    await pumpFor(tester, const Duration(milliseconds: 200));
    expect(find.text('f/16'), findsOneWidget);
    expect(haptics, isNotEmpty);
  });
}
