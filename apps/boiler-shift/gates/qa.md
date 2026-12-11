---
gate: qa
app: boiler-shift
verdict: PASS
reviewer: qa
date: 2026-12-06
attempt: 4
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

---

# Attempt 2 (commit 3473b75, 2026-12-06)

## Verdict
**FAIL.** Both attempt-1 defects are fixed, and the crank art now meets precheck C2. The new crank stance causes a new defect: at 28 of the valve/facing combinations, the stance puts Ebba over air. She hangs there for the whole crank and then drops to the catwalk below.

## Checklist results
- [x] `dart format --set-exit-if-changed lib test`: clean.
- [x] `flutter analyze`: no issues.
- [!] `flutter test`: the committed suite (103 tests, including the attempt-1 QA tests) all passes. With the new QA test, the count is 103 passed and 1 failed (`test/qa/crank_stance_test.dart`).
  - I checked that the attempt-1 QA assertions were not weakened. These are unchanged: jaw on the valve tile, at least 50 % of the wheel visible, identical wrench pixels, the 1.3x and 2.0x text cases, and the robustness checks.
  - The builder added a "fair start" crank test in `rooms_test.dart`.
  - The builder also added a 1 s settle to the banner sweep in `ads_policy_test.dart`. This waits out the overscroll stretch before the banner is measured. The ≥ 32 dp check itself is unchanged, so it is accepted.
- [x] app-ci run 47640340471 (3473b75):
  - `build` (debug APK) passed.
  - `emulator-smoke` passed on API 24 (pid 4023) and on API 34 (pid 3562), still running after 20 s.
  - `release-manifest` passed. The permissions are unchanged: AD_ID, INTERNET, FOREGROUND_SERVICE, ACCESS_NETWORK_STATE, WAKE_LOCK, ACCESS_ADSERVICES_AD_ID/ATTRIBUTION/TOPICS, plus the app's own DYNAMIC_RECEIVER_NOT_EXPORTED permission.
  - `release-guard` failed, which is expected: the IDs, privacy URL and signing are still placeholders, which are Founder items.
  - The run's overall "failure" comes from release-guard alone.

## Re-checks
- **Crank art vs precheck C2: PASS.** Ebba now stands 7 px beside the valve. The wrench reaches down, and its jaw (15, 20) sits on the nut. The wheel is fully visible and turns. The wrench pixels are identical in all 4 crank frames, so it never swings. In every other pose the wrench is carried over the shoulder. No hammer exists, and no frame shows a strike. Checked by compositing the sprite sheet with the valve tile in both facings.
- **Text at 2.0x: PASS.** The Shift select tiles now grow with the text scale. No overflow at 568x320 or 640x360 at 1.3x or 2.0x.
- **Changed rooms 9–30 and Overtime: PASS.**
  - All 31 files pass the room rules: size, flat catwalks, at least 3 off-axis gauges, no top-centre goal, no four-tier layout, mirror match under 60 %, pairwise match under 80 %, and every valve reachable.
  - No hazard ever moves downward (data test plus random play over every room).
- **Difficulty: OK on paper.** Slack is measured with the QA tour model: the fastest gauge's 0→95 % time minus the shortest closed tour of all valves plus cranks.
  - Shifts 11–20: 27–45 s of slack.
  - Shifts 21–30: 12–23 s of slack.
  - Shift 23 is still the tightest at 12.4 s (up from 9.6 s). Shift 27 has 13.5 s. Shift 30 has 17.0 s and needs a bleed about every 7.8 s.
  - A human playtest of shifts 23, 27 and 30 is still advised.

## Defects
1. **The crank stance floats Ebba over air, then she drops.**
   - What is wrong: `ShiftSim._player` always snaps x to `valve centre − facing × crankStance`, without checking support. When she faces away from the catwalk at an edge valve, she cranks standing in mid-air. Once the crank ends, the normal support check drops her to the floor below. The player loses the position the room was designed around. Ebba can turn on the spot at a valve, so either facing happens in normal play.
   - Where it happens: 28 cases, found by `test/qa/crank_stance_test.dart`. Examples:
     - shift 6 gauge 1, facing right: falls from row 14 to row 21.
     - shift 10 gauges 2 and 3.
     - shift 12 gauge 0.
     - shift 17 gauges 1 and 5.
     - shift 23 gauge 1.
     - shifts 24, 25 and 27.
     - Overtime gauges 0 and 5.
   - Fix: pick the stance side that has catwalk support. If the side behind her has no support, flip her facing to the supported side, or fall back to the valve centre with a mirrored crank frame. The jaw must stay on the nut in both cases, and the attempt-1 crank tests must still pass. Then make `crank_stance_test.dart` pass.
   - Owner: game-builder.

## Notes
- New QA test, not committed: `apps/boiler-shift/app/test/qa/crank_stance_test.dart`.
- Snapping into the stance moves Ebba by up to 12 px in a single step. This is cosmetic, but the builder could lerp it over about 80 ms.
- Cases where the crank was cut short at t = 0 by a timed hazard are not counted as defects. There were 4: soot or fuse at shift 23 gauge 3, shift 24 gauge 0, shift 30 gauge 6, and Overtime gauge 0.
- The low-end profile run and hand play are still not done.

---

# Attempt 3 (commit 292535d, 2026-12-06)

## Verdict
**PASS**: the attempt-2 defect is fixed, every automated check is green, and nothing new was found.

## Checklist results
- [x] `dart format --set-exit-if-changed lib test`: clean.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 105 passed, none skipped or failing. This includes all four QA files (`test/qa/`).
  - The QA tests are byte-identical to the versions QA wrote, so none was weakened.
  - The builder added a content test: every valve has catwalk on at least one side, which the crank stance needs.
- [x] app-ci run 47641237318 (workflow_dispatch, 292535d):
  - `build`: success (debug APK built).
  - `emulator-smoke`: success on API 24 (pid 4089) and API 34 (pid 3537), still running after 20 s.
  - `release-manifest`: success, with the same 9 permissions as attempt 2.
  - `release-guard`: failure, which is **expected**. The same 6 placeholder items remain (privacy URL, 4 AdMob IDs plus the App ID, upload-key signing); these are Founder items RP-1/3/4.

## Re-checks
- **Crank stance: PASS.**
  - `ShiftSim` now takes the stance on the side that has catwalk under it, and turns Ebba round if needed. The mirrored crank frame keeps the jaw on the nut.
  - Support is checked at stance x ± 2 px, which is the column next to the valve. This matches the new content test.
  - The valve-centre fallback is never reached in shipped rooms.
  - `crank_stance_test.dart` passes: no falls in any valve/facing combination across all 31 rooms.
- **Crank art vs C2: PASS.** The crank tests are unchanged and still pass: jaw on the valve tile, wheel visible, wrench pixels identical across frames, no hammer, swing or strike frames.
- **Rooms and difficulty:** unchanged since attempt 2 (no asset diff from 3473b75), so the attempt-2 results still hold.

## Notes for the Orchestrator and the next gates
- Still not done (no device or human available):
  - The low-end cold-start and jank profile run.
  - Hand play of shifts 23, 27 and 30, the tightest shifts at 12–17 s of slack.
  - Neither is a checklist failure, but schedule both before listing.
- FOREGROUND_SERVICE in the merged manifest is for compliance-gate to confirm.
- The live web check on "Ebba" is still with uniqueness-auditor and legal-screen.

---

# Attempt 4: delta (commit 992fc5e, 2026-12-06)

## Verdict
**PASS.** The self-scald fix and the wall-vent timing changes cause no regressions, and every automated check is green.

## Checklist results
- [x] `dart format --set-exit-if-changed lib test`: clean.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 106 passed, none skipped or failing.
  - The `test/qa/` files are unchanged since attempt 3 (no diff from 292535d).
  - The builder added a test: a bleed never scalds the player who opened it, for every valve and both facings.
- [x] app-ci run 47670502455 (workflow_dispatch, 992fc5e):
  - `build`: success.
  - `emulator-smoke`: success on API 24 (pid 4170) and API 34 (pid 3553), still running after 20 s.
  - `release-manifest`: success, with the same 9 permissions.
  - `release-guard`: failure, which is **expected**. The same 6 placeholder items remain, for the Founder (RP-1/3/4).

## Re-checks
- **New crank behaviour: PASS.**
  - Ebba now cranks on the side away from the valve's jet, facing the valve. She uses the jet side only when the away side has no catwalk.
  - On the jet side she is immune to her own jet until she is out of it or it stops. The immunity clears on the first step she is not in it.
  - When she cranks from the away side she is never in her own jet. In that case the jet still blocks the catwalk, and walking into it still scalds her.
  - Other gauges' jets still scald her.
- **Crank stance stays on the catwalk: PASS.** `crank_stance_test.dart` passes: no falls in any valve/facing combination across all 31 rooms. `crank_render_test.dart` (jaw on the nut, wheel visible, wrench never moves) also passes.
- **Changed shifts 16, 23, 24 and 26: PASS.**
  - Only one wall-vent phase changed in each room, each now 2.0. Tiles and gauges are unchanged, so the room rules and asymmetry still hold (content tests green).
  - Slack in the tour model is unchanged, because vent phase does not affect it:
    - shift 23: 12.4 s (still the tightest)
    - shift 24: 19.7 s
    - shift 26: 22.7 s
    - shift 16: 44.7 s
- n/a The store feature graphic and listing files are outside the QA scope; they belong to the growth-publisher, uniqueness and legal gates.

## Notes
- **For product-spec to ratify (not a defect):** 28 of the 151 valves sit at a catwalk end whose only catwalk side lies in the jet's path. There Ebba cranks from the jet side and is immune to her own jet for as long as she stays in it. So she can walk out along her own jet, which deviates from "touching a jet any other way scalds". Without this, the scald could not be avoided, so the choice is reasonable, but it should be written into spec.md "Rules". Examples: shift 6 gauge 1, shift 23 gauge 1, Overtime gauges 0 and 5.
- Still open, as before: the low-end profile run and hand play of shifts 23, 27 and 30.
