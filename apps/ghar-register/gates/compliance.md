---
gate: compliance
app: ghar-register
verdict: PASS
reviewer: compliance-gate
date: 2026-12-11
attempt: 1
---

# Compliance gate: Ghar Register

## Verdict
**PASS**: the app meets all 60 items. G is applied to every ad request, the app is 18+, the first session has no ad, the rewarded ad sits behind an offer sheet with Not now, Cancel and a 10 s timeout, there is no interstitial, and Data safety and the policy match the 11-permission release manifest. Open items are Founder or release items only.

## Scope
- Reviewed HEAD c092ce2 (app commit 749c666, store package the store folder at HEAD, shared-package commit 330f3af).
- CI: app-ci run 48870878060. `release-manifest` and `build` pass. `release-guard` fails only on the Phase 0 placeholders (policy URL, test AdMob IDs, debug signing). Those are Founder or release items, not defects.
- Policy sources, checked 2026-12-11: Play Console Help 11926878 (target API 36 required from 2026-08-31, WebFetch of a stored copy dated 2026-12-10). The Policy Center root was not fetchable in earlier gates (robots), so the Help pages cited in `gates/compliance-prebuild.md` still stand. Last reviewed against Google Play policy: 2026-12-11.
- QA delta attempts are running in parallel and were ignored. QA is PASS in `gates/qa.md`.

## G rating check (packages/studio_core, commit 330f3af)
`GoogleAdsService.initialize()` runs `MobileAds.instance.initialize()`, then `updateRequestConfiguration(RequestConfiguration(maxAdContentRating: 'G'))`, and only then sets readiness true and preloads. Every banner, interstitial and rewarded request is gated on `_ready`, so none can go out before G is set. The app config passes `AdContentRating.g` through `StudioServices.production`. Default for other apps stays PG (`ad_content_rating_test.dart`). No child-directed tag is set, which is correct for an 18+ audience.

## Checklist results

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` (36 on Flutter 3.50.1, as in boiler-shift). Play requires 36 from 2026-08-31. The CI log does not print the numeric value, so re-confirm 36 on the signed AAB.
2. [x] minSdk = `flutter.minSdkVersion`, as in the starter. Emulator smoke on API 24 passes (QA).
3. [x] Release is built as an AAB by release CI. Not built here (no signing). Re-check on the signed AAB.
4. [x] applicationId `com.vedroxlabs.ghar_register`: new, not reused.
5. [x] `version: 1.0.0+1`. First upload.
6. [x] No `android:debuggable` in the main manifest, no debug banner. Release is still signed with the debug key (release-guard). Release item.
7. [x] No crash or ANR in the QA run (`gates/qa.md` PASS).
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading.
10. [x] Works offline. No network code of our own.

### B. Permissions
11. [x] Release APK permissions (run 48870878060, `release-manifest (ghar-register)`): 11. They are the 9 AdMob and AndroidX merged ones, plus `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`. Exception recorded in `studio/decisions/log.md:29` (matrix row 13, GR-1). `VIBRATE` is removed in the manifest.
12. [x] No location, SMS, call log, contacts, camera, microphone, storage, accessibility, `QUERY_ALL_PACKAGES`, install-packages or exact-alarm permission.
13. [x] No foreground-service type declared. `FOREGROUND_SERVICE` is merged from Google SDKs, as in every ad app. The app has no service of its own.
14. [x] `AD_ID` is present and declared in Data safety.
15. [x] No background location. The reminder is a daily inexact alarm.
16. [x] Our code uses no device identifiers.
17. [x] No accessibility APIs.
18. [x] `POST_NOTIFICATIONS` is asked only when the user turns on the reminder, after a Hindi and English explanation dialog (`settings_screen.dart:42-62`). Off by default.

### C. Ads
19. [x] `main.dart` calls `StudioBootstrap(services).run()`: session, `gatherConsent()`, then `ads.initialize()` only if `canRequestAds()` (`bootstrap.dart`). `lib/` never imports `google_mobile_ads`; it uses `AdsService` only.
20. [x] `StudioSettingsTiles` gives the Privacy options tile when UMP requires it. `showPrivacyOptions` re-applies consent at once, and `ads.disable()` stops ads on withdrawal.
21. [x] No ad of any kind in the first session. `AnchoredBanner` returns nothing when `isFirstSession`, and the rewarded path is skipped (`_adFree`).
22. [x] No interstitial: `AppConfig.interstitials = false`, and no `maybeShowInterstitial` call in `lib/` (grep). QA `ads_test` scans for it.
23. [x] No unexpected ad. The only full-screen ad is the opt-in rewarded one.
24. [x] The banner sits below the list on Aaj and Vendors only, in `ContentBanner` with 32 dp gaps (GR-4). None on the Hisaab check, the card, Away or Settings.
25. [x] Rewarded is opt-in. Settings, Year PDF, offer sheet (`rewarded_offer.dart`) saying what you get, with "Watch ad" and "Not now". Back or a scrim tap makes no ad request. While loading, a "Loading ad" overlay has Cancel (`cancelRewarded()`), and the load times out after 10 s (`rewarded_attempt.dart:57`). On failure a dialog offers Cancel, Make without ad or Retry. The reward is always granted (the PDF is made).
26. [x] No ads in notifications, widgets or lock screen. Notification text is generic.
27. [x] Max ad content rating G, applied in code (see "G rating check").
28. [x] Real standalone value: household register and bill check.
29. [x] Test IDs by default (`ad_unit_ids.dart`, `${admobAppId}`). Real IDs only from CI environment variables.
30. [x] No incentivised clicks, no "click the ad" text.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the SDK behaviour and the 11-permission manifest verified above: device IDs, approximate location, app interactions, crash logs and diagnostics, collected and shared with Google. The register and cards are local. Cards and the PDF leave only through a user-started share (user-initiated exemption, GR ruling).
32. [x] `privacy-policy.md` and `privacy-policy.hi.md` exist. They name AdMob and its data, cover deletion, backup and the G rating. The public URL, developer name and email are Founder placeholders.
33. [x] In-app Privacy policy tile in Settings. It opens `AppConfig.privacyPolicyUrl`, still the example.com placeholder (release item).
34. [x] No accounts, no email, no off-device free text.
35. [x] Local data is a household register. Vendor labels may be people's names and stay on the phone (GR-3). Auto Backup is disclosed (GR-8).
36. [x] Target audience 18+ (adult heads of household). Not in Families. No child-directed flag.
37. [x] Art and copy are adult household items (milk can, ruled register page). No characters, mascots or child themes. A Hindi-speaking seniors and families audience is not child-directed.
38. [x] IARC answers are in `store/listing.md`: Everyone or the equivalent.
39. [x] Not a finance app: no payment, UPI, lending or wallet. House and Home. Financial features: none (GR-2).
40. [x] No accounts, so account deletion is n/a. Confirmed.

### E. Content, spam, repetitive content
41. [x] Uniqueness gate PASS (`gates/uniqueness.md`). Listing text cosine against story-chair is 0.253, under the 0.30 own-portfolio limit.
42. [x] 12 original presets in `presets.json`. No scraped content.
43. [x] Not a webview wrapper, not a thin template.
44. [x] No impersonation.
45. [x] No third-party names, art or audio in the app or listing. The legal gate is separate (BLOCK on Founder items only, attempt 3). It still has to PASS for shipping.
46. [x] Nothing inappropriate.
47. [x] The listing matches the code: first session ad-free, banner on Aaj and Vendors, one opt-in rewarded ad, no interstitial.
48. [x] Not scheduled. The listing keeps it off story-chair's release day.
49. [x] No placeholder text in the app. Store placeholders are Founder items (email, URL).
50. [x] Back behaviour correct (QA).

### F. Store listing metadata
51. [x] Titles 29 and 30 characters, no stuffing.
52. [x] Short descriptions 74 and 69 characters. Full 2,212 and 2,466.
53. [x] No third-party names.
54. [x] No ranking, price or "free" in the title.
55. [x] No testimonials.
56. [x] Real app screenshots, hi and en sets.
57. [x] Icon 512x512, original.
58. [x] Feature graphic 1024x500.
59. [x] House and Home. Email and privacy URL are Founder placeholders.
60. [x] Release notes accurate. Audience 18+ agrees with D36 to D38.

## Hindi settings tiles
`settings_screen.dart:463` passes `StudioSettingsLabels.forLanguageCode(languageCode)`. Hindi gives गोपनीयता नीति, गोपनीयता विकल्प (with a Hindi subtitle) and ओपन-सोर्स लाइसेंस (`studio_settings_labels.dart`). The app has `flutter_localizations`, so the licence page is Hindi too.

## Evidence
- `gh run view 48870878060` and the `release-manifest` job log: 11 permissions, no `foregroundServiceType` line.
- `packages/studio_core/lib/src/ads/ads_service.dart:85-125,140-155`, `bootstrap.dart:19-62`, `test/ad_content_rating_test.dart`.
- `apps/ghar-register/app/lib/{main.dart,app/app_config.dart,features/ads/*,features/settings/settings_screen.dart}`, `AndroidManifest.xml`.
- grep of `lib/` for `google_mobile_ads`, `maybeShowInterstitial`, `showRewarded`: only the Settings rewarded flow.
- `store/{data-safety,listing,privacy-policy,privacy-policy.hi}.md`.

## Defects
None blocking.

## Notes (non-blocking)
1. **Stale text in `store/listing.md` (IARC paragraph):** it says "studio_core is still PG, platform-core request 03 pending". That is no longer true after 330f3af. Owner: growth-publisher, before `ready-to-publish`.
2. **`store/data-safety.md`** cites older CI runs (47640355943). The permission set is identical in run 48870878060. Refresh the citation at listing time.
3. **US-state privacy section (Founder or counsel item):** the English section and its Hindi translation are unapproved by a human. The English text is word for word the float-rule section approved 2026-12-02. It stays accurate only if AdMob publishes a US states regulations message. Status: **open, Founder item**. It does not block this gate. It blocks `ready-to-publish`.
4. **Release items still open (Founder):** public privacy URL (Hindi and English), developer name and support email, real AdMob IDs and the US-states message, upload-key signing, and a signed-AAB re-check of the 11 permissions and targetSdk 36. Fluent Hindi review of listing, policy and in-app strings.
5. Data safety "deletion request" answer is "No" and the policy gives the support email. Keep both in step once the email exists.
