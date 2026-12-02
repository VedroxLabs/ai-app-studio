---
gate: qa
app: float-rule
verdict: BLOCK
reviewer: qa
date: 2026-12-02
attempt: 5
---

# QA gate: Float Rule

## Verdict
**BLOCK** at a803bc6 (studio_core `showRewarded` → `RewardedResult`, handoff 07).

**What passes**
- The builder's and platform-core's suites are green locally and on CI:
  - float-rule: 111 tests
  - studio_core: 44 tests
- The APK builds, and the app launches and stays running on API 24 and API 34.
- The new result signal handles each rewarded outcome correctly: no fill, closed early, rewarded, notification shade, and late load.

**What blocks:** QA re-gated the rewarded flow and found one defect that predates this change.
- While a rewarded request is loading (up to 10 s), the Play screen shows nothing and the Hint button still works. A player who taps Hint again gets the offer sheet again, and a second "Watch ad" starts a second, parallel rewarded request. Two full-screen ads can then load and show back to back.
- QA's new `test/qa/qa_rewarded_inflight_test.dart` reproduces it: it sees 2 requests where 1 is expected. With that test included, the suite is 111 passed and 1 failed.
- QA missed this in attempts 1–4.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test`: the builder's suite passes 111 of 111, 0 skipped. With the QA tests: **111 passed, 1 failed** (`qa_rewarded_inflight_test`, defect 1). The 24 earlier QA tests pass.
  - `packages/studio_core`: 44 passed, including `rewarded_attempt_test` (11) and `consent_withdrawal_test`.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. The levels are unchanged since 4fae284.
- [x] `flutter build apk --debug`: success. app-ci run 46891708647 at a803bc6, job "build (float-rule)": format 0 changed, analyze clean, 111 tests passed, `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46891708647/job/143497363319
- [x] `app-ci` emulator smoke test (same run): launched, and still running after 20 s.
  - API 24 success (pid 3945): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46891708647/job/143499950050
  - API 34 success (pid 3430): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46891708647/job/143499950075
  - release-guard and release-manifest were not requested in this dispatch. No Android files changed.

### Other apps on the same run (studio_core changed, app code did not)
- **shaping-steps:** build passed (format 0 changed, analyze clean, 80 tests, APK built). Emulator API 24 (pid 4027) and API 34 (pid 3287) both succeeded. No regression, so its qa.md is unchanged.
- **yarn-runway:** build passed (format 0 changed, analyze clean, 108 tests, the same count as its QA gate, APK built). Emulator API 24 (pid 4017) and API 34 (pid 3756) both succeeded. No regression, so its qa.md is unchanged.
- Neither app uses rewarded ads. The only API change, the return type of `showRewarded`, does not reach their code.

### Rewarded flows (re-gated for this change)
| Flow | Expected | Result | Evidence |
|---|---|---|---|
| Ads not ready | `unavailable` at once; the SDK is not asked; SnackBar shown | PASS | rewarded_hint_test |
| No fill, load error, airplane mode | `unavailable` as soon as the load fails; SnackBar at once; no hint | PASS | rewarded_hint_test, app_test "rewarded ad unavailable: SnackBar at once, no hint", rewarded_attempt_test |
| Load timeout (10 s), then a late ad | `unavailable` at 10 s; the late ad is disposed and never shown | PASS | rewarded_attempt_test (late load after timeout) |
| Consent withdrawn while loading | `unavailable`; the ad is disposed | PASS | rewarded_attempt_test, consent_withdrawal_test |
| Closed early | `notRewarded`; no hint; no SnackBar | PASS | rewarded_hint_test, app_test "closed early" |
| Rewarded | `rewarded`; +1 hint, capped at 5; no SnackBar | PASS | rewarded_hint_test, app_test "opt-in rewarded ad gives +1" |
| Notification shade while loading | The outcome is not affected; no lifecycle heuristic is left | PASS | rewarded_hint_test "notification shade…". `AppLifecycleListener`, the timer and the 500 ms delay were removed from `rewarded_hint.dart` |
| Unexpected error | `unavailable`; never throws | PASS | rewarded_hint_test |
| Hint tapped again while a request is pending | No second request; the player sees that a request is under way | **FAIL** | `qa_rewarded_inflight_test`: 2 requests (defect 1) |

- **Code review of `RewardedAttempt` and `GoogleAdsService.showRewarded`:**
  - The result completes exactly once, and `onReward` runs at most once.
  - Once an ad has loaded there is no timeout, so the player can watch for as long as the ad runs.
  - Show errors and show-failure callbacks both dispose the ad.
  - `play_screen` shows the SnackBar only for `unavailable`, through the root ScaffoldMessenger it captured before the request.
  - The edge case where the reward arrives after dismissal grants the reward but reads `notRewarded`. That cannot cause a wrong SnackBar.
- **Attempt-4 note 4 (lifecycle heuristic):** resolved.

### Earlier QA checks (re-run)
- [x] **Touch targets:** `qa_touch_target_test` and `touch_target_test` pass.
- [x] **Portrait:** `qa_portrait_lock_test` passes.
- [x] **First session:** `qa_startup_order_test` and the ads_policy_test "never in the first session" test pass.
- [x] **Hint sheet:** all 16 cases of `qa_hint_sheet_test` pass.
- [x] **Required tests exist:** boot, screens, consent order, no ad on the first screen, interstitial cap, and game tick plus JSON load. All present and passing.

### Manual / judgement
- [x] Acceptance criteria 1–6 still pass. Nothing in levels, rules, persistence or the palette changed since attempt 4.
- [ ] AC7 / checklist: fails, because of defect 1 and the red QA test.
- [x] Back button, 1.3× text, offline launch, Settings and persistence: unchanged since attempt 4.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `--verify` OK; levels_test |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | game_test, app_test, content_variety_test |
| 7 | Game passes checklists/qa-release.md | **FAIL** | Defect 1; the suite is red with the QA test |

## Evidence
- Local (Flutter at /home/user/sdk/flutter): float-rule format, analyze, +111 tests, `--verify` OK; studio_core +44.
- QA probe with a fake whose rewarded request stays pending:
  - Tap Hint, then "Watch ad" (1 request), then Hint again: the offer sheet appears again.
  - "Watch ad" again makes 2 requests in flight.
  - Completing both granted 2 hints.
  - No progress indicator is shown while a request is pending.
- CI run 46891708647 (all apps, a803bc6): 3 builds and 6 emulator jobs succeeded. Job links for float-rule are above; the others are in the run: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46891708647
- QA test files:
  - New in this attempt, not committed: `test/qa/qa_rewarded_inflight_test.dart`, 1 case, failing.
  - Unchanged and passing: `qa_touch_target_test`, `qa_startup_order_test`, `qa_portrait_lock_test`, `qa_hint_sheet_test`.

## Defects (required if not PASS)
Addressed to **game-builder**.

1. **A second rewarded request can start while the first is still loading, with no loading feedback.**
   - **Problem:** in `play_screen.dart`, `_hint()` awaits `requestRewarded(...)`, which can take up to 10 s to load. During that time:
     - the screen shows no sign that an ad is coming;
     - the Hint button stays enabled;
     - a second tap reopens the offer sheet, and "Watch ad" starts a parallel `showRewarded`.
   - **Risk:** on a slow network both loads can complete, and the SDK can be asked to show two full-screen ads back to back. The second ad would appear right after the player closed the first, which is unexpected. That is a risk under pre-submission-policy C23 and the rewarded-ad UX rules.
   - **Fix:**
     - Keep an in-flight flag in `_PlayScreenState`, or in `AdBreaks` or a small app-level guard. While a request is pending, the Hint button must neither start a new request nor reopen the offer sheet.
     - Show a visible "Loading ad…" state, such as a disabled Hint button with a progress indicator or a non-blocking SnackBar or overlay, until the result arrives.
     - Clear the flag on every `RewardedResult`, including `unavailable`.
     - Optionally, guard in `studio_core` too, so that `showRewarded` refuses or joins a request that is already in flight. That is a platform-core decision.
   - **Acceptance:** `test/qa/qa_rewarded_inflight_test.dart` passes. Its rule: a pending request, then Hint again, still leaves 1 request; after the first request ends, a new offer is possible. Add a builder test for the loading indicator, and do not weaken the QA test.

## Notes
1. **For compliance-gate:** after the fix, compliance should run its delta check on `rewarded_hint.dart` and `play_screen.dart`, as handoff 07 asks.
2. **Device check still pending:** test the test rewarded unit with airplane mode and with the notification shade pulled, once a device or Firebase Test Lab is available.
3. **Still open from attempt 2 (minor):**
   - The L51–60 Complete motif is small at 320×568 with 1.3× text.
   - Compact rows that break a rule show no cross.
   - Clue numbers ignore the system text size.
4. **Still open from attempt 4:** the difficulty-curve notes for product-spec (the L15 technique bump, and pack 2 ending softer than its middle).
5. **Not committed:** QA committed nothing. `qa_rewarded_inflight_test.dart` should go in with the builder's fix.
