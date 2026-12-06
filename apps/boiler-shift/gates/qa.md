---
gate: qa
app: boiler-shift
verdict: FAIL
reviewer: qa
date: 2026-12-06
attempt: 1
---

# QA gate: Boiler Shift

## Verdict
**FAIL**: the crank as drawn breaks precheck C2 / spec AC 2. While cranking, Ebba stands on the valve and hides all of the valve wheel (0 of 31 pixels visible), and the wrench jaw is drawn in mid-air 3 px right of and 3 px above the valve tile. The text also overflows the Shift select tiles at 2.0x font scale. Everything else is green: format, analyze, the builder's 91 tests, the debug APK build, and the emulator smoke test on API 24 and API 34.

## Checklist results (`checklists/qa-release.md`, commit 3d5721f)
Automated
- [x] `dart format --set-exit-if-changed lib test`: clean, also with the QA tests added.
- [x] `flutter analyze`: no issues.
- [!] `flutter test`: the builder's suite has 91/91 passing with none skipped. With the QA tests added it is 98 passed and 4 failed (`test/qa/crank_render_test.dart` x2, `test/qa/small_screen_test.dart` 2.0x cases x2).
- [x] `flutter build apk --debug`: built in app-ci run 47615606872, job `build (boiler-shift)` (https://github.com/VedroxLabs/ai-app-studio/actions/runs/47615606872).
- [x] app-ci emulator smoke test: passed on API 24 and API 34. On both, the app was launched by monkey and was still running after 20 s (pids 4031 and 3534).

Required tests exist
- [x] Boots to Title (`test/app/screens_test.dart`).
- [x] Every spec screen is reachable: Title, Shift select with briefing and preview, Shift, Results, Settings.
- [x] Consent completes before ads initialise, and there are no ads without consent (`ads_policy_test.dart`).
- [x] No ad on the first screen of the first session (Title test, plus the scripted first 60 s).
- [x] Interstitial: every 2nd completed shift, at least 180 s apart, never in the first session, never mid-shift, only on leaving Results.
- [x] Game boots and ticks (FlameTester); levels load from JSON.

Manual / judgement
- [!] Acceptance criteria, see below. AC 2 fails.
- [x] Back: Shift pauses (and a second back resumes). Results ignores back for 600 ms, then goes to Menu. On the burst card back does nothing, which is acceptable because Clock out and Spare are both shown.
- [!] Text at 1.3x passes on 568x320 and 640x360 for every screen. At **2.0x**, the Shift select tiles overflow by 24 px (see defect 2).
- n/a Dark mode: the app is dark-only.
- [x] Offline: there is no network content. Ads fail silently and the rewarded flow shows "No ad right now".
- [x] Settings has the StudioSettingsTiles: privacy policy, privacy options and licences.
- [x] No placeholder or debug UI found.

Performance
- [x] Sim plus paint with 7 gauges and every jet on is well under budget (`performance_test.dart`). The fixed step has no per-frame allocation, and the dt clamp is 0.25 s (QA test).
- [ ] The cold start and jank profile run on a low-end emulator profile was **not run**: app-ci has no profile job. This is not counted as a defect, but it must be done before listing.

## Acceptance criteria (spec.md)
1. Name [C1]: **PASS** for the app. "Ebba Fenwick" is in credits, and there is no "Ida" in lib, levels or store. The live web check is still open with uniqueness-auditor and legal-screen.
2. No swing [C2]: **FAIL**. The wrench never swings: the wrench head pixels are identical in all 4 crank frames, and no sheet has a hammer, swing or strike frame. But it is not on the nut, and the turning wheel is not visible. See defect 1.
3. No falling hazards [C3]: **PASS**. The data test and the sim test pass. QA added random play over all 31 rooms for each room's full length (Overtime 240 s): no hazard ever had vy > 0. Soot is horizontal, jets are horizontal or upward, belts carry nothing, and hazards are faceless (hazards.json).
4. Rooms [C4]: **PASS**. All 31 files exist. Size, flat catwalks, at least 3 off-axis gauges, no top-centre goal and no four-tier layout all pass. Mirror match is under 60 % and pairwise match under 80 %. Every valve is reachable with jets off.
5. Rules: **PASS** (burst, 0.6 s crank, 2 s jets, +3-tile hop, scald knockback with 1.2 s stagger, stars).
6. First 60 s: **PASS**. Scripted from cold start to Results: no burst before 60 s and no ad.
7. Ads: **PASS**.
   - No ad widget on the Shift screen. Banners sit in the content with at least 32 dp clearance (sweep at 4 sizes x 1.0/1.3).
   - Rewarded goes through an offer sheet with "Watch ad" / "Not now". "Not now", back or a tap outside makes no ad request. Unavailable shows "No ad right now".
   - Spare Gauge is once per attempt and nothing is stored.
   - Test IDs only (`AdUnitIds` defaults; the manifest App ID falls back to Google's test ID).
8. Copy [C5]: **PASS** (scan test, plus a QA grep of lib, levels and store).
9. Art [C6, C7]: hazards are faceless (**PASS**). Palette and icon are for the compliance, uniqueness and legal gates.
10. Performance: **PASS** on unit timing. The emulator profile run is still open, see above.
11. Safety: **PASS**. Sparks change at most 3 times a second, and there is no full-screen flash. The burst HUD is a 9 px red bar, not a flash.
12. The checklist: **FAIL** (AC 2 and 2.0x text).

## Evidence
- Worktree at 3d5721f, Flutter at /home/user/sdk/flutter/bin. Format exit 0, analyze clean, `flutter test` gave "+91: All tests passed!" before the QA tests and "+98 -4" after.
- `test/qa/crank_render_test.dart` puts Ebba where `ShiftSim` puts her while cranking (x = valve centre, feet on the catwalk). `RoomPainter._drawEbba` draws her at (x-8, y-24) after the tiles. The result is jaw (15,12) at (83.5, 156.5) against valve tile x 72-80, y 160-168 (shift 1 gauge 0), and the valve frames are 100 % covered by opaque Ebba pixels. A composite in the QA scratch area confirmed it: the wrench points into empty air beside her chest.
- `test/qa/small_screen_test.dart` at 568x320 and 640x360, with 2.0x text, gives "RenderFlex overflowed by 24 pixels" at `lib/features/shifts/shift_select_screen.dart:179`. The grid uses a fixed `mainAxisExtent: 76`.
- `test/qa/robustness_test.dart`: random input over all 31 rooms with no exception, Ebba in bounds, no downward hazard. A 30 s frame gap runs at most 0.25 s of game time. The event queue is capped at 64. All pass.
- app-ci run 47615606872 (workflow_dispatch, emulator + release_inspect, 3d5721f):
  - `build`: success (analyze, test, debug APK).
  - `emulator-smoke` API 24 and API 34: success.
  - `release-manifest`: success. Release APK permissions: INTERNET, ACCESS_NETWORK_STATE, WAKE_LOCK, AD_ID, ACCESS_ADSERVICES_AD_ID/ATTRIBUTION/TOPICS, and **FOREGROUND_SERVICE** (merged from a dependency; for compliance-gate to confirm).
  - `release-guard`: failure, which is **expected**. The privacy URL, the five AdMob IDs and the upload-key signing are still placeholders (RP-1/3/4, Founder items). This is not a QA defect.
- Audio: `FlameGameAudio` uses `flame_audio` with the pre-rendered WAVs, and errors are swallowed (`preload().catchError`).
- Difficulty, from the QA tour model (`/tmp/claude-0/-home-user/a44d0fdb-6d57-5881-8c23-86986be334f2/scratchpad/tools/tour.py`, not committed: Dijkstra over walk, ladder, jump and drop moves, shortest closed tour of all valves plus 0.6 s per crank, compared with the fastest gauge's 0→95 % time):
  - Shift 30 needs a bleed every 7.7 s. Its minimum tour is 22.5 s against a 41.9 s limit, so 19 s of slack.
  - Tightest is **shift 23**: a 28.7 s tour against 38.3 s, only 9.6 s of slack before any jets, scalds or vent timing.
  - Every shift is feasible on paper, and slack falls steadily from 59 s (shift 1) to 10–22 s (shifts 21–30). Shift 23 (and probably 27) needs the human playtest the builder asked for.

## Defects
1. **Crank art is off the nut and hides the valve wheel (AC 2 / precheck C2).**
   - What is wrong: during `Pose.crank`, Ebba is centred on the valve tile. The jaw anchor (15,12) lands outside the valve tile, and her body covers 100 % of the turning wheel. So the rendered frame shows the wrench "off the valve nut mid-action", and the wheel is not "visibly turning".
   - Fix: offset Ebba while cranking so she stands beside the valve. Facing right, sprite left = valve centre − 15 + 0.5. Mirror this when facing left. Lower the jaw so it sits on the nut (valve tile rows, feet − 8 … feet). Then make `test/qa/crank_render_test.dart` pass: jaw on the valve tile in every room tested, and at least 50 % of the valve pixels visible in every crank frame. Keep the "wrench pixels identical" invariant.
   - Owner: asset-art for the crank row and jaw in `ebba.png`/`ebba.json`; game-builder for the offset in `RoomPainter._drawEbba` and/or `ShiftSim` crank x.
2. **Shift select tiles overflow at 2.0x font scale.**
   - What is wrong: a fixed 76 px tile height overflows by 24 px at 568x320 and 640x360. Android 14+ allows 200 % font.
   - Fix: size the tiles from the text scale, or clamp the tile text with `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5)` inside the tile. Then make `test/qa/small_screen_test.dart` pass at 2.0x.
   - Owner: game-builder.

## Notes
- QA tests were added (uncommitted) under `apps/boiler-shift/app/test/qa/`: `crank_render_test.dart`, `small_screen_test.dart` and `robustness_test.dart`. The builder must commit them with the fix and must not weaken them.
- At 568x320 the field drops to 2 physical px per field px (about 0.76 dp per px; Ebba is about 18 dp tall). That is legal integer scaling, but it is small. Product-spec could consider narrower gutters.
- Not done by QA (no device or human): hand play of shifts 1, 11 and 30, and the low-end profile run. Re-test on attempt 2.
