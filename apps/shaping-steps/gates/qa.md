---
gate: qa
app: shaping-steps
verdict: FAIL
reviewer: qa
date: 2026-12-02
attempt: 3
---

# QA gate: Shaping Steps

## Verdict
**FAIL**: rework 3 (46265fe) moved the Plan result banner into a lazily built `ListView.builder`. Each time the user scrolls the banner off screen and back, it is disposed and a brand-new banner ad is requested (defect 1). Everything else passes: suite green, APK builds, spacing and licence changes OK.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 28 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 78 passed, 0 failed, 0 skipped. Separately, `flutter test test_store` (store screenshot goldens) passed 2
- [x] `flutter build apk --debug` succeeds. CI link: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46810173048 (PR app-ci at 46265fe, job `build (shaping-steps)` 143218217876 success; `build (yarn-runway)` also success)
- [x] `app-ci` emulator smoke on API 24 and API 34. Passed at 9285477 (run 46805107426). Not re-dispatched for 46265fe: rework 3 changes only Dart UI, strings and studio_core Dart, with no Android, manifest or dependency changes (`git diff --stat 21be462 46265fe -- android pubspec.*` is empty). **Must be re-dispatched on the head that fixes defect 1.**

### Required tests exist
- [x] App boots to the home screen: `test/app_test.dart`
- [x] Every screen in `spec.md` is reachable: `test/app_test.dart` (1.3x walk), `test/qa_dark_mode_test.dart`
- [x] Consent before ads init: `test/studio_policy_test.dart`; `test/banner_bootstrap_test.dart`
- [x] No ad on the first screen of the first session: `test/app_test.dart`, `test/banner_bootstrap_test.dart` (real tracker and bootstrap order)
- [x] Interstitial frequency cap: `test/studio_policy_test.dart`
- n/a Games: not a game

### Manual / judgement
- [x] Every acceptance criterion in `spec.md` checked (table below)
- [x] Back button behaviour: unchanged since attempt 2
- [x] Text fits at 1.3x: `test/app_test.dart` 1.3x walk, and `test/ad_spacing_test.dart` runs at 1.0x and 1.3x
- [x] Dark mode: `test/qa_dark_mode_test.dart` passes
- [x] Offline launch: unchanged (local only; load error message; corrupt or over-limit plans dropped)
- [x] Settings: privacy policy, privacy options, licences. Material Icons (CC BY 4.0) is registered via `registerStudioLicenses()` in `main.dart` and in `StudioBootstrap`, and credited in `Strings.creditsBody`; tested in `test/studio_policy_test.dart`
- [x] No placeholder text or debug UI in the app. (Repo hygiene issue in Notes: golden-failure PNGs were committed under `test_store/failures/`. They are not in the APK.)
- [!] Ad placement review of rework 3: see defect 1

### Performance (games and heavy apps)
- n/a Not a game or heavy app (attempt 2 benchmark: largest allowed plans 1–16 ms)

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | In-row 64 -> 72: 8 increases, gaps differ by <= 1, sums to 64 | PASS | `test/plan/in_row_test.dart` |
| 2 | Over rows 60 -> 48 each end / 40 rows: 6 shaping rows, none after 40, ends at 48 | PASS | `test/plan/over_rows_test.dart` |
| 3 | Impossible over-rows input gives a clear error, not a plan | PASS | `test/app_test.dart` AC3 |
| 4 | Buttonholes 7 on 100 sts: gaps +-1, margins +-1 | PASS | `test/plan/buttonholes_test.dart` |
| 5 | Work mode survives restart; undo goes back one row | PASS | `test/app_test.dart` |
| 6 | >= 10 unit tests per algorithm | PASS | in-row 11, over-rows 11, buttonholes 10 (+ limits 6) |
| 7 | No ad in Work mode or on the first screen of the first session | PASS | No `BannerSlot` in `work_screen.dart`; home banner keeps `enabled: !isFirstSession` and rebuilds on readiness; `naturalBreak` first-session guard; tests above |
| 8 | Input limits with a clear error; largest plan < 200 ms | PASS | `test/plan/limits_test.dart`, `app_test.dart` over-limit test |
| 9 | App passes `checklists/qa-release.md` | FAIL | defect 1 |

## Evidence
- Local, Flutter 3.50.1, at 46265fe with a clean tree for shaping-steps: format 0 changed, analyze clean, `flutter test` "+78: All tests passed!", `flutter test test_store` "+2: All tests passed!"
- No test lines removed or weakened between 9285477 and 46265fe (`git diff -- test` has no removed lines). New: `test/ad_spacing_test.dart`, plus the licence test in `test/studio_policy_test.dart`
- Rework 3 ad-placement review:
  - Home: `Divider` + `BannerSlot` in `bottomNavigationBar`. The FAB has 16 dp extra bottom padding, giving >= 32 dp to the banner. The empty state has 48 dp bottom padding.
  - New plan: `Divider` + banner at the bottom, with 40 dp scroll padding.
  - Plan result: the pinned action bar is ad-free, with a `Divider` and 24 dp top padding. The banner is item 4 of the `ListView.builder` header, with 24 dp + `Divider` + 24 dp above it and 24 dp below. `test/ad_spacing_test.dart` asserts all distances at 1.0x and 1.3x.
  - Work mode: still no ads.
  - The spacing itself is OK.
- Defect 1 probe (temporary widget test, deleted afterwards): with `fakeStudioServices(firstSession: false)` and the example plan, I opened Plan result, then flung the list down 3000 px and back up five times. `FakeAdsService.bannersCreated` went from 3 to 8, i.e. one new banner request per scroll cycle.
- APK: PR app-ci run 46810173048 at 46265fe, `build (shaping-steps)` success
- Native and manifest: unchanged since attempt 1. `MainActivity.kt` keep-screen-on channel OK; no `<uses-permission>` in the app's main manifest

## Release manifest
**Pending.** Compliance defect 3 named qa as the evidence owner for the merged release manifest. The dispatch run https://github.com/VedroxLabs/ai-app-studio/actions/runs/46809631884 (sha 21be462) ran job `release-manifest (shaping-steps)` (143216342507), which **failed** in the step "Build release APK for inspection". Per the coordinator, the cause is a release lint crash in `webview_flutter_android`, which platform-core is fixing. The apkanalyzer step was skipped, so no permissions, services, `foregroundServiceType` or min/target SDK data exists yet. (`release-guard (shaping-steps)` fails by design until accounts exist.) For when it is filled in: there are no Android or dependency changes between 21be462 and 46265fe, so a fixed run at any later head is valid evidence for this app. To fill in: full merged permission list, any `<service>`/`foregroundServiceType`, min SDK, target SDK.

## Defects (required if not PASS)
1. **Plan result banner is re-requested on every scroll**:
   - **What is wrong:** `plan_result_screen.dart` puts `BannerSlot` (`Key('result-banner-area')`) in the header items of a lazily built `ListView.builder`. When the user scrolls the row list, the item leaves the cache extent and is disposed: `BannerSlot._release` disposes the ad. Scrolling back builds a new `BannerSlot`, which calls `createBanner` and loads a fresh ad (measured: 5 extra requests in 5 scroll cycles). This is user-driven ad refresh far faster than AdMob's 30 s minimum. It inflates requests and impressions, which is an AdMob invalid-traffic and policy risk, and under "any doubt, don't ship" it must be fixed. yarn-runway likely has the same pattern (its banner was also moved into scroll content); check it there too.
   - **Remediation:** keep the banner alive while the screen is open. Either (a) in studio_core, make `BannerSlot` use `AutomaticKeepAliveClientMixin` (`wantKeepAlive => _banner != null`), so it survives lazy lists; or (b) in the app, render the Plan result as a `CustomScrollView` with the header, including the banner, in a non-recycled `SliverToBoxAdapter`/`SliverList` with `KeepAlive`, and the row list as a separate `SliverList.builder`. Add a widget test asserting that `bannersCreated` does not increase after scrolling the result list away and back several times. Keep `ad_spacing_test.dart` green, then re-dispatch the emulator smoke test.
   - **Owner:** flutter-builder (app change and test). If option (a) is chosen: platform-core.

## Notes
- Repo hygiene (non-blocking, owner flutter-builder): 46265fe committed 20 golden-failure images under `apps/shaping-steps/app/test_store/failures/*.png` (`*_isolatedDiff/maskedDiff/masterImage/testImage`). They are test debris, not shipped in the APK. `git rm` them and add `test_store/failures/` to `.gitignore`.
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy` unless overridden at build time.
- Firebase Test Lab physical-device coverage: n/a until the Founder creates Firebase.
- QA-authored `test/qa_dark_mode_test.dart` is unchanged and passing.
