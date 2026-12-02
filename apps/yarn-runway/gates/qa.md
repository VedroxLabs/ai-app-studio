---
gate: qa
app: yarn-runway
verdict: FAIL
reviewer: qa
date: 2026-12-02
attempt: 1
---

# QA gate: Yarn Runway

## Verdict
**FAIL**: the maths, all seven acceptance criteria and the ad-safety rules pass, but in the real start-up order the Projects banner never appears for returning users (spec ad placement not met, QA test red), and the emulator smoke test has not completed (defects 1 and 2).

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 28 files, 0 changed
- [x] `flutter analyze`: No issues found
- [!] `flutter test`: 88 passed, 1 failed, 0 skipped. The 83 builder tests all pass. QA added 6 tests and 1 of them fails: `test/qa/qa_startup_order_test.dart` "returning user: Projects banner appears once bootstrap finishes" (defect 1)
- [x] `flutter build apk --debug` succeeds at 7527971 (app-ci dispatch run 46804141392, job "build (yarn-runway)": format, analyze, test, build apk and upload all succeeded): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46804141392/job/143197842759
- [!] `app-ci` emulator smoke test on API 24 and API 34: **pending, not verified**. The dispatched run 46804141392 got as far as the install-and-launch step, then both jobs were cancelled by the workflow concurrency group when new commits (0288ff8, 58544ac, 9285477) were pushed to the branch: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46804141392 (defect 2)

### Required tests exist
- [x] App boots to the home screen: app_test "boots to Projects with the example walkthrough"
- [x] Every screen in spec.md is reachable: Projects, Runway check, Verdict, Buy estimate and Settings are all reached in app_test (returning-user banner test, settings test, 1.3x test)
- [x] Consent completes before AdsService initialises: studio_policy_test "consent completes before the ads SDK initialises" and "ads never initialise without consent"
- [x] No ad widget on the first screen of the first session: app_test "no banner on the first screen of the first session", plus QA "first session: still no Projects banner after bootstrap finishes" (passes)
- [x] Interstitial frequency cap respected: studio_policy_test (90 s cap, first session) and app_test ("at least 90 s apart", "no interstitial in the first session, even after 10 min", "no interstitial anywhere but leaving Verdict")
- n/a Games tick/level test: this is a tools app

### Manual / judgement
- [x] Every acceptance criterion checked (see the table below)
- [x] Back button: Verdict uses `PopScope`, and both back and "Re-weigh later" go through `leftVerdict` (tested). The other screens use the default Navigator pop, and app_test navigates back from each one
- [x] 1.3x font: app_test "every screen fits a small phone at 1.3x text" passes with no overflow
- [x] Dark mode: app_test "dark mode renders Projects and Verdict"; theme.dart has a dark variant. Red is used only for Short
- [x] Offline launch: all content is local. Ads stay off without consent or network. On a storage error the app shows `Strings.loadError`, never a blank screen
- [x] Settings has a privacy policy link, privacy options (UMP) and licences through `StudioSettingsTiles`, plus units, bind-off and credits. No ads (tested)
- [x] No placeholder text or debug UI: `debugShowCheckedModeBanner: false`, and the starter placeholder content was removed. The policy URL still defaults to `https://example.com/privacy` (a compliance-gate item, see Notes)

### Performance (heavy inputs)
- [x] No unbounded work. `rowsNeeded` is capped at 99,999 (validated), the row simulation is O(rows) and capped at 100,000, there are at most 6 colours, and the buy estimate is O(pieces). QA worst case (6 colours, shaping, 99,999 rows, a 1e12 g ball): about 8 to 10 ms per `computeRunway` on desktop JIT. Realistic inputs take microseconds. No ANR path was found. See Notes for a minor jank observation.
- n/a Cold start and profile-run jank on an emulator low-end profile: no local Android SDK. The CI emulator smoke test is pending (defect 2)

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Verdict rule; 50→47.6 g, 18 rows → 18 left, Tight; 20 rows → "Short by ~2 rows" | PASS | `runway.dart` closed form `floorEps((remaining − 1.5·perRow)/perRow)`; runway_test (15 cases, plus a 2000-case random check); app_test AC1 ×2 |
| 2 | Shaping "+2 sts every 4 rows" raises per-row cost and lowers rows left | PASS | shaping_test (14), app_test AC2 (17 vs 18) |
| 3 | g ↔ oz and cm ↔ in give the same verdict | PASS | the engine is unit-agnostic (ratios only); 500 random unit cases; app_test AC3; buy cm/in test |
| 4 | Second weight ≥ first → inline error | PASS | `RunwayProblem.afterNotLess`; app_test AC4 |
| 5 | Readings persist across restarts; re-weighing updates the verdict | PASS | storage_test; app_test AC5 (restart, then re-weigh turns Tight into "Makes it with ~3 rows spare") |
| 6 | ≥ 10 unit tests each for runway, shaping, stripes and buy estimate | PASS | 15 / 14 / 12 / 12 |
| 7 | App passes checklists/qa-release.md | FAIL | defects 1 and 2 |

Ad placement rules vs spec: no banner on Projects in the first session (pass). Banners on Check, Verdict and Buy (pass). None on Settings (pass). The interstitial fires only when leaving Verdict, at least 90 s apart and never in the first session (pass). The banner on Projects for returning users is **not shown** in the production start-up order (fail, defect 1).

## Evidence
- `export PATH=/home/user/sdk/flutter/bin:$PATH` (Flutter 3.50.1) in apps/yarn-runway/app: `flutter pub get` OK; `dart format --set-exit-if-changed lib test` 0 changed; `flutter analyze` no issues; `flutter test` +88 −1
- `python3 scripts/validate_repo.py`: passed
- CI checks for 7527971: PR run 46804115271 was cancelled by a newer push. Dispatch run 46804141392 (`slug=yarn-runway`, `emulator=true`, head 752797159b): build success; emulator-smoke API 24 and API 34 cancelled at "Install, launch, and check the app is still alive after 20 s". A later PR run on 9285477 (46805053018) failed `flutter build apk` on a Gradle plugin-portal download error (network/infra, not app code; format, analyze and test passed there)
- Defect 1 root cause: `lib/main.dart` calls `runApp()` before `StudioBootstrap(services).run()`. `lib/features/home/projects_screen.dart:141-144` passes `enabled: services.ads.isReady && !services.session.isFirstSession`, which is evaluated at first build (ads not ready yet), and `bottomNavigationBar` sits outside the screen's `ListenableBuilder`, so nothing rebuilds it when ads become ready. The builder's tests miss this because `readyServices()` initialises ads *before* `pumpWidget`. The same `enabled: ads.isReady` pattern is at `check_screen.dart:420`, `verdict_screen.dart:103` and `buy_screen.dart:241`. Those screens are normally opened after bootstrap, but they have the same latent issue
- This is not caused by the concurrent studio_core edit. The current `BannerSlot` (58544ac) listens to `AdsService.readiness`, and its doc comment says passing `ads.isReady` in `enabled` "then stays empty until its parent rebuilds". The app's call sites prevent the fix from taking effect. shaping-steps had the same defect (fixed in 9285477)
- QA tests added (kept in the suite, uncommitted):
  - `apps/yarn-runway/app/test/qa/qa_startup_order_test.dart`: production start-up order, returning user (FAILS) and first session (passes)
  - `apps/yarn-runway/app/test/qa/qa_perf_test.dart`: worst-case runway timing, the rowsNeeded cap, huge stripe/sample/every values, and buy estimate with 1000 huge pieces (all pass)

## Defects (required if not PASS)
1. **Projects banner never appears for returning users in the real start-up order**: `projects_screen.dart:141-144` freezes `enabled` at first build, before `StudioBootstrap` makes ads ready, so the spec's "banner afterwards" placement on Projects is never served (QA test `test/qa/qa_startup_order_test.dart` fails) → on Projects use `BannerSlot(ads: services.ads, session: services.session, hideInFirstSession: true)` (the slot reads readiness and the session lazily). On Check, Verdict and Buy drop `enabled: ...isReady` and use `BannerSlot(ads: ...)`. Make the QA start-up-order test pass without weakening it, and keep "no banner on the first screen of the first session" green. It is also worth adding a variant that uses the production `PrefsSessionTracker` via `mockPreviousSessions(n)` from `studio_core/testing.dart`. → owner: flutter-builder
2. **Emulator smoke test not completed**: app-ci dispatch run 46804141392 (API 24 and API 34) was cancelled by the concurrency group when newer commits were pushed to claude/project-thread-o8otn6 → after defect 1 is fixed and pushed, dispatch `app-ci` once with `slug=yarn-runway, emulator=true` and avoid pushing to the branch until it finishes. Re-run `build apk` too if the Gradle plugin-portal error seen in run 46805053018 recurs (infra flake). → owner: orchestrator

## Notes
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy` (known and flagged in code). Same situation as shaping-steps.
- Minor and non-blocking: `computeRunway` is recomputed in `build()` (one call per project card on Projects, and on every drag event of the Verdict margin slider). It is bounded at about 10 ms on desktop in a pathological worst case, so there is no ANR risk, but it could jank a low-end phone with absurd inputs (for example a 0.001 g/row reading). Memoising the result per project and bind-off setting would remove this.
- The builder's README.md under app/ is still starter text (not user-facing).
- Nothing was committed. The two QA test files are new and uncommitted.
