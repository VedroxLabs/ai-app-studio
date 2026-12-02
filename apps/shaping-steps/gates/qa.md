---
gate: qa
app: shaping-steps
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 2
---

# QA gate: Shaping Steps

## Verdict
**PASS**: at head 9285477 the attempt-1 ANR defect is fixed. The over-rows plan is O(rows), inputs are capped and a clear error is shown above the caps, and plans are cached. The suite is green, the APK builds, the emulator smoke test passes on API 24 and 34, and every acceptance criterion passes.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 27 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 69 passed, 0 failed, 0 skipped
- [x] `flutter build apk --debug` succeeds. CI link: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46805107426 (job `build (shaping-steps)`, sha 9285477, workflow_dispatch)
- [x] `app-ci` emulator smoke test (manual dispatch) passes on API 24 and API 34. Same run 46805107426: jobs `emulator-smoke (shaping-steps, 24)` and `(shaping-steps, 34)` both success

### Required tests exist
- [x] App boots to the home screen (widget test): `test/app_test.dart` "boots to an empty home with an example"
- [x] Every screen in `spec.md` is reachable: all five screens are walked in `test/app_test.dart` (the 1.3x test) and in `test/qa_dark_mode_test.dart`
- [x] Consent completes before ads initialise: `test/studio_policy_test.dart`. Also covered by the real bootstrap order in `test/banner_bootstrap_test.dart` (consent denied gives 0 banners)
- [x] No ad widget on the first screen of the first session: `test/app_test.dart` "no banner on the first screen of the first session". Also `test/banner_bootstrap_test.dart`, which uses the real `PrefsSessionTracker` and the real pump-then-bootstrap order and expects 0 banners in the first session
- [x] Interstitial frequency cap respected: `test/studio_policy_test.dart` (90 s cap, first session) and app-level "no interstitial in the first session, even after 90 s"
- n/a Games: not a game

### Manual / judgement
- [x] Every acceptance criterion in `spec.md` checked (table below)
- [x] Back button behaviour correct on every screen (unchanged from attempt 1)
- [x] Text fits at 1.3x system font: automated 360x640 dp walk at 1.3x through every screen, no overflow
- [x] Dark mode: `test/qa_dark_mode_test.dart` walks all five screens in platform dark mode with no exceptions. Colours come from the theme. There was no visual review on a device
- [x] Offline launch: everything is local. If storage fails to load, `Strings.loadError` is shown. Corrupt or over-limit saved plans are dropped by `tryFromJson`/`planStepCount`, not crashed on
- [x] Settings has a privacy policy link, privacy options and licences. Privacy options now goes through `StudioBootstrap.showPrivacyOptions`, so withdrawing consent disables ads for the rest of the session. The policy URL is still a placeholder (see Notes)
- [x] No placeholder text or debug UI
- [x] (Added by QA: crash/ANR inspection) Attempt-1 defect 1 is fixed. See Evidence

### Performance (games and heavy apps)
- n/a Not a game or heavy app. At the input caps the largest plans compute in 1–16 ms (Evidence)

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | In-row 64 -> 72: 8 increases, gaps differ by <= 1, sequence sums to 64 | PASS | `test/plan/in_row_test.dart` (AC1 round and flat) |
| 2 | Over rows 60 -> 48 each end over 40 rows: 6 shaping rows, none after 40, final 48 | PASS | `test/plan/over_rows_test.dart` (AC2: rows 7,14,21,28,34,40) |
| 3 | Impossible over-rows input shows a clear error, not a plan | PASS | `test/app_test.dart` "AC3: impossible input shows an error, not a plan" |
| 4 | Buttonholes: 7 holes on 100 sts, equal gaps +-1, equal margins +-1 | PASS | `test/plan/buttonholes_test.dart` (AC4, 1-st and 2-st holes) |
| 5 | Work mode survives restart on the same row; undo goes back one row | PASS | `test/app_test.dart` "work mode: advance, undo, and no ads", "AC5: progress survives recreating the app" |
| 6 | Unit tests cover all three algorithms with >= 10 cases each | PASS | in-row 11, over-rows 11, buttonholes 10, plus limits 6 and wording 8 |
| 7 | No ad in Work mode or on the first screen of the first session | PASS | `work_screen.dart` has no `BannerSlot`; the completion interstitial fires only after Work mode is popped; Home `BannerSlot(enabled: !isFirstSession)` rebuilds on `ads.readiness`, which flips only after `session.start()` and consent; `naturalBreak` returns early in the first session. Tests: `app_test.dart`, `banner_bootstrap_test.dart` |
| 8 | Input limits (sts <= 2000, rows <= 2000, holes <= 100, hole size <= 20); over-limit gives a clear error; largest allowed plan < 200 ms | PASS | `test/plan/limits_test.dart` (6 tests), `app_test.dart` "over-limit input shows an error, not a plan"; number fields capped at 4 digits (`new_plan_screen.dart:164`); QA benchmark below |
| 9 | App passes `checklists/qa-release.md` | PASS | this report |

## Evidence
- Local, Flutter 3.50.1, at 9285477 with a clean working tree: format 27 files / 0 changed; analyze clean; `flutter test` "+69: All tests passed!". Re-run later against platform-core's uncommitted studio_core/starter edits: still analyze clean and 69 passed. `packages/studio_core`: analyze clean, 23 tests passed
- No test lines were removed or weakened between e84677a and 9285477 (`git diff ... -- test` has no removed lines). New tests: `limits_test.dart`, `banner_bootstrap_test.dart`, one widget test in `app_test.dart`
- APK and emulator: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46805107426. build (shaping-steps) job 143201104984, emulator API 24 job 143203433897 and API 34 job 143203433881, all success
- PR-triggered app-ci run 46805053018 for the same sha: `build (yarn-runway)` failed on a Gradle network error ("Error resolving plugin dev.flutter.flutter-plugin-loader ... Gradle threw an error while downloading artifacts from the network"), which cancelled `build (shaping-steps)`. The cause is transient and outside shaping-steps. The APK evidence for this gate is the dispatch run above, built from the same sha
- QA ANR re-probe (temporary benchmark test, deleted afterwards), desktop JIT:
  - Over rows 2000 -> 1 one edge / 2000 rows: 9 ms
  - 2000 -> 2 evenly / 2000 rows: 16 ms
  - 2000 -> 1000 evenly perRow 1: 11 ms
  - In-row 2000 -> 1000: 1 ms
  - 99999-row, 99999-st and 9999-hole inputs: rejected immediately with `rowsOverLimit` / `stitchesOverLimit` / `holesOverLimit`
  - Attempt 1 needed 41 s for the worst case
- Code review of the rework: `over_rows.dart` uses a `Set<int>` for `isShapingRow` and the count loop; `WorkScreen` and `PlanResultScreen` cache the `ComputedPlan` per terminology; `AppStore.load` uses `planStepCount`
- studio_core 58544ac review:
  - `BannerSlot` listens to `readiness`, releases its banner when not allowed, and disposes it exactly once (the `identical` guards on load/fail callbacks)
  - `GoogleAdsService.disable()` drops readiness and any preloaded interstitial, and late-loading ads are disposed when not ready
  - The pacer is not reset when ads are re-enabled
  - No crash paths found
- `MainActivity.kt` keep-screen-on channel and `AndroidManifest.xml` are unchanged since attempt 1 (no permissions, test AdMob placeholder). Both were OK then

## Defects (required if not PASS)
None.

## Notes
- Attempt-1 note (the home banner never appears for returning users) is resolved by studio_core 58544ac plus rework 2.
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy`.
- For the Orchestrator: platform-core has uncommitted edits in `packages/studio_core` (banner_slot.dart, testing.dart, banner_slot_test.dart) and `starter/`. This gate reviewed the committed 9285477. The app still passed analyze and tests against those edits at the time of review, but if they change `BannerSlot` behaviour, shaping-steps needs a QA re-run.
- Builder-declared risk accepted: over-rows shaping can fall on wrong-side rows; the wording is generic.
- `apps/shaping-steps/app/test/qa_dark_mode_test.dart` (QA-authored) is committed in 9285477 and unchanged.
- Firebase Test Lab physical-device coverage: n/a until the Founder creates Firebase.
