---
gate: compliance
app: mix-ledger
verdict: PASS
reviewer: compliance-gate
date: 2026-12-05
attempt: 1
---

# Compliance gate: Mix Ledger

## Verdict
**PASS (scoped to `ready-to-publish` only)**. All 60 items pass or are n/a with a reason. I checked them against the app and store package at c4c4eaa (QA attempt 1 PASS at d6bfafc, recorded in 2b91cbe).
- The code, the merged release manifest, Data safety, the privacy policy and the listing agree with each other.
- **Reminders are off in v1** (Orchestrator decision, `studio/decisions/log.md` 2026-12-05):
  - `AppConfig.dumpRemindersEnabled = false`;
  - `main.dart` passes no `ReminderScheduler`;
  - there is no notification plugin in `pubspec.lock`;
  - no `POST_NOTIFICATIONS` or `RECEIVE_BOOT_COMPLETED` permission exists.

  The listing, the policy and Data safety all say this.

This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced (same scope as hook-across).

## Scope and code state
- **Reviewed commit.** I reviewed c4c4eaa (store package), which sits on ec96485 (the studio_base split) and 2b91cbe (QA PASS). HEAD has since moved to 84808e4 through other apps' commits and `gates/uniqueness.md`. `git diff --stat c4c4eaa HEAD -- apps/mix-ledger packages starter` shows only `gates/uniqueness.md`. `gates/legal.md` is untracked (in progress).
- **Platform change after QA.** ec96485 moved analytics, session, licences and the settings tiles from studio_core into the new `packages/studio_base`. studio_core re-exports studio_base.
  - The only change in the mix-ledger lockfile is the transitive `studio_base` path entry. It adds no new plugin: its dependencies are `shared_preferences` and `url_launcher`, both already present.
  - `StudioBootstrap.run()` still runs session, then consent, then `canRequestAds()`, then `initialize()`.
  - `StudioSettingsTiles` now delegates to `StudioBaseSettingsTiles` and gets the same three tiles, with Privacy options still wired to UMP.
- **Re-verified at c4c4eaa.** CI run 47557027557 at c4c4eaa was cancelled, so I re-ran the checks myself. In a scratch worktree at c4c4eaa with Flutter 3.50.1, `flutter analyze` reported no issues and `flutter test` reported **112 passed** (including `ad_policy_test` and `banner_bootstrap_test`). PR run 47556133386 (`build (mix-ledger)`: success) is at 2b91cbe, before the split.
- **Lockfile (direct and via studio_core):** `google_mobile_ads` 9.2.0, `path_provider` 2.1.6, `shared_preferences` 2.5.6, `url_launcher` 6.3.3. No notification, share, HTTP or analytics plugin.
- **Release manifest evidence.** app-ci run 47532258343 at d6bfafc, job release-manifest 145711895492. I read the log myself. The manifest-relevant inputs (AndroidManifest, gradle, plugins) are unchanged since then.
- **release-guard** 145711895479 fails as designed. It flags `PRIVACY_POLICY_URL`, `ADMOB_APP_ID`, `ADMOB_BANNER_ID` and `ADMOB_INTERSTITIAL_ID` as unset, and the release as signed with the debug key.

## Release preconditions (all must be evidenced in the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release `--dart-define=PRIVACY_POLICY_URL` (today it falls back to `https://example.com/privacy`). The draft box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in the policy and the listing.
- **RP-3** The real AdMob App ID and the banner and interstitial unit IDs come only from CI secrets. There is no rewarded unit.
- **RP-4** The release is a signed AAB using an upload key from CI secrets.
- **RP-5** AdMob Privacy & messaging has a published GDPR message and a US states regulations message.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers as in `listing.md`
  - Advertising ID: yes
  - No foreground-service declaration
- **RP-7** The release week has ≤ 3 releases, and the release is not on the same day as pinhole-bench or meterless (film niche) or any other release of ours.
- **RP-8** The release/upload job `needs:` `release-guard` or runs `python3 scripts/release_check.py mix-ledger` before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews the policy once, including the **HUMAN REVIEW REQUIRED** US-state section. The review is recorded in `studio/decisions/`.

## Checklist results
**Policy check 2026-12-05 (WebFetch):** Play Console Help 11926878 says new apps and updates must target API 36 from 2026-08-31. Carried over from the 2026-12-03 checks (hook-across):
- Help 10787469: "collected" means sent off the device; processing only on the device is not disclosed.
- FGS declarations apply only to typed services.
- AdMob's Play data disclosure for the Mobile Ads SDK.

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` = 36 (Flutter 3.50.1 `FlutterExtension.kt`, CI `FLUTTER_VERSION: 3.50.1`), which meets the requirement *(checked 2026-12-05)*. Re-confirm on the AAB.
2. [x] minSdk = `flutter.minSdkVersion` (24). Smoke tests passed on API 24 and API 34.
3. n/a: there is no AAB until an upload key exists (RP-4).
4. [x] `com.vedroxlabs.mix_ledger`. It is new.
5. [x] `1.0.0+1`, wired to Flutter's version values.
6. [x] No `android:debuggable`. The debug `INTERNET` is in `src/debug` only. `debugShowCheckedModeBanner: false` (QA).
7. [x] `gates/qa.md` attempt 1 is PASS. The app is still alive after 20 s on both APIs.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. `MainActivity` is a bare `FlutterActivity`. `grep` of `lib/` for `google_mobile_ads|MobileAds|package:http|HttpClient|MethodChannel|Clipboard` finds nothing. `dart:io` is used only for `ledger.json`.
10. [x] Fully offline (local JSON and the bundled `formats.json`). Ad slots stay empty offline.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has 9 permissions:
    - `AD_ID`
    - `INTERNET`
    - `FOREGROUND_SERVICE`
    - `com.vedroxlabs.mix_ledger.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
    - `ACCESS_NETWORK_STATE`
    - `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`
    - `ACCESS_ADSERVICES_ATTRIBUTION`
    - `ACCESS_ADSERVICES_TOPICS`

    All are merged from the SDKs, the same set as our other ad-supported apps. The source manifest has no `uses-permission`.
12. [x] None of the prohibited permissions are present. `getApplicationSupportDirectory` is app-private. The only `<queries>` entry is Flutter's `PROCESS_TEXT`.
13. [x] No `foregroundServiceType`. The components grep lists `<service` at 169, 242, 248, 255 and 406, none typed.
14. [x] `AD_ID` is present and declared under Device or other IDs.
15. [x] No background work. The clip stopwatch is an in-app ticker that is cancelled on leaving the screen (QA).
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: notifications are off in v1. The reminder code is unreachable (no scheduler, the switch is hidden). **Turning reminders on needs a new compliance check** of `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, the in-context ask, and the policy and Data safety updates (decision log line 29 allows it in principle; this gate confirms nothing for v1.1).

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap(services).run()`. The app reaches ads only through `ContentBanner` and `AdsService.maybeShowInterstitial` (`AdBreaks.leftDetail`).
20. [x] Settings → `StudioSettingsTiles` (privacy policy, Privacy options when UMP requires it, licences), plus Credits.
21. [x] Both banners use `hideInFirstSession: true`, and `leftDetail` returns early on `isFirstSession`. QA: no ad of any kind in the first session.
22. [x] The single interstitial runs after the Detail route pops, only if a run or clip test was saved in that visit, and it must pass the 90 s pacer. It never runs on launch or exit, and never on leaving Clip test or the stopwatch.
23. [x] It follows the user's own back navigation from Detail. There is no ad mid-input.
24. [x] The banners are end-of-content `ContentBanner`s on Batches and Calculator only. The QA sweeps (Roboto, 320 × 568 and 320 × 640, nav bar 0 and 48 dp) show a ≥ 32 dp gap with a divider, and the pinned "Mix a batch" button uses `actionBarTopPadding`.
25. n/a: no rewarded ads.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg` (studio_core).
28. [x] A real standalone ledger tool.
29. [x] Test App ID default in gradle, `AdUnitIds` defaults. release-guard flags the unset real IDs.
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and the SDKs.
    - The four Mobile Ads SDK groups are collected and shared, Required, with all purposes, encrypted in transit.
    - No accounts. Not in Families.
    - The deletion answer "No" is consistent with the policy.
    - Ledger text (labels and notes) is correctly **not** declared: it stays on the device and no code passes it to an SDK.
    - The local-data table matches the code: `ledger.json` and `.bad` (`ledger_store.dart`); `mix_ledger.formats`, `mix_ledger.clip_multiplier` and `mix_ledger.notifications_asked` (`app_settings.dart`); `studio.session_count` (studio_base); the UMP state.
    - UMP adds no data type, and account identifiers map to Device or other IDs (as for our other apps).
32. [x] `store/privacy-policy.md`:
    - It names AdMob and the same four data groups.
    - Its ad placements match the code: banners at the end of Batches and on Calculator; the full-screen ad on leaving Detail after a save, 90 s; none in the first session; no rewarded ads.
    - It says there is no notification permission in v1.
    - It discloses Android backup and gives deletion routes.
    - Children: 16+.
    - The US-state section is marked for human review (RP-5, RP-9). The URL and contact are RP-1/RP-2.
33. [x] The privacy policy tile is present. The `example.com` default is release-guarded (RP-1, RP-8).
34. [x] Our code collects nothing. The analytics are the debug stub.
35. [x] Local data is non-sensitive (darkroom records, settings, session count). Auto Backup (`allowBackup` unset) is accepted and disclosed, as for our other apps.
36. [x] The listing says 16–17 and 18+, not in Families. The policy and Data safety both say 16+.
37. [x] An adult hobby tool for photo chemistry: steel, teal and amber; no characters or mascots. I viewed the feature graphic and `02-detail-next-run.png`.
38. [x] IARC answers are drafted, all none, with "Controlled substances: none" (photo chemistry only). Everyone / PEGI 3 is expected.
39. [x] No sensitive category (Photography tool). The app gives no chemical safety, health or disposal advice beyond the static line "follow your chemistry's own instructions and local disposal rules", so the Dangerous Products and Health policies are not engaged.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. [x] `gates/uniqueness.md` is PASS (84/100, 84808e4).
42. [x] Content set per spec: 5 default formats in `formats.json` plus the rule engine. It is original, with no presets or brand data.
43. [x] Not a webview or thin template.
44. [x] No impersonation. "Chem Log" is deliberately not used.
45. Deferred to the legal gate (in progress, not PASS yet). That gate must clear the "Ledger" trademark note (listing open item 1). Gate status will reflect it.
46. [x] No inappropriate content.
47. [x] The description's claims map to tested behaviour (listing copy notes, QA AC1–AC12). Reminders are not mentioned.
48. [x] Not scheduled (RP-7).
49. [x] No placeholder or TODO text in `lib/` or the assets, apart from the guarded policy URL.
50. [x] Back behaviour uses default pops everywhere (QA).

### F. Store listing metadata
51. [x] "Mix Ledger: Darkroom Bath Log" is 29/30 characters (measured).
52. [x] Short description 79/80. Full description 2,717/4,000 (measured).
53. [x] No brands or people in the metadata.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body.
55. [x] No testimonials.
56. [x] 8 screenshots at 1080×1920 RGB of real app screens, with no ad slots and no device frames.
57. [x] `icon-512.png` is 512×512 RGB.
58. [x] `feature-graphic.png` is 1024×500 RGB.
59. [x] App → Photography, with accurate tags. Email and URL are RP-1/RP-2.
60. [x] Release notes (376/500) are accurate. The rating and audience match D36–D38.

## Evidence
- `git log` / `git diff --stat d6bfafc c4c4eaa -- apps/mix-ledger/app packages` and `c4c4eaa HEAD`, as described in Scope.
- Files read:
  - `AndroidManifest.xml` (main, debug)
  - `build.gradle.kts`
  - `MainActivity.kt`
  - `pubspec.yaml`, `pubspec.lock`
  - `lib/main.dart`, `app_config.dart`
  - `ad_breaks.dart`, `batches_screen.dart:37-75`, `calculator_screen.dart:120-135`
  - `settings_screen.dart`, `ledger_store.dart`, `app_settings.dart`, `reminders.dart`, `strings.dart`
  - studio_core `bootstrap.dart` and `studio_settings_tiles.dart`, studio_base `studio_base_settings_tiles.dart` and `pubspec.yaml`
  - `store/*.md`, `gates/qa.md`, `spec.md`
- Local run at c4c4eaa: `flutter analyze` clean; `flutter test` reported "+112: All tests passed!" The scratch worktree was removed afterwards.
- `gh api` job logs 145711895492 (permissions, components) and 145711895479 (release-guard reasons). Run 47557027557 at c4c4eaa was cancelled.
- PNG IHDR: icon 512×512, feature graphic 1024×500, 8 × 1080×1920, all colour type 2 (RGB).
- WebFetch 2026-12-05: Play Console Help 11926878 (API 36 from 2026-08-31).

## Defects (required if not PASS)
None.

## Notes
1. **Reminders v1.1:** enabling them re-opens B11, B18, D31 and D32 and the listing (open item 6). It needs a fresh compliance check before build is merged, not only at the next gate.
2. **CI at the current tree:** no completed app-ci run covers mix-ledger after ec96485. My local run stands in for it. The pre-upload attempt must cite a green CI run, including release-manifest, at the upload commit.
3. **Portfolio:** mix-ledger is the first of three film-photography apps (pinhole-bench, meterless). Release spacing is in RP-7. Uniqueness owns template-farm risk and has passed this app.
4. This gate file is uncommitted. The Orchestrator commits it.
