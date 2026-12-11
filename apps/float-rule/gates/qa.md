---
gate: qa
app: float-rule
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 7
---

# QA gate: Float Rule

## Verdict
**PASS** at 3de2520. This attempt covers three changes:
- studio_core's full-screen busy coordinator and `cancelRewarded` (cd98a9f, handoff 09)
- a modal rewarded load with Cancel (handoff 10)
- the SnackBar inset fix

**Defect fixed:** the attempt-6 defect is gone. `qa_snackbar_inset_test` passes all 12 cases locally and on CI.

**Overlap sequences:** the overlap sequences that compliance listed pass with studio_core's production busy logic:
- solved while loading, then Next and the interstitial
- back, or leaving the screen, while loading
- rewarded requested while an interstitial is showing

**Loading overlay:** it fits on 320 and 360 dp phones at 1.0× and 1.3× text, with and without a 48 dp nav bar. The AppBar back button is blocked while it shows, and system back acts as Cancel.

**Test results:**
- **float-rule:** the suite is green, 139 tests including 9 new QA tests.
- **studio_core:** 69 tests pass.
- **CI:** all three apps build, pass their tests and survive the emulator smoke test on API 24 and API 34.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 48 files, 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [x] `flutter test`: 139 passed, 0 failed, 0 skipped. That is the builder's 130 plus 9 new cases in `test/qa/qa_ad_loading_overlay_test.dart`.
  - All QA tests pass: touch target, portrait lock, startup order, hint sheet (16), rewarded in-flight, SnackBar inset (12), and the loading overlay (9).
  - `packages/studio_core`: 69 passed.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels (no level changes).
- [x] `flutter build apk --debug`: success. app-ci run 46896230528 at 3de2520, job "build (float-rule)": format 0 changed, analyze clean, "130 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46896230528/job/143513408464
  - The CI log lists all 12 `qa_snackbar_inset_test` cases and all 6 `rewarded_modal_test` cases as passing.
- [x] `app-ci` emulator smoke test (same run): launched, and still running after 20 s.
  - API 24 success (pid 4066): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46896230528/job/143516301688
  - API 34 success (pid 3462): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46896230528/job/143516301588
  - release-guard and release-manifest were not requested in this dispatch. No Android files changed.

### Other apps on the same run (studio_core changed)
- **shaping-steps:** format 0 changed, analyze clean, 80 tests passed, APK built (job 143513408500). Emulator API 24 (pid 3953) and API 34 (pid 3492) both succeeded. No regression, so its qa.md is unchanged.
- **yarn-runway:** format 0 changed, analyze clean, 108 tests passed, APK built (job 143513408456). Emulator API 24 (pid 3968) and API 34 (pid 3128) both succeeded. No regression, so its qa.md is unchanged.
- **Code exposure:** neither app shows rewarded ads.
  - shaping-steps' interstitial path now goes through the coordinator's busy check. With no rewarded request in flight, that check never refuses, and its interstitial tests are unchanged and green.
  - yarn-runway's interstitial path is the same.

### Rewarded flow and full-screen overlap
These checks use the production `FullScreenCoordinator` through `FakeAdsService.holdRewardedLoad` / `holdInterstitial`, not overridden fakes.

| Sequence | Expected | Result | Evidence |
|---|---|---|---|
| Watch ad, then try to tap the board, Restart or Hint while loading | All blocked by the modal barrier; still exactly 1 request | PASS | rewarded_modal_test "modal" |
| Watch ad, then Cancel | Overlay closes, not busy, no SnackBar; the late load is discarded (`rewardedShown` 0, `lateRewardedDiscarded` 1); no hint | PASS | rewarded_modal_test, qa_ad_loading_overlay_test (all 8 sizes) |
| Seq. 1: Watch ad, solve, Next | Cancelled at solve; interstitial shows (1); Level 7 opens; late load discarded, `rewardedShown` 0 | PASS | rewarded_modal_test "sequence 1" |
| Seq. 2: Pack, L6, Watch ad, system back; Watch ad again, then route popped | Back cancels and the player stays on L6; the pop cancels through `dispose`; Pack is visible; late load discarded; `rewardedShown` 0 | PASS | rewarded_modal_test "sequence 2" |
| Seq. 3: interstitial on screen, then Watch ad | `unavailable` at once, no overlay, SnackBar, no hint, `rewardedShown` 0 | PASS | rewarded_modal_test "sequence 3" |
| AppBar back while loading | Blocked under the barrier; overlay stays | PASS | qa_ad_loading_overlay_test |
| System back while loading | Cancel; stays on Play; no SnackBar; not busy | PASS | qa_ad_loading_overlay_test, rewarded_modal_test |
| Cancel, then the first load arrives late, then retry | Late load discarded; the retry shows exactly 1 ad and grants 1 hint; the next back leaves Play | PASS | qa_ad_loading_overlay_test |
| Hint tapped again while a request is pending | No second request | PASS | qa_rewarded_inflight_test |
| Restart after Cancel | Harmless | PASS | rewarded_modal_test |
| No fill, closed early, rewarded, timeout and late load, consent withdrawn | As in attempt 5 | PASS | rewarded_hint_test, app_test, studio_core rewarded_attempt_test |

- **Code review:**
  - `cancelRewarded()` is called on Cancel, back, `dispose`, Levels, Restart, solve and the start of `_next()` before `beforeNextLevel()`.
  - `PopScope(canPop: !loading)` and the full-route `ModalBarrier` cover the AppBar.
  - The flag clears in `finally` and on Cancel.
  - A `cancelled` result shows no message.
  - The SnackBar's bottom margin is measured from the top of the controls bar plus 8 dp.
  - Once a rewarded ad is on screen, cancel is a no-op by design. The ad covers the app, so no app action can run in the meantime.

### Loading overlay layout
- [x] `qa_ad_loading_overlay_test` checks 8 configurations with Roboto metrics: 320×568 and 360×640, 1.0× and 1.3× text, nav bar 0 and 48 dp.
  - In every case the "Loading ad…" card shows with no overflow, and Cancel is fully on screen above the nav bar.
  - Cancel closes the overlay and clears the busy state.
- [x] The card sits in a `SingleChildScrollView`, so larger text scrolls instead of overflowing.

### Earlier QA checks (re-run, all pass)
- [x] **Touch targets:** `qa_touch_target_test` and `touch_target_test`.
- [x] **Portrait:** `qa_portrait_lock_test`.
- [x] **First session:** `qa_startup_order_test` and ads_policy_test (no interstitial in the first session).
- [x] **Hint sheet:** all 16 cases of `qa_hint_sheet_test`.
- [x] **SnackBar inset:** all 12 cases of `qa_snackbar_inset_test`.
- [x] **Required tests:** boot, every screen reachable, consent before ads, no ad on the first screen, interstitial cap, and game tick plus JSON level load. All present and passing.

### Manual / judgement
- [x] Every acceptance criterion checked (table below)
- [x] Back button: default pop everywhere, except Play while an ad loads, where back acts as Cancel (tested).
- [x] Text fits at 1.3× on every screen, sheet, overlay and SnackBar tested by the builder and by QA.
- n/a Dark mode: light only, by design.
- [x] Offline launch: content is bundled, and the emulator launched without a network. With no network a rewarded request ends as `unavailable` and shows the SnackBar.
- [x] Settings has the privacy policy, privacy options, licences and Credits.
- [x] No placeholder or debug UI.
- [x] Ad placement:
  - The banner appears only on Pack after L3, with a 32 dp gap, a divider and the nav-bar inset.
  - The interstitial appears only at Complete → Next: never in the first session, at least 90 s and 2 levels apart, and never while another full-screen ad is busy.
  - Rewarded ads are opt-in and modal while loading, can be cancelled, and never overlap another full-screen ad or appear after the player has moved on.
- [x] Persistence: unchanged.

### Performance
- [x] No change at runtime beyond the overlay and the coordinator's state checks.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `--verify` OK; levels_test |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test. Also none in the first session, and no full-screen overlap. |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | game_test, app_test, content_variety_test |
| 7 | Game passes checklists/qa-release.md | PASS | This report |

## Evidence
- Local (Flutter at /home/user/sdk/flutter, HEAD 3de2520): float-rule format, analyze, +139 tests and `--verify` OK; studio_core +69.
- CI run 46896230528 (all apps, 3de2520): 3 builds and 6 emulator jobs all succeeded. Links for float-rule are above; the others are in the run: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46896230528
- QA test files:
  - New in this attempt, not committed: `test/qa/qa_ad_loading_overlay_test.dart`, 9 cases, all passing. It loads Roboto from the Flutter SDK and fails loudly if Roboto is missing.
  - Committed and unchanged: `qa_snackbar_inset_test` (formatting only), `qa_rewarded_inflight_test`, `qa_hint_sheet_test`, `qa_touch_target_test`, `qa_startup_order_test` and `qa_portrait_lock_test`.

## Defects (required if not PASS)
None.

## Notes
1. **Over to compliance-gate (attempt 4):** compliance should re-check C22 and C23 against sequences 1–3 (handoff 10, ask 2). The QA evidence for those sequences is in the table above.
2. **Possible stuck busy flag:** if the SDK never delivers an interstitial's dismissed or failed callback, the busy flag stays set, and rewarded requests report `unavailable` for the rest of the session. Platform-core accepts this by design because it fails safe (handoff 09). QA agrees: the player sees the SnackBar, and no ad overlaps.
3. **Device check still pending:** run it once a device or Firebase Test Lab is available, using the test rewarded unit. Cover airplane mode, the notification shade, Cancel and back during a load, and Next straight after solving.
4. **Still open from earlier attempts:**
   - The L51–60 Complete motif is small at 320×568 with 1.3× text.
   - Compact rows that break a rule show no cross.
   - Clue numbers ignore the system text size.
   - Difficulty-curve notes for product-spec: L15 and the end of pack 2.
5. **release-guard** fails by design until accounts exist. It was not part of this dispatch.
6. **Not committed:** QA committed nothing. `qa_ad_loading_overlay_test.dart` should be committed with the next float-rule commit.
