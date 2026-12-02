---
gate: compliance
app: shaping-steps
verdict: BLOCK
reviewer: compliance-gate
date: 2026-12-02
attempt: 1
---

# Compliance gate: Shaping Steps

## Verdict
**BLOCK**: the core consent and ads architecture is sound, but three things about the app itself fail or cannot be verified. (1) On Plan result, the banner is pinned 8 dp under the primary action buttons, and on two other screens primary controls sit next to the banner. This is an accidental-click risk (C24). (2) The privacy policy and the Data safety draft misstate what happens when a user declines consent. (3) The merged release manifest (permissions and foreground services) has not been inspected (B11–B14). A fourth defect makes the account-dependent release preconditions mechanically enforceable.

## Treatment of account-dependent items (decision and reasoning)
Some items can only be satisfied once the Founder creates accounts: the public privacy-policy URL (#5), support email (#7), developer name (#1), real AdMob IDs (#2), the upload signing key and the Play Console declarations. I record these as **release preconditions (RP-1 to RP-7 below), not as defects**. Reasons:
- The agreed pipeline target is `ready-to-publish`, which explicitly excludes uploading.
- No app-team agent can fix them, so a BLOCK on them would stall every pilot app with no remediation path.

To stop growth-publisher releasing on paper alone:
- **A PASS from this gate, now or after rework, is scoped to `ready-to-publish` only.** It is not a release approval.
- **Before any upload to any track,** compliance-gate must be re-run as a new attempt against the actual signed release AAB, with RP-1 to RP-7 evidenced.
- Defect 4 adds a build-time guard so that a release build fails if the placeholders are still in place.

Anything about the app's own code, layout, copy or manifest follows "any doubt → don't ship" and is a defect.

### Release preconditions (must all be evidenced in the pre-upload compliance re-run)
- **RP-1** Public privacy-policy URL exists. The same URL is in the listing, in Play Console, and in the release build via `--dart-define=PRIVACY_POLICY_URL=...`, and it is not `example.com`. The "Draft status" box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in `store/privacy-policy.md` and `store/listing.md`.
- **RP-3** Real AdMob App ID (`ADMOB_APP_ID`) and unit IDs (`ADMOB_BANNER_ID`, `ADMOB_INTERSTITIAL_ID`) come only from CI secrets. Nothing is committed. `AdUnitIds.usesTestIds` is false in the release build.
- **RP-4** The release is a signed AAB (`flutter build appbundle --release`) using an upload key from CI secrets. `android/app/build.gradle.kts` currently signs release with the **debug** key. The keystore is never committed.
- **RP-5** A UMP GDPR message (EEA/UK/CH) and, if served there, a US-states message are created and published in AdMob Privacy & messaging. Without a published message the consent form never shows.
- **RP-6** Play Console declarations match `store/data-safety.md` and `store/listing.md`: Data safety, the Ads declaration "contains ads", target audience 13+ with no Families opt-in, IARC answers, and the Advertising ID declaration "yes, advertising/analytics".
- **RP-7** Release week has ≤ 3 releases, and the release is not on the same day as `yarn-runway` (E48).

## Checklist results
Policy checks (2026-12-02):
- The Play Policy Center index (play.google.com/about/developer-content-policy/) could not be fetched: robots.txt was unreachable for the fetch tool.
- The target API requirement was checked on the Play Console Help page "Target API level requirements" (support.google.com/googleplay/android-developer/answer/11926878) on 2026-12-02.
- The Mobile Ads SDK data disclosure (developers.google.com/admob/android/privacy/play-data-disclosure) was re-read on 2026-12-02.

### A. Technical / platform
1. [x] `targetSdk = flutter.targetSdkVersion` = **36** (`/home/user/sdk/flutter/.../FlutterExtension.kt:34`). Play requires API 36 for new apps and updates from 2026-08-31 *(checked 2026-12-02)*.
2. [x] `minSdk = flutter.minSdkVersion` = 24, the same as the starter. QA's CI emulator smoke test passed on API 24 and API 34.
3. n/a: no release AAB exists yet (no Play Console or upload key). This is a release precondition: RP-4.
4. [x] `com.vedroxlabs.shaping_steps`. The slug's hyphen is not legal in an applicationId, so the underscore is the only valid form of `com.vedroxlabs.<slug>`. It is new and not reused.
5. [x] `version: 1.0.0+1` (pubspec), wired to `flutter.versionCode`/`versionName`. It must increment per upload.
6. [x] There is no `android:debuggable` in the main manifest. `debugShowCheckedModeBanner: false`. The debug-only `INTERNET` permission is in `src/debug`. The release signing config is debug-signed: see RP-4.
7. [x] `gates/qa.md` attempt 2 is PASS. The ANR is fixed, and there were no crashes on API 24 or 34.
8. [x] Flutter default ABIs (arm64-v8a included).
9. [x] There is no dynamic code loading. `webview_flutter` comes in transitively via `google_mobile_ads`, for ad rendering only.
10. [x] All maths and storage are local. Ads are simply absent offline. A load error shows `Strings.loadError`.

### B. Permissions & sensitive APIs
11. [!] **Not verified.** The app manifest declares no permissions itself. The `google_mobile_ads` 9.2.0 plugin manifest adds `INTERNET`. play-services-ads 25.5.0, UMP 4.0.0 and their transitive libraries (for example androidx.work) merge more permissions. These may include `ACCESS_NETWORK_STATE`, `AD_ID`, `ACCESS_ADSERVICES_*`, `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED` and `FOREGROUND_SERVICE`. No merged manifest or `apkanalyzer` output exists. I could not produce one either: there is no Android SDK or Gradle cache locally, and the proxy refused both the Google Maven and CI artifact downloads. `store/data-safety.md` asserts a three-permission list that nobody has verified. → Defect 3.
12. [!] Very likely clean, because no app code or plugin requests any of these. It is not verifiable without the merged manifest. → Defect 3.
13. [!] Not verified. androidx.work, if merged, declares `SystemForegroundService`. Whether a `foregroundServiceType` or `FOREGROUND_SERVICE_*` permission ends up in the merged manifest is unknown. That decides whether a Play foreground-service declaration is needed. → Defect 3.
14. [!] `AD_ID` is expected from play-services-ads (via ads-identifier), and Data safety declares it. Its presence in the merged manifest is not verified. → Defect 3.
15. [x] No background work in our code. `FLAG_KEEP_SCREEN_ON` is window-scoped and cleared on Work-mode dispose (`MainActivity.kt`, `screen_awake.dart`).
16. [x] No IMEI, serial or MAC access in `lib/` or `MainActivity.kt`.
17. [x] No accessibility APIs.
18. n/a: the spec has no notifications, and there is no `POST_NOTIFICATIONS` request in the code.

### C. Ads policy
19. [x] `main.dart` runs `StudioBootstrap(services).run()`, which goes session → `gatherConsent()` → `canRequestAds()` → `ads.initialize()` (the only `MobileAds.instance.initialize` call, in `ads_service.dart`). The app never imports `google_mobile_ads`: grep of `lib/` shows only `BannerSlot`/`AdsService`. `BannerSlot` requests a banner only when `readiness` is true.
20. [x] `StudioSettingsTiles` shows "Privacy options" when `getPrivacyOptionsRequirementStatus() == required`. It routes through `StudioBootstrap.showPrivacyOptions`, which applies withdrawal immediately.
21. [x] Home `BannerSlot(enabled: !session.isFirstSession)` rebuilds on `readiness`. There is no splash ad.
22. [x] Interstitials are shown only after save (on leaving Plan result) and after leaving Work mode on completion. `naturalBreak` returns early in the first session. The pacer enforces 90 s and at most 6 per session. Work mode has no ads.
23. [x] Both interstitial triggers follow a navigation the user started. Neither fires during typing or row-tapping.
24. [!] **Accidental-click placement.** `plan_result_screen.dart:163-196`: the pinned bottom bar is Save plan / **Start working** (the primary CTA), then 8 dp of padding, then `BannerSlot`. The banner sits directly under the two most-tapped buttons. `new_plan_screen.dart:179-304`: when scrolled to the end, the primary **Calculate** button rests 16 dp above the bottom-bar banner. `home_screen.dart`: the extended "New plan" FAB floats at the default 16 dp margin directly above the banner. → Defect 1.
25. n/a: no rewarded ads (spec).
26. [x] No notification, widget or lock-screen surfaces.
27. [x] `RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg)` is set in `GoogleAdsService.initialize`.
28. [x] It is a real three-algorithm tool with offline value.
29. [x] Manifest App ID defaults to the Google test ID (`build.gradle.kts`, `ADMOB_APP_ID` env override). Unit IDs default to test IDs (`ad_unit_ids.dart`, `--dart-define` override). No real IDs are in the repo. Release use: RP-3 and Defect 4.
30. [x] There is no "click"/"tap the ad" copy in `strings.dart` or the listing. There are no incentives.

### D. Privacy, Data safety, children
31. [!] The data types and purposes match Google's Mobile Ads SDK disclosure (re-read 2026-12-02). UMP adds no new type (see Notes). However, the file states that EEA/UK/CH collection starts only "after UMP consent", and its permission list is unverified. → Defects 2 and 3.
32. [!] `store/privacy-policy.md` exists, names the SDK and its data use, and covers deletion. The contact email and URL are release preconditions (RP-1, RP-2). **But** the Consent section says "If you do not consent ... the App turns ads off for that session". That is inaccurate: see Defect 2.
33. [x] Settings → "Privacy policy" opens `services.privacyPolicyUrl` externally. The value is a placeholder (`https://example.com/privacy`) until RP-1, and is guarded by Defect 4.
34. [x] Our code sends nothing off-device. `DebugAnalyticsService` prints only in debug builds. No accounts and no network calls of our own.
35. [x] Local data covers plan numbers and modes, an optional plan name, progress, terminology, keep-screen-on, the session counter and UMP state. All of it is non-sensitive. Auto Backup is accepted (see Notes).
36. [x] Listing target audience is 13–15, 16–17, 18+. Not in Families.
37. [x] The theme is adult craft (knitting/crochet shaping maths). The palette is muted. The icon and screenshots are utilitarian with no characters or mascots (viewed `feature-graphic.png`, `03-plan-result.png`).
38. [x] IARC answers are drafted in `store/listing.md`.
39. [x] Not a health, finance, gambling, dating, news, VPN or government app.
40. [x] There are no accounts anywhere in `lib/` or studio_core.

### E. Content, spam & repetitive content
41. Deferred: owned by the uniqueness gate (not read, per instructions). The pre-check was PASS. Shipping still requires `gate_status.py` unanimous PASS.
42. n/a for a quota (tools app). The algorithms are original, and there is no scraped content.
43. [x] Not a webview wrapper.
44. [x] No impersonation.
45. Deferred: owned by the legal gate (not read, per instructions). ASSETS.md lists only original assets and BSD-3 dependencies.
46. [x] No inappropriate content.
47. [x] Listing claims map to tested features (QA AC1–AC8). "No ads in Work mode" is true. "Calculators work offline" is true.
48. [x] Not scheduled. Same-day separation from `yarn-runway` is planned. Enforced at release: RP-7.
49. [x] No lorem or TODO in user-visible strings. The `TODO` comments in `build.gradle.kts` are template comments, not UI. The only broken link is the placeholder policy URL (RP-1 and Defect 4).
50. [x] QA confirmed back behaviour on every screen. Work mode uses `PopScope` without blocking pop.

### F. Store listing metadata
51. [x] "Shaping Steps: Knit Calculator" is 30/30 characters. No emoji or caps stuffing.
52. [x] Short description is 79/80. Full description is about 2,074/4,000.
53. [x] No other brands or people in the metadata. (Competitor names appear only in internal research notes.)
54. [x] No "#1/best/top/free" in the title or icon. "Free and supported by ads" appears only in the description body as a disclosure.
55. [x] No testimonials.
56. [x] Screenshots are rendered from real app widgets, 1080×1920, with no device frames. The renderer caveat is noted in the listing.
57. [x] `store/icon-512.png` is 512×512, original (ASSETS.md), and not system-like.
58. [x] `store/feature-graphic.png` is 1024×500.
59. [x] Category Lifestyle and the tags are accurate. Contact email and policy URL are release preconditions (RP-1, RP-2).
60. [x] Release notes are accurate. Rating and audience match D36–D38.

## Evidence
- `apps/shaping-steps/app/android/app/src/main/AndroidManifest.xml`: no `<uses-permission>`, no `allowBackup`, AdMob App ID placeholder `${admobAppId}`. `src/debug/AndroidManifest.xml`: `INTERNET` only.
- `android/app/build.gradle.kts`: `admobAppId` from env, defaulting to test `ca-app-pub-3940256099942544~3347511713`. `targetSdk`/`minSdk` use Flutter defaults. Release `signingConfig = debug`.
- `/home/user/sdk/flutter/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt:23-34`: compileSdk 36, minSdk 24, targetSdk 36.
- `~/.pub-cache/hosted/pub.dev/google_mobile_ads-9.2.0/android/build.gradle:69-73`: `play-services-ads:25.5.0` (the next-gen SDK is off unless `USE_NEXT_GEN_SDK` is set) and `user-messaging-platform:4.0.0`. The plugin manifest declares `INTERNET`. The `url_launcher_android` and `webview_flutter_android` manifests declare no permissions.
- `grep -rn "google_mobile_ads|MobileAds|Interstitial|Rewarded|http|dart:io" lib/` returns no direct SDK use. Ads are reached only via `BannerSlot` (home:141, new_plan:304, plan_result:196) and `naturalBreak` (plan_result:64, work:83).
- `packages/studio_core/lib/src/bootstrap.dart` (consent-then-init order, `applyConsent`), `consent/consent_service.dart`, `ads/ads_service.dart` (PG rating, readiness gating), `ads/banner_slot.dart` (no margin or separator around `AdWidget`), `ads/ad_unit_ids.dart` (test defaults), `settings/studio_settings_tiles.dart`.
- I tried to fetch the merged manifest inputs for B11–B14. `curl https://dl.google.com/dl/android/maven2/.../play-services-ads-25.5.0.pom` returned **403** (proxy). The maven.google.com retry was refused by the permission system. `gh run download 46805107426 -n shaping-steps-debug-apk` was refused by the proxy (blob host not allowed). There is no Android SDK, `apkanalyzer` or Gradle cache locally.
- WebFetch on 2026-12-02:
  - The Play Policy Center index failed (robots.txt unreachable).
  - The Play Console Help target-API page says API 36 is required from 2026-08-31.
  - AdMob "Google Play data disclosure" lists IP address (general location), user product interactions, diagnostics (crash logs, launch time, hang rate, energy) and device/account identifiers (ad ID, app set ID, signed-in account identifiers), for advertising, analytics and fraud prevention, with TLS in transit. That page does not map to Play categories, and **no UMP-specific disclosure exists**. The AdMob privacy/UMP overview page has none either.
- Store graphics sizes were read from the PNG headers: icon 512×512, feature graphic 1024×500, six screenshots at 1080×1920.

## Defects (required if not PASS)
1. **Banners adjacent to primary controls (C24, accidental clicks)**. On Plan result, `BannerSlot` sits 8 dp below the pinned Save plan / Start working row (`plan_result_screen.dart:163-196`). On New plan, the Calculate button can rest 16 dp above the bottom banner. On Home, the extended FAB floats 16 dp above the banner. `BannerSlot` adds no separation.
   → (a) On **Plan result**, remove `BannerSlot` from the pinned `bottomNavigationBar`. Keep that bar ad-free (buttons only), and place the banner inside the scrolling content after the Stitch check card, with ≥ 24 dp above and below and a `Divider` above it.
   → (b) On **New plan**, add bottom padding to the `SingleChildScrollView` so that, when scrolled to the end, the Calculate button's bottom edge is ≥ 32 dp from the banner's top edge, and put a `Divider` at the top of the banner area.
   → (c) On **Home**, lift the FAB so its bottom edge is ≥ 32 dp above the banner. For example, wrap it in `Padding(bottom: 16)` in addition to the Scaffold's 16 dp margin, and put a `Divider` at the top of the banner area.
   → Add a widget test per screen asserting the vertical gap between the nearest tappable control and the banner slot is ≥ 24/32 dp as specified.
   → owner: flutter-builder. Optional: platform-core adds a `separated: true` option to `BannerSlot` that renders the divider and padding, so every app gets it.
2. **Consent-decline behaviour misstated (D31/D32)**. `store/privacy-policy.md` ("Consent" section) says "If you do not consent, or you withdraw consent, the App turns ads off for that session". `store/data-safety.md` says EEA/UK/CH collection starts only "after UMP consent". In UMP, a user who declines in the GDPR form still ends with consent status `OBTAINED`, and `canRequestAds()` returns true. Google can then serve limited or non-personalised ads, and the SDK still collects data for those (for example IP-derived location, diagnostics and fraud prevention). Our code turns ads off only when `canRequestAds()` is false. The statements over-promise.
   → Rewrite the policy's Consent section along these lines: "Where the law requires it, the App asks for your privacy choices, using Google's User Messaging Platform, before any ad is requested. If you decline personalised advertising, Google may still show non-personalised or limited ads, which use less data, as described at https://policies.google.com/technologies/partner-sites. You can change your choices at any time in Settings → Privacy options. Changes apply immediately."
   → In `data-safety.md`, change "only start after UMP consent" to "only start after the UMP consent flow has completed; declining personalised ads can still result in limited ads, so collection remains 'Required'".
   → owner: growth-publisher.
3. **Merged release manifest not inspected (B11–B14, D31)**. Permissions and foreground-service entries merged from play-services-ads 25.5.0, UMP 4.0.0 and transitive androidx libraries are unknown. `data-safety.md` asserts `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID` without evidence.
   → In CI (app-ci workflow, free minutes), build the release variant with test IDs: `flutter build apk --release` and `flutter build appbundle --release`. Publish the text output of `apkanalyzer manifest permissions` and `apkanalyzer manifest print` (or the file `build/app/intermediates/merged_manifest/release/**/AndroidManifest.xml`) as a job log or a small text artifact.
   → Record the full permission list and any `<service>` with `foregroundServiceType` in `gates/qa.md` Evidence or a handoff.
   → Permissions outside {INTERNET, ACCESS_NETWORK_STATE, AD_ID, ACCESS_ADSERVICES_AD_ID / ATTRIBUTION / TOPICS, and androidx.work's WAKE_LOCK / RECEIVE_BOOT_COMPLETED / FOREGROUND_SERVICE} come back to compliance-gate.
   → Any `FOREGROUND_SERVICE_<TYPE>` permission or typed FGS must either be removed via `tools:node="remove"` in the app manifest, if unused by the ads SDK, or justified. Send that back here.
   → growth-publisher then updates the permission list in `data-safety.md` to the verified list.
   → owner: qa (CI evidence), flutter-builder (any manifest removals), growth-publisher (text).
4. **Release placeholders not mechanically guarded (supports RP-1 and RP-3)**. A plain `flutter build appbundle --release` today silently ships the `https://example.com/privacy` link and Google test ad IDs, and is debug-signed.
   → Add a release-build guard that fails the build when `PRIVACY_POLICY_URL` is unset or contains `example.com`, or when the App ID or unit IDs are the Google test IDs. For example:
     - in `android/app/build.gradle.kts`, a `gradle.taskGraph.whenReady` check on release tasks for `ADMOB_APP_ID`, plus the release signing config reading from env;
     - and a CI step that greps the `--dart-define` inputs before `flutter build appbundle`.
   → The guard must not affect debug/profile builds or tests.
   → owner: platform-core (guard in `starter/` and the shared CI step), then flutter-builder (adopt it in `apps/shaping-steps/app`).

## Notes
- **Android Auto Backup (allowBackup unset): accepted, no change required.**
  - The backed-up data is non-sensitive: stitch and row numbers, mode, an optional plan name, progress, two settings, the session counter and the UMP consent state.
  - It goes only to the user's own Google backup, which the user controls in Android settings, is end-to-end encrypted on Android 9+ with a screen lock, and is never accessible to us.
  - Our code does not transmit it, so it is not "collected by the developer" for Data safety, and `privacy-policy.md` already discloses it plainly.
  - Restoring the session counter or the UMP state on a new device does not weaken any ad rule. UMP re-validates consent on every `requestConsentInfoUpdate`, and a restored user is not a first-time user.
  - Revisit if any sensitive or free-text-heavy data is ever stored.
- **UMP data types: no additional Data safety type.**
  - Google publishes no separate Play data disclosure for UMP (checked 2026-12-02). The AdMob privacy and UMP pages describe only consent behaviour.
  - Whatever UMP transmits to decide geography and record the choice maps onto categories already declared as Collected and Shared: IP-derived approximate location, device or other IDs, and app interactions. "Fraud prevention, security and compliance" is already a declared purpose for every type.
  - The declared set is therefore a superset of any plausible UMP collection. The answers must be re-checked if Google publishes a UMP-specific disclosure, or when the UMP or Ads SDK versions change.
- **Account identifiers mapping:** keep "if applicable, identifiers related to signed-in accounts" under Device or other IDs, as Google's own earlier disclosure table did. Re-check if Google adds an explicit Play-category mapping.
- **Data deletion answer "No"** is consistent with the policy (we hold nothing). Keep it unless the support email is made a formal deletion channel. If it is, switch the answer to "Yes" in both files together.
- **studio_core working tree:** QA noted uncommitted platform-core edits (BannerSlot `hideInFirstSession`). This gate reviewed the files on disk. The consent and ads ordering is unchanged in them. If the Defect 1 fix uses a new `BannerSlot` option, QA must re-run.
- **Portfolio:** shaping-steps is our second or third knitting-niche app (yarn-runway, float-rule). Template-farm risk is owned by the uniqueness gate (not read here). The Orchestrator must keep the release-day separation (RP-7).
- **Re-submission:** after Defects 1–4, run compliance attempt 2. Before any upload, run a further attempt against the signed release AAB with RP-1 to RP-7 evidenced.
