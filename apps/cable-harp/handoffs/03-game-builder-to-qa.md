# Handoff 03: game-builder → qa

- **App:** `cable-harp` · **Stage:** build → qa · **Date:** 2026-12-07

## Delivered
- `apps/cable-harp/app/`: the game, scaffolded with `python3 scripts/new_app.py cable-harp --name "Cable Harp" --kind game` (Flame starter, ads on `studio_core`, Google test ad IDs only).
- `app/lib/game/engine/`: pure-Dart rules. `swing_sim.dart` (pendulum, reach, tuck, clean window, combo, falls, lanyard reel, Safety Line, hints), `span.dart` (bays, hangers, fog, cradles, wind), `span_rules.dart` (the C3 rules + reachability), `long_span.dart` (bay layout + seeded Long Span), `scoring.dart`, `melody.dart`, `modes.dart`.
- `app/lib/game/render/`: `sheets.dart` (atlases, fixed `drawRawAtlas` batches and point buffers), `span_painter.dart` (whole frame + HUD staff strip, no per-frame allocation). `app/lib/game/cable_harp_game.dart` (Flame host, camera, sim events → audio/haptics).
- `app/lib/game/audio/`: `game_audio.dart` (one interface; `FlameGameAudio` = per-mode low-latency `AudioPool`s for plucks/chords, `FlameAudio.bgm` for loops, Music/SFX toggles), `melody_player.dart` (replay + title whistle), `wav.dart` (Dart WAV mixer for Share WAV).
- `app/lib/features/`: Title, Bridge map, Play, Melody card, Melodies, Settings (Music, SFX, beat offset slider + tap-along calibration, haptics, reset, studio tiles, credits), ads (`ad_breaks.dart`, `rewarded_offer.dart`), progress store.
- `app/assets/levels/span_01..30.json` + `long_span.json`, authored with `app/tool/make_spans.dart` (fixed seeds).
- Art and audio copied from `art/` and the rendered WAVs; `pubspec.yaml` registers `assets/levels/`, `assets/images/`, `assets/audio/`, `assets/palette.json`. Launcher mipmaps replaced by asset-art's. Manifest has `sensorLandscape`.
- `apps/cable-harp/ASSETS.md`: asset-art rows kept; level files, the authoring tool and dependency licences appended.

## Definition of done (met?)
- [x] `dart format` clean, `flutter analyze` no issues, `flutter test` **143 passing**, `python3 scripts/validate_repo.py` passes.
- [x] Boot-and-tick Flame test (`test/app/game_test.dart`).
- [ ] `flutter build apk --debug` and the emulator smoke run: no local Android SDK. These come from app-ci; see the result below.
- AC coverage in tests:
  - AC 1: `test/qa/hero_colour_test.dart`. Green hues < 15 %, the most common colour is not green, oatmeal is the dominant fill once the ink outline is skipped.
  - AC 2 and AC 10: `test/qa/copy_scan_test.dart`. Scans lib, assets, Android res, `../audio`, `../store`.
  - AC 3: `test/content/spans_test.dart`. Checks 30 files and 20 Long Span seeds over their first 60 cables, plus the difficulty-curve table. `test/engine/bot_test.dart`: a scripted player clears all 30 spans with 0 falls, and the Long Span on 5 seeds.
  - AC 4: seeded phrase tests in `melody_test.dart`. No tune literal anywhere.
  - AC 5: `test/engine/rules_test.dart`.
  - AC 7: `melody_test.dart`. Keep caps at 20, replay equals the run's events, Share WAV is 16-bit mono PCM, ≤ 30 s, and needs no permission (share_plus from cache).
  - AC 8: `test/app/first_60_seconds_test.dart`.
  - AC 9: `test/app/ads_policy_test.dart`. Banner sweep at 3 sizes × 2 text scales, interstitial pacing, share-sheet rule, offer sheet with equal buttons 32 dp apart, cancel, no fill.
  - AC 12: WAVs re-rendered from `audio/sounds.json` with `scripts/chiptune.py` came out byte-identical (175/175, checked 2026-12-07). Toggles are covered in `screens_test.dart`.
  - AC 13: `game_test.dart`. Span 30 (26 cables, fog, wind, 2 cradles) runs sim + paint at ≤ 4 ms a frame with zero buffer overflow. The 60 fps low-end device run itself is QA's.

## Open issues / risks
- **AC 6 latency (QA item) is not measured.** There is no device or emulator here. Notes play through `AudioPool` in `PlayerMode.lowLatency` (SoundPool), preloaded per mode at span start, behind `GameAudio`. If tap-to-sound is over ~50 ms or notes drop in 20 fast catches, raise the platform-core request (docs/retro-audio.md "Revisit trigger"); only `FlameGameAudio` changes.
- **Spec deviations and tuning calls** (proposals to product-spec where noted):
  1. **Span length.** A fluent scripted player clears spans in 15–85 s (span 1 ≈ 15 s; with 6 s per cable ≈ 45–60 s). The spec says 60–180 s. Cable counts follow the table exactly, so first-time players land nearer the band than the bot. *Proposal:* restate the band as "30–120 s for a new player", or add cables.
  2. **Tuck release.** +10 % speed within 0.2 s of an apex is implemented exactly. Speed near the apex is low, so the tuck mostly adds height. The "gaps that need a tuck" in spans 11–30 are wide gaps that a full swing reaches, and the tuck helps. Reachability is checked *without* the tuck. *Proposal:* "gaps that reward a tuck release".
  3. **Swing upkeep.** Halvard kicks to keep his swing near 86° (auto-pump). After a catch his gloves slide down to at least 70 % of the cable. Without these a player could stall on a short cable near a tower. The spec is silent on both.
  4. **Cradles** knock Halvard only in flight. A cradle rolls over the clamp of a held cable. Knocks while hanging were unavoidable at full swing. A knock bounces him back, and he may re-grab the same cable.
  5. **Gusts** alternate direction. Headwind gusts are 60 % of the tailwind force.
  6. **Span ends.** Spans 10, 20 and 30 end at the last tower with the anchorage block beyond it, tied by a backstay. The card says "Anchorage reached". The other spans end at a tower. No span ends at a bell.
  7. **Offer sheet buttons** read "Watch ad" / "Not now", as the Orchestrator brief asks. The spec table says "No thanks".
  8. **Melody timing.** Replay and Share WAV keep the run's order, pitches, chord tones and rests, and the gaps between them. Silences longer than 2 beats are shortened to 2 beats. Share WAV is cut at 30 s.
  9. **Span 1 stars.** The clean % counts only catches made after the drums start (25 s).
  10. **HUD hints** sit in a 9 px second row of the HUD strip, under the staff. Nothing else is drawn over the field. Pause is in the right gutter, outside the integer-scaled field.
  11. **Mode preview** is offered only for the first locked mode (Dorian, then Mixolydian). It does not record stars or unlock anything.
- The content count is 30 spans + Long Span. The Orchestrator already accepted this ("same call as Boiler Shift").

## CI (app-ci, slug cable-harp, emulator + release_inspect)
- See the run linked in the commit thread. The result is recorded below by game-builder after the run.

## Asks of the receiver
1. Run `checklists/qa-release.md` on the app-ci APK and emulator profile. Record the AC 6 latency method and number in `gates/qa.md`, and do 20 fast consecutive catches on span 1 or 2.
2. Check visually at 1×: Halvard is upright with no hunch (AC 1), and gulls and cradles are faceless. Check fog readability in spans 11+.
3. Check 60 fps on the low-end profile on span 30 (AC 13).
4. Play span 1 cold as a new player and confirm the first 60 s, the hint order, and that the drums fade in at 25 s.
5. Check that Share WAV opens in a standard player on the emulator and that no permission prompt appears.
