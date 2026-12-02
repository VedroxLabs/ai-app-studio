---
gate: qa
app: shaping-steps
verdict: FAIL
reviewer: qa
date: 2026-12-02
attempt: 1
---

# QA gate: Shaping Steps

## Verdict
**FAIL**: the automated suite is green and every acceptance criterion passes, but a valid over-rows input hangs the UI thread (ANR risk) and the plan is recomputed on every launch and every Work-mode tap (defect 1).

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 25 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 59 passed, 0 failed, 0 skipped (58 from the builder + 1 QA dark-mode test)
- [x] `flutter build apk --debug` succeeds. CI link: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46802098995 (`build (shaping-steps)`, commit e84677a, artifact `shaping-steps-debug-apk`). This also compiles the edited `MainActivity.kt`.
- [x] `app-ci` emulator smoke test (manual dispatch) passes on API 24 and API 34: run https://github.com/VedroxLabs/ai-app-studio/actions/runs/46802882407, jobs `emulator-smoke (shaping-steps, 24)` and `(shaping-steps, 34)` both success (launch + alive after 20 s)

### Required tests exist
- [x] App boots to the home screen (widget test): `test/app_test.dart` "boots to an empty home with an example"
- [x] Every screen in `spec.md` is reachable: Plans, New plan, Plan result, Work mode, Settings are all reached in `test/app_test.dart` (1.3x test walks all five) and in `test/qa_dark_mode_test.dart`
- [x] Consent: `ConsentService` completes before `AdsService` initialises (unit test with fakes): `test/studio_policy_test.dart` "consent completes before the ads SDK initialises" and "ads never initialise without consent"
- [x] No ad widget on the first screen of the first session: `test/app_test.dart` "no banner on the first screen of the first session"
- [x] Interstitial frequency cap respected: `test/studio_policy_test.dart` "interstitials respect the 90 s cap and the first session", plus app-level "no interstitial in the first session, even after 90 s"
- n/a Games: not a game

### Manual / judgement
- [x] Every acceptance criterion in `spec.md` checked (see table below; AC8 depends on this gate)
- [x] Back button behaviour correct on every screen: default route pops everywhere; Start working uses `pushAndRemoveUntil(isFirst)` so Back from Work mode returns to Plans; Save pops to Plans; Work mode uses `PopScope` only to request the completion ad after leaving
- [x] Text fits at 1.3x system font: automated small-phone (360x640 dp) 1.3x walk through every screen raises no overflow (`test/app_test.dart`). Work card and completion view are inside `SingleChildScrollView`
- [x] Dark mode looks correct: `AppTheme.dark()` wired as `darkTheme`; QA added `test/qa_dark_mode_test.dart` which walks all five screens in platform dark mode with no exceptions. (No device visual review possible here; colours are theme-derived.)
- [x] Offline launch: all content is computed locally; storage load failures show `Strings.loadError` instead of a blank screen; corrupt saved data is dropped rather than crashing (`AppStore.load`, `SavedPlan.tryFromJson`). Ads simply stay off when offline
- [x] Settings has privacy policy link, privacy options (UMP, shown when required) and licences: `StudioSettingsTiles` in `settings_screen.dart:51`, tested in "settings: policy, licences, credits and terminology". The policy URL is still the `example.com` placeholder (compliance-gate item, see Notes)
- [x] No placeholder text or debug UI: `debugShowCheckedModeBanner: false`; starter placeholder content removed; no TODO/lorem in `lib/`
- [!] (added by QA, code inspection for crash/ANR) see defect 1

### Performance (games and heavy apps)
- n/a Cold start / jank profile: not a game or heavy app. But see defect 1 for a synchronous O(n^2) computation on the UI thread.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | In-row 64 -> 72: 8 increases, gaps differ by <= 1, sequence sums to 64 | PASS | `test/plan/in_row_test.dart:14,25` (round and flat) |
| 2 | Over rows 60 -> 48 each end over 40 rows: 6 shaping rows, none after 40, final 48 | PASS | `test/plan/over_rows_test.dart:12` (rows 7,14,21,28,34,40; ends at 48) |
| 3 | Impossible over-rows input shows a clear error, not a plan | PASS | `test/app_test.dart:82` (80 -> 50 each end over 10 rows: error text, no result screen) |
| 4 | Buttonholes: 7 holes on 100 sts, equal gaps +-1, equal margins +-1 | PASS | `test/plan/buttonholes_test.dart:14,22` |
| 5 | Work mode survives restart on the same row; undo goes back one row | PASS | `test/app_test.dart:96,117` |
| 6 | Unit tests cover all three algorithms with >= 10 cases each | PASS | in-row 11, over-rows 11, buttonholes 10 (+8 wording), each with a sweep asserting the stitch check |
| 7 | No ad in Work mode or on the first screen of the first session | PASS | `work_screen.dart` has no `BannerSlot`; completion interstitial only fires from `PopScope` after Work mode is popped; Home banner gated on `!isFirstSession`; `naturalBreak` returns early in the first session. Tests: `app_test.dart:96,134,164,186,194` |
| 8 | App passes `checklists/qa-release.md` | FAIL | defect 1 |

## Evidence
- `dart format --set-exit-if-changed lib test` -> "Formatted 25 files (0 changed)" (Flutter 3.50.1, local, 2026-12-02)
- `flutter analyze` -> "No issues found!"
- `flutter test` -> "+59: All tests passed!" (0 skipped)
- APK: app-ci run 46802098995, job `build (shaping-steps)` success, artifact `shaping-steps-debug-apk`
- Emulator smoke: app-ci workflow_dispatch run 46802882407, https://github.com/VedroxLabs/ai-app-studio/actions/runs/46802882407: build, emulator-smoke API 24 (job 143196206722) and API 34 (job 143196206804) all success
- `android/app/src/main/kotlin/com/vedroxlabs/shaping_steps/MainActivity.kt`: one `MethodChannel("shaping_steps/screen")`, `setKeepScreenOn` adds/clears `FLAG_KEEP_SCREEN_ON` on the activity window (main thread, platform-channel handler), unknown methods -> `notImplemented()`. Dart side (`screen_awake.dart`) swallows `MissingPluginException`/`PlatformException`; flag cleared in `WorkScreen.dispose`. OK.
- `android/app/src/main/AndroidManifest.xml`: no `<uses-permission>` entries in main; AdMob app ID is the `${admobAppId}` placeholder (test ID by default); `exported="true"` only on the launcher activity. OK.
- Ad placement vs spec: banners on Plans (not first session), New plan, Plan result; none in Work mode or Settings; interstitial only via `naturalBreak` (after save leaving Plan result, and after leaving Work mode on completion), never in the first session, >= 90 s pacing from the shared `InterstitialPacer`. OK.
- ANR probe (temporary benchmark test, deleted afterwards): `computePlan(PlanSpec(kind: overRows, start: n, target: 1, rows: n, placement: oneEdge))` on desktop JIT: n=1000 9 ms, 5000 123 ms, 10000 424 ms, 20000 1.6 s, 99999 41 s. Inputs up to 5 digits (99999) are accepted by `new_plan_screen.dart:164`.

## Defects (required if not PASS)
1. **Over-rows plan computation is quadratic and runs on the UI thread (ANR)**: `ShapingPlan.isShapingRow` (`lib/features/plan/over_rows.dart:54`) and the count loop at `over_rows.dart:146` use `List.contains` on `shapingRows` inside a loop over every row, so the work is O(rows x shaping rows). `computePlan` is called synchronously on the UI thread when the user taps Calculate (`new_plan_screen.dart:111`), in every `PlanResultScreen.build`, on **every tap** in Work mode (`work_screen.dart` `build` calls `computePlan`), and for every saved plan in `AppStore.load` at startup (`app_store.dart` `tryFromJson`). A valid input that the form accepts (e.g. 99999 -> 1 sts, one edge, over 99999 rows) blocks for ~41 s on a desktop JIT; 20000 rows takes 1.6 s per tap. Once saved, such a plan makes every cold start hang, i.e. a likely ANR in Play pre-launch (robo) testing. -> (a) Use a `Set<int>` (or a bool-per-row list) for shaping-row lookup in `over_rows.dart` so the plan is O(rows); (b) cap inputs to a sane craft range with a clear error message (e.g. stitches <= 2000, rows <= 2000, buttonholes <= 100; exact limits your call, document them in the spec acceptance table); (c) compute the plan once per plan/terminology in Work mode (cache in state) instead of on every tap; (d) add unit tests: the max-limit input completes in < 100 ms, and an over-limit input yields a `PlanException` with a clear message. -> owner: flutter-builder

## Notes
- Non-blocking, owner platform-core: in production the Plans (home) banner for returning users will almost never appear. `main.dart` runs `runApp` before `StudioBootstrap`, so Home's `BannerSlot` is created while `ads.isReady` is false (and `session` not yet started), and `BannerSlot` (`packages/studio_core/lib/src/ads/banner_slot.dart`) only creates its ad in `initState` and has no `didUpdateWidget`/readiness listener. The widget test passes only because the fake ads are initialised before `pumpWidget`. This errs on the safe side for policy (fewer ads), so it is not a defect for this gate, but the spec's "banner afterwards" on Plans is not met in practice. It is starter-wide (`starter/flutter_app/lib/main.dart` has the same order). Suggested fix in studio_core: let `BannerSlot` react to `enabled` changes / ads readiness.
- For compliance-gate: `AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy` (known, flagged in the code).
- Builder-declared risk accepted by QA: over-rows shaping can land on odd (wrong-side) rows; wording is generic. Not a spec requirement.
- QA added `apps/shaping-steps/app/test/qa_dark_mode_test.dart` (not committed). No tests were deleted or weakened.
- Firebase Test Lab physical-device coverage: n/a until the Founder creates Firebase.
