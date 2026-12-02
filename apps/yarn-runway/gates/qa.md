---
gate: qa
app: yarn-runway
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 5
---

# QA gate: Yarn Runway

## Verdict
**PASS**: at 13a2c14 (rework 4) the suite is green locally and on the CI runner (108 tests, 0 skipped, QA tests included), the APK builds, the attempt-4 inset defect is fixed, and all spec acceptance criteria and ad-placement rules pass. The emulator and release-manifest evidence from run 46812203876 still applies, because no Android files changed.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 31 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 108 passed, 0 failed, 0 skipped. `test/qa` (13 tests) passes on its own too
- [x] `flutter build apk --debug`: success at 13a2c14. PR app-ci run 46813881593, job "build (yarn-runway)", where format, analyze, test and build APK all succeeded: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46813881593/job/143230643589
  - The QA perf test passed on the runner: worst case 11,115 µs per call (limit 50,000), and 10x rows cost 9.4x the time (limit 40x).
- [x] `app-ci` emulator smoke test from run 46812203876 at 2d79930 still applies:
  - API 24 success: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143226576865
  - API 34 success: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143226576992
  - Between 2d79930 and 13a2c14, nothing changed under `apps/yarn-runway/app/android/`, in the app's or studio_core's `pubspec.yaml`, or in any native code. Only Dart layout code changed.

### Required tests exist
- [x] App boots to the home screen (app_test)
- [x] Every screen in spec.md is reachable (app_test)
- [x] Consent completes before AdsService initialises (studio_policy_test)
- [x] No ad widget on the first screen of the first session:
  - app_test
  - `qa_startup_order_test.dart`, which uses the real start-up order with both the fake and the production session tracker
- [x] Interstitial frequency cap respected (studio_policy_test, app_test)
- n/a Games tick/level test: this is a tools app

### Manual / judgement
- [x] Every acceptance criterion checked (see the table below)
- [x] Back button: Verdict `PopScope` leads to `leftVerdict`. Other screens use the default pop. All tested
- [x] Text fits at 1.3x font scale (tested, including the scroll sweep on Verdict at 1.3x)
- [x] Dark mode correct (tested)
- [x] Offline launch: content is local, and the emulator launch was clean
- [x] Settings has the privacy policy, privacy options (UMP), licences and credits (Material Icons CC BY 4.0)
- [x] No placeholder or debug UI. The policy URL default is a compliance-gate item
- [x] Ad placement, all checked:
  - **Floating UI:** nothing floats over the ad. Projects has a pinned "New check" bar.
  - **Size:** the in-content banner reserves the real 320 × 50 area.
  - **Spacing:** ≥ 32 dp plus a divider separate the visible banner from every button, at every 10 dp of scroll on every ad screen (builder sweep group, plus `qa_banner_scroll_test.dart`).
  - **Banner requests:** the Projects banner is kept across adding and deleting projects.
  - **Settings:** no ads.
  - **Interstitial:** only when leaving Verdict, at least 90 s apart, and never in the first session.
- [x] Edge-to-edge (targetSdk 36):
  - `qa_banner_inset_test.dart` is unchanged and its 3 cases now pass. The banner slot sees 0 dp of system inset on Projects, Runway check and Buy, so the ad view keeps its full 50 dp.
  - Fix: `ContentBanner` wraps the slot in `MediaQuery.removePadding` and uses `BannerSlot(inline: true)`.
  - The builder's "edge-to-edge" group covers a 48 dp inset: lists end above the navigation bar, and pinned buttons sit above it.

### Performance
- [x] Inputs are bounded, the maths is linear (scaling check), results are memoised per project copy and per margin value, and there is no ANR path. Runner and local timings are above.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Verdict rule; 50→47.6 g, 18 rows → 18 left, Tight; 20 rows → "Short by ~2 rows" | PASS | runway_test (15 plus a 2000-case random check), app_test AC1 |
| 2 | Shaping "+2 sts every 4 rows" raises per-row cost and lowers rows left | PASS | shaping_test (14), app_test AC2 |
| 3 | g ↔ oz and cm ↔ in give the same verdict | PASS | 500 random unit cases, app_test AC3, buy cm/in |
| 4 | Second weight ≥ first → inline error | PASS | app_test AC4 |
| 5 | Readings persist across restarts; re-weigh updates the verdict | PASS | storage_test, app_test AC5 |
| 6 | ≥ 10 unit tests each for runway, shaping, stripes and buy estimate | PASS | 15 / 14 / 12 / 12 |
| 7 | App passes checklists/qa-release.md | PASS | this report |

## Evidence
- Flutter 3.50.1 locally at rework 4: `dart format` 0 changed; `flutter analyze` clean; `flutter test` +108; `validate_repo.py` passed. Locally the perf test measured 5,956 µs per call, and 10x rows cost 6.4x the time.
- `git compare 2d79930...13a2c14` shows no Android or pubspec files for yarn-runway or studio_core.
- QA test files:
  - **Checked unchanged:** `qa_banner_inset_test.dart` (3 cases, each `expect(slotBottomInset, 0)`) and `qa_startup_order_test.dart` (4 cases).
  - **Committed by the coordinator:** `qa_perf_test.dart`, the attempt-4 version (median plus scaling).
  - **Builder-adapted:** `qa_banner_scroll_test.dart`, the attempt-4 version, verified.
- Release manifest (run 46812203876, unchanged since):
  - **Permissions:** `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `AD_ID`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, and `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. All come from the SDKs; the app declares none.
  - **SDK levels:** minSdk 24 and targetSdk 36 (Flutter 3.50.1 defaults).

## Defects (required if not PASS)
None.

## Notes
- **release-guard** (publish-time, not part of the QA checklist) still fails on debug signing until the Founder provides an upload key. It also checks the test AdMob IDs and the placeholder policy URL. All three are expected before accounts exist.
- **Release lint:** `lint { checkReleaseBuilds = false }` is the studio workaround. platform-core should revisit it before the first real release.
- **For compliance-gate:**
  - `FOREGROUND_SERVICE` and `WAKE_LOCK` come in through the SDK.
  - The `AD_ID` and AdServices permissions affect the Data safety form.
  - The policy URL is still example.com.
- **Device coverage:** none on physical devices yet. Firebase Test Lab waits until the Founder creates Firebase.
- **Not committed by QA:** nothing was committed in this attempt. `test/qa/qa_banner_inset_test.dart` and the attempt-4 QA test changes should go in with the next commit if they are not already on the branch.
