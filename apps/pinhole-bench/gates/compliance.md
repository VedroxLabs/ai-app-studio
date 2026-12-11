---
gate: compliance
app: pinhole-bench
verdict: PASS
reviewer: compliance-gate
date: 2026-12-05
attempt: 1
---

# Compliance gate: Needle Hour (`pinhole-bench`)

## Verdict
**PASS (scoped to `ready-to-publish` only)**. All 60 items pass or are n/a with a reason. I checked them against the app and store package at abfe3e5 (QA attempt 2 PASS at 2ed5391).
- The code, the merged release manifest, Data safety, the privacy policy and the listing agree with each other.
- **The three app-added permissions are justified and disclosed** (`studio/decisions/log.md` line 29, matrix row 13: "compliance confirms at the full gate"; this gate confirms them for v1.0.0):
  - `POST_NOTIFICATIONS` is requested only when the user switches on a solargraphy reminder (`solar_card_editor.dart:79`), never at launch;
  - `RECEIVE_BOOT_COMPLETED` serves only the plugin's non-exported `ScheduledNotificationBootReceiver`;
  - `VIBRATE` serves only the countdown cue (`MainActivity.kt`, clamped to 50–1000 ms).
- **Screen-on is the window flag, not a wake lock.** `MainActivity.kt` only adds or clears `FLAG_KEEP_SCREEN_ON`. The app adds no `WAKE_LOCK` (the one in the merged manifest comes from the SDK baseline). `CountdownController._sync` sets the flag only while a frame is running and clears it in `dispose()`.
- **No exact alarms.** `AndroidScheduleMode.inexactAllowWhileIdle` (`notifications.dart:75`). `SCHEDULE_EXACT_ALARM` and `USE_EXACT_ALARM` are absent from the source manifest, the plugin manifest (22.3.3 merges only `VIBRATE` and `POST_NOTIFICATIONS`) and the CI release manifest.
- **The sun-safety line** "Never look at the sun through any device." (`Strings.sunLine`) appears as a warning banner at the top of Solargraphy (`solargraphy_screen.dart:48`, visible in screenshot 08) and under the card editor (`solar_card_editor.dart:250`). The app and listing contain no eclipse or sun-viewing content.

This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-10 evidenced.

## Scope and code state
- **Reviewed commit:** abfe3e5 (store package), which is HEAD. `git diff --stat abfe3e5 HEAD -- apps/pinhole-bench packages` is empty.
- **Changes since QA:** `git diff --stat 2ed5391 abfe3e5 -- apps/pinhole-bench/app packages starter` shows only `test/qa/qa_cap_boundary_test.dart` and the `test_store/` screenshot harness (outside `lib/`, not shipped). No `lib/`, manifest, gradle or lockfile change. `packages/` is unchanged since c4c4eaa, where I verified the bootstrap order for mix-ledger.
- **Lockfile:** `google_mobile_ads` 9.2.0 (`play-services-ads` 25.5.0, UMP 4.0.0, confirmed in the pub-cache `build.gradle`), `flutter_local_notifications` 22.3.3, `timezone`, `path_provider`, `shared_preferences`, `url_launcher`, `studio_core` and `studio_base` by path. `http` is transitive only; `lib/` imports no HTTP client.
- **Release manifest evidence:** app-ci run 47558491093 at 2ed5391, job release-manifest 145794181567. I read the log myself through `gh api`. The run conclusion is `failure` only because release-guard fails by design.

## Release preconditions (all must be evidenced in the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release `--dart-define=PRIVACY_POLICY_URL` (today it falls back to `https://example.com/privacy`). The draft box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}`, `{{PRIVACY_URL}}` and `{{Developer name}}` are replaced in the policy and the listing.
- **RP-3** The real AdMob App ID and the banner and interstitial unit IDs come only from CI secrets. There is no rewarded unit.
- **RP-4** The release is a signed AAB using an upload key from CI secrets.
- **RP-5** AdMob Privacy & messaging has a published GDPR message and a US states regulations message.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers as in `listing.md`
  - Advertising ID: yes
  - No foreground-service declaration and no exact-alarm declaration
- **RP-7** The release week has ≤ 3 releases, and the release is not on the same day as mix-ledger or meterless or any other release of ours.
- **RP-8** The release/upload job `needs:` `release-guard` or runs `python3 scripts/release_check.py pinhole-bench` before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews the policy once, including the **HUMAN REVIEW REQUIRED** US-state section. The review is recorded in `studio/decisions/`.
- **RP-10** On a device or Firebase Test Lab with the **R8 release build**: the Android 13+ prompt appears once on the first reminder toggle; a scheduled reminder is delivered and survives a reboot; the countdown vibrates and the screen stays on only while a frame runs. If reminders do not work in release, remove the reminder sentences from the description and policy before upload (listing open item 6), or fix them. Otherwise E47 fails.

## Checklist results
**Policy check 2026-12-05.** Carried over from today's mix-ledger check (WebFetch): Play Console Help 11926878 says new apps and updates must target API 36 from 2026-08-31. Carried over from the 2026-12-03 checks (hook-across):
- Help 10787469: "collected" means sent off the device; processing only on the device is not disclosed. Local notifications are therefore not collection.
- FGS declarations apply only to typed services.
- AdMob's Play data disclosure for the Mobile Ads SDK.

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` = 36 (Flutter 3.50.1), which meets the requirement *(checked 2026-12-05)*. Re-confirm on the AAB.
2. [x] minSdk = `flutter.minSdkVersion` (24). The emulator smoke passed on API 24 and API 34 (QA).
3. n/a: there is no AAB until an upload key exists (RP-4).
4. [x] `com.vedroxlabs.pinhole_bench`. It is new.
5. [x] `1.0.0+1`, wired to Flutter's version values.
6. [x] No `android:debuggable`. The debug `INTERNET` is in `src/debug` only. QA found no debug UI, and no `print(` remains.
7. [x] `gates/qa.md` attempt 2 is PASS. The app is alive after 20 s on both APIs.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. The only `MethodChannel` is `needle_hour/screen` (`keepOn`, `vibrate`). `lib/` has no `google_mobile_ads`, HTTP client or clipboard use.
10. [x] Fully offline (local JSON, bundled `drill_sizes.json` and `formats.json`). The CI smoke was an offline launch.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has 12 permissions:
    - 9 merged from the SDKs, the same baseline as our other ad-supported apps: `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, `com.vedroxlabs.pinhole_bench.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
    - 3 approved departures from the allow-list (decision log line 29, matrix row 13, confirmed here): `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`. Each has one purpose, and the policy, Data safety and the listing's Permissions paragraph disclose it.
12. [x] None of the prohibited permissions are present: no exact alarm, `CAMERA`, `RECORD_AUDIO`, location, storage, contacts or `QUERY_ALL_PACKAGES`. The documents folder is app-private. The only `<queries>` entry is Flutter's `PROCESS_TEXT`.
13. [x] No `foregroundServiceType`. The CI components grep lists services at 199, 272, 278, 285 and 436, none typed. The notification plugin declares no service.
14. [x] `AD_ID` is present and declared under Device or other IDs.
15. [x] No background location. The only background work is one OS-scheduled inexact alarm per card with a reminder on, plus the boot receiver that reschedules them. The countdown ticker is in-process and stops when no frame is pending. The screen flag is window-scoped, so it lapses as soon as the activity is not visible.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. [x] Notifications are in the spec (screen 6, AC9). `requestNotificationsPermission()` runs only from `_toggleReminder(true)`, the user's own tap on the switch labelled "Remind me at 09:00 on the end date" inside that card's editor. That label is the in-context explanation of exactly what will be sent. The switch is disabled until an end date in the future exists, so the prompt cannot fire uselessly. If permission is refused, the switch stays off with "Notifications are off for Needle Hour. Allow them in system settings…". There is no re-prompt loop and the rest of the app works. Notification content is the user's card label plus a fixed sentence. There are no ads, no urgency copy, and the notifications use a dedicated "Solargraphy reminders" channel.

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap(services).run()`. The bootstrap runs `ads.initialize()` only after `consent.canRequestAds()` (`bootstrap.dart:49-51, 77-89`). The app reaches ads only through `ContentBanner` and `AdsService.maybeShowInterstitial` (`AdBreaks.leftCountdown`).
20. [x] Settings → `StudioSettingsTiles` (privacy policy, Privacy options when UMP requires it, licences), plus About the formulas and Credits.
21. [x] All three banners (Cameras, Designer, Films) use `hideInFirstSession: true`. `leftCountdown` returns early on `isFirstSession`. QA ad_policy tests pass.
22. [x] The single interstitial runs on popping Countdown, only after ≥ 1 completed frame since the last break, never while any frame runs, never in the first session, and it must pass the 90 s pacer. Completing a frame only counts it. It never runs on launch or exit.
23. [x] It follows the user's own back navigation. There is no ad mid-input or mid-exposure.
24. [x] The banners are end-of-content `ContentBanner`s. The pinned bars use `actionBarTopPadding`. QA banner sweeps pass.
25. n/a: no rewarded ads.
26. [x] No ads in notifications or anywhere outside the app.
27. [x] `MaxAdContentRating.pg` (studio_core, unchanged).
28. [x] A real standalone design, exposure and log tool.
29. [x] Test App ID default in gradle, `AdUnitIds` defaults. release-guard flags the unset real IDs.
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and the SDKs.
    - The Mobile Ads SDK groups (approximate location, app interactions, crash logs and diagnostics, device or other IDs) are collected and shared, Required, with all purposes, encrypted in transit.
    - No accounts. Not in Families.
    - The deletion answer "No" is consistent with the policy.
    - User text (camera and film names, notes, card labels, typed places) is correctly **not** declared: it stays on the device. The reminder title is rendered by the local notification system only.
    - The local-data table matches the code: `needle_hour.json` and `.tmp` (`app_store.dart:23,79`); the plugin's `scheduled_notifications` store; `studio.session_count`; the UMP state. The app's own code does not use `shared_preferences` (it is a dev dependency).
    - UMP adds no data type. Account identifiers map to Device or other IDs (as for our other apps).
32. [x] `store/privacy-policy.md`:
    - It names AdMob and the same data groups.
    - Its ad placements match the code; no rewarded ads; none in the first session.
    - It has a Permissions section: notifications (asked on the first reminder toggle), start-at-boot, vibration, and the window flag needing no permission. It states there is no exact alarm, location, camera or microphone access.
    - It discloses Android backup and gives deletion routes, including that switching a reminder off or deleting a card cancels the reminder.
    - Children: 16+.
    - The US-state section is marked for human review (RP-5, RP-9). The URL and contact are RP-1/RP-2.
33. [x] The privacy policy tile is present. The `example.com` default is release-guarded (RP-1, RP-8).
34. [x] Our code collects nothing. The analytics are the debug stub.
35. [x] Local data is non-sensitive (camera geometry, film values, notes, typed place labels, dates). Typed places are free text with no GPS, and the policy asks users not to type personal information. Auto Backup (`allowBackup` unset) is accepted and disclosed, as for our other apps.
36. [x] The listing says 16–17 and 18+, not in Families. The policy and Data safety both say 16+.
37. [x] An adult hobby tool: pale sky, graphite and sun yellow; geometric hole-and-cone motif; no characters or mascots; no school-project framing (spec). I viewed the feature graphic and `08-solargraphy.png`.
38. [x] IARC answers are drafted, all none. Shares location: no (IP-derived location is in Data safety). Everyone / PEGI 3 is expected.
39. [x] No sensitive category (Photography tool). Dangerous Products and Health: the only sun-related content is the static warning. There is no sun-viewing, eclipse or solar-observation guidance. Solargraphy is framed as leaving a can camera outdoors for months, which does not involve looking at the sun.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (not run yet; `gate_status.py` reports MISSING). The pre-check B1–B5 conditions are reflected in the title and copy. Gate status will reflect it.
42. [x] Content set per spec: no film or reciprocity presets (user-entered only), bundled `drill_sizes.json` and `formats.json`, and the optics engine. It is original.
43. [x] Not a webview or thin template.
44. [x] No impersonation. There are no brand or film-stock names.
45. Deferred to the legal gate (not run yet). The "Needle Hour" trademark check is open (listing open item 1).
46. [x] No inappropriate content. The sun line is a safety warning, not dangerous content.
47. [x] The description's claims map to tested behaviour (listing copy notes, QA AC1–AC14). Reminder delivery in the release build is RP-10.
48. [x] Not scheduled (RP-7).
49. [x] No placeholder, TODO, lorem or "eclipse" text in `lib/` or the assets, apart from the guarded policy URL.
50. [x] Back behaviour uses default pops everywhere (QA `qa_reach_back_test`).

### F. Store listing metadata
51. [x] "Needle Hour: Pinhole Designer" is 29/30 characters.
52. [x] Short description 77/80. Full description 3,483/4,000 (listing's measurement).
53. [x] No brands or people in the metadata. Rayleigh and Petzval are scientific constant names.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body.
55. [x] No testimonials.
56. [x] 8 screenshots at 1080×1920 RGB of real app screens (rendered by the app through the `test_store` harness), with no ad slots and no device frames.
57. [x] `icon-512.png` is 512×512 RGB.
58. [x] `feature-graphic.png` is 1024×500 RGB.
59. [x] App → Photography, with accurate tags. Email and URL are RP-1/RP-2.
60. [x] Release notes (341/500) are accurate. The rating and audience match D36–D38.

## Evidence
- `git log 2ed5391..abfe3e5`, `git diff --stat 2ed5391 abfe3e5 -- apps/pinhole-bench/app packages starter`, `git diff --stat c4c4eaa abfe3e5 -- packages starter` (empty), `git diff --stat abfe3e5 HEAD` (empty).
- Files read:
  - `AndroidManifest.xml` (main, debug), `build.gradle.kts`, `MainActivity.kt`
  - `pubspec.yaml`, `pubspec.lock`
  - `lib/main.dart`, `app_config.dart`, `strings.dart` (reminder and sun strings)
  - `ad_breaks.dart`, `platform/device.dart`, `platform/notifications.dart`
  - `countdown_controller.dart:146-172`, `countdown_screen.dart:84-92`
  - `solar_card_editor.dart:60-80, 236-251`, `solargraphy_screen.dart:36-60`
  - `settings_screen.dart`, `app_store.dart`
  - studio_core `bootstrap.dart`
  - `store/*.md`, `gates/qa.md`, `spec.md`, handoffs 03 and 04, `studio/decisions/log.md`
- Pub cache: `flutter_local_notifications-22.3.3/android/src/main/AndroidManifest.xml` (only `VIBRATE` and `POST_NOTIFICATIONS`); `google_mobile_ads-9.2.0/android/build.gradle` (`play-services-ads` 25.5.0, UMP 4.0.0).
- Greps of `lib/` for ads SDK, HTTP, clipboard, wake lock, exact-alarm, request-permission, `print(`, TODO, lorem and eclipse, with results as above.
- `gh api .../actions/jobs/145794181567/logs`: the 12 permissions; components with no `foregroundServiceType`.
- PNG IHDR: icon 512×512, feature graphic 1024×500, 8 × 1080×1920, all colour type 2 (RGB). I viewed `08-solargraphy.png` and `feature-graphic.png`.
- `python3 scripts/gate_status.py pinhole-bench`: QA PASS; compliance, uniqueness and legal MISSING (before this file).

## Defects (required if not PASS)
None.

## Notes
1. **Non-blocking hardening (flutter-builder, optional):**
   - A one-line helper under the reminder switch (as mix-ledger's `reminderHelp`) would make the ask even clearer.
   - The notification title shows the user's card label on the lock screen. This is acceptable because the label is the user's own non-sensitive text; a generic title would be stricter.
   - Auto Backup may restore the plugin's scheduled-reminder store on a new phone. This is harmless and disclosed.
   - The notification small icon is still the launcher foreground (QA note).
2. **CI at the reviewed tree:** the manifest-relevant inputs are unchanged since run 47558491093. The pre-upload attempt must cite a green build and release-manifest run at the upload commit.
3. **Portfolio:** this is the second of three film-photography apps (mix-ledger, meterless). Release spacing is in RP-7. Uniqueness owns template-farm risk; its full gate is still to run.
4. This gate file is uncommitted. The Orchestrator commits it.
