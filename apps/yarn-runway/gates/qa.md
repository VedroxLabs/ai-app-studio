---
gate: qa
app: yarn-runway
verdict: FAIL
reviewer: qa
date: 2026-12-02
attempt: 4
---

# QA gate: Yarn Runway

## Verdict
**FAIL**: rework 3 fixes the FAB-over-banner defect, and CI (build, emulator smoke on API 24 and API 34, release manifest) is green. One regression from moving the banner into the list remains: on Buy estimate the system navigation inset reaches the banner slot and squeezes the 50 dp ad view (QA test red, defect 1).

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 31 files, 0 changed
- [x] `flutter analyze`: No issues found
- [!] `flutter test`: 104 passed, 1 failed, 0 skipped. The failure is the new QA test `test/qa/qa_banner_inset_test.dart` "Buy estimate: no system inset at the banner slot" (defect 1). Everything else is green, including the builder's scroll-sweep accidental-click group and all earlier QA tests
- [x] `flutter build apk --debug`: success at 2d79930 (rework 3 pushed), app-ci dispatch run 46812203876: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143225026404
- [x] `app-ci` emulator smoke test, same run:
  - API 24: success, https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143226576865
  - API 34: success, https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143226576992
- [x] Release manifest (`release_inspect=true`), job https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812203876/job/143225026412:
  - **Permissions:** `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `com.google.android.gms.permission.AD_ID`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, and `com.vedroxlabs.yarn_runway.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. All come from the ads SDK and its AndroidX dependencies. The app itself declares none.
  - **Components:** 2 providers, 5 services and 9 receivers (from the merged SDK manifests).
  - **SDK levels:** minSdk 24 and targetSdk 36, from the Flutter 3.50.1 defaults (`FlutterExtension.kt`) used by `build.gradle.kts`. I could not download the artifact through the sandbox proxy, so these values are not read from the APK. The job's step summary shows them.
- n/a `release-guard (yarn-runway)`: failure, "release is signed with the debug key". This is a publish-time guard, not part of `checklists/qa-release.md`. It is expected until the Founder provides an upload key. Recorded in Notes.

### Required tests exist
- [x] App boots to the home screen (app_test)
- [x] Every screen in spec.md is reachable (app_test)
- [x] Consent completes before AdsService initialises (studio_policy_test)
- [x] No ad widget on the first screen of the first session: app_test, plus `qa_startup_order_test.dart` (4 cases, real start-up order, fake and production session tracker)
- [x] Interstitial frequency cap respected (studio_policy_test, app_test)
- n/a Games tick/level test: this is a tools app

### Manual / judgement
- [x] Every acceptance criterion checked (see the table below)
- [x] Back button: unchanged; tested
- [x] 1.3x font: tested, including the scroll sweep on Verdict at 1.3x on a small phone
- [x] Dark mode: tested
- [x] Offline launch: content is local; the emulator launch is clean
- [x] Settings has the privacy policy, privacy options, licences and credits (Material Icons CC BY 4.0)
- [x] No placeholder text or debug UI (policy URL: compliance item)
- [!] **Ad placement and rendering:**
  - The FAB is gone. Projects now has a pinned "New check" bar with a divider and 32 dp of top padding.
  - `ContentBanner` reserves the real 320 × 50 area.
  - The builder's group sweeps every 10 dp of scroll on all ad screens and keeps ≥ 32 dp plus a divider between the visible banner part and every button.
  - The Projects banner has a `GlobalKey`, so adding or deleting projects does not re-request it (tested).
  - The bottom inset on Buy is still wrong (defect 1).

### Performance
- [x] Inputs are bounded: rowsNeeded ≤ 99,999, the simulation is capped at 100k rows, there are at most 6 colours, and results are memoised.
- [x] Worst case: about 6 ms per call locally (median of 9 warmed runs). 10x the rows costs 6.5–8.6x the time, which is linear. See "Perf test decision".

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Verdict rule; 50→47.6 g, 18 rows → 18 left, Tight; 20 rows → "Short by ~2 rows" | PASS | runway_test, app_test AC1 |
| 2 | Shaping "+2 sts every 4 rows" lowers rows left | PASS | shaping_test, app_test AC2 |
| 3 | g ↔ oz and cm ↔ in give the same verdict | PASS | unit and widget tests |
| 4 | Second weight ≥ first → inline error | PASS | app_test AC4 |
| 5 | Readings persist; re-weigh updates the verdict | PASS | storage_test, app_test AC5 |
| 6 | ≥ 10 unit tests each area | PASS | 15 / 14 / 12 / 12 |
| 7 | App passes checklists/qa-release.md | FAIL | defect 1 |

## Evidence
- **Local runs** (Flutter 3.50.1, local rework 3, which matches pushed 2d79930 for this app): `dart format` 0 changed; `flutter analyze` clean; `flutter test` +104 −1; `validate_repo.py` passed.
- **Builder edits to `qa_banner_scroll_test.dart` (verified, not weakened):**
  - (1) The button lookup changed from FAB to `Key('new-check')`. This is required, because the FAB no longer exists.
  - (2) The `reason:` string is now guarded. This was a genuine QA bug: `overlaps.first` threw `StateError` when the list was empty, so the test could never pass.
  - The sweep, the 320 × 50 model and both assertions are unchanged.
  - With a pinned bar outside the list viewport, the overlap assertion now holds structurally. The builder's 10 dp sweep group carries the ≥ 32 dp check.
- **Defect 1 root cause:**
  - `buy_screen.dart` has no `bottomNavigationBar`, and its `ListView` uses an explicit `padding` (16, 8, 16, 0). Scaffold does not strip the bottom view padding for its body, and an explicit-padding `ListView` does not consume it, so widgets inside the list still see `MediaQuery.padding.bottom`.
  - `BannerSlot` wraps the `AdWidget` in `SafeArea(top: false)` inside `ContentBanner`'s fixed 50 dp `SizedBox`. With a 24 dp gesture-navigation inset, the ad view gets about 26 dp instead of 50 dp: the creative is cropped, or AdMob reports insufficient space.
  - The QA test measures 24.0 dp of inset at the slot on Buy and 0 on Projects and Runway check, where Scaffold removes it because a pinned `bottomNavigationBar` exists.
  - targetSdk 36 means edge-to-edge is enforced on Android 15+, so this happens on real gesture-navigation devices. The end of the Buy list also runs under the navigation bar, because its bottom padding is 0.
  - The emulator smoke test cannot catch this, since it only checks that the process is alive.

## Perf test decision (CI failure at 7bc2f0c)
- PR run 46812617038 failed `build (yarn-runway)` on QA's own `qa_perf_test.dart`: 17,162 µs/call against a < 16,000 µs single-mean threshold on a shared GitHub runner (https://github.com/VedroxLabs/ai-app-studio/actions/runs/46812617038/job/143226554133). The same code measures about 6–9 ms locally, and the same test passed in run 46812203876.
- **Decision: test robustness, not an app defect.**
  - The worst case needs absurd inputs (a 1e12 g ball, or 1e-5 g per row) to reach the 100k-row simulation cap.
  - The algorithm is linear and bounded, and results are memoised, so it runs once per input change and never on an ANR path.
  - A closed-form rewrite of the shaping and stripes maths would put correctness risk on core code to shave milliseconds off a pathological case. No defect is raised.
- **QA updated its own test so that it measures the intent (no super-linear or ANR path) rather than runner speed:**
  - (a) **Absolute bound.** Median of 9 runs after a warm-up, per call < 50 ms. That is 100x below the 5 s ANR threshold, and any O(n²) path at 100k rows would take seconds.
  - (b) **New machine-independent scaling check.** 10x the simulated rows must cost < 40x the time. Linear is about 10x (measured 6.5–8.6x); quadratic would be about 100x.
- This is a re-specification by the test's author, documented here, not a weakening to get green: the old 16 ms figure was a frame budget measured on desktop JIT and was never a device guarantee. The new scaling check catches the sibling app's O(n²) class of bug on any runner.
- Optional for flutter-builder (non-blocking): the Verdict margin slider recomputes on every drag event. Caching per margin value would remove the residual jank in the pathological case.

## Defects (required if not PASS)
1. **Buy estimate: the system navigation inset squeezes the in-content banner**: on Buy, `BannerSlot`'s `SafeArea` inside the fixed 320 × 50 `banner-area` sees the gesture-bar inset (24 dp in the test). The ad view gets about 26 dp, so the creative is cropped or rejected for insufficient space. The end of the list also sits under the navigation bar. → Fix, either way:
   - in `ContentBanner`, wrap the slot in `MediaQuery.removePadding(context: context, removeTop: true, removeBottom: true, …)`; or
   - in `buy_screen.dart`, give the `ListView` a bottom padding of `MediaQuery.paddingOf(context).bottom` and strip the inset for its children (for example by wrapping the list in `MediaQuery.removePadding(removeBottom: true)` after reading the inset).

   Then make `test/qa/qa_banner_inset_test.dart` pass unchanged. Consider also adding a Verdict case to it. → owner: flutter-builder

## Notes
- **release-guard** fails only on debug signing. An upload-key signingConfig from CI secrets is a Founder/account item, and it gates publish, not QA. The guard also checks test AdMob IDs and the placeholder policy URL. Those are expected until AdMob and hosting exist.
- **Release lint workaround:** `android/app/build.gradle.kts` has `lint { checkReleaseBuilds = false }` (the studio LINT_MARKER), so release lintVital checks are skipped. This is acceptable for the pilot. platform-core should keep it on its list to revisit before the first real release.
- **For compliance-gate:**
  - The release APK carries `FOREGROUND_SERVICE` and `WAKE_LOCK` (from the ads SDK's AndroidX WorkManager or other SDK manifests, not app code), plus the `AD_ID` and AdServices permissions. Check the Play foreground-service declaration needs and the Data safety entries.
  - The policy URL is still example.com.
- `studio_core` BannerSlot keep-alive (d5d1d6e) is in and compatible. `ContentBanner` also keeps itself alive, which is harmless.
- Nothing was committed by QA. QA test files:
  - `app/test/qa/qa_perf_test.dart`: updated, 5 tests, green
  - `app/test/qa/qa_startup_order_test.dart`: green
  - `app/test/qa/qa_banner_scroll_test.dart`: builder-adapted, green
  - `app/test/qa/qa_banner_inset_test.dart`: new; Projects and Check green, Buy red until defect 1 is fixed
