---
gate: qa
app: pinhole-bench
verdict: FAIL
reviewer: qa
date: 2026-12-05
attempt: 1
---

# QA gate: Needle Hour (`pinhole-bench`)

## Verdict
**FAIL** at 21f4923. The automated suite, CI build, emulator smoke and merged-manifest check are all green, and 13 of the 14 acceptance criteria pass. Two input-robustness defects reproduce with inputs the app accepts as valid:
- **D1 (major):** some valid reciprocity tables crash the Exposure screen.
- **D2 (minor):** an absurdly long corrected time overflows `Duration`, so the frame "ends" the moment it starts.

Both have failing reproduction tests (below). Following the gate rule, QA cannot pass with a failing test. Both fixes are small, local engine/UI guards.

**Tests:**
- Local suite (clean worktree at 21f4923, Flutter at /home/user/sdk/flutter): **116 passed, 0 failed, 0 skipped**. That is the builder's 104 plus 12 new QA cases in `test/qa/` (4 files).
- The 2 defect reproductions fail by design. They are kept here only and are not in the repo.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 50 files, 0 changed (46 at the build commit, plus 4 QA files)
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 116 passed, 0 failed, 0 skipped
- [x] `flutter build apk --debug`: success. In app-ci run 47557162122 at 21f4923, job "build (pinhole-bench)" reported format 0 changed, analyze clean and "104 tests passed", and built `app-debug.apk`. That build compiles the Kotlin `needle_hour/screen` channel (`keepOn`, `vibrate`) with core-library desugaring (`desugar_jdk_libs:2.1.4`). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47557162122/job/145790010004
- [x] `app-ci` emulator smoke test, same run. The app launched and was still running after 20 s. The emulator had no network ("not connected"), so this was also an offline launch.
  - API 24: success (pid 3626). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47557162122/job/145791440821
  - API 34: success (pid 3531). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47557162122/job/145791440826
- [x] release-manifest, job 145790010022. `flutter build apk --release` built with R8 and desugaring (55.5 MB). The merged release manifest lists **12 permissions**, which are the 9 SDK-merged ones plus the 3 approved ones:
  - **9 SDK-merged:** `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. This set is identical to hook-across and yarn-runway. `WAKE_LOCK` is in that ads/WorkManager baseline and the app does not add it.
  - **3 approved for this app:** `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` (matrix row 13, studio/decisions/log.md).
  - **Absent:** `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `CAMERA`, `RECORD_AUDIO` and every location permission.
  - The plugin's two receivers are in the manifest and not exported.

  https://github.com/VedroxLabs/ai-app-studio/actions/runs/47557162122/job/145790010022
- n/a release-guard (job 145790010010) fails by design. `PRIVACY_POLICY_URL`, the AdMob IDs and the upload key stay unset until the accounts exist.

### Required tests exist
- [x] App boots to its first screen. A fresh install goes to Designer (ac01, qa_reach_back).
- [x] Every screen in spec.md is reachable: Cameras, Designer, Exposure, Countdown, Films (plus the editor), Solargraphy (plus the card editor) and Settings. Back unwinds each one (`qa_reach_back_test`).
- [x] Consent completes before AdsService initialises (ad_policy_test, using fakes).
- [x] No ad on the first screen of the first session (ad_policy_test, banner_bootstrap_test).
- [x] The interstitial frequency cap is respected (ad_policy_test, 90 s with `InterstitialPacer`).
- n/a Game tick and level JSON: this app is a tool, not a game.

### Accepted deviations (Orchestrator), verified
| Deviation | Check |
|---|---|
| Pinned "Design a camera" bar instead of a FAB | Present on Cameras. The banner sweep passes (ad_policy_test). Back from the first-run Designer lands on empty Cameras with the bar (qa_reach_back). |
| Designer opens whenever no camera is saved | `openDesigner: store.cameras.isEmpty` in studio_app.dart; ac01 |
| Long times as m:ss (75:12) | `formatExposure(4512) == '75:12'` (qa_edge_values) |
| flutter_local_notifications ^22 | Resolved 22.3.3; debug and release builds succeed on CI |
| POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE | Merged manifest as above |

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back button: default pop on every screen. Leaving Countdown is the only interstitial break. The first-run Designer pops to Cameras.
- [x] Text fits at 1.3× on 320 × 640 with tap targets ≥ 48 dp (ac12 "every screen").
- [x] Dark mode renders every screen and both editors at 1.3× on 320 × 640 with no exception (qa_reach_back).
- [x] Offline launch works: all data is local and the emulator smoke ran with no network.
- [x] Settings has the privacy policy, privacy options (UMP), licences, Credits and "About the formulas" (ac12).
- [x] No placeholder or debug UI. The only "placeholder" is the privacy URL comment, which compliance owns. `debugPrint` is used only in platform error paths.
- [!] **Robustness with accepted input:** D1 and D2.

### Performance
- n/a A full profile run is not required for a simple tool. The CI smoke shows the app is up well within 20 s on API 24.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Designer first; Exposure only from a saved camera | PASS | ac01 (4 tests), qa_reach_back |
| 2 | Design maths: 50 mm Rayleigh Ø 0.32 (0.3151), f/159, drill 0.30, 46.8°; Petzval Ø 0.26, f/193 | PASS | optics_test, ac02_04. Hand-checked: 1.9·√(50·0.00055) = 0.3151 |
| 3 | Coverage: 135 0.5 stop with no warning; 4×5 3.5 stops "strong vignetting"; 0.3 mm material "cuts the corners" | PASS | optics_test, ac02_04. tan θ = 1.537 ≥ 0.32/0.3 |
| 4 | Measured Ø 0.40: f/125, +27 %, exposure uses 125 | PASS | optics_test, ac05_06 |
| 5 | Meter transfer 4.0 s and 0.4 s | PASS | exposure_test, ac05_06 |
| 6 | Power 8.0 s; table 6.1 s; 200 s → 16:26 extrapolated; bad tables refused | **PASS for the stated values.** The table model also feeds D1 | exposure_test, ac05_06, ac12 |
| 7 | No presets, no CAMERA, app-added permissions only those in Data | PASS | ac07, CI merged manifest (12 = 9 SDK + 3) |
| 8 | Screen on while running, cues at T−10 s and 0, away 60 s, notes persist | PASS | ac08 (8), qa_countdown_edge (4: a single end cue under repeated ticks, the flag drops on end and on Stop, no late cue > 1 min) |
| 9 | Solargraphy reminder at 09:00, off cancels, sun line, no eclipse | PASS (unit level) | ac09 (8), qa_reminder_edge (3: moving the date moves the single reminder, a past 09:00 is blocked, no reschedule on cold start). Delivery on a device is pending (Notes) |
| 10 | Kept apart from meterless | PASS | ac10 |
| 11 | Ads: none in first session; banners only on Cameras, Designer, Films with 32 dp plus divider sweep; interstitial on leaving Countdown | PASS | ad_policy_test (incl. sweeps), banner_bootstrap_test, qa_countdown_edge (no break while a frame runs; one after it ends) |
| 12 | Persistence, limits, portrait, 1.3× layout, 48 dp | PASS | ac12, ac13 |
| 13 | Name and identity, palette and feature-graphic brief in ASSETS.md | PASS | ac13; ASSETS.md lines 22, 29–30 |
| 14 | Passes checklists/qa-release.md | **FAIL** | D1, D2 |

## Evidence
- Clean worktree at 21f4923: `dart format` 0 changed, `flutter analyze` clean, `flutter test` gave +116 with all tests passing.
- app-ci run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47557162122. Results by job: build success, release-manifest success, emulator-smoke 24 and 34 success, release-guard failure (expected).
- Code reviewed:
  - optics.dart, exposure.dart, reciprocity.dart, time_format.dart;
  - countdown_controller.dart and countdown_screen.dart;
  - ad_breaks.dart, app_store.dart, reminders.dart, notifications.dart, device.dart;
  - MainActivity.kt, build.gradle.kts, AndroidManifest.xml.
- New QA tests in `apps/pinhole-bench/app/test/qa/` (12 cases, all passing):
  - `qa_reach_back_test.dart`: 3 cases covering reachability, back from the first-run Designer, and dark mode at 1.3×.
  - `qa_countdown_edge_test.dart`: 4 cases covering cue count, the screen flag on end and Stop, no late cue, and the interstitial with a running frame.
  - `qa_reminder_edge_test.dart`: 3 cases covering a date move, a past 09:00, and restart.
  - `qa_edge_values_test.dart`: 2 cases covering the longest f-number with p = 2 (no exception) and the 60 s display boundary.

## Defects
1. **D1 (major): Exposure crashes with a valid but steep reciprocity table.**
   - **What happens:**
     - The film editor accepts the table (1→1, 1.01→100, 1.02→10000) because `validateTable` only checks 3–5 points, positive values and rising values.
     - Picking that film and typing a meter reading of 2 s at f/16 on the f/160 camera gives t_p = 200 s. Extrapolation from the last segment (slope ≈ 465) returns `Infinity`.
     - `formatExposure(Infinity)` calls `.round()` and throws `UnsupportedError: Infinity or NaN toInt` inside `ExposureScreen.build`. That gives a red screen in debug and a grey body in release.
     - The crash recurs for every long reading with that film until the film is edited.
   - **Fix:**
     - (a) In `Reciprocity.correct` (or `_table`), return a finite result: treat a non-finite result as "out of range".
     - (b) In Exposure, show an inline "too long to time" message instead of the time and disable *Add to countdown* when the corrected time is not finite or is above a sane cap. See D2: for example, > 30 days, or whatever the builder justifies.
     - Optionally, (c) bound the table inputs in the film editor, for example to 1/4000–10⁶ s.
   - **Test:** add the D1 test below to `test/qa/`.
   - **Owner:** flutter-builder.
2. **D2 (minor): An over-long corrected time overflows `Duration`, so the frame ends the instant it starts.**
   - **What happens:**
     - The camera is f = 500 mm with a measured Ø 0.05 mm (f/10000, both within the Designer's ranges). The film uses power p = 2.0, and the meter reads f/16 at 60 s. That gives t_c ≈ 5.5 × 10¹⁴ s.
     - Exposure shows it and lets the user add it. *Start* computes `Duration(milliseconds: (seconds*1000).round())`, which overflows the microsecond int.
     - `endAt` lands in the past. The frame shows "ended 68098599354:46 ago" at once, is marked `completed`, and counts towards the interstitial break.
   - **Fix:** use the same cap as D1(b). Exposure refuses times above the cap, and `CountdownController.start` refuses (does nothing for) any frame whose `seconds` is not finite or is above the cap. This covers stored data too.
   - **Test:** add the D2 test below to `test/qa/`.
   - **Owner:** flutter-builder.

### Failing reproductions (add as `test/qa/qa_defects_test.dart`; both must pass after the fix)
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import '../support/harness.dart';

const Camera extremeCamera = Camera(
  id: 'cx', name: 'Extreme', focalMm: maxFocalMm, formatId: '4x5',
  widthMm: 96, heightMm: 120, constantKind: ConstantKind.rayleigh,
  constant: 1.9, mode: HoleMode.measured, measuredMm: minHoleMm,
);

Future<void> pickFilm(WidgetTester tester, String name) async {
  await tapKey(tester, 'film');
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(clearAssets);

  testWidgets('D1: a valid table with close metered points (1, 1.01, 1.02 s) '
      'does not crash Exposure on a 200 s reading', (tester) async {
    const pts = [TablePoint(1, 1), TablePoint(1.01, 100), TablePoint(1.02, 10000)];
    expect(validateTable(pts), isNull, reason: 'the film editor saves it');
    resetData(cameras: [camera40()],
        films: [film(name: 'Typo', r: const Reciprocity.table(pts))]);
    await boot(tester, await readyServices());
    await tester.tap(find.text('Box 40'));
    await tester.pumpAndSettle();
    expect(find.byType(ExposureScreen), findsOneWidget);
    await pickFilm(tester, 'Typo');
    await enter(tester, 'meter-time', '2'); // f/16 → t_p = 200 s
    expect(tester.takeException(), isNull);
  });

  testWidgets('D2: an over-long corrected time is refused or runs; it never '
      'ends the instant it starts', (tester) async {
    resetData(cameras: [extremeCamera],
        films: [film(name: 'Slow', r: const Reciprocity.power(2))]);
    await boot(tester, await readyServices());
    await tester.tap(find.text('Extreme'));
    await tester.pumpAndSettle();
    await pickFilm(tester, 'Slow');
    await enter(tester, 'meter-time', '60'); // t_c ≈ 5.5e14 s
    final add = tester.widget<FilledButton>(find.byKey(const Key('add-to-countdown')));
    if (add.onPressed == null) return; // refused: fine
    await tapKey(tester, 'add-to-countdown');
    await tapKey(tester, 'go-countdown');
    final start = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('start-'));
    await tester.tap(start.first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(textOf(tester, 'big-sub'), isNot(contains('ago')));
  });
}
```
Observed at 21f4923:
- **D1:** `UnsupportedError: Infinity or NaN toInt`.
- **D2:** `big-sub` = "ended 68098599354:46 ago".

## Notes
- **Still pending on a device:** these do not block, but they need Firebase Test Lab or a physical phone once Firebase exists.
  - (a) The Android 13+ permission prompt appears once, on the first reminder toggle.
  - (b) An inexact reminder arrives around 09:00 and survives a reboot through the plugin boot receiver.
  - (c) The countdown vibrates at T−10 s and at 0, and the screen stays on only while a frame runs.
  - (d) A scheduled notification works in the **R8 release** build. flutter_local_notifications serialises with Gson, and R8 problems have occurred with it in the past. The release APK builds, but it has not been run on a device.
- **Notification small icon** is `@mipmap/ic_launcher_foreground`. Android renders the small icon from its alpha channel, so it may show as a blob. This is cosmetic; a dedicated monochrome `drawable` would be cleaner, and asset-art could supply one.
- **Countdown digits** can show "60.0" for under 100 ms (from 59.9 to 60.0 s remaining) because of rounding up. This is cosmetic and not filed.
- **Reminders are scheduled at the UTC instant of local 09:00.** After a time-zone change the reminder keeps the original instant. This is acceptable for an inexact reminder.
- **For legal-screen:** `dbus` (MPL-2.0) is a Linux-only transitive dependency and is not in the APK.
- **Rework scope:** D1 and D2 only. Re-run the 12 QA cases plus the 2 reproductions, and dispatch app-ci again.
