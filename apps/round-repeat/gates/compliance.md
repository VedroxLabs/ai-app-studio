---
gate: compliance
app: round-repeat
verdict: PASS
reviewer: compliance-gate
date: 2026-12-03
attempt: 1
---

# Compliance gate: Round Repeat

## Verdict
**PASS (scoped to `ready-to-publish` only)**: all 60 items pass or are n/a with a reason, checked against the app at c8c4924 (QA PASS) and the store package in d519e93.
- The code, the merged release manifest, Data safety, the privacy policy and the listing agree with each other.
- **Ruling on the exported PNG:** it is neither "collected" nor "shared" for Data safety purposes (see D31).

This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced (same scope as float-rule and yarn-runway, and the 2026-12-02 decision-log entry).

## Scope and code state
- HEAD is d519e93. `git diff --stat c8c4924 HEAD -- apps/round-repeat/app packages` lists only QA's three `test/qa/` files and growth-publisher's `test_store/store_screenshots_test.dart`. None is compiled into the release.
- `git status` is clean apart from this file.
- studio_core's last change is 3d4a536 (`ContentBanner` moved from yarn-runway, with no behaviour change). It includes the full-screen coordinator from cd98a9f, which float-rule attempt 4 verified.
- Lockfile:
  - `google_mobile_ads` 9.2.0
  - `share_plus` 13.3.1
  - `shared_preferences` 2.5.6
  - `url_launcher` 6.3.3 (via studio_core)

  The ads SDK is the same as in our other apps, so the SDK Data-safety basis carries over. `share_plus` is the only new native dependency.
- CI evidence: app-ci run 47168843235 at c8c4924 (workflow_dispatch). Jobs:
  - build: success
  - release-manifest 144476487018: success
  - emulator smoke API 24 and API 34: success
  - **release-guard 144476486572: failure**, as designed

## Release preconditions (all must be evidenced in the pre-upload compliance attempt)
These are the same items as for float-rule, adapted for this app. They are release preconditions, not defects. The pipeline target is `ready-to-publish`, and no app-team agent can complete them.
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release build (`--dart-define=PRIVACY_POLICY_URL=...`; `AppConfig` still defaults to `https://example.com/privacy`). The "Draft status" box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in `store/privacy-policy.md` and `store/listing.md`.
- **RP-3** The real AdMob App ID and the banner and interstitial unit IDs come only from CI secrets. Nothing is committed. There is no rewarded unit.
- **RP-4** The release is a signed AAB using an upload key from CI secrets. `build.gradle.kts` still signs release with the debug key.
- **RP-5** AdMob Privacy & messaging has a published GDPR message (EEA/UK/CH) **and** a US states regulations message.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`, with the PNG export *not* declared (D31)
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers as in `store/listing.md`
  - Advertising ID: yes
  - No foreground-service declaration (B13)
- **RP-7** The release week has ≤ 3 releases. Round Repeat is **not released on the same day as float-rule** (shared colourwork theme) or any other craft app. See Note 3 on portfolio concentration.
- **RP-8** The future release/upload CI job must `needs:` `release-guard` or run `python3 scripts/release_check.py round-repeat` before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews `store/privacy-policy.md` once, including the **HUMAN REVIEW REQUIRED** US-state section. The review is recorded in `studio/decisions/`.

## Checklist results
Policy checks (2026-12-03):
- The Play Policy Center index could not be fetched again (the fetch tool reported that robots.txt was unreachable).
- Checked the same day instead:
  - Play Console Help "Target API level requirements" (answer 11926878): API 36 is required for new apps and updates from 2026-08-31. The extension to 2026-11-01 has expired.
  - Play Console Help "Data safety section" (answer 10787469): "collect" means transmitting data off the device. Data processed only on the device need not be disclosed. An on-device transfer to another app counts as sharing *unless* it is "based on a specific user-initiated action, where the user reasonably expects the data to be shared". The page gives no share-sheet example.
- Carried over from 2026-12-02, with the SDK unchanged:
  - Foreground service requirements (answer 13392821): triggered by declared types.
  - AdMob "Google Play data disclosure" for the Mobile Ads SDK.

### A. Technical / platform
1. [x] targetSdk 36 (Flutter 3.50.1 default; CI `FLUTTER_VERSION: 3.50.1`). This meets the API 36 requirement *(checked 2026-12-03)*. Re-confirm on the AAB.
2. [x] `minSdk = flutter.minSdkVersion` (24). Emulator smoke tests passed on API 24 (job 144479960014) and API 34 (job 144479959981).
3. n/a: there is no release AAB until an upload key exists (RP-4). The release APK builds in CI (55.0 MB).
4. [x] `com.vedroxlabs.round_repeat`. It is new and follows the slug convention.
5. [x] `1.0.0+1`, wired to `flutter.versionCode` and `flutter.versionName`.
6. [x] No `android:debuggable`. The debug-only `INTERNET` is in `src/debug`. The lint workaround has no policy effect.
7. [x] `gates/qa.md` attempt 1 is PASS: 166 tests, app alive after 20 s on both APIs, perf budgets met.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. `MainActivity` is a bare `FlutterActivity`. `grep -rnE "google_mobile_ads|MobileAds|package:http|HttpClient|dart:io|MethodChannel|path_provider" lib/` finds nothing.
10. [x] Fully local, with no network code of our own. Ads are simply absent offline. Export works offline; the share target may need a network.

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

    This is the same set as float-rule, yarn-runway and shaping-steps. The app's own manifest declares no `uses-permission`, and share_plus adds none.
    - Source: I read job 144476487018's log myself (`gh api .../actions/jobs/144476487018/logs`). It prints `apkanalyzer manifest permissions` for `app-release.apk` verbatim.
    - The artifact zip (15756967880) is behind the blob host that the proxy blocks, as before.
12. [x] None of the prohibited permissions are present.
    - No `READ/WRITE_EXTERNAL_STORAGE`, `READ_MEDIA_*`, `MANAGE_EXTERNAL_STORAGE`, camera, location, contacts, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES` or exact alarm.
    - Export uses no MediaStore and no storage permission.
    - The manifest's `<queries>` block is only Flutter's `PROCESS_TEXT`.
13. [x] No `foregroundServiceType`: the CI components grep lists `<service` at lines 190, 263, 269, 276 and 427, none typed. The plain `FOREGROUND_SERVICE` comes from the SDK libraries. No Play FGS declaration is needed.
14. [x] `AD_ID` is present and declared (Device or other IDs; Advertising ID "yes", RP-6).
15. [x] No background work of our own.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: no notifications.

**share_plus components (coordinator question):** I verified them from the library manifest at `~/.pub-cache/hosted/pub.dev/share_plus-13.3.1/android/src/main/AndroidManifest.xml`.
- They match merged-manifest lines 146 (`<provider`) and 157 (`<receiver`) in the CI components list.
- `ShareFileProvider` (authority `${applicationId}.flutter.share_provider`):
  - `exported="false"`, `grantUriPermissions="true"`
  - its paths file `res/xml/flutter_share_file_paths.xml` exposes only `<cache-path path="share_plus/">`
  - access is granted per share, through a URI grant to the app the user picks
- `SharePlusPendingIntent` receiver: `exported="false"`. It is an explicit-intent target for the chooser's "chosen component" callback.
- The plugin's Android sources contain no `HttpURLConnection`, `java.net.URL` or OkHttp use.

Both components expose nothing to other apps beyond what the user shares. Pass.

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap(services).run()`, which runs session, UMP, `canRequestAds()`, then `initialize()` (`ads_test` "studio policy"). The app never imports `google_mobile_ads`. Ads go only through studio_core: `ContentBanner` and `AdsService.maybeShowInterstitial` (from `leftSeamView`).
20. [x] Settings uses `StudioSettingsTiles`, so the privacy-policy, Privacy options and licence tiles are all present.
21. [x] No ad in the first session at all.
    - All four `ContentBanner`s (Designs, Band stack, Fit, Library) use `hideInFirstSession: true`, with the session read lazily.
    - `leftSeamView` returns early on `isFirstSession`.
    - Designs is the first screen, and QA checked that it reserves no banner area and creates no banner (`bannersCreated == 0`).
    - There is no splash ad.
22. [x] The only interstitial is in `band_stack_screen.dart:193-199`. `leftSeamView` runs after the Seam view route pops, and only if `visit.exported` is true.
    - `visit.exported` is set only after `deps.share(...)` returns.
    - The interstitial needs: not first session, the shared 90 s pacer, and the full-screen coordinator.
    - It never runs on launch, on app exit or mid-task. Leaving the Seam view after finishing an export is a natural break.
    - There is no rewarded format.
23. [x] The interstitial follows the user's own back from the Seam view, never during editing, drawing or typing. The share sheet is a separate system activity, and no ad is requested while it is up.
24. [x] The banners use the studio_core `ContentBanner` (the yarn-runway pattern):
    - They sit at the end of the content: Designs list footer, Band stack after "Add band / Add from library", Fit, Library.
    - Each has a ≥ 32 dp gap and dividers.
    - The pinned action bars (Designs "New design", Band stack Fit/Seam) have a divider and `actionBarTopPadding`. Nothing floats over the ad.
    - Band editor, Seam view and Settings have no banner.
    - QA's sweep checks ≥ 32 dp at every 10 dp of scroll and 0 dp system inset in the slot (AC9, AC10).
25. n/a: no rewarded ads.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg` (studio_core).
28. [x] A real standalone design tool: solver, seam view, editor and a 37-motif library.
29. [x] Test IDs are the defaults: manifest App ID `ca-app-pub-3940256099942544~3347511713` and `AdUnitIds`. `release_check.py` flags the unset `ADMOB_APP_ID`, `ADMOB_BANNER_ID` and `ADMOB_INTERSTITIAL_ID` (job 144476486572).
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and the SDKs.
    - The four Mobile Ads SDK types (approximate location, app interactions, crash logs and diagnostics, Device or other IDs) are collected and shared, Required, with all three purposes, encrypted in transit.
    - There are no accounts. Not in Families, audience 16+.
    - The deletion answer "No" is consistent with the policy.
    - The local-data table matches the code:
      - `app_store.dart` keys `round_repeat.designs` and `round_repeat.unit`
      - `studio.session_count`
      - the share_plus cache
      - UMP state
    - The permission list matches B11 exactly.
    - UMP adds no type, and account identifiers map to Device or other IDs (same conclusions as for our other apps).

    **Ruling on the exported PNG (asked by growth-publisher): not collected, not shared. Accepted as drafted.**
    - *Collection:* Play defines collection as transmission off the device by the app or its SDKs. Our code and share_plus send nothing off the device. The PNG is rendered locally, written to the app's own cache, and handed to the app the user picks through an on-device URI grant.
    - *Sharing:* an on-device transfer to another app would be sharing. It falls under the exception for a "specific user-initiated action, where the user reasonably expects the data to be shared" *(answer 10787469, checked 2026-12-03)*. Every step is the user's choice:
      1. the user taps the share-icon "Export PNG" action in the Seam view;
      2. the user picks "Full round" or "One repeat per band";
      3. the user picks the destination in the Android system chooser.

      Nothing is sent without that chooser choice. The listing ("send it through your phone's share sheet") and the policy ("Exporting a chart") describe exactly this.
    - *Content:* the PNG holds only the user's own chart, and its file name is based on the design name. There is no metadata, identifier or other data.
    - Keep this ruling only while all three hold: export stays user-triggered through the system share sheet; no automatic or background upload is added; and no developer- or SDK-owned destination is added. Any of those would require "Files and docs" (or "Photos") to be declared.
32. [x] `store/privacy-policy.md`:
    - It names Google AdMob and lists the same four data groups.
    - It states no developer collection and lists the local storage.
    - Its new "Exporting a chart" section is accurate: temporary cache, share sheet, the user picks the destination, no upload, no storage permission, contents limited to the chart and the design-name-based file name.
    - It discloses Android Auto Backup and covers deletion routes.
    - Its ad description matches the code: banners on Designs, band list, Fit and Library; a full-screen ad only after leaving the Seam view following an export, ≥ 90 s; none in the first session; no rewarded ads.
    - The US-state section is marked for human review (RP-5, RP-9). The URL and contact are RP-1/RP-2.
33. [x] The Settings → "Privacy policy" tile comes from `StudioSettingsTiles`. The `example.com` default is blocked for release (RP-1, RP-8).
34. [x] Our code collects nothing. The text fields (design and band names, Fit numbers) stay local. Analytics events (for example `export` {mode}) go to `DebugAnalyticsService`, which prints only.
35. [x] Local data is non-sensitive: designs, units, the session count, the temporary PNG cache and UMP state. **Auto Backup** (`allowBackup` unset) is **accepted**, on the same reasoning as our other apps: the data is non-sensitive, goes to the user's own backup, we cannot access it, and it is disclosed in the policy. Cache is excluded from backup by Android.
36. [x] The listing's target audience is "16–17, 18+ (… not in the Families programme)". The policy (Children) and Data safety (Families row) both say 16+.
37. [x] An adult or teen technical design tool: gauge, stitch counts and seam maths.
    - Muted palette (bottle green, sage, coral), flat geometric cells.
    - No characters or mascots.
    - I viewed `store/feature-graphic.png` and `screenshots/04-seam-break.png`. The concept targets adult colourwork designers.
38. [x] IARC answers are drafted, all "none" (Everyone / PEGI 3 expected).
    - "User interaction: none" is correct. The app has no native user-to-user communication. The OS share sheet hands a file to another app, which handles any exchange.
    - Answer "No" to the native interaction/sharing question at upload, consistent with this.
39. [x] No sensitive category. Art & Design tool.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (final gate not yet run). The pre-check was PASS with 4 boundary conditions.
    - Compliance check of the boundaries: `grep -rniE "float|tracker|increase|decrease" store/{listing,privacy-policy,data-safety}.md` finds nothing.
    - The icon is a ring with three bands, not float-rule's V-stitch diamond. I viewed it in the feature graphic.
    - The solver and seam view are present. See Note 3 on portfolio concentration.
42. [x] 37 library motifs (spec quota ≥ 30), original and generated in code (`lib/data/motifs.dart`, ASSETS.md one row per motif). Nothing is scraped and there are no named-designer patterns.
43. [x] Not a webview or thin template.
44. [x] No impersonation. Competitor names appear only in internal listing notes, not in the description, title or graphics.
45. Deferred to the legal gate (not run).
46. [x] No inappropriate content.
47. [x] The description's claims map to tested features. growth-publisher's copy notes cite the tests, and I spot-checked:
    - the limits in `limits.dart`
    - 37 motifs
    - export modes and share sheet (`seam_screen.dart:75-135`)
    - the ad placements
    - "No storage permission is needed" (B12)

    There is no "only/first" claim, as pre-check note 2 requires.
48. [x] Not scheduled (RP-7, Note 3).
49. [x] No placeholder or debug text in the UI. The only placeholder is the guarded policy URL.
50. [x] Back behaviour is OK (QA). The interstitial after back from the Seam view lands on Band stack and traps nothing.

### F. Store listing metadata
51. [x] "Round Repeat: Hat & Yoke Bands" is 30/30 characters (measured), with no stuffing, emoji or caps.
52. [x] Short description 77/80. Full description 2,512/4,000 (measured).
53. [x] No other brands or people in the metadata. The ads vendor appears only in the policy and Data safety.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body.
55. [x] No testimonials.
56. [x] 8 screenshots at 1080×1920 RGB, rendered from real app screens with never-initialised ad fakes. They show no ad slots and no device frames. The listing documents that the widen-fix arrow glyph is avoided in the shots, and on devices the system font draws it, so this is not misleading.
57. [x] `store/icon-512.png` is 512×512 RGB and original (ASSETS.md).
58. [x] `store/feature-graphic.png` is 1024×500 RGB.
59. [x] App → Art & Design, with accurate tags. Email and URL are RP-1/RP-2.
60. [x] Release notes are accurate. The rating and audience match D36–D38.

## Evidence
- `git log`: d519e93 (store) on top of the QA PASS (e611cdc) for c8c4924. `git diff --stat c8c4924 HEAD -- apps/round-repeat/app packages` touches only tests and the screenshot harness.
- Files inspected:
  - `app/android/app/src/main/AndroidManifest.xml` (no `uses-permission`, `${admobAppId}`, no `allowBackup`)
  - `android/app/build.gradle.kts` (test App ID default, Flutter SDK levels, release signed with the debug key)
  - `pubspec.yaml`, `pubspec.lock`
  - `lib/main.dart`, `lib/app/app_config.dart`
  - `lib/features/ads/ad_breaks.dart`, `lib/features/common/share.dart`
  - `lib/features/seam/seam_screen.dart:70-135`, `lib/features/stack/band_stack_screen.dart:190-200, 295-320, 385-410`, `lib/features/designs/designs_screen.dart:105-130`
  - `lib/features/storage/app_store.dart` keys, `lib/strings.dart:171-181`
  - share_plus 13.3.1 library manifest and `res/xml/flutter_share_file_paths.xml`
- `gh api .../actions/runs/47168843235`: head c8c4924. Jobs as listed in Scope.
- `gh api .../actions/jobs/144476487018/logs`: the 9 permissions above, and components `<provider` 146/184/245, `<receiver` 157/282–395, `<service` 190/263/269/276/427, no `foregroundServiceType`.
- Store files read: `data-safety.md`, `privacy-policy.md`, `listing.md`.
- PNG IHDR: icon 512×512, feature graphic 1024×500, 8 screenshots at 1080×1920, all RGB. Viewed: the feature graphic and `04-seam-break.png`.
- WebFetch 2026-12-03:
  - Play Policy Center index: robots unreachable.
  - Play Console Help 11926878 (target API).
  - Play Console Help 10787469 (Data safety: collection and sharing definitions and exceptions).

## Defects (required if not PASS)
None.

## Notes
1. **PNG export ruling (D31) conditions:** if a later version adds automatic or background upload, a cloud save, a developer- or SDK-owned destination, or embeds anything beyond the chart in the image, re-open D31. In that case "Files and docs" (or "Photos") must be declared, and the policy's "Exporting a chart" section updated.
2. **share_plus:** any version bump must re-check the library manifest (components unexported, cache-only paths) and the merged permissions at the pre-upload attempt.
3. **Portfolio concentration (for the Orchestrator):** the registry now has five craft apps from one developer:
   - shaping-steps
   - yarn-runway
   - float-rule
   - hook-across
   - round-repeat

   Each has a distinct function and Play category (Lifestyle tools, a Puzzle game, an Art & Design tool). Template-farm risk is owned by the uniqueness gate, and I see no BLOCK-level overlap from the compliance side.

   Recommendations for the release schedule:
   - spread these releases over separate weeks, with ≤ 3 per week overall;
   - never release two craft apps on the same day;
   - keep round-repeat and float-rule in different weeks (shared colourwork theme).

   Before adding a sixth craft-niche concept, consult `uniqueness-auditor` at portfolio level.
4. **Cosmetic (not gate items):** the Seam view leaves empty space on tall phones, and the Fit field outline shows under the app bar when scrolled (listing notes, for flutter-builder).
5. **Before upload:** run a further compliance attempt against the signed AAB with RP-1 to RP-9 evidenced. It must include apkanalyzer permissions, target-sdk and components matching B11–B13, a passing `release_check.py`, and fresh target-API and Data-safety checks.
6. **Commit:** this gate file is uncommitted. The Orchestrator commits it.
