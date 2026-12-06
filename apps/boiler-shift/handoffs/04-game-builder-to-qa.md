# Handoff 04: game-builder → qa

- **App:** `boiler-shift` · **Stage:** build → qa · **Date:** 2026-12-06

## Delivered
- `apps/boiler-shift/app/`: Flutter + Flame game scaffolded with `scripts/new_app.py --kind game`.
  - Rules as pure Dart in `lib/game/engine/` (gauges, crank 0.6 s, 2 s jets, steam hop +3 tiles, scald 1-tile knockback + 1.2 s stagger, soot lanes, fuse boxes, belts, hatches, Overtime, stars and score).
  - Allocation-free renderer (`lib/game/render/`): static room recorded once, moving sprites through fixed `drawRawAtlas` batches, mirrored sheets made at load.
  - Screens: Title, Shift select (+ briefing / opt-in Shift preview), Shift, Results card, Settings.
  - Audio via `flame_audio` with asset-art's pre-rendered WAVs (`docs/retro-audio.md` option A), behind `GameAudio`.
- `apps/boiler-shift/app/assets/levels/`: 30 shifts + `overtime.json`, from `app/tool/gen_rooms.py` (shift 1 hand-laid).
- `apps/boiler-shift/ASSETS.md`: level files, generator and new dependencies appended.

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test`: clean.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: all pass (boot-and-tick Flame test, room rules AC 4, no downward hazard AC 3, rules AC 5, scripted first 60 s AC 6, ad rules and banner clearance sweep AC 7, copy scan AC 8, performance AC 10).
- [ ] `flutter build apk --debug`: not run here (no Android SDK in this environment). Needs the app-ci run.
- [x] Test ad IDs only (starter manifest placeholder); no data collected by our code; no permissions added.

## Open issues / risks
- **Spec gaps filled by the builder:** a valve takes a crank only at ≥ 10 % pressure (stops farming 100-point bleeds on an empty gauge); after a stagger there is 0.6 s of scald immunity (no chained scalds); "completed shift" for the interstitial count means reaching the whistle (or ending an Overtime run), not a burst; floor vents run on a timer (on 1.5–1.6 s per 3–4 s) and also appear in shift 1, because its first 60 s asks for one.
- **Tuning:** late shifts need about one bleed every 8 s (shift 30). This needs a human playtest; rates live in `tool/gen_rooms.py`.
- **Performance:** the 60 fps low-end check is a profile run on the emulator. Unit timing: sim + paint for 7 gauges with all jets on is well under 4 ms a frame.
- The live web check on "Ebba" is still with uniqueness-auditor / legal-screen (characters.md).

## Asks of the receiver
1. Run `checklists/qa-release.md`, including the app-ci APK build and emulator smoke test (API 24 and 34) and a profile run of shift 30 / Overtime.
2. Play shifts 1, 11 and 30 by hand and check the controls feel and the difficulty.
3. Write `apps/boiler-shift/gates/qa.md`.
