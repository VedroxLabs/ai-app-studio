---
gate: qa
app: story-chair
verdict: PASS
reviewer: qa
date: 2026-12-11
attempt: 4
---

# QA gate: Roz Ek Sawal (रोज़ एक सवाल), formerly Baithak Voice

> **Current verdict: PASS (attempt 3, ea04ff0).** See "Attempt 3" at the end. Attempts 1 and 2 below are kept as history.

## Verdict
**FAIL** at 74e67ef: two microphone-flow defects break SC-3 and the core loop for a common Android 11+ permission choice. Both are reproduced by new failing QA tests. Two lower-severity defects are also listed.

**Green:**
- format, analyze and the builder's 81 tests;
- the CI build, the merged release manifest (12 permissions) and the emulator smoke test on API 24 and API 34;
- ad placement, backup exclusion, deletion, strings, contrast and the 200% layout.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 41 files, 0 changed (with the QA files).
- [x] `flutter analyze`: no issues (with the QA files).
- [!] `flutter test`: the builder's 81 tests pass. Of the 6 QA tests, 4 pass and 2 fail: `qa_mic_start_race_test` (D1) and `qa_mic_regrant_test` (D2). Total is 85 passing and 2 failing.
- [x] `flutter build apk --debug`: app-ci run 47615824809 (workflow_dispatch, headSha 74e67ef), job `build (story-chair)` green, artifact `story-chair-debug-apk`. This is the first compile of `MainActivity.kt` and `ReminderScheduler.kt`, and it succeeded.
- [x] `app-ci` emulator smoke passes: `emulator-smoke (story-chair, 24)` and `(story-chair, 34)` are green (launch, alive after 20 s).
- n/a `release-guard` is red, as expected before publishing: no `ADMOB_APP_ID` or `ADMOB_BANNER_ID` is set, and the release is signed with the debug key. It does not affect QA.

### Required tests exist
- [x] App boots to the home screen: `flows_test` first run, and `qa_startup_order_test`.
- [x] Every screen in spec.md is reachable: `qa_screens_reachable_test` covers screens 1–9 and the own-questions editor.
- [x] Consent completes before `AdsService` initialises: `qa_startup_order_test` (fakes, real `StudioBootstrap`).
- [x] No ad widget on the first screen of the first session: `qa_startup_order_test` covers both Language on a fresh install and Today for returning prefs.
- n/a Interstitial frequency cap: the app has no interstitial. The tests assert `interstitialsShown == 0` and `rewardedRequests == 0`.
- n/a Games.

### Manual / judgement
- [!] Acceptance criteria: see below (AC4 and AC5 fail).
- [x] Back button:
  - Recording: Back = Stop + save.
  - Mic explanation: Back = Not now.
  - Saved: Back pops to Today.
  - Declined, My Stories, Settings: normal pop.
- [x] Text fits at 1.3× and at 2.0×: `layout_test` covers screens 1–9 at 200% on 360 × 640 in both languages with no overflow.
- n/a Dark mode: light theme only, by design (contrast-checked pair).
- [x] Offline launch: no network calls in app code. Questions come from assets, everything else from local prefs and files.
- [x] Settings has the privacy policy, privacy options and licences (`StudioSettingsTiles`). The OFL font licences are registered.
- [x] No debug UI. The privacy URL placeholder `example.com` is a known release-guard item.

## Acceptance criteria (spec.md)
1. **Three taps [U6]: PASS.** Speak → Stop → Send opens the share sheet with the .m4a plus the card (flows_test).
2. **Senior layout: PASS.** 200% with no clipping. Buttons ≥ 64 dp, record button 168 dp. Contrast AAA from tokens. TTS reads in the chosen language. See D3 for the 22 sp body rule from the Screens section.
3. **Mic explanation [SC-2]: PASS.** Shown on the first Speak tap only and before the dialog. Back = Not now. No timer.
4. **Mic limits [SC-3]: FAIL (D1).** Lifecycle changes, focus loss, the 15-min cap and Back all stop and save. A lifecycle change while the recorder is still starting is ignored. The recording state is shown in colour plus text. There is no service.
5. **Declined [SC-4]: FAIL (D2).** The denied path itself works and does not loop. But a re-askable permission (one-time grant expired, auto-reset, single deny) is treated as declined forever.
6. **Storage and send [SC-5, SC-6]: PASS.**
   - Files are in `filesDir/recordings` and `cards`, which is app-private.
   - Sharing goes through the `share_plus` FileProvider.
   - The zip is built in cache and deleted after sharing.
   - No send happens without a tap.
   - The SAF save path is not built, which the spec allows. See D4.
7. **Backup [SC-7]: PASS.** I checked that `getApplicationSupportDirectory` on Android is `filesDir`, so `domain="file" path="recordings/"` and `"cards/"` match. The wording is in Settings and in the My Stories empty state.
8. **Deletion [SC-8]: PASS.** Both deletions ask for confirmation and remove the files (tests).
9. **Notifications [SC-9]: PASS (code and tests); device check pending.**
   - The permission is asked only from the reminder setting, after an explanation.
   - The schedule uses `setInexactRepeating`.
   - The boot and update receiver reschedules from private prefs.
   - The text is generic.
   - The off switch cancels the alarm and the flag.
10. **Ads [SC-10]: PASS, except the known pending item.**
    - One `ContentBanner` on My Stories, after the backup note, with 32 dp clear space.
    - None in the first session.
    - No interstitial, app-open or rewarded ads.
    - Test IDs only.
    - Rating G waits on the studio_core change (known, not a QA defect).
11. **Permissions and SDKs [SC-1]: PASS.** The CI `release-manifest` lists 12 permissions:
    - AD_ID, INTERNET, FOREGROUND_SERVICE, DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION, ACCESS_NETWORK_STATE, WAKE_LOCK and ACCESS_ADSERVICES_AD_ID/ATTRIBUTION/TOPICS. These 9 are the same AdMob set as hook-across and float-rule.
    - RECORD_AUDIO, POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED.
    - Of the plugins, only `record_android` declares a permission (RECORD_AUDIO).
12. **Content [U4, SC-14]: PASS.** 365 + 365 questions. The word scan is clean. One question a day, custom questions first.
13. **Copy and name [U1, U2, U5, SC-13]: PASS** (strings_test).
14. **Language: PASS in-app.** Every app string exists in both languages and the reminder text follows a language switch. Devanagari on a device and on the notification is not yet verified. The `StudioSettingsTiles` labels are English only, which is known and pending on studio_core.
15. **Checklist: FAIL** (D1, D2).

## Native code review (MainActivity.kt, ReminderScheduler.kt)
- **OK:**
  - The alarm is inexact, uses `RTC_WAKEUP` and `FLAG_IMMUTABLE`, and needs no exact-alarm permission.
  - The `exported="false"` boot receiver still gets `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`, which are system broadcasts. WorkManager uses the same pattern.
  - `show()` posts only when the reminder is on and, on API 33+, only when the permission is granted.
  - Title and body come from prefs and are refreshed on a language switch.
  - `openSettings` uses the app-details intent.
  - No WAKE_LOCK and no service.
- **Defect (part of D2):** `status()` returns `permanentlyDenied` whenever the permission was asked once and `shouldShowRequestPermissionRationale` is false. That condition is also true after a one-time grant expires and after auto-reset, where the system *will* still show the dialog. An outside tap that dismisses the dialog is reported as permanently denied in the same way.
- **Minor, not blocking:**
  - If the activity is recreated while the dialog is up, `pendingResult` is lost and the Dart future never completes. `configChanges` makes this rare.
  - The notification channel name is the app title rather than a channel purpose such as "Daily question".
  - `INTERVAL_DAY` repeats drift by an hour across DST. This does not matter in India.

## Evidence
- Clean worktree at 74e67ef. Flutter is at `/home/user/sdk/flutter/bin`.
  - `flutter pub get` OK. `dart format --set-exit-if-changed lib test`: 0 changed. `flutter analyze`: no issues.
  - `flutter test`: 81/81 before the QA tests were added. With the QA tests, 85 pass and 2 fail.
- `gh run view 47615824809`: build, release-manifest and emulator-smoke 24/34 green. release-guard is red for test IDs and debug signing, which is expected.
- Plugin manifests in the pub cache: `record_android-2.3.0` (RECORD_AUDIO only) and `share_plus-13.3.1` (receiver, no permission). wakelock_plus, audioplayers, flutter_tts and path_provider declare none.
- `record_android` with `AudioInterruption.PAUSE` pauses on focus loss, which emits `RecordState.pause`, so `interruptions` fires. Verified in the plugin's `AudioInterruptionPolicyTest`.
- New QA tests in `apps/story-chair/app/test/qa/` (not committed):
  - `qa_startup_order_test.dart` (2 cases, pass);
  - `qa_screens_reachable_test.dart` (1 case, pass);
  - `qa_mic_regrant_test.dart` (2 cases: case 1 FAILS for D2, case 2 passes);
  - `qa_mic_start_race_test.dart` (1 case, FAILS for D1).

## Defects
1. **D1: Mic can stay open in the background if the app leaves the foreground while recording is starting [SC-3].**
   - **What is wrong:** In `lib/features/recording/recording_screen.dart`, `_finish()` returns early while `_recording` is false. `_recording` only becomes true after `await recorder.start()` and `await screenAwake.enable()`. Any lifecycle change (Home, a call, screen-off) during that window is ignored, and then the recorder runs with the app in the background. The `if (!mounted) { await _finish(null); }` safety net is dead code for the same reason. `qa_mic_start_race_test` reproduces it: after the start completes, `isOpen` is still true.
   - **Remediation:**
     - Track "start in flight" separately from "recording". Once `recorder.start` returns, check `WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed` (or a flag set by `didChangeAppLifecycleState`) and immediately stop and save with `AutoStop.left`.
     - Make the `!mounted` path actually stop the recorder.
     - Make `qa_mic_start_race_test` pass without weakening it.
   - **Owner:** flutter-builder.
2. **D2: A re-askable microphone permission is treated as permanently declined, so recording is lost after "Only this time" [SC-4, core loop].**
   - **What is wrong:** After the first explanation, `startSpeaking` (`lib/features/recording/speak_flow.dart`) only reads `mic.status()` and never calls `request()` again. In addition, `MainActivity.status()` reports `permanentlyDenied` for any permission that was asked before and has no rationale. On Android 11+, "Only this time" (and auto-reset of unused apps, or a dialog dismissed with an outside tap) therefore sends the senior to "Microphone is off → Open settings" on every later Speak tap, even though the system dialog could simply be shown again. `qa_mic_regrant_test` case 1 fails with `requests` 0, expected 1.
   - **Remediation:**
     - (a) In `speak_flow.dart`, when the explanation was already shown and the status is `denied` (not `permanentlyDenied`), call `mic.request()` once for this tap. Show Declined only if that result is not granted. One request per user tap is not a loop, so the existing `flows_test` "no re-prompt loop" case stays valid.
     - (b) In `MainActivity.kt`, let `status()` return `denied` for any non-granted permission. Decide `permanentlyDenied` only in `onRequestPermissionsResult`: denied there and `!shouldShowRequestPermissionRationale` means permanently denied. Treat an empty `grantResults` (dialog dismissed) as `denied`.
     - Make both `qa_mic_regrant_test` cases pass.
   - **Owner:** flutter-builder.
3. **D3 (low): Secondary text is below the spec's 22 sp body minimum.**
   - **What is wrong:** `bodySmall` is 20 sp. It is used for:
     - story dates;
     - the SC-7 backup note on My Stories once stories exist;
     - "answered today";
     - credits.

     In addition, list subtitles are 20 sp and input helper text is 18 sp. The spec's Screens section says "body ≥ 22 sp".
   - **Remediation:** Raise `bodySmall`, `listTileTheme.subtitleTextStyle` and `helperStyle` to 22 sp in `lib/app/theme.dart`. The warm-brown colour can stay if it keeps 7:1. Re-run `layout_test`.
   - **Owner:** flutter-builder.
4. **D4 (low): "Send all" loads every recording into memory on the UI thread.**
   - **What is wrong:** `buildStoriesZip` (`lib/features/stories/send.dart`) calls `readAsBytesSync` on every .m4a and encodes the zip synchronously. With a year of answers this is hundreds of MB, which risks an out-of-memory crash or an ANR on low-end phones. "Send all" is the only way users can keep a copy (SC-7 wording).
   - **Remediation:**
     - Stream the files into the zip with `ZipFileEncoder` (`archive_io`, `addFile`), running in `Isolate.run`.
     - Show a large "Preparing…" state while it runs.
     - Keep the existing zip test, and add one that builds a zip from many larger files.
   - **Owner:** flutter-builder.

## Notes
- **Known pending, not QA defects:** the max ad content rating G and the Hindi `StudioSettingsTiles` labels both wait on the studio_core change (handoff 03). The Compliance gate must confirm G before shipping.
- **Device checks still owed** (the emulator smoke test only covers launch). They need a physical device, or Firebase Test Lab once the Founder creates Firebase:
  - the mic path (explanation → record → stop → send) and its screen capture for the Play mic question;
  - stopping on an incoming call and on screen-off;
  - the reminder after a reboot;
  - Devanagari on screens, the card and the notification.

  Re-run them on attempt 2.
- `share_plus` copies shared files into its own cache folder, and that copy of the zip stays until the next share. It is in cache (not backed up, cleared by the OS), so this is not a defect. Compliance may want to note it against SC-5.
- The banner sits inline at the end of the My Stories list, not anchored adaptive as the spec says. SC-10 clearance is met. Leave it to Compliance and product-spec whether this matters.
- For attempt 2, rerun all 4 QA files. D1 and D2 are closed only when `qa_mic_start_race_test` and `qa_mic_regrant_test` pass unchanged.

---

## Attempt 2 (2026-12-06, c9373da)

### Verdict
**PASS**: D1–D4 are fixed. All four QA files pass unchanged (byte-identical to attempt 1). Format, analyze, the 88 tests, and the CI build, manifest and emulator jobs are all green.

### Checklist results
- [x] `dart format --set-exit-if-changed lib test`: 41 files, 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 88/88 pass, none skipped. That is 81 builder tests, 6 QA cases and 1 new store test.
- [x] `flutter build apk --debug`: app-ci run 47639827017 (headSha c9373da), `build (story-chair)` green.
- [x] `release-manifest`: the same 12 permissions as attempt 1 (AdMob's 9 + RECORD_AUDIO, POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED).
- [x] `emulator-smoke` on API 24 and API 34: green.
- n/a `release-guard`: red, as expected before publishing (placeholder privacy URL, no AdMob IDs, debug signing).
- [x] Required tests (boot, every screen reachable, consent before ads, no ad on the first screen of the first session): pass.
- [x] Acceptance criteria 1–15: AC4 and AC5 now pass. The other criteria stay as in attempt 1. The device parts of AC9 and AC14 are still owed.

### Defect closure
1. **D1: closed.**
   - `_recording` is set as soon as `recorder.start` returns.
   - Leaving the foreground before or during the start (`_leftForeground`, or `lifecycleState` is not resumed) stops and saves at once with the "left" notice.
   - The `!mounted` path now really stops the recorder.
   - Screen-awake is disabled again if `enable()` finishes after a stop.
   - `qa_mic_start_race_test` passes.
2. **D2: closed.**
   - `speak_flow.dart` asks once per Speak tap when the status is `denied`.
   - `MainActivity.status()` now returns only granted or denied.
   - `permanentlyDenied` is decided only in `onRequestPermissionsResult`: refused and no rationale.
   - An empty `grantResults` (dialog dismissed) counts as `denied`.
   - Both `qa_mic_regrant_test` cases pass. The flows_test "no re-prompt loop" case still passes.
3. **D3: closed.** `bodySmall`, list subtitles, input label and helper text are now 22 sp. The 200% layout tests and the AAA contrast test pass.
4. **D4: closed.**
   - `ZipFileEncoder.addFileSync` streams each file from disk inside `Isolate.run`.
   - A large non-dismissible "Preparing…" dialog shows while it runs, with Hindi and English strings.
   - The zip is still deleted in `finally`.
   - The new 40 × 256 KB store test passes.

### Native code re-review (MainActivity.kt)
**OK:**
- One request at a time (`busy` guard).
- Results map correctly.
- On API < 33 the notification permission is treated as granted.
- `ReminderScheduler.kt` is unchanged from attempt 1, which was OK.

**Behaviour to know (not a defect):** `status()` never reports `permanentlyDenied` now. After "don't ask again", each Speak tap makes one silent `requestPermissions` call, which Android answers at once without a dialog, and then shows Declined. That is one call per user tap and no loop, so SC-4 is met. In production the Dart branch "permanentlyDenied → no request" is reached only through the request result.

**Residual minor items, unchanged:** a lost `pendingResult` if the activity is recreated during the dialog; the channel name is the app title.

### Notes
- **First-grant path:** the permission result and the `resumed` lifecycle event arrive on the same ordered platform channel before the recorder-start reply. So the new foreground check should not stop a recording right after "Allow". Confirm this in the owed device run (explanation → Allow → record).
- **Still owed, non-blocking:** real-device checks (mic path and screen capture, call and screen-off stop, reminder after reboot, Devanagari on screen, card and notification).
- **Still pending, known:** G max ad content rating and the Hindi `StudioSettingsTiles` labels (studio_core change).
- The QA tests in `app/test/qa/` were committed in c9373da by the builder or Orchestrator, not by QA.

---

## Attempt 3 (2026-12-07, delta c9373da..ea04ff0)

### Verdict
**PASS.** The applicationId move (365fd1e) and the rename to Roz Ek Sawal / रोज़ एक सवाल (544f1ed) introduce no defect. Format, analyze and all 91 tests are green. No old name remains in shipped strings or resources. The permission and reminder channels match end to end. CI build, release-manifest and emulator-smoke on API 24 and API 34 are green.

### Checklist results
- [x] `dart format --set-exit-if-changed lib test test_store`: 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 91/91 pass, none skipped. The 4 QA files are unchanged except for the package import rename (`story_chair` to `roz_ek_sawal`) and the expected name. No assertion was weakened.
- [x] `flutter build apk --debug`: app-ci run 47699845885 (headSha 4ab55d8), `build (story-chair)` green. Since 4ab55d8 the only change under `app/` is `test_store/compose_store.py`, a store-art script that is not in the APK.
- [x] `release-manifest`: the same 12 permissions as attempts 1 and 2. `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` is now prefixed with `com.vedroxlabs.roz_ek_sawal`.
- [x] `emulator-smoke` on API 24 and API 34: green. The job reads `applicationId: com.vedroxlabs.roz_ek_sawal` from the APK, launches it with monkey, and `pidof` succeeds after 20 s.
- n/a `release-guard`: red, as expected before publishing (no AdMob secrets, placeholder privacy URL, debug signing).
- [x] Required tests (boot, every screen reachable, consent before ads, no ad on the first screen of the first session): pass.
- [x] Acceptance criteria 1–15: unchanged from attempt 2 (all pass). AC13 (copy and name) now covers the new name: `strings_test` checks `AppConfig.appName`, `Strings.appName`, the Hindi `appTitle`, `android:label="@string/app_name"`, and both `values/` and `values-hi/` `app_name`. The device parts of AC9 and AC14 are still owed.

### Delta review
- **Application ID:** set once as `val studioApplicationId = "com.vedroxlabs.roz_ek_sawal"` in `android/app/build.gradle.kts`, and used as `applicationId = studioApplicationId`. The namespace matches. The new `android_config_test` case checks there is exactly one definition and no literal `applicationId = "`.
- **Kotlin package:** `MainActivity.kt` and `ReminderScheduler.kt` moved to `kotlin/com/vedroxlabs/roz_ek_sawal/`. No `story_chair` directory is left. The manifest's relative names (`.MainActivity`, `.ReminderReceiver`, `.ReminderBootReceiver`) resolve against the new namespace, and all three classes exist there.
- **Launcher label:** `@string/app_name` gives "Roz Ek Sawal" by default and "रोज़ एक सवाल" in `values-hi`. The Hindi spelling (with nukta) is the same in `strings.xml`, `strings.dart` and the language screen.
- **Permission channel, end to end:**
  - Dart `MethodChannel('roz_ek_sawal/permissions')` matches Kotlin `PERMISSIONS_CHANNEL = "roz_ek_sawal/permissions"`.
  - Methods `status`, `request` and `openSettings`, and the `name` argument (`microphone`, `notification`), are all handled in Kotlin. The results `granted`, `denied` and `permanentlyDenied` map in `_PermissionChannel.map`.
  - Reminder: Dart `roz_ek_sawal/reminder` matches `ReminderScheduler.CHANNEL`. `schedule` (hour, minute, title, body) and `cancel` are handled.
  - The handler logic is byte-identical to attempt 2 apart from the constants and the fallback title.
- **Old-name scan** (`baithak`, `बैठक`, `story_chair`, `story-chair`, case-insensitive) over `app/` excluding build output:
  - No hits in `lib/` strings, Android resources, manifest, Kotlin or pubspec.
  - The only hits are repo-path comments (`apps/story-chair/...`), the untracked IDE file `.idea/modules.xml`, and the Hindi word बैठकर ("sitting") in 2 questions in `assets/questions/hi.json`. None of these is a shipped app name.
  - The shared zip is now `roz-ek-sawal-stories.zip`. The fallback notification title is "Roz Ek Sawal". The reminder prefs file was renamed to `roz_reminder`, which is harmless because there is no installed base.
- **Other changes in the range (not part of the rename):** the theme now has an `iconTheme` (deep maroon), and the Mic-explanation and Saved glyphs are explicitly maroon. `glyph_colour_test` covers this, and it looks correct. `test_store/` (store screenshot generator) is outside `test/`, so it does not run in `flutter test`. It is analyzed and formatted.

### Notes
- **Not a defect:** the notification channel's user-visible name is still the app title (now "Roz Ek Sawal"), as noted in attempts 1 and 2.
- **Recommendation for flutter-builder (not blocking):** add a unit test that reads `MainActivity.kt` and `ReminderScheduler.kt` and asserts that their channel names equal the Dart constants. The emulator smoke test cannot catch a channel mismatch, because the permission channel is only called after a user tap.
- **Still owed, non-blocking:** real-device checks (mic path and screen capture, call and screen-off stop, reminder after reboot, Devanagari on screens, card, notification, and now the Hindi launcher label).
- **Evidence:** a clean detached worktree at HEAD ea04ff0, using `/home/user/sdk/flutter/bin/flutter`. The main checkout has uncommitted changes from someone else in `packages/studio_base` and `packages/studio_core`. The suite also passes there (91/91), but this verdict is for the committed state. `python3 scripts/validate_repo.py` passed.

## Attempt 4 (2026-12-11, delta 8360524..c092ce2)

**Verdict: PASS.** No defects.

### Automated (clean detached worktree at origin HEAD c092ce2)
- [x] `dart format --set-exit-if-changed lib test`: 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 93 pass, none skipped, none deleted or weakened. Temporary probe tests I wrote for the large-text check were removed again and are not committed.
- [x] app-ci run 48870881933 (builder-reported, not re-run by me): build with debug APK and emulator-smoke API 24 and 34 success.

### Change review
- G ad rating: `AppConfig.maxAdContentRating = AdContentRating.g`, passed to `StudioServices.production(...)` in `lib/main.dart`.
- Hindi tiles: `StudioSettingsLabels.forLanguageCode(ctrl.lang.code)`, so the tiles follow the in-app language rather than the device locale. New tests: Hindi in-app language shows the Hindi licences label and not the English one. All 93 pass.

### Is the G-rating wiring really effective? Yes. A stronger test is optional.
Chain read in `packages/studio_core`: `StudioServices.production(maxAdContentRating:)` (`bootstrap.dart`) builds `GoogleAdsService(maxAdContentRating:)`. Its `requestConfiguration` getter builds `RequestConfiguration(maxAdContentRating: 'G')`. `initialize()` calls `MobileAds.instance.updateRequestConfiguration(requestConfiguration)` right after SDK init and before `_preloadInterstitial()` and any rewarded load, so no ad request precedes it. The core test `packages/studio_core/test/ad_content_rating_test.dart` covers production-to-`GoogleAdsService` pass-through, the G and PG SDK strings and the PG default.
The app-level test only checks the constant and that `main.dart` contains the wiring string. That is a source-text check, so it would still pass if the line sat in a comment or the call were moved. It is acceptable because the remaining links are covered in core and `main()` cannot be run in a unit test. Residual gap: the real SDK call is not exercised without a device. Optional stronger test, for platform-core or the builders: a `StudioServices.production` seam (a factory taking `AppConfig`) or a one-line app test that builds `StudioServices.production(maxAdContentRating: AppConfig.maxAdContentRating)` and asserts `(ads as GoogleAdsService).requestConfiguration.maxAdContentRating == 'G'`. Not blocking.

### Hindi tile labels at large text
I ran a throw-away probe (Hindi, 2.0x text scale, 360 x 640): the privacy-policy and licences tiles are laid out, wrap to several lines, `didExceedMaxLines` is false and there are no overflow exceptions. Measured sizes: policy 240 x 177, licences 240 x 236 dp. The "Privacy options" tile (with its subtitle) only appears when UMP says privacy options are required (EEA), so it was not shown in the probe. It is the same `ListTile` widget with wrapping text, so I expect it to behave the same, but I did not see it. It needs a device or an emulator with an EEA consent state.

### Notes
- Release-guard fails by design in Phase 0.
- Hindi copy still needs a fluent review before listing (unchanged).
