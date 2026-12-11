// Screens, settings (AC 12 toggles), the library, stored data, and layout
// on small landscape screens.
import 'package:cable_harp/app/cable_harp_app.dart';
import 'package:cable_harp/app/theme.dart';
import 'package:cable_harp/features/map/bridge_map_screen.dart';
import 'package:cable_harp/features/melodies/melodies_screen.dart';
import 'package:cable_harp/features/melody/melody_card.dart';
import 'package:cable_harp/features/play/play_screen.dart';
import 'package:cable_harp/features/progress/progress_store.dart';
import 'package:cable_harp/features/settings/settings_screen.dart';
import 'package:cable_harp/features/title/title_screen.dart';
import 'package:cable_harp/game/audio/game_audio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../support/helpers.dart';
import 'ads_policy_test.dart' show won;

void main() {
  setUp(freshPrefs);

  testWidgets('the app boots to the Title', (tester) async {
    landscape(tester);
    await tester.pumpWidget(
      CableHarpApp(
        services: fakeStudioServices(),
        content: diskContent,
        audio: RecordingAudio(),
      ),
    );
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(find.text('Play · Span 1'), findsOneWidget);
  });

  testWidgets('Title whistles a seeded phrase, then the last melody', (
    tester,
  ) async {
    landscape(tester);
    final audio = RecordingAudio();
    final ctx = await makeCtx(audio: audio);
    await pumpTitle(tester, ctx);
    await pumpFor(tester, const Duration(seconds: 8));
    expect(audio.whistles, isNotEmpty);
    await ctx.store.setLastMelody(sampleMelody());
    audio.whistles.clear();
    await pumpTitle(tester, await makeCtx(audio: audio));
    await tester.pumpWidget(const SizedBox());
    final ctx2 = await makeCtx(audio: audio);
    await pumpTitle(tester, ctx2);
    await pumpFor(tester, const Duration(seconds: 8));
    final m = sampleMelody();
    expect(audio.whistles.take(3), [
      for (final n in m.notes.where((n) => !n.rest)) m.mode.midi(n.degree) - 48,
    ]);
  });

  testWidgets('Bridge map: 30 spans in 3 sections, locks, Long Span', (
    tester,
  ) async {
    landscape(tester);
    freshPrefs(starsUpTo(10, 2));
    final ctx = await makeCtx();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BridgeMapScreen(ctx: ctx),
      ),
    );
    await tester.pump();
    for (var id = 1; id <= 30; id++) {
      await tester.scrollUntilVisible(
        find.byKey(Key('span-$id')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(ctx.store.unlocked(11), isTrue);
    expect(ctx.store.unlocked(12), isFalse);
    expect(ctx.store.longUnlocked, isTrue);
    await tester.scrollUntilVisible(
      find.byKey(const Key('map-long-span')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tapAndWait(tester, find.byKey(const Key('map-long-span')));
    expect(find.byType(PlayScreen), findsOneWidget);
  });

  testWidgets('Long Span stays locked until span 10 is cleared', (
    tester,
  ) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    final b = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('long-span')),
    );
    expect(b.onPressed, isNull);
  });

  testWidgets('Settings: Music and SFX toggles persist; Music off stops the '
      'loop', (tester) async {
    landscape(tester);
    final audio = RecordingAudio();
    final ctx = await makeCtx(audio: audio);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SettingsScreen(ctx: ctx),
      ),
    );
    await tester.pump();
    await tapAndWait(tester, find.byKey(const Key('set-music')));
    expect(ctx.store.music, isFalse);
    expect(audio.music.last, 'stop');
    await tapAndWait(tester, find.byKey(const Key('set-sfx')));
    expect(ctx.store.sfx, isFalse);
    expect((await ProgressStore.load()).sfx, isFalse);
    expect(find.text('Privacy policy'), findsOneWidget);
  });

  testWidgets('Settings → Credits shows the Material Icons credit (legal D1)', (
    tester,
  ) async {
    landscape(tester);
    final ctx = await makeCtx();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SettingsScreen(ctx: ctx),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('credits-tile')), 200);
    await tapAndWait(tester, find.byKey(const Key('credits-tile')));
    expect(
      find.textContaining('Material Icons by Google (CC BY 4.0)'),
      findsOneWidget,
    );
    expect(find.textContaining('No CC-BY'), findsNothing);
  });

  test('FlameGameAudio stays silent when Music / SFX are off', () {
    // With both toggles off it must return before touching any player.
    final a = FlameGameAudio(musicOn: () => false, sfxOn: () => false);
    expect(() => a.play(Sfx.grab), returnsNormally);
    expect(() => a.whistle(3), returnsNormally);
  });

  test('beat-offset calibration: median of tap minus tick, clamped', () {
    final ticks = [for (var i = 0; i < 8; i++) 1000 + i * 652];
    expect(
      CalibrationDialog.offsetFrom(ticks, [for (final t in ticks) t + 40]),
      40,
    );
    expect(
      CalibrationDialog.offsetFrom(ticks, [for (final t in ticks) t - 250]),
      -100,
    );
    expect(CalibrationDialog.offsetFrom(ticks, [ticks[0], ticks[1]]), isNull);
  });

  testWidgets('Melodies: play, rename, delete', (tester) async {
    landscape(tester);
    final audio = RecordingAudio();
    final ctx = await makeCtx(audio: audio);
    await ctx.store.keepMelody(sampleMelody('First'));
    await ctx.store.keepMelody(sampleMelody('Second'));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: MelodiesScreen(ctx: ctx),
      ),
    );
    await tester.pump();
    await tapAndWait(
      tester,
      find.byKey(const Key('melody-play-0')),
      const Duration(seconds: 5),
    );
    expect(audio.plucks.length, 3);
    await tapAndWait(tester, find.byKey(const Key('melody-rename-1')));
    await tester.enterText(find.byKey(const Key('rename-field')), 'Tidewater');
    await tapAndWait(tester, find.byKey(const Key('rename-save')));
    expect(ctx.store.melodies[1].name, 'Tidewater');
    await tapAndWait(tester, find.byKey(const Key('melody-delete-0')));
    await tapAndWait(tester, find.byKey(const Key('delete-confirm')));
    expect(ctx.store.melodies.single.name, 'Tidewater');
    expect(audio.sfx, contains(Sfx.delete));
  });

  testWidgets('only the documented keys are stored', (tester) async {
    landscape(tester);
    final ctx = await makeCtx();
    await ctx.store.recordSpan(1, stars: 2, score: 300, combo: 4);
    await ctx.store.recordLong(score: 900, metres: 120);
    await ctx.store.keepMelody(sampleMelody());
    await ctx.store.setLastMelody(sampleMelody());
    await ctx.store.setBeatOffsetMs(30);
    await ctx.store.setMusic(false);
    await ctx.store.setSfx(true);
    await ctx.store.setHaptics(false);
    final prefs = await SharedPreferences.getInstance();
    final ours = prefs.getKeys().where((k) => k.startsWith('cable_harp.'));
    expect(ProgressStore.keys.containsAll(ours), isTrue);
    await ctx.store.resetProgress();
    expect(ctx.store.stars(1), 0);
    expect(ctx.store.melodies.length, 1, reason: 'melodies survive a reset');
  });

  for (final size in const [Size(640, 320), Size(914, 411)]) {
    testWidgets('no overflow at ${size.width}x${size.height}, text 1.3', (
      tester,
    ) async {
      landscape(tester, size: size);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      freshPrefs(starsUpTo(12));
      final ctx = await makeCtx();
      await ctx.store.keepMelody(sampleMelody());
      for (final screen in <Widget>[
        TitleScreen(ctx: ctx),
        BridgeMapScreen(ctx: ctx),
        MelodiesScreen(ctx: ctx),
        SettingsScreen(ctx: ctx),
        MelodyCard(ctx: ctx, outcome: won(12)),
        PlayScreen.span(ctx: ctx, id: 12),
      ]) {
        await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: screen));
        await pumpFor(tester, const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the play field is integer-scaled and the pause button sits '
      'outside it', (tester) async {
    landscape(tester);
    final ctx = await makeCtx();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: PlayScreen.span(ctx: ctx, id: 1),
      ),
    );
    await pumpFor(tester, const Duration(milliseconds: 300));
    final field = tester.getRect(find.byKey(const Key('play-field')));
    final px = field.width * 2.625 / 320;
    expect(px, closeTo(px.roundToDouble(), 1e-6));
    expect(field.width / field.height, closeTo(320 / 176, 1e-6));
    final pause = tester.getRect(find.byKey(const Key('pause')));
    expect(pause.overlaps(field), isFalse);
    expect(pause.width, greaterThanOrEqualTo(48));
    await tapAndWait(tester, find.byKey(const Key('pause')));
    expect(find.byKey(const Key('pause-panel')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
