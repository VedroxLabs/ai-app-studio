---
gate: qa
app: yarn-runway
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 2
---

# QA gate: Yarn Runway

## Verdict
**PASS**: at 5c1f23c (rework 1) the automated suite is green (92 tests, 0 skipped), the APK builds, the emulator smoke test passes on API 24 and API 34, all spec acceptance criteria pass and every ad-placement rule holds in the production start-up order.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 28 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 92 passed, 0 failed, 0 skipped. That is 90 from builder and QA attempt 1, plus 2 new QA tests that use the production session tracker
- [x] `flutter build apk --debug`: success at 5c1f23c, app-ci run 46806476355, job "build (yarn-runway)": https://github.com/VedroxLabs/ai-app-studio/actions/runs/46806476355/job/143205728616
- [x] `app-ci` emulator smoke test (manual dispatch by the orchestrator, run 46806476355, head 5c1f23c): API 24 success https://github.com/VedroxLabs/ai-app-studio/actions/runs/46806476355/job/143207867318 · API 34 success https://github.com/VedroxLabs/ai-app-studio/actions/runs/46806476355/job/143207867299 (app launched and its process was still alive after 20 s)

### Required tests exist
- [x] App boots to the home screen: app_test "boots to Projects with the example walkthrough"
- [x] Every screen in spec.md is reachable: Projects, Runway check, Verdict, Buy estimate and Settings are all reached in app_test
- [x] Consent completes before AdsService initialises: studio_policy_test "consent completes before the ads SDK initialises" and "ads never initialise without consent"
- [x] No ad widget on the first screen of the first session:
  - app_test "no banner on the first screen of the first session"
  - QA `test/qa/qa_startup_order_test.dart` checks the real order (runApp, then bootstrap): fake first session, plus the production `PrefsSessionTracker` on a fresh install
- [x] Interstitial frequency cap respected:
  - studio_policy_test: 90 s cap and first session
  - app_test: "at least 90 s apart", "no interstitial in the first session, even after 10 min" and "no interstitial anywhere but leaving Verdict"
- n/a Games tick/level test: this is a tools app

### Manual / judgement
- [x] Every acceptance criterion checked (see the table below)
- [x] Back button: Verdict uses `PopScope`, and both back and "Re-weigh later" go through `leftVerdict` (tested). The other screens use the default Navigator pop
- [x] 1.3x font: app_test "every screen fits a small phone at 1.3x text" shows no overflow
- [x] Dark mode: app_test "dark mode renders Projects and Verdict". Red is used only for Short
- [x] Offline launch: all content is local. Ads stay off without consent or network. On a storage error the app shows `Strings.loadError`, never a blank screen. The emulator launch is clean
- [x] Settings has a privacy policy link, privacy options (UMP) and licences through `StudioSettingsTiles`, plus units, bind-off and credits. No ads (tested)
- [x] No placeholder text or debug UI. The policy URL still defaults to `https://example.com/privacy` (a compliance-gate item, see Notes)

### Performance (heavy inputs)
- [x] No unbounded work:
  - `rowsNeeded` is capped at 99,999 (validated)
  - the row simulation is O(rows) and capped at 100,000
  - there are at most 6 colours
  - the buy estimate is O(pieces)
  - QA worst case: about 9 ms per `computeRunway` on desktop JIT
  - rework 1 memoises results per project and bind-off setting (`app_store.dart:75`, an `Expando`), so rebuilds no longer recompute
  - no ANR path found
- [x] Cold start: the app is alive and has not crashed 20 s after launch on API 24 and API 34 emulators (CI). No local profiler is available, but there is no heavy start-up work: storage loads and consent runs in the background after the first frame

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Verdict rule; 50→47.6 g, 18 rows → 18 left, Tight; 20 rows → "Short by ~2 rows" | PASS | closed form in `runway.dart`; runway_test (15 cases plus a 2000-case random check); app_test AC1 ×2 |
| 2 | Shaping "+2 sts every 4 rows" raises per-row cost and lowers rows left | PASS | shaping_test (14); app_test AC2 (17 vs 18) |
| 3 | g ↔ oz and cm ↔ in give the same verdict | PASS | the engine is unit-agnostic; 500 random unit cases; app_test AC3; buy cm/in test |
| 4 | Second weight ≥ first → inline error | PASS | `RunwayProblem.afterNotLess`; app_test AC4 |
| 5 | Readings persist across restarts; re-weighing updates the verdict | PASS | storage_test; app_test AC5 |
| 6 | ≥ 10 unit tests each for runway, shaping, stripes and buy estimate | PASS | 15 / 14 / 12 / 12 |
| 7 | App passes checklists/qa-release.md | PASS | everything above |

Ad placement vs spec. All rules pass in tests that use the production start-up order:
- **Projects:** no banner in the first session; a banner for returning users once bootstrap finishes
- **Check, Verdict and Buy:** banners
- **Settings:** no ads
- **Interstitial:** only when leaving Verdict, at least 90 s apart, never in the first session

## Evidence
- Flutter 3.50.1 in apps/yarn-runway/app at 5c1f23c:
  - `flutter pub get` OK
  - `dart format` 0 changed
  - `flutter analyze` clean
  - `flutter test` +92, all passed
- `python3 scripts/validate_repo.py`: passed
- Attempt 1 defects resolved:
  1. **Projects banner (fixed).** `projects_screen.dart:143-147` now uses `BannerSlot(ads:, session:, hideInFirstSession: true)`. `enabled: ads.isReady` was removed at `check_screen.dart:418`, `verdict_screen.dart:117` and `buy_screen.dart:240`. The QA test "returning user: Projects banner appears once bootstrap finishes" now passes. The QA test files were kept unchanged. I checked that their assertions and thresholds were not weakened.
  2. **Emulator smoke (fixed).** Run 46806476355 completed with success on API 24 and API 34.
- QA tests added in attempt 2, uncommitted, in `apps/yarn-runway/app/test/qa/qa_startup_order_test.dart`. Both pass:
  - "production session tracker: returning user gets the banner" (uses `mockPreviousSessions(3)`)
  - "production session tracker: fresh install shows no banner" (uses `mockPreviousSessions(0)`)

## Defects (required if not PASS)
None.

## Notes
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy` (known and flagged in code).
- The README.md under app/ is still starter text (not user-facing).
- No physical-device (Firebase Test Lab) coverage yet. That waits until the Founder creates Firebase.
- Nothing was committed by QA. The QA test files under `app/test/qa/` should be committed along with the app.
