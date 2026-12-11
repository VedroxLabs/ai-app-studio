---
gate: qa
app: cable-harp
verdict: PASS
reviewer: qa
date: 2026-12-11
attempt: 2
---

# QA gate: Cable Harp (attempt 2, delta)

## Verdict
**PASS.** D1 (sound-effect players never released) is fixed in 419177d. Format, analyze and tests are green on a clean worktree at origin 5dab198 (no cable-harp changes after 419177d). Everything else from attempt 1 still holds, because the only app-code change is `lib/game/audio/game_audio.dart`. Two device checks are still owed before publish (AC 6 latency, late-span tightness); they cannot be run here and are not failures of the code.

## Delta checks
- [x] `dart format --set-exit-if-changed lib test tool`: 0 of 49 files changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 147 passed, 0 skipped (143 + 4 new in `test/qa/sfx_player_leak_test.dart`). No test deleted or weakened; the diff only touches `game_audio.dart` and adds tests.
- [x] `flutter build apk --debug`: app-ci run 48802771147: `build (cable-harp)` success, `release-manifest` success, `emulator-smoke (cable-harp, 24)` and `(cable-harp, 34)` success. `release-guard` fails by design (test AdMob IDs, placeholder policy URL, debug signing).
- [x] Merged release permissions: the standard AdMob set (INTERNET, ACCESS_NETWORK_STATE, AD_ID and so on) plus `com.vedroxlabs.cable_harp.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. The latter is added by AndroidX for non-exported dynamic receivers. It is app-private (signature-level, named after our package) and needs no Data safety disclosure. Recorded for compliance. No storage or microphone permission.

## D1 verification: fixed
Review of the diff: every clip (plucks, chords, 16 SFX/UI, 42 whistle notes) now plays through preloaded `Voices` (low-latency players created in `preload()` or `prepareMode()`). Nothing is created at play time once loaded, so the native player count is bounded. Each start is followed by a `stop` after clip length + 120 ms, and a busy voice is cut and reused (round-robin). The fallback (not loaded yet) uses `FlameAudio.play` and disposes that player after the clip; failures decrement `oneShotsAlive`. A mode switch during loading disposes the stale voices, and a failed `create` disposes partial players. `test/qa/sfx_player_leak_test.dart` (my A1, plus 3) passes: no players created at play time for preloaded SFX, UI and whistle; no leak for catches before the pools load; clip lengths in `Sfx.clipMs` match the WAV assets.

## New risks from the fix (no defect; owed device check)
1. Resident players: 32 SFX/UI (16 x 2) + 42 whistle (42 x 1) = 74 at preload, plus 42 note players per scale mode (7 notes x 2 files x 3). Peak is about 116 native players (the old mode's 42 are disposed on a mode switch). The clips are tiny (22.05 kHz 8-bit mono, under 1.3 s), so sample memory is small. Whether 116 players is cheap on a low-end phone is not measurable here. Check on a device: idle memory after boot and after the first span, and no audio dropouts.
2. Startup cost: `preload()` is fire-and-forget (`cable_harp_app.dart` line 49) and never blocks first frame, but it makes about 74 x 3 sequential platform-channel calls after boot, and `prepareMode` makes 42 x 3 more at span start. Emulator smoke on API 24 and 34 passed with this load. A catch before loading finishes uses the one-shot fallback (correct, no leak, but cold and slower). Same exposure as attempt 1 for the first span on slow devices.
3. Voice cut-off: a voice that is still busy is stopped and restarted. Three voices per note and two per SFX make this unlikely in normal play. Rapid taps on UI sounds could clip an earlier tap, which is harmless.
4. Plucks use `stop()` after 480 ms rather than the previous AudioPool stop. Behaviour is equivalent; not audible-tested here.

## Acceptance criteria
Attempt 1 results stand for all of them: 1 to 5 and 7 to 12 pass. D1 is closed, so 14 now passes.
- AC 6 latency: code path passes; **measurement owed**. The fix adds no work at tap time beyond the existing `setVolume` + `resume` (a `stop` first only if the voice is busy). Needs tap-to-sound on a physical low-end device and 20 fast consecutive catches with no dropped notes.
- AC 13 performance: partial. Boot-and-tick and the 4 ms/frame span 30 test pass. 60 fps on a low-end device is owed.
- Late-span tightness (spans 25 to 30 feel fair at +-90 ms) is a feel check owed on a device.

## Owed before publish (device, free tier)
1. Tap-to-sound latency and 20 fast catches (AC 6).
2. 60 fps, idle memory and audio dropout check on a low-end device, with the 116-player footprint in mind (risk 1).
3. Late-span tightness play-through on a device.
4. Exported WAV opens in a standard player.
Firebase Test Lab can take items 1 and 2 once the Founder creates Firebase.

# Attempt 1 (history, FAIL)


## Attempt 1 record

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
