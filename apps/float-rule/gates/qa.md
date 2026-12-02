---
gate: qa
app: float-rule
verdict: BLOCK
reviewer: qa
date: 2026-12-02
attempt: 6
---

# QA gate: Float Rule

## Verdict
**BLOCK** at 99e3f6c (rework 5, handoff 08).

The attempt-5 defect is fixed. Only one rewarded request can run at a time, the Hint button shows "Loading ad…" while it waits, and `qa_rewarded_inflight_test` passes locally and on CI. The suite is green on CI (116 tests), the APK builds, and the app runs on API 24 and API 34.

The new floating "No ad available" SnackBar does not account for the system navigation bar. With the 48 dp three-button navigation bar (edge-to-edge, targetSdk 36), it covers the top 20 dp of the Undo and Hint buttons for its 4 s lifetime. Covering those buttons is exactly what the change was meant to stop.

QA's new `test/qa/qa_snackbar_inset_test.dart` fails its 4 nav = 48 dp cases. With it, the suite is 124 passed, 4 failed.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 46 files, 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test` (clean worktree at 99e3f6c):
  - Builder's suite: 116 of 116 passed, 0 skipped. This includes `qa_rewarded_inflight_test` and the 24 earlier QA tests.
  - With the QA tests: **124 passed, 4 failed**. All 4 failures are `qa_snackbar_inset_test` with nav = 48 (defect 1).
  - `packages/studio_core`: 44 passed.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels (no level changes).
- [x] `flutter build apk --debug`: success. app-ci run 46893708828 at 99e3f6c, job "build (float-rule)": format 0 changed, analyze clean, 116 tests passed (the log lists ✅ `qa_rewarded_inflight_test`), `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46893708828/job/143504426269
- [x] `app-ci` emulator smoke test (same run): launched, still running after 20 s.
  - API 24 success (pid 3967): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46893708828/job/143507083041
  - API 34 success (pid 2749): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46893708828/job/143507083066
  - release-guard and release-manifest were not requested. No Android files changed.

### Rewarded flow (rework 5)
- [x] **One request at a time:** while a request is pending, the Hint button is disabled and shows a spinner with "Loading ad…".
  - A second tap starts no second request and opens no second sheet (`qa_rewarded_inflight_test`).
  - `_hint()` and the code after the sheet also check the flag.
- [x] **Flag cleared on every outcome:** rewarded, notRewarded, unavailable, and if the call throws (`finally`).
  - Builder tests cover each outcome.
  - QA probe: after `unavailable`, tapping Hint reopens the offer sheet in every size, text-scale and inset combination tested.
- [x] **Leaving Play while loading:** no exception. The notifier is disposed, and the late result is dropped (app_test).
- [x] **"Loading ad…" fits:** at 320 and 360 dp, 1.0× and 1.3× text, with Roboto metrics, there was no overflow.
- [x] **Earlier flows:** not ready, no fill, timeout and late load, consent withdrawn, closed early, rewarded, notification shade, and unexpected error all behave as in attempt 5.
- [ ] **SnackBar placement:** it overlaps the buttons when there is a 48 dp nav-bar inset (defect 1).

### Earlier QA checks (re-run, all pass)
- [x] **Touch targets:** `qa_touch_target_test` and `touch_target_test`.
- [x] **Portrait:** `qa_portrait_lock_test`.
- [x] **First session:** `qa_startup_order_test` and ads_policy_test.
- [x] **Hint sheet:** all 16 cases of `qa_hint_sheet_test`.
- [x] **Required tests:** boot, screens, consent order, no ad on the first screen, interstitial cap, and game tick plus JSON load.

### Manual / judgement
- [x] Acceptance criteria 1–6 still pass. Nothing in levels, rules, persistence or the palette changed.
- [ ] AC7 / checklist: fails, because of defect 1 and the red QA tests.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `--verify` OK; levels_test |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | game_test, app_test, content_variety_test |
| 7 | Game passes checklists/qa-release.md | **FAIL** | Defect 1; the suite is red with the QA tests |

## Evidence
- SnackBar card (the `Material` inside the `SnackBar`) against the Undo/Hint buttons, 360×640, after a no-fill result:

  | Nav-bar inset | SnackBar card (y) | Buttons (y) | Clearance |
  |---|---|---|---|
  | 0 | 464–552 | 580–628 | +28 dp |
  | 24 dp (gesture bar) | 464–552 | 556–604 | +4 dp |
  | 48 dp (three-button bar) | 464–552 | 532–580 | **−20 dp (overlap)** |

  - The same overlap occurs at 1.3× text, where the card is 446–552, and on 320×568.
  - The SnackBar's position does not move with the inset. The buttons move up by the inset because the body is wrapped in `SafeArea`.
- **Clean-worktree run:** a stray uncommitted studio_core change appeared in the shared working tree during this attempt (`full_screen_coordinator.dart` and others). It is not QA's change, and QA did not touch it. All local results above come from a clean worktree checked out at 99e3f6c.
- **QA test files:**
  - New in this attempt, not committed: `test/qa/qa_snackbar_inset_test.dart`. It has 12 cases (320×568 and 360×640, nav 0, 24 and 48 dp, 1.0× and 1.3× text). The 4 nav = 48 cases fail.
  - `qa_rewarded_inflight_test.dart`, committed in 99e3f6c, is unchanged and passes.

## Defects (required if not PASS)
Addressed to **game-builder**.

1. **The "No ad available" SnackBar covers the Undo/Hint buttons on phones with a three-button navigation bar.**
   - **Problem:**
     - In `play_screen.dart` the SnackBar floats with a fixed `EdgeInsets.fromLTRB(16, 0, 16, 88)` margin, measured from the bottom of the screen.
     - The controls sit inside `SafeArea`, so they move up by the nav-bar inset.
     - With a 48 dp inset, which Android 15+ shows edge-to-edge at targetSdk 36, the card overlaps the top 20 dp of both buttons for 4 s. A 24 dp gesture bar leaves only 4 dp of clearance.
   - **Fix:** position the SnackBar from the controls, not from a constant. Any of these works:
     - add `MediaQuery.paddingOf(context).bottom` to the bottom margin;
     - measure the controls bar and place the SnackBar above it;
     - show the message inline above the controls instead of as a SnackBar.
   - **Acceptance:** all 12 cases of `test/qa/qa_snackbar_inset_test.dart` pass. In every case the SnackBar card ends at or above the top of both Undo and Hint. Do not weaken the test.

## Notes
1. **Newer commits not covered by this verdict:** the studio_core edits seen in the working tree are now committed as cd98a9f ("full-screen busy coordinator + cancelRewarded"), after compliance attempt 3 BLOCK at 54c3fff.
   - cd98a9f changes float-rule's `rewarded_hint.dart` and studio_core's ads code.
   - This attempt-6 verdict covers 99e3f6c only. cd98a9f needs its own QA pass, together with the defect-1 fix.
2. **For compliance-gate:** after the fix, compliance should run its delta check on `rewarded_hint.dart` and `play_screen.dart`.
3. **Device check:** still pending, with the test rewarded unit, airplane mode, the notification shade, and repeated Hint taps while an ad loads.
4. **Still open from earlier attempts:**
   - The L51–60 Complete motif is small at 320×568 with 1.3× text.
   - Compact rows that break a rule show no cross.
   - Clue numbers ignore the system text size.
   - The difficulty-curve notes for product-spec (L15, and the end of pack 2).
5. **Not committed:** QA committed nothing. `qa_snackbar_inset_test.dart` should go in with the fix.
