---
gate: qa
app: pinhole-bench
verdict: PASS
reviewer: qa
date: 2026-12-05
attempt: 2
---

# QA gate: Needle Hour (`pinhole-bench`)

## Verdict
**PASS** at 2ed5391 (rework for attempt 1, handoff 05).

**Defects:** D1 and D2 are fixed and both reproductions pass. Nothing regressed.

**Local tests:** **128 passed, 0 failed, 0 skipped**, made up of:
- the builder's 104 and fix tests (7);
- the 2 attempt-1 reproductions (`test/qa/qa_defects_test.dart`, verbatim);
- 15 QA cases from attempts 1 and 2: 12, plus 3 new cap-boundary cases.

**CI:** the suite passes (125 tests on CI, before the 3 new QA cases), both APKs build, and the app survives the emulator smoke on API 24 and API 34. The merged release manifest is unchanged from attempt 1: 9 SDK permissions plus 3 approved ones.

## Defects re-checked
| # | Defect | Result | Evidence |
|---|---|---|---|
| D1 | A valid steep table crashed Exposure (`Infinity`) | **PASS** | Details below |
| D2 | A corrected time over the `Duration` range ended the frame at once | **PASS** | Details below |

**D1 detail:**
- `qa_defects_test` D1 passes with no exception.
- `qa_fixes_test` D1 shows "too long" plus the inline `too-long` line, *Add* is disabled, and a normal reading with the same film still gives 0.4 s.
- Code review:
  - `Reciprocity.correct` maps NaN to infinity.
  - `formatExposure` returns "–" for non-finite values and values over the cap, so it can no longer throw.
  - Table values are bounded to 1/4000–10⁶ s (`TableError.outOfRange`).
- QA check `qa_cap_boundary_test`: in the editor UI, 2 000 000 s shows the range message and cannot be saved, and 1 000 000 s saves.

**D2 detail:**
- `qa_defects_test` D2 passes: the over-cap result is refused and *Add* is disabled.
- `qa_fixes_test` D2: a stored 5.5e14 s frame shows "too long", *Start* is disabled, and the screen flag stays off.
- QA check `qa_cap_boundary_test`:
  - exactly 30 days starts, keeps the screen on, and reads 43200:00, then 41760:00 a day later;
  - 30 days + 1 s is refused by the button and by `CountdownController.start()` called directly;
  - Stop drops the flag.
- The T−10 s check now compares seconds as doubles, so it never builds a huge `Duration`.

## Builder's change to the QA test (ruling)
**Accepted.** In `test/qa/qa_edge_values_test.dart`, the test "longest f-number, f/16 at 60 s, power p = 2.0" now expects "too long" and a disabled *Add*, with no exception.

**Why:**
- The attempt-1 version asserted "can be added and started". That encoded exactly the behaviour D2 asked to remove; QA's own D2 reproduction allowed "refused" as the correct outcome.
- The 30-day cap is a reasonable product limit. Solargraphy (months) is logged on cards and never timed, so no spec use case loses anything.
- The test still checks that no exception is thrown and that the Countdown screen opens. The check is not weaker.

**QA's own fault:** the attempt-1 file accidentally contained a `print('QA-PROBE …')` debug line. The builder removed it correctly. No `print(` remains in `lib/` or `test/`.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 53 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test` (clean worktree at 2ed5391, Flutter at /home/user/sdk/flutter): **128 passed, 0 failed, 0 skipped**
- [x] `flutter build apk --debug`: success. In app-ci run 47558491093 at 2ed5391, job "build (pinhole-bench)" reported format 0 changed, analyze clean and "125 tests passed", and built `app-debug.apk`. That build includes the Kotlin `needle_hour/screen` channel and desugaring. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47558491093/job/145794181572
- [x] `app-ci` emulator smoke, same run. The app launched and was still running after 20 s. The emulator had no network, so this was also an offline launch.
  - API 24: success (pid 4022). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47558491093/job/145795442729
  - API 34: success (pid 3581). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47558491093/job/145795442727
- [x] release-manifest (job 145794181567). The release APK built with R8 (55.5 MB). It lists **12 permissions**:
  - **9 SDK-merged:** `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. This is the baseline shared with hook-across and yarn-runway; `WAKE_LOCK` comes from the SDK and the app does not add it.
  - **3 approved for this app:** `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` (matrix row 13).
  - **Absent:** exact alarm, `CAMERA`, `RECORD_AUDIO` and every location permission.

  https://github.com/VedroxLabs/ai-app-studio/actions/runs/47558491093/job/145794181567
- n/a release-guard fails by design (job 145794181526). The privacy URL, AdMob IDs and upload key are unset until the accounts exist.

### Required tests exist
- [x] Boot: a fresh install goes to Designer.
- [x] Every spec screen and both editors are reachable, and back unwinds each one (`qa_reach_back_test`).
- [x] Consent completes before ads initialise.
- [x] No ad on the first screen of the first session.
- [x] The interstitial 90 s cap is respected.
- n/a Game checks: this app is a tool, not a game.

### Accepted deviations (Orchestrator), verified
| Deviation | Check |
|---|---|
| Pinned "Design a camera" bar instead of a FAB | ad_policy sweeps, qa_reach_back |
| Designer opens whenever no camera is saved | ac01 |
| Long times as m:ss | `formatExposure(4512) == '75:12'`; a 30-day time shows as 43200:00 |
| flutter_local_notifications ^22 | 22.3.3; debug and release builds succeed |
| POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE | Merged manifest as above |
| New: 30-day timing cap, table values 1/4000–10⁶ s | Accepted (ruling above). No spec acceptance criterion needs a value outside these limits. The AC 6 table (1→1, 10→20, 100→400) and the 16:26 extrapolation still pass |

### Regressions checked
- **AC 2–6 values:** unchanged (engine and UI tests).
- **Extrapolation:** the extrapolated badge still shows for 16:26. It is hidden only when the result is over the cap, where the "too long" line replaces it.
- **`formatRemaining`:** no longer shows "60.0" (attempt-1 cosmetic note closed). 60 s and 60.001 s still show 1:00 and 1:01.
- **Countdown:** cues, the screen flag, the away/return remainder, "ended … ago", notes and the interstitial on leaving behave as before (ac08, qa_countdown_edge, ad_policy).
- **Reminders:** reminders and solargraphy are unchanged (ac09, qa_reminder_edge).
- **Layout:** 1.3× text, banner sweeps and dark mode all pass.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back button: default pop everywhere. Leaving Countdown is the only interstitial break.
- [x] Text fits at 1.3× on 320 × 640 with tap targets ≥ 48 dp.
- [x] Dark mode: every screen renders.
- [x] Offline launch works (emulator with no network).
- [x] Settings has the privacy policy, privacy options, licences, Credits and About the formulas.
- [x] No placeholder or debug UI.
- [x] Robustness with accepted input: D1 and D2 are closed.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Designer first; Exposure only from a saved camera | PASS | ac01, qa_reach_back |
| 2 | Design maths (Ø 0.3151, f/159, drill 0.30, 46.8°; Petzval 0.2587, f/193) | PASS | optics_test, ac02_04 |
| 3 | Coverage: 0.5 stop; 3.5 stops with vignetting; cut-off in 0.3 mm material | PASS | optics_test, ac02_04 |
| 4 | Measured Ø 0.40 → f/125, +27 %, exposure uses 125 | PASS | optics_test, ac05_06 |
| 5 | Meter transfer: 4.0 s and 0.4 s | PASS | exposure_test, ac05_06 |
| 6 | Reciprocity: 8.0 s, 6.1 s, 16:26 extrapolated; bad tables refused | PASS | exposure_test, ac05_06, ac12, qa_fixes, qa_cap_boundary |
| 7 | No presets; no CAMERA; app-added permissions only those in Data | PASS | ac07, CI manifest |
| 8 | Countdown: screen on, cues, away/return, notes | PASS | ac08, qa_countdown_edge, qa_cap_boundary |
| 9 | Solargraphy reminder at 09:00, off cancels, sun line, no eclipse | PASS (unit level) | ac09, qa_reminder_edge; delivery on a device is pending (Notes) |
| 10 | Kept apart from meterless | PASS | ac10 |
| 11 | Ads policy | PASS | ad_policy_test, banner_bootstrap_test, qa_countdown_edge |
| 12 | Persistence, limits, portrait, layout | PASS | ac12, ac13 |
| 13 | Name and identity | PASS | ac13, ASSETS.md |
| 14 | Passes checklists/qa-release.md | PASS | This report |

## Evidence
- **Local:** clean worktree at 2ed5391. Format 0 changed, analyze clean, +128 tests with all passing.
- **CI:** app-ci run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47558491093 (workflow_dispatch). build, release-manifest and emulator-smoke 24/34 succeeded; release-guard failed, as expected.
- **Diff reviewed (3645cf0..2ed5391):** reciprocity.dart, time_format.dart, exposure_screen.dart, countdown_controller.dart, countdown_screen.dart, strings.dart, and the test changes.
- **QA tests in `apps/pinhole-bench/app/test/qa/`:**
  - `qa_reach_back_test.dart` (3)
  - `qa_countdown_edge_test.dart` (4)
  - `qa_reminder_edge_test.dart` (3)
  - `qa_edge_values_test.dart` (2, the first updated by the builder and accepted)
  - `qa_defects_test.dart` (2, the D1/D2 reproductions)
  - new in attempt 2: `qa_cap_boundary_test.dart` (3)

## Defects
None.

## Notes
- **Still pending on a device:** these do not block. Use Firebase Test Lab or a phone once Firebase exists.
  - The Android 13+ permission prompt appears once.
  - The inexact 09:00 reminder arrives and survives a reboot.
  - The countdown vibrates at T−10 s and at 0, and the screen stays on only while a frame runs.
  - A scheduled notification works in the R8 release build (flutter_local_notifications uses Gson).
- **Notification small icon** is still `@mipmap/ic_launcher_foreground`. This is cosmetic; asset-art could add a monochrome drawable.
- **Reminder time zone:** reminders are scheduled at the UTC instant of local 09:00, so they do not follow a time-zone change. This is acceptable for an inexact reminder.
- **For legal-screen:** `dbus` (MPL-2.0) is a Linux-only transitive dependency and is not in the APK.
