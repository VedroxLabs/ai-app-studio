# Pre-submission policy checklist (60 points)

Owner: **compliance-gate**. Copy the results into `apps/<slug>/gates/compliance.md`.
Mark each item `[x]` pass, `[!]` fail, or `n/a` with a reason. **Any `[!]` means BLOCK.**
Items tagged *(check current policy)* must be verified against the live Play Policy Center page,
with the date of the check recorded.

Last reviewed against Google Play policy: _YYYY-MM-DD (update monthly)_

## A. Technical / platform (1–10)
1. [ ] `targetSdkVersion` meets the current Play requirement *(check current policy)*.
2. [ ] `minSdkVersion` ≥ the starter's value. Builds and runs on the oldest supported API in CI.
3. [ ] Release is built as an Android App Bundle (`flutter build appbundle`) for submission.
4. [ ] `applicationId` is unique, follows `com.vedroxlabs.<slug>`, and is never reused from a killed app.
5. [ ] `versionCode` and `versionName` are set and increment on every upload.
6. [ ] No debug flags in release (`android:debuggable` absent, no debug banners).
7. [ ] App does not crash or ANR during the QA run (see `gates/qa.md`).
8. [ ] 64-bit native libraries are present (Flutter default).
9. [ ] No code is downloaded and executed at runtime (no dynamic code loading).
10. [ ] App works offline or degrades gracefully, with no blank screens when offline.

## B. Permissions & sensitive APIs (11–18)
11. [ ] Manifest permissions are only `INTERNET`, `ACCESS_NETWORK_STATE`, and any the ads SDK
    merges in (`AD_ID`). Run `apkanalyzer manifest permissions` or grep the merged manifest.
12. [ ] No location, SMS, call log, contacts, camera, microphone, storage-all-files,
    accessibility, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES` or exact alarm permission.
13. [ ] No foreground service types declared unless justified *(check current policy)*.
14. [ ] `com.google.android.gms.permission.AD_ID` is present, because the app uses the
    advertising ID, and declared in Data safety.
15. [ ] No background location or background activity that drains battery.
16. [ ] No use of device identifiers (IMEI, serial, MAC) for any purpose.
17. [ ] No accessibility-service APIs used for non-accessibility purposes.
18. [ ] Notification permission (Android 13+) is only requested if the spec has notifications,
    and only after a clear in-context explanation.

## C. Ads policy (19–30)
19. [ ] UMP consent form is shown **before** any ad request where required (EEA/UK/CH), and
    `MobileAds.initialize` is called only after `canRequestAds()` is true.
20. [ ] Privacy options entry point (`showPrivacyOptionsForm`) is reachable from Settings when required.
21. [ ] No ads on the first screen of the first session or on splash/loading screens.
22. [ ] Interstitials only at natural breaks, never on app launch, never on exit, never
    interrupting gameplay. Frequency capped at ≥ 90 s.
23. [ ] No interstitial that appears unexpectedly while the user is doing something (e.g. typing or tapping).
24. [ ] Banners do not overlap content or controls, and are not placed next to buttons in a way
    that invites accidental clicks.
25. [ ] Rewarded ads are opt-in, clearly labelled, and actually grant the reward.
26. [ ] No ads in notifications, widgets, lock screen, or outside the app.
27. [ ] Ad content rating max set appropriately (G or PG) via `RequestConfiguration`.
28. [ ] Ads are not the primary purpose of the app, and the app has real standalone value.
29. [ ] Test ad unit IDs are used in all non-release builds. Real IDs come only from CI secrets.
30. [ ] No incentivised clicks, and no "click the ad" text anywhere.

## D. Privacy, Data safety, children (31–40)
31. [ ] `store/data-safety.md` exists and matches actual SDK behaviour (ads SDK: device or other
    IDs, app interactions, diagnostics; purpose: advertising, analytics, fraud prevention).
32. [ ] `store/privacy-policy.md` exists. It is publicly hostable, names the ads SDK and its data
    use, gives a contact email, and covers deletion requests.
33. [ ] In-app link to the privacy policy (Settings screen).
34. [ ] No personal data collected by our own code (no accounts, no email capture, no free-text
    sent off-device).
35. [ ] Any data stored locally is non-sensitive (scores, settings).
36. [ ] Target audience declared **13+** (pilot policy). Not in the Families programme.
37. [ ] Content, art and copy do not primarily appeal to children (cartoon style alone is OK
    only if the theme is clearly adult or teen).
38. [ ] Content rating questionnaire answers drafted in `store/listing.md` (IARC).
39. [ ] No sensitive-category features: health, finance, gambling, dating, news, VPN, government
    *(check current policy if close)*.
40. [ ] Account deletion requirement: n/a while the app has no accounts. Confirm there are none.

## E. Content, spam & repetitive content (41–50)
41. [ ] App provides unique value. It is not a duplicate of another of our apps (see uniqueness gate PASS).
42. [ ] Content set meets the spec quota (e.g. ≥ 500 unique quiz items), is original or CC0, and
    has no scraped content.
43. [ ] Not a "webview wrapper" of a website we don't own, and not a template filled with thin content.
44. [ ] No impersonation of another app, brand, person or organisation.
45. [ ] No IP infringement in name, icon, art, audio or content (see legal gate PASS).
46. [ ] No inappropriate content: violence, sexual content, hate, dangerous acts.
47. [ ] Functionality matches the description, with no hidden features and no misleading claims.
48. [ ] This app is not one of > 3 releases this week, and not released the same day as a
    similar app of ours (portfolio spam risk).
49. [ ] All user-visible text is free of placeholder text (lorem ipsum, TODO) and of broken links.
50. [ ] Uses the platform back behaviour correctly and does not trap users.

## F. Store listing metadata (51–60)
51. [ ] Title ≤ 30 characters, with no keyword stuffing, emoji spam or ALL CAPS.
52. [ ] Short description ≤ 80 characters. Full description ≤ 4000.
53. [ ] No other apps', brands' or people's names in the metadata.
54. [ ] No ranking/price/promotional claims ("#1", "best", "free", "top") in the title or icon.
55. [ ] No testimonials or unattributed user quotes.
56. [ ] Screenshots show the real app. No misleading UI, and no device frames with other brands.
57. [ ] Icon is 512×512, original, and does not mimic system or other apps' icons.
58. [ ] Feature graphic is 1024×500.
59. [ ] Category and tags are accurate. Contact email and privacy policy URL are filled in.
60. [ ] Release notes are accurate. Content rating and target audience match D36–D38.
