---
gate: qa
app: meterless
verdict: PASS
reviewer: qa
date: 2026-12-06
attempt: 3
---

# QA gate: Meterless

## Verdict
**PASS** at 266f5f2. All six attempt-1 defects are fixed and verified:
- The rewarded flow is honest. A modal "Loading ad…" overlay with Cancel blocks the shutter, the dials, Home, Next roll and the frames while an ad loads.
- Keeper frames develop readable. Clipping and blocking start only past the latitude edge and grow from there.
- The content renames are consistent.
- Audio setup is fully inside the try.

The suite is green: 170 tests, which is the builder's 156 plus 14 new QA tests. CI builds the APK, and the app survives 20 s on API 24 and API 34. I found no regressions. One cleanup item is not blocking (Note 1).

## Review of the builder's changes to QA tests
| Test | Change | Decision | Reason |
|---|---|---|---|
| `qa_defects_test` "Spot meter honesty…" (was QA's `defect_spot_honesty_test`) | No longer expects the shutter tap to advance to "2 / 12". Now expects the overlay to be up, the shutter and dial taps to be swallowed (still "1 / 12", "f/8"), and the reading to land on frame 1 after the ad. | **Accept** | My attempt-1 report named "or the shutter is blocked" as an accepted fix. My original test, run unchanged against 266f5f2, fails only at that precondition (`"2 / 12"` not found, line 36), not at the honesty assertion. The core assertion `rewardedForNothing == false` is kept word for word. The new version also asserts the positive outcome (`rewardedShown` 1, reading shown, "1 left"), so it is stricter. |
| `qa_rewarded_inflight_test` "Re-shoot: … Home while loading discards the ad" | Now taps Home under the overlay (asserted to stay on the sheet), then Cancel, then Home. | **Accept** | Home is meant to be covered while the ad loads. The test now proves that, and leaves through the designed path. All original assertions are kept: `rewardedShown` 0, `lateRewardedDiscarded` 1, `reshootUsed` 0, no Re-shoot screen. It also adds that the sheet was actually left. |
| `qa_rewarded_inflight_test` "Re-shoot: system back while loading…" | Back now cancels and stays on the sheet with Re-shoot still offered. Before, back left the sheet. | **Accept** | Back-as-Cancel matches the float-rule precedent and the overlay design: the player stays where they were and loses nothing. The invariants I care about are kept: no ad shown, use not spent. It also checks the overlay is gone and Re-shoot is still available. |
| `qa_rewarded_inflight_test` "Re-shoot: other frames cannot start a second request" | The frame-2 tap is now absorbed by the overlay (`warnIfMissed: false`) instead of opening the reason sheet. | **Accept** | The assertion is unchanged: exactly 1 request and Re-shoot disabled. The overlay simply makes the case stronger. |
| `qa_defect_keeper_render_test` | Adopted verbatim. | Accept | It is byte-identical to my attempt-1 defect test, and it passes. |
| Other QA tests (`qa_back_and_flow`, `qa_session_ads_sweep`, `qa_difficulty_content`, `qa_contact_readability`) | Unchanged | n/a | All pass. |

- No builder test was weakened: `git diff e03eea2 266f5f2 -- apps/meterless/app/test` removes no lines.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 58 files, 0 changed (new QA tests included).
- [x] `flutter analyze`: No issues found.
- [x] `flutter test`: 170 passed, 0 failed, 0 skipped. That is 156 at 266f5f2 plus 14 new QA tests (`qa_render_rule_test` 6, `qa_ad_overlay_test` 8).
- [x] `flutter build apk --debug`: app-ci run 47575395654 at 266f5f2 (slug meterless; emulator, release_inspect and ad_units banner,interstitial,rewarded).
  - Job "build (meterless)": format 0 changed, analyze clean, "156 tests passed", `app-debug.apk` built.
  - https://github.com/VedroxLabs/ai-app-studio/actions/runs/47575395654
- [x] `app-ci` emulator smoke test (same run): launched and still running after 20 s.
  - API 24: success (job 145848892904)
  - API 34: success (job 145848892908)
  - The per-slug concurrency fix held: this run was not cancelled.
- release-manifest: success. Release permissions are unchanged from attempt 1, all from the ads SDK: AD_ID, INTERNET, ACCESS_NETWORK_STATE, WAKE_LOCK, FOREGROUND_SERVICE, ADSERVICES AD_ID / ATTRIBUTION / TOPICS, and the dynamic-receiver permission. No CAMERA.
- release-guard: fails by design. It lists the privacy URL, the AdMob app, banner, interstitial and rewarded IDs, and debug signing.
- `python3 scripts/validate_repo.py`: passed.

### Required tests exist
- [x] All present and passing, unchanged from attempt 1: boot, every screen reachable, consent before ads, no ad on the first screen of the first session, interstitial cap, and game tick plus JSON load.

### Defect verification (attempt-1 list)
1. **Spot meter could grant nothing: fixed.**
   - `ShootScreen` holds an `_adLoading` notifier. `_shoot()` and `_step()` return early while it is set, and `AdLoadingOverlay` (ModalBarrier plus card) covers the AppBar too.
   - `PopScope` treats back as Cancel while loading. `onReward: session.grantSpot` is now safe because the frame cannot change.
   - Tests:
     - `qa_defects_test`: honesty, Cancel, back
     - QA `qa_ad_overlay_test`: Cancel then retry grants; no-fill clears the overlay with the "No ad right now" message and shooting resumes; a load that never completes times out (2 s fake), the overlay clears, and the late ad is discarded with nothing spent
2. **Keepers developed clipped: fixed.** Details under "Render rule" below.
3. **R39 "Fast film" mismatch: fixed.**
   - R36 (Fast B&W 1600) is now titled "Fast film" and unlocks the fast-film note.
   - R38 "Blue hour" (Fast B&W 1600, dusk note) and R39 "Lamp light" (B&W 400, night-street note) were reshuffled to match.
   - Frames are unchanged: the pinned-frames test passes, and the seeds are untouched.
   - The builder's `content_test` now checks that intro notes land on the first roll with that film or camera.
4. **Chapter titles: fixed.** They are now "First light / Hard light / Thin margins / Odd cameras, low light / Night and full rolls". The generator comment documents the bands.
5. **No loading feedback: fixed.** The same overlay is used on Shoot and on the Contact sheet.
6. **Audio setup outside the try: fixed.**
   - `setPlayerMode` and `setReleaseMode` are awaited inside the try.
   - The builder's test runs `AudioSfx` with no plugin and asserts no escaped async error.

### Render rule [B2]: visual and model check
- **Goldens viewed:**
  - Colour Neg 400 +2 Keeper: lighter and lower in contrast, but every building, window, tree and the road are readable. There is no pure white.
  - Colour Neg 400 −1 Keeper: darker, with all shapes readable.
  - Slide 100 +2 Miss: sky and road clip to white, and the buildings survive as pale grey.
  - Slide 100 −2 Miss: shadows block to black, and the lit façade and sky survive.
  - Slide 100 at 0: unchanged from attempt 1.
  - The Keeper and Miss frames are now clearly different by eye, as B2 intends.
- **QA `qa_render_rule_test`**, over all 4 films × 26 scenes:
  - No layer clips or blocks at any Perfect or Keeper error.
  - One stop past either edge, every scene shows clipping (over) or blocking (under).
  - The clipped and blocked counts never shrink as the error grows.
  - Every layer's lightness is monotone in the error, so there is no reversal from the saturation fade or soft limit.
  - Pure #FFFFFF and #000000 appear only on clipped and blocked layers.
  - The Shoot eye view (hidden ±⅓) never clips.
- **Observation, not a defect:** one third past the edge, some flat scenes do not clip or block yet. Examples are overcast on Slide over, and front-lit sun under. Clipping grows from the brightest layers (`kClipGrowthPerStop` 2), and every scene shows it within one stop. The text tag and grade ("Miss") carry the verdict from the first third, so the sheet stays readable. This is consistent with "the clipped area grows with each further stop".

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] **Back button:** as in attempt 1, plus back-as-Cancel while an ad loads on Shoot and on the Contact sheet. It does not open the "Leave this roll?" dialog and does not leave the sheet.
- [x] **Overlay at 1.3× text:** QA `qa_ad_overlay_test` checks 320×568 and 360×640 at 1.0× and 1.3× with a 48 dp nav bar, on Shoot and on the Contact sheet.
  - No overflow, "Loading ad…" visible, and Cancel ≥ 48 dp tall and fully above the nav bar.
  - Screen layout at 1.3× is still covered by the builder's `layout_test` (green).
- n/a **Dark mode:** light only.
- [x] **Offline:** unchanged. A rewarded request with no network or no fill ends with the message, and the overlay never sticks (timeout tested).
- [x] Settings, and no placeholder or debug UI: unchanged.

### Ad placement and frequency
- [x] **First session:** no ad anywhere. **Later sessions:** banners only on Home, Rolls and Field notes, and one interstitial only when leaving the sheet (QA sweep, green).
- [x] **Interstitial cannot start while a rewarded ad is in flight:** `_leave` cancels the rewarded request first, and Home and Next roll are covered during the load.
- [x] **Rewarded honesty:** opt-in only. Caps of 2 and 1, no Re-shoot on daily rolls, no carry-over. A cancelled, timed-out or unfilled request spends nothing, and a shown ad always grants.

### Difficulty curve and content
- [x] **Independent band re-check** (`qa_difficulty_content_test`, unchanged): passes after the renames. Every frame can be shot Perfect in all 50 rolls, 731 daily dates and 3000 free-play seeds.

### Crash / ANR risks
- Low.
  - The overlay flag clears in `finally` and on Cancel. Cancel followed by retry works.
  - `dispose` still calls `cancelRewarded()`, and the notifier is disposed.
  - No new allocations in the render loop: colours are still cached per (archetype, e, film).

### Performance
- [x] Builder `performance_test` passes, including the new tone function (render ≤ 8 ms and first tile of 36 ≤ 500 ms on the host).
- n/a AC 12's 60 fps on a low-end device, cold start < 3 s and audio playback are still device-only. This is an open item for Firebase Test Lab and does not drive the verdict, as in attempt 1.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Stays a game; no CAMERA; wording | PASS | `stays_a_game_test`, CI release permissions |
| 2 | Scoring examples and latitude edges | PASS | `exposure_test` |
| 3 | Contact sheet: every frame, text tags, reasons, goldens; render rule | PASS | Goldens at −2/0/+2 (Slide) and CN400 Keepers at +2/−1; `qa_render_rule_test`; `qa_defect_keeper_render_test` |
| 4 | Content: table, reachability, repeats, counts | PASS | `content_test`, `qa_difficulty_content_test` |
| 5 | Progression and persistence | PASS | `progress_store_test`, `contact_sheet_test`, `qa_back_and_flow_test` |
| 6 | Daily roll | PASS | `generator_test`, QA (731 dates) |
| 7 | Rewarded: caps, unavailable harmless, never for nothing | PASS | `rewarded_test`, `qa_defects_test`, `qa_rewarded_inflight_test`, `qa_ad_overlay_test` |
| 8 | First 60 s; no ad in the first session | PASS | `first_60_seconds_test`, `qa_session_ads_sweep_test` |
| 9 | Ads placement, spacing and pacing | PASS | `ads_policy_test`, QA sweep |
| 10 | Art and IP | PASS | `stays_a_game_test` |
| 11 | Separation | PASS | `stays_a_game_test` |
| 12 | Performance | PARTIAL (open, device-only) | Host performance tests pass |
| 13 | Layout | PASS | `layout_test`, `qa_ad_overlay_test`, `game_test` |
| 14 | `checklists/qa-release.md` | PASS | This report |

## Evidence
- **Local runs** (clean worktree at 266f5f2, Flutter /home/user/sdk/flutter): format 0 changed, analyze clean, +170 all passed, `validate_repo.py` passed.
- **My attempt-1 defect tests, re-run unchanged at 266f5f2:**
  - Both keeper-render tests pass.
  - `defect_spot_honesty_test` fails only at its now-obsolete precondition `"2 / 12"` (shutter blocked by design). See the review table.
- **CI run 47575395654:** build, emulator API 24 and API 34, and release-manifest all succeed. Release-guard fails as expected.
- **New QA tests** (passing; copied to `apps/meterless/app/test/qa/`, not committed):
  - `qa_render_rule_test.dart` (6)
  - `qa_ad_overlay_test.dart` (8)

## Defects (required if not PASS)
None blocking.

## Notes
1. **Cleanup for game-builder (Minor, not blocking):** 266f5f2 committed 12 golden-failure artifacts under `apps/meterless/app/test/render/failures/`. These are `*_isolatedDiff`, `*_maskedDiff`, `*_masterImage` and `*_testImage` PNGs left by `flutter test` from the pre-fix goldens. They are not test inputs and are not in ASSETS.md.
   - Fix: delete the folder and add `test/**/failures/` to the app's `.gitignore`.
   - Legal-screen may ask about untracked images until then.
2. **Device check still pending** (Firebase Test Lab): low-end frame rate while dialling, cold start, audio, and the overlay on a real rewarded load (test unit), including airplane mode.
3. **For product-spec:** R16 is still the steepest step. Watch its star rate once live.
4. **Not committed:** QA committed nothing. Commit the two new QA test files with the next meterless commit.

## Attempt 3 (delta at 9b6eb3e): PASS
This attempt checks the change made for compliance C25/E47: a "Watch a short ad to …" offer sheet with Watch ad and Not now now appears before both rewarded ads. The attempt-2 verdict and evidence above still apply to everything else.

- **QA assertions are unchanged.** I diffed every `test/qa` file against 266f5f2, and against QA's own copies for the two attempt-2 files, with `tapAndWait(` and `tapRewarded(` normalised. The only differences are that call. `tapRewarded` taps the control and then "Watch ad" if the offer opens (`test/helpers.dart`). No `expect` changed.
- **Offer flows** (new `qa_rewarded_offer_test`, 12 tests, all pass):
  - **Not now:** no ad request and nothing spent. Shooting continues, and a later Watch ad grants the reading.
  - **Offer text:** states the reward and the uses left ("2 left", then "1 left").
  - **Tap outside:** no ad request and nothing spent.
  - **Back:** closes only the offer. Mid-roll it does not open "Leave this roll?". On the Contact sheet it does not leave the sheet (no interstitial), Re-shoot stays offered and the use is not spent.
  - **Watch ad, then the load times out:** the overlay clears, "No ad right now" shows, and nothing is spent.
  - **Re-shoot, Watch ad then Cancel, then Watch ad then grant:** the re-shoot screen opens and exactly one ad is shown.
- **Layout:** both offers fit at 320×568 and 360×640, at 1.0×, 1.3× and 2.0× text, with a 48 dp nav bar. There is no overflow, and "Not now" and "Watch ad" are each at least 48 dp tall and fully above the nav bar. The builder's `rewarded_offer_test` also covers 320×640 at 1.0× and 1.3×.
- **Code review:**
  - `_spot()` refuses while the film card is up, and checks again after the offer before requesting.
  - `_reshoot()` sets busy only after "Watch ad", and checks `canReshoot` again.
  - The offer is a modal route, so the Shoot screen and the Contact sheet cannot change underneath it.
- **Suite:**
  - **Local:** format 0 changed (61 files), analyze clean, 190 tests pass with none skipped (178 at 9b6eb3e plus 12 new QA tests).
  - **CI run 47589256570** at 9b6eb3e, dispatched with emulator and release_inspect, ad_units banner,interstitial,rewarded: https://github.com/VedroxLabs/ai-app-studio/actions/runs/47589256570
    - build: 178 tests passed and the debug APK built
    - emulator API 24 and API 34: success
    - release-manifest: success, with the same 8 ads-SDK permissions and no CAMERA
    - release-guard: fails by design, with the same 6 items
- **Attempt-2 Note 1 is resolved.** The golden-failure PNGs under `test/render/failures/` were deleted in 9b6eb3e.
- **New QA test, not committed:** `apps/meterless/app/test/qa/qa_rewarded_offer_test.dart` (12 tests).
- **Defects:** none.
