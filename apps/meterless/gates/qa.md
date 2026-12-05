---
gate: qa
app: meterless
verdict: FAIL
reviewer: qa
date: 2026-12-05
attempt: 1
---

# QA gate: Meterless

## Verdict
**FAIL** at e03eea2 because of two Major defects:
- **Rewarded honesty:** the player can sit through a Spot meter ad and get nothing.
- **Contact-sheet render:** Keeper frames develop as blown-out white or blocked black, which contradicts the grade, the spec's render rule [B2] and the game's own "Film latitude" field note.

Everything else is green:
- The automated suite passes locally and on CI: 121 builder tests plus 25 new QA tests, all passing.
- The debug APK builds on CI.
- The app launches and survives 20 s on API 24 and API 34.
- Ad placement and frequency are correct.
- The content follows the difficulty table.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 48 files, 0 changed. Still 0 changed with the QA tests added (53 files).
- [x] `flutter analyze`: No issues found, QA tests included.
- [x] `flutter test`: 146 passed, 0 failed, 0 skipped. That is the builder's 121 plus 25 QA tests in `test/qa/`.
  - The 3 defect tests below fail and are kept out of the suite (report only, see Evidence).
- [x] `flutter build apk --debug`: success on CI run 47559204028, job "build (meterless)": format 0 changed, analyze clean, "121 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47559204028
  - It could not be built locally because this sandbox has no Android SDK.
- [x] `app-ci` emulator smoke test (same run): launched and still running after 20 s.
  - API 24: success (job 145797784294)
  - API 34: success (job 145797784323)
- The run is on branch head 2ed5391. `git diff e03eea2 2ed5391 -- apps/meterless packages .github/workflows` is empty, so the result is equivalent to e03eea2.
- The first two meterless dispatches were cancelled because `cancel-in-progress` shares a concurrency group with other apps' dispatches on the branch (runs 47557067653 and 47557966282). See Notes.

### Required tests exist
- [x] **Boots to Home:** `screens_test` "boots to Home with real assets (cold start)".
- [x] **Every screen in spec.md reachable:** Home, Roll select, Shoot, Contact sheet, Field notes and Settings.
  - Covered by `screens_test` and by the QA test `qa_session_ads_sweep_test`, which drives the real `MeterlessApp` shell through the UI only.
- [x] **Consent before ads:** `ads_policy_test` asserts the order `gatherConsent → canRequestAds → ads.initialize`, and that ads never initialise without consent.
- [x] **No ad widget on the first screen of the first session:** `ads_policy_test`, plus the QA first-session journey (bannersCreated 0, interstitialsShown 0).
- [x] **Interstitial frequency cap:** `ads_policy_test` covers the ≥ 90 s spacing, no interstitial in the first session and none mid-roll.
- [x] **Game boots and ticks, and levels load from JSON:** `game_test`.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] **Back button.** QA test `qa_back_and_flow_test` covers each case:
  - Rolls, Field notes and Settings pop to Home.
  - Shoot on frame 1 leaves at once.
  - Shoot mid-roll asks first: "Keep shooting" keeps the frame, and "Leave" records nothing.
  - On the Contact sheet, back goes Home once, through the interstitial check.
  - On the Re-shoot screen, back returns to the sheet and spends the use. This is accepted behaviour; the frame keeps its first result.
- [x] **1.3× text:** builder `layout_test` checks 320 × 640 at 1.0× and 1.3×.
  - It covers every screen, the film card, the spot reading on all four cameras, the 36-frame sheet and the reason sheet.
  - It runs with the Ahem test font, which is wider than Roboto.
- n/a **Dark mode:** light only (`ThemeMode.light`).
- [x] **Offline:** all content is bundled.
  - The daily roll is seeded only by the date (QA: 731 consecutive dates generate).
  - A rewarded request with no network shows "No ad right now. Nothing was used."
  - If content fails to load, the app shows a message instead of crashing.
- [x] **Settings:** `StudioSettingsTiles` (privacy policy, privacy options, licences), Credits, Sound, Haptics and Reset with confirmation. The privacy URL is the placeholder; the release guard flags it.
- [x] **No placeholder text or debug UI:** `debugShowCheckedModeBanner: false`. The only `debugPrint` is in `sfx.dart` on audio failure.

### Ad placement and frequency
- [x] **First session, no ad anywhere.** QA `qa_session_ads_sweep_test` plays the whole journey through the UI with ads ready: Home, Rolls, Field notes, Settings, then all of R1 shot at f/16 1/500, the sheet, Next roll and R2.
  - Result: `bannersCreated` 0, `interstitialsShown` 0, `rewardedRequests` 0.
- [x] **Later session: banners in the right places only.** Banners appear on Home, Roll select and Field notes. There is none on Settings, Shoot or Contact sheet (QA and builder tests).
- [x] **Banner spacing:** the builder sweep checks 32 dp plus the divider at 320/411 dp and 1.0×/1.3× text.
- [x] **Interstitials only on leaving the Contact sheet.** Exactly one shows when leaving the sheet after a full roll, and none during the roll (QA).
  - It is awaited before Next roll pushes the new Shoot screen, so it never lands mid-roll.
  - Pacing is ≥ 90 s (builder).
- [!] **Rewarded honesty:** opt-in only, the caps hold, and `unavailable` changes nothing. But the Spot meter can be watched for nothing (Defect 1).
- [x] **Rewarded loads still in flight.** These pass:
  - A second Spot tap while loading makes no new request.
  - Re-shoot: leaving with Home or system back while loading discards the late ad (`rewardedShown` 0, use not spent).
  - Other frames cannot start a second Re-shoot request.

### Difficulty curve and content
- [x] **Band table re-derived independently** (QA `qa_difficulty_content_test`):
  - Frames per roll: 4 / 8 / 12 / 24 / 36.
  - Full-stop dials on R1–15 and ⅓-stop from R16.
  - Hidden ±⅓ only from R26, and Field camera only before R26.
  - Box, Folder and Glass all appear in R26–35.
  - No Slide 100 before R16, B&W 400 first at R10, and Fast B&W 1600 only from R36.
  - Side/back light, shade and heavy overcast only from R6. Snow, sand and golden hour only from R16. Dusk, window and night only from R36.
- [x] **Every frame can be shot Perfect on its camera's grid:**
  - all 50 campaign rolls
  - 731 daily rolls (2 years; all four films occur; Field camera with ⅓-stop dials and no modifier, as accepted)
  - 3000 free-play seeds, covering all 16 film × camera pairings
  - edge seeds from the clock
  - No frame repeats within a roll. A daily roll at 23:59 matches the same date at 00:00, and the next date differs.
- [x] **The R1 coach line is honest:** every R1 frame's target is f/16 1/500.
- [x] **Content counts:** 50 rolls, 26 archetypes, 19 field notes.
  - The notes' stop offsets match the public EV table.
  - No "calculator", "exposure tool" or stray "meter" wording. The app name is exempt, as accepted.
- [!] **Content consistency:** R39 is titled "Fast film" and unlocks the "Fast film" note, but it is a B&W 400 roll, while Fast B&W 1600 already arrived at R36. Chapter titles also lag the bands. Defects 3 and 4, both Minor.
- **Difficulty note (not a defect):** R16 adds Slide 100, ⅓-stop dials, snow/sand and golden hour all at once, as the spec's band requires. That is the steepest step. Product-spec should watch the R16 star rate once live.

### Contact sheet: the "+2 on Slide 100 is nearly all white" question
- **Judgement: Slide 100 at +2 is correct.** It is a Miss, 1.5 stops past the film's +½ edge, and a slide two stops over really is close to blank film.
  - The frame stays readable through text. The tile shows "+2" and "Miss", and so does its semantics label ("Frame 1, +2, Miss").
  - The reason sheet says "2 stops over … Slide 100 holds ½ under / ½ over".
  - Every scene keeps at least one unclipped layer. QA `qa_contact_readability_test` passes.
- **The real defect sits underneath it (Defect 2).** The same rendering pushes frames that are still inside latitude to white or black. Measured near-white pixel share for clear-front-street (150 × 100 px):

  | Film | e | Grade | Near-white |
  |---|---|---|---|
  | Colour Neg 400 | +1⅔ | Keeper | 0.66 |
  | Colour Neg 400 | +2 | Keeper | 0.67 |
  | Slide 100 | +2 | Miss | 0.96 |

  - On bright-overcast-street, a Colour Neg +2 Keeper gains 97 % extra near-white pixels.
  - On the low side, a Colour Neg / B&W / Fast B&W −1 Keeper on night-street gains 66 % extra near-black.
  - The canonical AC 2 frame (f/16 1/125, "+2, Keeper") therefore looks blown: only the sky keeps any tone.
  - The player cannot tell a Keeper from a Miss by eye, and the sheet contradicts the "Film latitude" note ("holds … two stops over").

### Crash / ANR risks (code review)
- Low overall.
  - Corrupt prefs fall back to fresh data.
  - A content-load failure shows a message.
  - The generator has a guard, and every daily date and free-play seed tested generates without hitting it.
  - Pictures are disposed when the frame changes.
  - Rewarded calls are wrapped (`requestRewarded` never throws).
  - The interstitial is wrapped.
- **Minor:** in `AudioSfx`, `setPlayerMode` / `setReleaseMode` are not awaited and run outside the try. A platform failure there would be an unhandled async error. It would be logged, not fatal (Defect 6).

### Performance
- [x] **Builder `performance_test` passes** on the host: scene render ≤ 8 ms per archetype, first tile of a 36-frame sheet ≤ 500 ms, and a single record per frame with no per-tick allocation.
  - The Flame loop draws a cached Picture.
- n/a **Not measurable here:** AC 12's 60 fps on a low-end profile, cold start < 3 s and a jank-free profile run.
  - There is no device or profiling on the free tier, and the CI emulator only checks survival.
  - Open item for Firebase Test Lab. It does not drive this verdict.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Stays a game: no EV, meter or setting on Shoot (coach only on R1 F1); no CAMERA; wording | PASS | `stays_a_game_test`. CI release manifest permissions: AD_ID, INTERNET, ACCESS_NETWORK_STATE, WAKE_LOCK, FOREGROUND_SERVICE, ADSERVICES ×2 and the dynamic-receiver permission, all from the ads SDK. No CAMERA. |
| 2 | Scoring examples and inclusive latitude edges | PASS | `exposure_test` |
| 3 | Contact sheet: every frame, signed text tag, reason; goldens at −2/0/+2 | **FAIL** | Tags, reasons and goldens pass. The render rule fails: Keepers render clipped (Defect 2). |
| 4 | Content: 50 rolls per table, reachability, no repeats, ≥ 500 pairs, 26 archetypes, ≥ 12 notes | PASS | `content_test`, `qa_difficulty_content_test` (R39 naming is Minor Defect 3) |
| 5 | Progression: 50 % unlock, exact stars, daily after R5, free after R10, persistence | PASS | `progress_store_test`, `contact_sheet_test`. QA: a re-shoot that lifts a roll to 50 % unlocks the next roll and the note. |
| 6 | Daily roll: same date same frames, next date different, offline | PASS | `generator_test`, QA (731 dates, 23:59/00:00) |
| 7 | Rewarded: two buttons only, caps, no Re-shoot on daily, no carry-over, `unavailable` harmless, no currency | **FAIL** | Caps and messages pass. The Spot meter can be watched with nothing granted (Defect 1). |
| 8 | First 60 s scripted from cold start; no ad in the first session | PASS | `first_60_seconds_test`, `qa_session_ads_sweep_test` |
| 9 | Ads: interstitial only leaving the sheet, ≥ 90 s; no banner on Shoot or Sheet; 32 dp sweep | PASS | `ads_policy_test`, QA sweep |
| 10 | Art and IP: drawn in code, exact names, no brands | PASS | `stays_a_game_test` |
| 11 | Separation: no pinhole, reciprocity or grid; palette; feature graphic | PASS | `stays_a_game_test`. Feature-graphic composition is left to the uniqueness and legal gates. |
| 12 | Performance | PARTIAL | Host tests pass; 60 fps on a low-end device is not measurable on the free tier (open) |
| 13 | Layout: portrait, 1.3× at 320 × 640, ≥ 48 dp, boot-and-tick | PASS | `layout_test`, `game_test`, manifest `screenOrientation="portrait"` |
| 14 | `checklists/qa-release.md` | **FAIL** | Defects 1 and 2 |

## Evidence
- **Local runs** (Flutter /home/user/sdk/flutter, clean worktree at e03eea2): format 0 changed, analyze clean, `flutter test` +146 all passed (121 builder + 25 QA).
- **CI run 47559204028** (dispatch with slug meterless, emulator and release_inspect; ad_units banner, interstitial, rewarded):
  - build: success
  - emulator-smoke API 24 and API 34: success
  - release-manifest: success
  - release-guard: failure, by design. It lists PRIVACY_POLICY_URL, ADMOB_APP_ID, the BANNER, INTERSTITIAL and REWARDED IDs, and debug signing.
- **QA tests added** (passing; copied to `apps/meterless/app/test/qa/`, not committed):
  - `qa_rewarded_inflight_test.dart` (5)
  - `qa_session_ads_sweep_test.dart` (3)
  - `qa_back_and_flow_test.dart` (7)
  - `qa_difficulty_content_test.dart` (8)
  - `qa_contact_readability_test.dart` (2)
- **Defect tests** (failing, report only, not copied):
  - Defect 1, `defect_spot_honesty_test.dart`: shoot while the Spot ad loads, complete the load, then expect not (ad shown AND no reading AND "2 left this roll"). It fails because the ad is shown and nothing is granted.
  - Defect 2, `defect_keeper_render_test.dart`, test "Keeper frames: no unclipped layer renders as white or black". For every film × archetype × Keeper e ≠ 0, it fails when a layer in `normal` state renders at lightness ≥ 0.97 (base < 0.85) or ≤ 0.03 (base > 0.15). It fails with **506 cases**, for example `cn400 clear-front-street buildingLit e=3/3 → white` and `cn400 clear-front-street ground e=5/3 → white`.
  - Defect 2, test "AC 2 frame … +2 Keeper is not mostly white": near-white share < 0.25. Actual **0.670**.

## Defects (required if not PASS)
1. **Major: Spot meter rewarded ad can grant nothing.**
   - **What happens:** in `lib/features/shoot/shoot_screen.dart`, `_spot()` captures `frame = session.index` and grants only `if (session.index == frame)`. While the ad loads, the shutter and dials stay live, and `_shoot()` does not cancel the request. If the player presses the shutter during the load, the ad then shows in full and the reward is silently dropped. Nothing tells the player the ad is loading; only the Spot button greys out.
   - **Fix:**
     - Call `ctx.services.ads.cancelRewarded()` at the top of `_shoot()`, and also on dial-independent navigation.
     - Better: block Shoot while `_rewardBusy` with a modal "Loading ad… / Cancel" overlay, as float-rule does (studio_core `cancelRewarded`; system back acts as Cancel).
     - Give Re-shoot the same loading feedback.
     - Make the defect test pass: after the shutter, either `rewardedShown == 0` with `lateRewardedDiscarded == 1`, or the shutter is blocked.
   - **Owner:** game-builder.
2. **Major: Keeper frames develop clipped (contact-sheet render rule [B2]).**
   - **What happens:** in `lib/game/render/scene_colors.dart`, `shiftedColor` multiplies HSL lightness by `toneAt(stops+e)/toneAt(stops)`. That ratio saturates to 1.0 for mid and bright layers at +1⅔ to +2, and toward 0 for dark layers at −1. So layers the model marks `normal` (inside latitude) render as pure white or black. A Colour Neg +2 Keeper looks like a Slide +2 Miss, and night-street −1 Keepers go black.
   - **Fix:**
     - Map the layer's display value directly through the S-curve and compress the in-latitude range, so that the film's over and under edges land near, not at, white and black (for example ≤ 0.92 and ≥ 0.06 lightness). Keep pure #FFFFFF and #000000 for `clipped` and `blocked` only.
     - Add goldens for Colour Neg 400 at +2 (Keeper) and −1 (Keeper), next to the Slide ±2 Misses.
     - Make both defect tests pass.
     - Keep the current Slide +2 look for Misses. It is correct.
   - **Owner:** game-builder, with asset-art if the tone constants in `theme/scene_style.dart` change.
3. **Minor: R39 "Fast film" mismatch.**
   - **What happens:** in `assets/levels/rolls.json`, R39 is titled "Fast film" and unlocks the `fast-film` note but uses B&W 400. Fast B&W 1600 first appears at R36 with no note.
   - **Fix:** give the `fast-film` note to the first Fast B&W 1600 roll, or make R39 a Fast B&W 1600 roll. Regenerate with `tool/gen_content.py` and keep the pinned-frames test updated.
   - **Owner:** game-builder.
4. **Minor: chapter titles lag their bands.**
   - **What happens:** "Odd cameras" is chapter 4 (R31–40), but the cameras start at R26. "After dark" is chapter 5 (R41–50), but dusk and night start at R36.
   - **Fix:** retitle the chapters to match their content.
   - **Owner:** game-builder.
5. **Minor: no loading feedback for rewarded ads.** Covered by the fix for Defect 1.
6. **Minor: unhandled async audio setup.**
   - **What happens:** in `lib/features/audio/sfx.dart`, `setPlayerMode` / `setReleaseMode` are not awaited and run outside the try.
   - **Fix:** create the player and `await` both calls inside the existing try.
   - **Owner:** game-builder.

## Notes
1. **For the next QA attempt:** re-run the 3 defect tests (saved by QA outside the repo; the assertions are described under Evidence) and the 25 QA tests. Commit `test/qa/*` with the fix.
2. **Release guard:** run it with `ad_units=banner,interstitial,rewarded`. The default omits ADMOB_REWARDED_ID, and this app uses rewarded ads.
3. **CI concurrency:** all `workflow_dispatch` runs on the branch share one concurrency group with `cancel-in-progress`. Two meterless dispatches were cancelled by other apps' dispatches. Platform-core could add the slug to the group.
4. **Open, device-only:** AC 12 (60 fps on a low-end profile), cold start < 3 s and audio playback. Use Firebase Test Lab once the Founder creates Firebase.
5. **For product-spec:** R16 is the steepest difficulty step. Watch its star rate once live.
