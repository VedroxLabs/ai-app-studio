---
gate: qa
app: cable-harp
verdict: FAIL
reviewer: qa
date: 2026-12-11
attempt: 1
---

# QA gate: Cable Harp

## Verdict
**FAIL**: one defect (D1). Each sound effect, UI tap and title-whistle note creates a new low-latency native `AudioPlayer` (`FlameAudio.play`), and that player is never released. Every catch leaks two players (grab and release). The Long Span is endless, so the leak has no upper bound. Everything else checked is green: format, analyze, 143/143 tests with none skipped, the debug APK, the emulator smoke run on API 24 and API 34, the ad rules, byte-identical audio, and the originality rules.

## Checklist results (`checklists/qa-release.md`, app code at be6d186, tested in a clean worktree at b2794ef; there are no cable-harp or packages/ changes between the two)
Automated
- [x] `dart format --set-exit-if-changed lib test tool`: 0 of 48 files changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 143 passed, 0 skipped. (`skip:` in `test/support/bot.dart` is a bot parameter, not a skipped test.)
- [x] `flutter build apk --debug`: app-ci run 47765439382 on be6d186, job `build (cable-harp)` succeeded (https://github.com/VedroxLabs/ai-app-studio/actions/runs/47765439382).
- [x] app-ci emulator smoke run, same run: `emulator-smoke (cable-harp, 24)` and `(cable-harp, 34)` succeeded. Monkey launched the app and its pid was still alive after 20 s. `release-manifest` succeeded. `release-guard` fails by design (test AdMob IDs, placeholder policy URL, debug signing).

Required tests exist
- [x] Boots to Title (`screens_test.dart` "the app boots to the Title").
- [x] Every spec screen is reachable: Title, Bridge map, Span, Melody card (`first_60_seconds_test.dart`), Melodies, Settings (`screens_test.dart`).
- [x] Consent completes before the ads SDK initialises (`ads_policy_test.dart`, fakes, call order checked).
- [x] No ad widget on the first screen of the first session (`ads_policy_test.dart` "Title: none in the first session"; `first_60_seconds_test.dart`).
- [x] Interstitial cap (`ads_policy_test.dart`: every 2nd span, ≥ 180 s apart, never in the first session, never after the share sheet).
- [x] Game boots and ticks (`game_test.dart`). Levels load from JSON (`spans_test.dart`, `bot_test.dart`).

Manual / judgement
- [x] Every AC checked (see below).
- [x] Back: Play → pause, back again → resume. Melody card → leave (after 600 ms). Lanyard panel ignores back and offers End span / Safety Line. Other screens pop. (Code review.)
- [x] 1.3× text: no overflow at 640×320 and 914×411 (`screens_test.dart`); banner sweep at 1.3× (`ads_policy_test.dart`).
- n/a Dark mode: the app is always dark (`ThemeMode.dark`).
- [x] Offline: everything is bundled. A content load failure shows a message (`Strings.loadFailed`), never a blank screen.
- [x] Settings has the studio tiles (privacy policy, privacy options, licences) and credits.
- [x] No placeholder text or debug UI (`debugShowCheckedModeBanner: false`; strings reviewed).
- [!] Performance: there is no device or low-end emulator profile here. `game_test.dart` runs span 30 sim + paint at ≤ 4 ms/frame with no buffer overflow. Owed: 60 fps on a low-end device (see Notes).

## Acceptance criteria (spec.md)
1. Hero colour [C1]: **pass**. My own count over 23 frames: 5200 opaque px. Green/lime is 5.37 %, and all of it is exactly #A8D13B. The most common colours are the ink outline #07090F, then oatmeal #CDB98F (1120 px). Viewed at 6×: an upright, stocky figure in an oatmeal jumper, with lime only on the harness straps and belt, a charcoal beanie and a beard. No hunch, no hood. The builder's test also passes.
2. No bells [C2]: **pass**. My grep of `app/lib`, the level, atlas and palette JSON, Android res, `store/` and `audio/` found no hits for bell(s), chime(s), ring to finish, castle, knight, rescue or the banned names. No audio file name has bell/chime/ding. `sounds.json` contains only noise, pulse, square and triangle voices; nothing is struck-metal or inharmonic. Spans end at a tower (27) or the anchorage (10, 20, 30).
3. Spans [C3]: **pass**. My own Python check of the 30 JSON files: spacing CV is 0.15–0.28 per span, with no equal-length + equal-spacing triplets. Cable counts per band are 8–12, 12–18, 16–22 and 18–26. Wind starts at span 4, cradles at 7, fog and 2 cradles from 11. The builder's reachability and 20-seed Long Span tests pass.
   - Fictional bridge [C4]: tapered dusk-grey towers with two unequal crossbeams, no arches, not red. The far background is hills and lights, with no real silhouette. Cradles and gulls are faceless (props sheet viewed). The real-bridge question itself is a legal-screen item.
4. Melodies [C4]: **pass**. No tune literal. Seeded phrases are generated (`melody_test.dart`).
5. Rules: **pass** (`rules_test.dart`: pendulum, tuck, reach, pitch in scale, ±90 ms with offset, combo, falls, Safety Line, stars, score).
6. Latency: **code path passes; measurement owed**. Path: pointer down → `SwingSim.press()` grabs at once if a cable is in reach → the event drains on the next Flame update (≤ 1 frame) → `AudioPool.start` (lowLatency/SoundPool, preloaded per mode in `PlayScreen.initState`) → 2 platform-channel calls (setVolume, resume). The WAVs are 22.05 kHz 8-bit mono with at most 1.8 ms of leading silence, and nothing is decoded at tap time. Expected app-side cost is ≤ ~20 ms plus the device's SoundPool output latency. Risks: (a) `prepareMode` loads 30–42 pools one after another at span start, so a catch made before loading finishes falls back to `FlameAudio.play` (cold, slower). This matters most on the first span of Dorian/Mixolydian on slow devices. (b) Each catch also starts 1 SFX player (see D1), which adds platform-thread work in the same frame. **Owed, before publish:** tap-to-sound on a physical low-end device (high-speed camera or loopback: tap mic + audio out), plus 20 fast consecutive catches on span 1 or 2 with no dropped notes. Emulator audio latency does not represent devices.
7. Melodies: **pass** (`melody_test.dart`: Keep cap 20, replay = run events, Share WAV ≤ 30 s, 16-bit mono). The manifest has no storage or mic permission; share_plus writes to the cache. Owed on a device: the WAV opens in a standard player.
8. First 60 s: **pass** (`first_60_seconds_test.dart`). My human-like bot also never used up the lanyard on span 1 before 60 s.
9. Ads: **pass**. The Play screen builds no ad widget. Banners are only on Title, Bridge map and Melodies, all with `hideInFirstSession: true`, and the sweep holds ≥ 32 dp. The interstitial only fires from `MelodyCard._leave` → `AdBreaks` (session 1, share and 180 s guards, plus the studio_core pacer). Rewarded only goes through `runRewarded`: an offer sheet ("Watch a short ad to …", "Watch ad" / "Not now", each 160 dp wide, 32 dp apart). Then a loading dialog with Cancel (`cancelRewarded`); the studio_core `RewardedAttempt` handles load timeout. "No ad right now" means no penalty. The reward is a Safety Line continue or a preview span; nothing is stored and there is no currency. Safety Line is only offered while the span is halted on the lanyard panel.
10. Copy: **pass** (scan as in AC 2; no night-shift framing in strings).
11. Art: **pass** for the facelessness check. The ASSETS.md content is for compliance/legal.
12. Audio: **pass**. `python3 audio/compose.py` regenerates `sounds.json` with no diff. `python3 scripts/chiptune.py audio/sounds.json --out <tmp>` gives 175 files, and all 175 are byte-identical to `app/assets/audio` (and to `art/assets/audio`). Toggles: `screens_test.dart`. Bgm in the background: `PlayScreen` pauses the loop (`bgm.isPlaying=false`), so `Bgm` will not auto-resume behind the pause menu.
13. Performance: **partial**. The boot-and-tick test and the ≤ 4 ms span 30 frame test pass. The 60 fps check on a low-end device is owed (Notes).
14. Checklist: **fail** because of D1.

## Evidence
- `flutter test` log: 143 passed. `flutter analyze`: no issues. `dart format`: 0 changed.
- `gh run view 47765439382`: build ✓, release-manifest ✓, emulator-smoke 24 ✓ / 34 ✓, release-guard ✗ (by design).
- Leak: `audioplayers-6.8.1/lib/src/audio_pool.dart` and `flame_audio-2.12.2/lib/flame_audio.dart:76-90` (`play` = new `AudioPlayer`, lowLatency, `ReleaseMode.release`). SoundPool players never fire `onComplete`, so `release` never runs. QA test A1 (appendix): 50 catches' worth of grab + release SFX → 100 players created, 100 never released (the test fails).
- Call sites: `lib/game/audio/game_audio.dart` `play()` and `whistle()`, plus the `_start()` fallback. They are called from `cable_harp_game.dart` `_drainEvents` (grab and release on every catch), `GameContext.tick()` (every UI tap), and `MelodyPlayer` whistles on Title.

## Defects
1. **D1: Sound-effect players leak (unbounded).** `FlameGameAudio.play(Sfx)`, `whistle()` and the no-pool fallback in `_start()` call `FlameAudio.play`. That creates a new lowLatency `AudioPlayer`, plus a native `WrappedPlayer` and a per-player event channel, on every call, and nothing ever releases it (SoundPool has no completion event). Every catch leaks 2 players, and every UI tap and whistle note leaks 1. A 30-minute Long Span is about 1,500+ leaked players: memory growth and platform-thread work that keep rising during play, which is a crash/ANR risk and also adds latency next to each pluck. → Play SFX, UI and whistle sounds through preloaded `AudioPool`s in `PlayerMode.lowLatency`, as the plucks already do: one pool per `Sfx` and per whistle note, created in `preload()`, with `maxPlayers` 2–3 and the stop function called after the clip length + margin (and `_noteLife` for notes). Alternatively, keep `FlameAudio.play` and `dispose()` the returned player after the clip length. Make the `_start()` fallback dispose its player too. Add test A1 from the appendix (or an equivalent) to `test/` and make it pass. → owner: game-builder

## Notes
- **Owed device checks (not defects; no device or Firebase Test Lab here):** AC 6 latency number and the 20 fast catches; AC 13 60 fps on span 30 on a low-end profile; Share WAV opening in a player; fog readability in spans 11+; a cold play of span 1 as a new player. Record them at re-check, or with Test Lab once Firebase exists.
- **Playability by simulation** (appendix A2, not committed). The builder's oracle bot clears all 30 spans with 0 falls. My human-like bot watches one forward swing, finds the release window that reaches the next cable (margin 0), then releases at its centre on the next swing.
  - Window widths per catch: spans 1–10 median 333 ms, p10 183 ms. Spans 11–20 median 250 ms, p10 67 ms. Spans 21–30 median 233 ms, p10 67 ms. The minimum is 1–2 frames on a few late catches; wind and cradles move between swings, so that is partly a bot artefact.
  - With ±50 / ±80 / ±120 ms of release noise it cleared 67 / 57 / 28 of 90 runs. Spans 1–10 stay forgiving.
  - My bot has no look-ahead, so this is a lower bound and not a defect. Spans 21–30 are tight for a human, though. Product-spec and the Orchestrator should know before tuning; a human playtest is the real check.
- Builder deviations 1–11 in handoff 03 are for product-spec/Orchestrator. QA saw no ad-rule or originality impact. "Not now" matches the Orchestrator brief.
- Minor, no fix required: `prepareMode` could be started on the Bridge map, or when the Title selects the next span, so pools are warm before the first catch (helps AC 6 risk a).

## Appendix: QA tests (not committed; put them in `app/test/qa_extra/` to run)

### A1 `sfx_player_leak_test.dart` (fails today: 100 created / 100 never released)
```dart
// QA gate appendix (D1): every native audio player the game creates for a
// sound effect must be released again. Counts audioplayers' platform calls.
import 'package:cable_harp/game/audio/game_audio.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sound effects do not leak native players', () async {
    final created = <String>{};
    final released = <String>{};
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        final id = (call.arguments as Map?)?['playerId'] as String?;
        if (call.method == 'create' && id != null) {
          created.add(id);
          messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$id'),
            (_) async => null,
          );
        }
        if (call.method.startsWith('setSource') && id != null) {
          Future<void>.delayed(Duration.zero, () {
            messenger.handlePlatformMessage(
              'xyz.luan/audioplayers/events/$id',
              const StandardMethodCodec().encodeSuccessEnvelope({
                'event': 'audio.onPrepared',
                'value': true,
              }),
              (_) {},
            );
          });
        }
        if ((call.method == 'dispose' || call.method == 'release') &&
            id != null) {
          released.add(id);
        }
        return call.method == 'getDuration' ? 300 : null;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '/tmp',
    );

    final audio = FlameGameAudio(musicOn: () => true, sfxOn: () => true);
    await audio.prepareMode(ScaleMode.pentatonic);
    final pooled = created.length;
    // 50 catches: grab + release sound each, as CableHarpGame plays them.
    for (var i = 0; i < 50; i++) {
      audio.play(Sfx.grab);
      audio.play(Sfx.release);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(seconds: 3));
    final sfxPlayers = created.length - pooled;
    final stillHeld = created.difference(released).length - pooled;
    // ignore: avoid_print
    print('pool players $pooled, sfx players created $sfxPlayers, '
        'sfx players never released $stillHeld');
    expect(stillHeld, lessThanOrEqualTo(Sfx.values.length),
        reason: 'one player per catch sound is created and never released');
  });
}
```

### A2 `window_test.dart` (playability report; prints, no assertions)
```dart
// QA gate appendix: release-window width per catch. On each cable the bot
// watches one forward swing, records when a release would reach the next
// cable (margin 0), then on the following forward swing releases at the
// window centre plus [jitterMs] of uniform noise.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cable_harp/game/engine/span.dart';
import 'package:cable_harp/game/engine/span_rules.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:flutter_test/flutter_test.dart';

Span loadSpan(int id) => Span.fromJson(
  jsonDecode(
    File('assets/levels/span_${id.toString().padLeft(2, '0')}.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>,
);

bool wouldFly(SwingSim s) {
  final next = s.cable + 1;
  final target = next >= s.span.cables.length ? -2 : next;
  return SpanRules.flies(s.span, s.hx, s.hy, s.releaseVx, s.releaseVy,
      target: target, skip: s.cable, push: s.windPush, t0: s.time, margin: 0);
}

({bool reached, int falls, List<double> windows}) run(
    int id, double jitter, int seed) {
  final rnd = Random(seed);
  final sim = SwingSim(loadSpan(id));
  final windows = <double>[];
  double? swingStart, wStart, wEnd, plan;
  var cable = -1;
  var prevOmega = 0.0;
  while (!sim.finished && sim.time < 600) {
    switch (sim.state) {
      case SwingState.ladder:
        if (sim.time >= 0.5) sim.press();
      case SwingState.flying:
      case SwingState.reeling:
      case SwingState.falling:
        cable = -1;
        if (!sim.holding) sim.press();
      case SwingState.hanging:
        if (sim.cable != cable) {
          cable = sim.cable;
          swingStart = wStart = wEnd = plan = null;
        }
        if (prevOmega <= 0 && sim.omega > 0) {
          swingStart = sim.time;
        }
        final w = sim.span.wind;
        final windy = w != null &&
            (w.warning(sim.time) || w.gusting(sim.time) ||
                w.warning(sim.time + 1.5));
        if (swingStart != null && sim.omega > 0 && sim.stateAge > 0.8) {
          final rel = sim.time - swingStart;
          if (plan != null && !windy && rel >= plan && rel < plan + 0.034) {
            sim.releaseInput();
            plan = null;
            break;
          }
          if (plan == null && !windy && wouldFly(sim)) {
            wStart ??= rel;
            wEnd = rel;
          }
        }
        if (prevOmega > 0 && sim.omega <= 0 && wStart != null && plan == null) {
          windows.add(wEnd! - wStart + 1 / 60);
          plan = (wStart + wEnd) / 2 + (rnd.nextDouble() * 2 - 1) * jitter;
          wStart = wEnd = null;
        }
        prevOmega = sim.omega;
      case SwingState.outOfLanyard:
      case SwingState.done:
        break;
    }
    if (sim.state != SwingState.hanging) prevOmega = 0;
    sim.advance(1 / 60);
    sim.clearEvents();
  }
  return (reached: sim.reachedEnd, falls: sim.fallsTotal, windows: windows);
}

void main() {
  test('release windows', () {
    for (final band in [(1, 10), (11, 20), (21, 30)]) {
      final all = <double>[];
      for (var id = band.$1; id <= band.$2; id++) {
        final r = run(id, 0, id);
        all.addAll(r.windows);
        // ignore: avoid_print
        print('span $id centre-release: ${r.reached ? 'cleared' : 'FAIL'} '
            'falls ${r.falls}, min window '
            '${(r.windows.reduce(min) * 1000).round()} ms');
      }
      all.sort();
      String ms(double s) => '${(s * 1000).round()}';
      // ignore: avoid_print
      print('spans ${band.$1}-${band.$2}: n ${all.length}, min ${ms(all.first)}'
          ', p10 ${ms(all[all.length ~/ 10])}, median ${ms(all[all.length ~/ 2])} ms');
    }
    for (final j in [0.05, 0.08, 0.12]) {
      var cleared = 0, falls = 0;
      for (var id = 1; id <= 30; id++) {
        for (var s = 1; s <= 3; s++) {
          final r = run(id, j, id * 7 + s);
          if (r.reached) cleared++;
          falls += r.falls;
        }
      }
      // ignore: avoid_print
      print('jitter ±${(j * 1000).round()} ms: cleared $cleared/90, falls $falls');
    }
  });
}
```
