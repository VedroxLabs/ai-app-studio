---
gate: compliance
app: hook-across
verdict: PASS
reviewer: compliance-gate
date: 2026-12-04
attempt: 1
---

# Compliance gate: Hook Across

## Verdict
**PASS (scoped to `ready-to-publish` only)**: all 60 items pass or are n/a with a reason, checked against the app at 2c905a0 (QA attempt 3 PASS, recorded in b0678c6) and growth-publisher's store package, committed in 754438a.
- The code, the merged release manifest, Data safety, the privacy policy and the listing agree with each other.
- **Share intake and pattern text:** the share-intake filter, clipboard use, share-out and private pattern files add no permission, no off-device transfer and no Data-safety type (D31).

This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced (same scope as round-repeat and float-rule).

## Scope and code state
- HEAD is 754438a (store package) on b0678c6 (QA attempt 3 PASS). `git diff --stat b0678c6 HEAD -- apps/hook-across/app/{lib,android,assets,pubspec.yaml,pubspec.lock} packages` is empty. The working tree is clean apart from this file.
- I reviewed the store docs as drafts on 2026-12-03 and re-checked them on 2026-12-04 against 754438a. The committed `data-safety.md` (11,100 B), `listing.md` (20,822 B) and `privacy-policy.md` (10,696 B) have the same sizes and mtimes as the reviewed drafts, and nothing has changed since the commit, so the review applies unchanged.
- 754438a also adds two files under `app/test_store/` and screenshot rows in `ASSETS.md`:
  - `store_screenshots_test.dart`
  - `make_store_fonts.py`, which builds screenshot-only Roboto copies with two DejaVu Sans arrow glyphs into git-ignored `build/store_fonts/`

  Neither is compiled into the release, and `pubspec.yaml` assets are unchanged, so no font ships. Glyph licensing for the store images is a legal-gate item.
- studio_core is at 3d4a536 (`ContentBanner` plus the cd98a9f full-screen coordinator).
- Lockfile: `google_mobile_ads` 9.2.0, `path_provider` 2.1.6, `shared_preferences` 2.5.6, `url_launcher` 6.3.3 (via studio_core). There is no share plugin: share in and out is ~60 lines of Kotlin in `MainActivity.kt`.
- CI evidence: app-ci run 47200290668 at 2c905a0 (workflow_dispatch). Jobs:
  - build 144589897495: success, 227 tests
  - release-manifest 144589897689: success
  - emulator smoke API 24 (144592813011) and API 34 (144592813531): success
  - **release-guard 144589897675: failure**, as designed. It flags `PRIVACY_POLICY_URL`, `ADMOB_APP_ID`, `ADMOB_BANNER_ID` and `ADMOB_INTERSTITIAL_ID` as unset, and the release build as signed with the debug key.

## Release preconditions (all must be evidenced in the pre-upload compliance attempt)
These are release preconditions, not defects. The pipeline target is `ready-to-publish`.
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release build (`--dart-define=PRIVACY_POLICY_URL=...`; `AppConfig` still defaults to `https://example.com/privacy`). The draft box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in the policy and the listing.
- **RP-3** The real AdMob App ID and the banner and interstitial unit IDs come only from CI secrets. There is no rewarded unit.
- **RP-4** The release is a signed AAB using an upload key from CI secrets. It is still signed with the debug key today.
- **RP-5** AdMob Privacy & messaging has a published GDPR message **and** a US states regulations message.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`, with pattern text, share-out and clipboard *not* declared (D31)
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers as in `store/listing.md`
  - Advertising ID: yes
  - No foreground-service declaration
- **RP-7** The release week has ≤ 3 releases, and the release is not on the same day as any other craft app (studio release-spacing rule, 049d861). See Note 4.
- **RP-8** The release/upload CI job `needs:` `release-guard` or runs `python3 scripts/release_check.py hook-across` before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews the policy once, including the **HUMAN REVIEW REQUIRED** US-state section. The review is recorded in `studio/decisions/`.

## Checklist results
Policy checks (2026-12-03, the same day as the round-repeat gate):
- The Play Policy Center index could not be fetched (robots.txt unreachable).
- Play Console Help 11926878: API 36 is required from 2026-08-31.
- Play Console Help 10787469 (Data safety):
  - "collect" means sent off the device;
  - processing only on the device is not disclosed;
  - an on-device transfer to another app counts as sharing unless it is "based on a specific user-initiated action, where the user reasonably expects the data to be shared".
- Carried over: FGS requirements (11926878's sibling 13392821, triggered by declared types) and the AdMob Mobile Ads SDK Play data disclosure.

### A. Technical / platform
1. [x] targetSdk 36 (Flutter 3.50.1 default, CI `FLUTTER_VERSION: 3.50.1`), which meets the requirement *(checked 2026-12-03)*. Re-confirm on the AAB.
2. [x] `minSdk = flutter.minSdkVersion` (24). Smoke tests passed on API 24 and API 34.
3. n/a: there is no AAB until an upload key exists (RP-4). The release APK builds (54.2 MB).
4. [x] `com.vedroxlabs.hook_across`. It is new and follows the slug convention.
5. [x] `1.0.0+1`, wired to Flutter's version values.
6. [x] No `android:debuggable`. The debug `INTERNET` is in `src/debug` only.
7. [x] `gates/qa.md` attempt 3 is PASS: 227 tests, alive after 20 s on both APIs, perf budgets met. Device share checks are pending (QA note 1, listing open item 8). They are a functionality item, not compliance; see Note 2.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading.
    - `MainActivity.kt` adds one `MethodChannel` (`hook_across/share`) with two methods:
      - `takePendingText`: returns the `EXTRA_TEXT` CharSequence of a `text/plain` `ACTION_SEND`.
      - `shareText`: starts `Intent.createChooser(ACTION_SEND text/plain)`.
    - It has no reflection, no class loading and no network.
    - `grep` of `lib/` for `google_mobile_ads|MobileAds|package:http|HttpClient` finds nothing. `dart:io` is used only for private files in `app_store.dart`.
10. [x] Fully offline. Ads are simply absent offline.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has 9 permissions:
    - `AD_ID`
    - `INTERNET`
    - `FOREGROUND_SERVICE`
    - `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
    - `ACCESS_NETWORK_STATE`
    - `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`
    - `ACCESS_ADSERVICES_ATTRIBUTION`
    - `ACCESS_ADSERVICES_TOPICS`

    This is the same set as our other four apps. The app's own manifest declares no `uses-permission`. Source: I read job 144589897689's log myself, which prints `apkanalyzer manifest permissions` verbatim. The artifact zip is behind the blob host the proxy blocks, as before.
12. [x] None of the prohibited permissions are present.
    - No storage, media, camera, location, contacts, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES` or exact alarm.
    - `path_provider`'s `getApplicationDocumentsDirectory()` is app-private (`app_flutter/`) and needs no permission.
    - The `<queries>` block is only Flutter's `PROCESS_TEXT`.
13. [x] No `foregroundServiceType`: the components grep lists `<service` at 180, 253, 259, 266 and 417, none typed. The plain `FOREGROUND_SERVICE` comes from the SDK libraries.
14. [x] `AD_ID` is present and declared (Device or other IDs; Advertising ID "yes", RP-6).
15. [x] No background work of our own.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: no notifications.

**Share intake, launch mode and clipboard (coordinator items):**
- *Intent filter:* `ACTION_SEND` + `DEFAULT` + `text/plain` on the already-exported launcher activity.
  - An intent filter needs no permission.
  - Only `EXTRA_TEXT` is read, as a CharSequence. No `EXTRA_STREAM`, file URI or `content://` is handled, so no URI grant or file access is possible.
  - Redelivered intents from Recents (`FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`) are ignored.
  - Input is untrusted text, processed by the pure-Dart scanner. The 50,000-character limit gives an inline error, and input over 10,000 characters is processed off the UI isolate (QA AC7/AC10).
  - Text is never executed, rendered as HTML or sent anywhere. Pass.
- *`singleTask` with `taskAffinity=""`:* one instance and one store. A share arrives through `onNewIntent`. No policy effect.
- *Clipboard:* `Clipboard.getData` is called only from the `_paste()` handlers behind the Paste buttons (`patterns_screen.dart:67-75, 200`; `detect_screen.dart:87-99, 200`). Nothing reads it in `initState` or in the background. `Clipboard.setData` runs only on the Copy button (`result_screen.dart:144`). Pass.

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap(services).run()`, which runs consent then `canRequestAds()` then `initialize()`. The app never imports `google_mobile_ads`. It reaches ads only through `ContentBanner` (Patterns, Glossary) and `AdsService.maybeShowInterstitial` (`AdBreaks.leftResult`).
20. [x] Settings has `StudioSettingsTiles`: privacy policy, Privacy options and licences.
21. [x] No ad in the first session.
    - Both `ContentBanner`s use `hideInFirstSession: true`, with the session read lazily.
    - `leftResult` returns early on `isFirstSession`.
    - Patterns is the first screen and shows no banner in the first session (QA AC8).
22. [x] The only interstitial runs when `ResultScreen`'s `PopScope` reports `didPop` and `AdBreaks.leftResult()` allows it:
    - Requires at least 2 conversions this session, not the first session, the 90 s pacer and the full-screen coordinator.
    - Programmatic pops for incoming shares run inside `withoutBreak`, so no ad greets a user arriving from another app (QA D5).
    - It never runs on launch, on exit or mid-input. Leaving a finished result is a natural break.
23. [x] The interstitial follows the user's own back from Result. Share-out (the chooser) and Copy request no ads.
24. [x] The banners use the studio_core `ContentBanner` (yarn-runway pattern) at the end of content on Patterns and Glossary only.
    - There is a ≥ 32 dp gap and dividers, and the pinned "Paste pattern" bar uses `actionBarTopPadding`.
    - There is no banner on Detect, Result or Settings, and never over pattern text.
    - QA's sweep checks every 10 dp of scroll and a 0 dp system inset in the slot (AC8, AC9).
25. n/a: no rewarded ads.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg` (studio_core).
28. [x] A real standalone tool: detector with evidence, converter with diff, glossary.
29. [x] Test IDs are the defaults (manifest App ID `ca-app-pub-3940256099942544~3347511713`, `AdUnitIds`). release-guard flags the unset real IDs.
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and the SDKs.
    - The four Mobile Ads SDK types are collected and shared, Required, with all purposes, encrypted in transit.
    - No accounts. Not in Families, audience 16+.
    - The deletion answer "No" is consistent with the policy.
    - The local-data table matches `app_store.dart`:
      - pattern files in `app_flutter/patterns/`
      - `hook_across.index`
      - legacy `hook_across.pattern.*` (migrated)
      - `hook_across.glossary_filter`
    - It also lists `studio.session_count` and the UMP state.
    - The permission list matches B11.
    - UMP adds no type, and account identifiers map to Device or other IDs (as for our other apps).

    **Ruling on pattern text (asked in the draft): not collected, not shared. Accepted as drafted.**
    - *Intake, paste, conversion and saved files:* everything is processed and stored on the device in app-private storage. Nothing is sent off the device by our code or by any SDK. Our code passes no pattern text to `AdsService` or the analytics stub. Per answer 10787469, this is not collection.
    - *Share-out:* the user taps Share on Result, and the Android chooser opens with the converted text. The user picks the destination. This is a "specific user-initiated action, where the user reasonably expects the data to be shared", so it is not sharing *(checked 2026-12-03)*.
    - *Copy:* the user taps Copy and the text goes on the system clipboard. This is user-initiated, on the device, and needs no declaration.
    - *Share-in:* data the user sends *to* us from another app, processed on the device, is not collection.
    - Keep this ruling only while all three hold: Share stays user-triggered through the system chooser; there is no automatic upload, sync, cloud backup of our own, or server-side conversion; and no pattern text reaches an SDK. Any change requires "App activity → Other user-generated content" to be declared.
32. [x] `store/privacy-policy.md`:
    - It names Google AdMob and lists the same four data groups.
    - "Pattern text you bring in" accurately describes Share (text only, no files or images), Paste ("only when you tap…", which matches B), Typing and the example.
    - "What the App keeps" lists every stored field, private files plus the index, and Delete.
    - It discloses Android backup, *including saved pattern text*.
    - "Copying and sharing" is accurate.
    - "What we collect: nothing" is accurate.
    - Its ad description matches the code (banners on Your patterns and Glossary; the full-screen ad only on leaving Result after the 2nd conversion; ≥ 90 s; none in the first session; no rewarded; "does not pass your pattern text to the ads SDK").
    - Children: 16+.
    - The US-state section is marked for human review (RP-5, RP-9). The URL and contact are RP-1/RP-2.
33. [x] The Settings → "Privacy policy" tile comes from `StudioSettingsTiles`. The `example.com` default is blocked for release (RP-1, RP-8).
34. [x] Our code collects nothing. The text field and titles stay local, and debug analytics print only.
35. [x] Local data is non-sensitive: pattern text the user chose to save, titles, counts, a filter, the session count and UMP state. **Auto Backup** (`allowBackup` unset), **including saved pattern files**, is **accepted** on the same reasoning as our other apps:
    - the data is the user's own, in their own Google backup;
    - we cannot access it;
    - it is not sensitive;
    - it is disclosed explicitly in the policy.

    Third-party copyright in pasted patterns is a legal-gate matter (listing open item 2). Restoring a backup to the same user raises no compliance issue.
36. [x] The listing's target audience is "16–17, 18+ (… not in the Families programme)". The policy and Data safety both say 16+.
37. [x] An adult text-conversion tool for crocheters working from published patterns.
    - Plum, lilac and mint palette; the icon is a hook arc between "sc" and "dc" tags.
    - No characters, mascots, flags or frogs.
    - I viewed `store/feature-graphic.png` and `screenshots/02-result-diff.png`. The example pattern is an adult coaster pattern.
38. [x] IARC answers are drafted, all "none" (Everyone / PEGI 3 expected). "User interaction: none" is correct, because Share hands text to the OS chooser and there is no native user-to-user exchange (same reading as round-repeat D38).
39. [x] No sensitive category (Lifestyle reference/tool).
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (the final gate has not run; the pre-check was PASS). See Note 4.
42. [x] 60 glossary terms (29 stitches, 19 other, 12 yarn), 21 hook sizes and 1 example pattern. These meet the spec quotas (≥ 60, ≥ 15, 1). All are original wording of public facts. No third-party pattern text ships: `example_pattern.txt` is the studio's own "Lilac Ripple Coaster".
43. [x] Not a webview or thin template.
44. [x] No impersonation. Competitor names appear only in internal listing notes.
45. Deferred to the legal gate (not run). It must confirm the "patterns you own, for your own use" sentence in the description and in-app Credits (`strings.dart:151`), per listing open item 2.
46. [x] No inappropriate content.
47. [x] The description's claims map to code and tests. I spot-checked:
    - 60 terms and 21 hook sizes (`terms.json`)
    - 100 patterns and 50,000 characters (spec limits, QA AC7)
    - the verdict strings
    - "Can't tell" / "Mixed" with nothing preselected
    - the confirm dialog
    - the amber ambiguous marking
    - text-only share intake
    - ad placements and caps

    "Share it to Hook Across" from a browser depends on the pending device check (Note 2).
48. [x] Not scheduled (RP-7).
49. [x] No placeholder or debug text in the UI, apart from the guarded policy URL.
50. [x] Back behaviour is OK (QA). `singleTask` with `onNewIntent` does not trap the user, and back from Detect after a share returns through the app's own stack.

### F. Store listing metadata
51. [x] "Hook Across: US or UK Crochet?" is 30/30 characters (measured), with no stuffing or caps abuse. "US" and "UK" are country abbreviations, not brands.
52. [x] Short description 76/80. Full description 2,955/4,000 (measured).
53. [x] No other brands or people in the metadata. The ads vendor appears only in the policy and Data safety.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body.
55. [x] No testimonials.
56. [x] 8 screenshots at 1080×1920 RGB of real screens (Detect UK, Result diff, term rule, Changes, Can't tell, Mixed, Glossary, Your patterns), with no ad slots and no device frames.
57. [x] `store/icon-512.png` is 512×512 RGB and original (ASSETS.md).
58. [x] `store/feature-graphic.png` is 1024×500 RGB.
59. [x] App → Lifestyle, with accurate tags. Email and URL are RP-1/RP-2.
60. [x] Release notes are accurate. The rating and audience match D36–D38.

## Evidence
- `git log`: 754438a (store) on b0678c6 (QA attempt 3 PASS) on 2c905a0. `git diff --stat 2c905a0 HEAD -- apps/hook-across/app/{lib,android,assets,pubspec.*} packages` is empty. `git status` is clean apart from this file.
- Files inspected:
  - `app/android/app/src/main/AndroidManifest.xml` (no `uses-permission`, SEND filter, `singleTask`, `${admobAppId}`, no `allowBackup`)
  - `MainActivity.kt` (full)
  - `build.gradle.kts` (test App ID default, debug signing)
  - `pubspec.yaml`, `pubspec.lock`
  - `lib/main.dart`, `lib/features/ads/ad_breaks.dart`
  - `lib/features/result/result_screen.dart:140-150, 240-256`
  - `lib/features/home/patterns_screen.dart:50-75, 118-135, 190-205`, `lib/features/detect/detect_screen.dart:40-55, 80-100, 151, 200`
  - `lib/features/glossary/glossary_screen.dart:35-50`, `lib/features/storage/app_store.dart:1-60`
  - `assets/terms.json` (counts), `assets/example_pattern.txt`
- `gh api .../actions/runs/47200290668`: head 2c905a0. Jobs as listed in Scope.
- `gh api .../actions/jobs/144589897689/logs`: the 9 permissions, and components `<provider` 174/235, `<receiver` 272–385, `<service` 180/253/259/266/417, no `foregroundServiceType`.
- `gh api .../actions/jobs/144589897675/logs`: the release-guard reasons above.
- Store files read: `data-safety.md`, `privacy-policy.md`, `listing.md`.
- PNG IHDR: icon 512×512, feature graphic 1024×500, 8 screenshots at 1080×1920, all RGB. Viewed: the feature graphic and `02-result-diff.png`.
- WebFetch 2026-12-03: Play Console Help 11926878 and 10787469. The Policy Center index was unreachable.

## Defects (required if not PASS)
None.

## Notes
1. **D31 ruling conditions:** if a later version adds a server, sync, a cloud save, file or PDF intake (`EXTRA_STREAM`), or passes any pattern text to an SDK, re-open D31, B12 and the policy.
2. **Device share checks (QA note 1, listing open item 8):** before upload, someone must confirm on a real device that sharing from a browser and a PDF reader reaches Detect, cold and warm. If the browser path fails, the listing sentence "select its text in your browser or another app and share it to Hook Across" must change. Otherwise it becomes a misleading-claim issue at the pre-upload attempt (E47).
3. **Commit hygiene:** the store package is committed in 754438a and matches what this gate checked. Any later edit to `store/*.md` re-opens D31, D32 and F51–F60. This gate file is uncommitted; the Orchestrator commits it.
4. **Portfolio:** hook-across is one of five craft-niche apps (with shaping-steps, yarn-runway, float-rule, round-repeat). It is a distinct crochet text-conversion tool with no overlap with the others' functions. The studio release-spacing rule (049d861) applies: ≤ 3 releases a week, and no two craft apps on the same day. Uniqueness owns template-farm risk.
5. **Before upload:** run a further compliance attempt against the signed AAB with RP-1 to RP-9 evidenced. It must include apkanalyzer permissions, target-sdk and components matching B11–B13, a passing `release_check.py`, and fresh target-API and Data-safety checks.
