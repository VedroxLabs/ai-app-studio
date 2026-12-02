---
gate: qa
app: shaping-steps
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 5
---

# QA gate: Shaping Steps

## Verdict
**PASS**: re-confirmed at c35dd1d after the studio_core `BannerSlot` inline-mode change (13a2c14). Home and New plan banners use the bottom-bar layout, with the 24 dp inset added below a full 320x50 ad. The Plan result banner is inline: no inset, full 50 dp box. Spacing tests still pass. The attempt-3 defect, fixed at d5d1d6e, stays fixed. `BannerSlot` now keeps itself alive in lazy lists, and a QA regression test on the real Plan result screen shows no new banner request after 5 scroll cycles. Local checks are green, the APK and release APK build, the emulator smoke test passes on API 24 and 34, and every acceptance criterion passes.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 30 files, 0 changed (at c35dd1d)
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 80 passed, 0 failed, 0 skipped at c35dd1d (includes QA's `test/qa_banner_scroll_test.dart` and new `test/qa_banner_inset_test.dart`). `packages/studio_core`: 33 passed. `flutter test test_store`: 2 passed
- [x] `flutter build apk --debug` succeeds. CI link at 13a2c14 (the studio_core change; c35dd1d only touches yarn-runway's gate file and board.md): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46813881593 (PR app-ci, job `build (shaping-steps)` 143230643500 success). The PR app-ci run for c35dd1d (46814511943) was cancelled, superseded by a push of acce6b4. That commit only changes yarn-runway and gate docs; its app-ci run was in progress when this was written: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46814895417. Earlier: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46811267813 (workflow_dispatch at d5d1d6e, job `build (shaping-steps)` 143221851861 success)
- [x] `app-ci` emulator smoke passes on API 24 and API 34: same run, `emulator-smoke (shaping-steps, 24)` 143223230988 and `(shaping-steps, 34)` 143223230970 both success (d5d1d6e). Not re-run for 13a2c14: the change is Dart layout only in `BannerSlot`, with no native, manifest or dependency change. The Orchestrator may re-dispatch before publish for belt-and-braces.

### Required tests exist
- [x] App boots to the home screen: `test/app_test.dart`
- [x] Every screen in `spec.md` is reachable: `test/app_test.dart` (1.3x walk), `test/qa_dark_mode_test.dart`
- [x] Consent before ads init: `test/studio_policy_test.dart`, `test/banner_bootstrap_test.dart`
- [x] No ad on the first screen of the first session: `test/app_test.dart`, `test/banner_bootstrap_test.dart` (real tracker and bootstrap order)
- [x] Interstitial frequency cap: `test/studio_policy_test.dart`
- n/a Games: not a game

### Manual / judgement
- [x] Every acceptance criterion in `spec.md` checked (table below)
- [x] Back button behaviour: unchanged since attempt 2
- [x] Text fits at 1.3x: `test/app_test.dart`, `test/ad_spacing_test.dart` (1.0x and 1.3x)
- [x] Dark mode: `test/qa_dark_mode_test.dart`
- [x] Offline launch: local only; load-error message; corrupt or over-limit plans dropped
- [x] Settings: privacy policy, privacy options, licences (Material Icons CC BY 4.0 registered and credited; tested)
- [x] No placeholder text or debug UI. Golden-failure PNGs were removed and `/test_store/failures/` is gitignored (d5d1d6e)
- [x] Ad placement (QA review): spacing per C24 (`ad_spacing_test.dart`); Work mode ad-free; Plan result banner kept alive in its lazy list (no scroll-driven refresh). Inline mode (13a2c14), checked with a 24 dp bottom inset in `test/qa_banner_inset_test.dart`: Home and New plan `BannerSlot` resolve to the bottom-bar layout and see the 24 dp inset, so the frame is a 50 dp ad plus 24 dp below it (74 dp). Plan result resolves to inline, so the frame is exactly 50 dp with padding removed; the ad box is 320x50 in both modes. The spacing gaps come from fixed boxes outside the slot: the FAB sits above the bottom bar; the result has 24 dp + Divider + 24 dp above and 24 dp below the banner, plus 24 dp top padding on the pinned bar. A taller ad therefore does not shrink any gap, and `ad_spacing_test.dart` still passes

### Performance (games and heavy apps)
- n/a Not a game or heavy app (attempt-2 benchmark: largest allowed plans 1–16 ms)

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | In-row 64 -> 72: 8 increases, gaps differ by <= 1, sums to 64 | PASS | `test/plan/in_row_test.dart` |
| 2 | Over rows 60 -> 48 each end / 40 rows: 6 shaping rows, none after 40, ends at 48 | PASS | `test/plan/over_rows_test.dart` |
| 3 | Impossible over-rows input gives a clear error, not a plan | PASS | `test/app_test.dart` AC3 |
| 4 | Buttonholes 7 on 100 sts: gaps +-1, margins +-1 | PASS | `test/plan/buttonholes_test.dart` |
| 5 | Work mode survives restart; undo goes back one row | PASS | `test/app_test.dart` |
| 6 | >= 10 unit tests per algorithm | PASS | in-row 11, over-rows 11, buttonholes 10 (+ limits 6) |
| 7 | No ad in Work mode or on the first screen of the first session | PASS | No `BannerSlot` in `work_screen.dart`; home `enabled: !isFirstSession` with readiness rebuild; `naturalBreak` first-session guard; tests above |
| 8 | Input limits with a clear error; largest plan < 200 ms | PASS | `test/plan/limits_test.dart`, `app_test.dart` over-limit test |
| 9 | App passes `checklists/qa-release.md` | PASS | this report |

## Evidence
- Attempt 5 local run at c35dd1d (clean tree for shaping-steps apart from the new QA test): format 30 files / 0 changed; analyze clean; `flutter test` +80 passed; `test_store` +2; studio_core +33. Attempt 4 local run at d5d1d6e (shaping-steps tree clean apart from the new QA test): format 0 changed; analyze clean; `flutter test` "+79: All tests passed!"; `flutter test test_store` "+2: All tests passed!"
- Diff 46265fe..d5d1d6e for shaping-steps:
  - `.gitignore` adds `/test_store/failures/`
  - 20 failure PNGs deleted
  - `android/app/build.gradle.kts` adds `lint { checkReleaseBuilds = false }`, the workaround for the `webview_flutter_android` lintVital crash
  - Plus the studio_core `BannerSlot` change: `AutomaticKeepAliveClientMixin`, `keepAlive` defaults to true, `super.build` called
  - No app `lib/` or test changes; no tests removed or weakened
- Defect-1 re-test on the real Plan result screen: new `test/qa_banner_scroll_test.dart`. Fake services (not first session), example plan, Make plan, then five cycles of fling -3000 px / +3000 px on the result `ListView`. `FakeAdsService.bannersCreated` is unchanged and the banner is still present. Before the fix, the identical probe at 46265fe went from 3 to 8 requests.
- APK, release APK and emulator: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46811267813. Jobs build, release-manifest and both emulator-smoke jobs succeeded; `release-guard (shaping-steps)` failed by design (no accounts yet)
- Native and manifest source: unchanged since attempt 1. `MainActivity.kt` keep-screen-on channel OK; no `<uses-permission>` in the app's own `AndroidManifest.xml`

## Release manifest
Source: job `release-manifest (shaping-steps)` 143221851813 in run 46811267813 (sha d5d1d6e). `flutter build apk --release` with test ad IDs, debug-signed; "Built build/app/outputs/flutter-apk/app-release.apk (53.6MB)". Inspected with apkanalyzer. Values were read from the job log, because downloading the `shaping-steps-release-manifest` artifact is blocked by this sandbox's egress proxy (blob storage host refused).

**Merged permissions (release APK, full list from `apkanalyzer manifest permissions`):**
1. `com.google.android.gms.permission.AD_ID`
2. `com.vedroxlabs.shaping_steps.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (androidx.core signature permission for non-exported dynamic receivers)
3. `android.permission.INTERNET`
4. `android.permission.FOREGROUND_SERVICE`
5. `android.permission.ACCESS_NETWORK_STATE`
6. `android.permission.WAKE_LOCK`
7. `android.permission.ACCESS_ADSERVICES_AD_ID`
8. `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
9. `android.permission.ACCESS_ADSERVICES_TOPICS`

None are declared by the app itself. They come from merged library manifests (Google Mobile Ads / Play services and their androidx dependencies). No typed `FOREGROUND_SERVICE_*` permissions are present.

**Services / receivers / providers:**
- The job's `components.txt` greps `<service|foregroundServiceType|<receiver|<provider`. It found 2 `<provider>`, 5 `<service>` (manifest lines 168, 241, 247, 254, 405) and 9 `<receiver>` elements.
- **No line contains `foregroundServiceType`**, so no foreground service type is declared anywhere in the merged manifest.
- Component class names are not printed in the log; they are in the artifact's `manifest-print.xml`.

**min / target SDK:**
- **minSdk 24, targetSdk 36 (derived).** `build.gradle.kts` uses `flutter.minSdkVersion` / `flutter.targetSdkVersion`, which are 24 / 36 in Flutter 3.50.1 (`flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt:26,34`; compileSdk 36). A library needing a higher minSdk would have failed the build.
- The apkanalyzer `min-sdk.txt` / `target-sdk.txt` values only go to the job summary and artifact, not the log. To confirm the exact values, read the run summary page or the artifact.

For compliance-gate:
- `FOREGROUND_SERVICE` and `WAKE_LOCK` come from SDK dependencies (likely androidx.work via Play services ads). The app has no foreground service of its own, and no `foregroundServiceType` is declared.
- `AD_ID` and the `ACCESS_ADSERVICES_*` permissions are expected with Google Mobile Ads and must match the Data safety and Advertising ID declarations.

## Defects (required if not PASS)
None.

## Notes
- `lint { checkReleaseBuilds = false }` disables release lintVital for the app. It is an accepted workaround for the upstream `webview_flutter_android` lint crash. Analyzer and tests still gate Dart code. platform-core should remove it once upstream is fixed.
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy` unless overridden at build time.
- `test/qa_banner_scroll_test.dart` (attempt 4) is committed. QA added `apps/shaping-steps/app/test/qa_banner_inset_test.dart` in attempt 5 (not committed). Release-manifest evidence from d5d1d6e still applies: there are no Android or dependency changes since. `test/qa_dark_mode_test.dart` is unchanged.
- The working tree has uncommitted yarn-runway changes (not reviewed here; separate app).
- Firebase Test Lab physical-device coverage: n/a until the Founder creates Firebase.
