---
gate: compliance
app: story-chair
verdict: PASS
reviewer: compliance-gate
date: 2026-12-11
attempt: 1
---

# Compliance gate: Roz Ek Sawal

## Verdict
**PASS**: the app meets all 60 items, with the recorded microphone exception. Recording is foreground only, behind an in-app rationale screen. Nothing leaves the phone without a user Send tap. G is applied to every ad request, the app is 18+, the only ad is one banner outside the first session, and Data safety and the policy match the 12-permission release manifest. Open items are Founder or release items only.

## Scope
- Reviewed HEAD c092ce2 (app commit c092ce2, store package 280473c and ea04ff0, shared-package commit 330f3af).
- CI: app-ci run 48870881933. `release-manifest` and `build` pass. `release-guard` fails only on the Phase 0 placeholders (policy URL, test AdMob IDs, debug signing). Those are Founder or release items, not defects.
- Policy sources, checked 2026-12-11: Play Console Help 11926878 (target API 36 required from 2026-08-31, WebFetch of a stored copy dated 2026-12-10). The Policy Center root was not fetchable in earlier gates (robots), so the Help pages cited in `gates/compliance-prebuild.md` still stand. Last reviewed against Google Play policy: 2026-12-11.
- QA delta attempts are running in parallel and were ignored. QA is PASS in `gates/qa.md`.

## G rating check (packages/studio_core, commit 330f3af)
`GoogleAdsService.initialize()` runs `MobileAds.instance.initialize()`, then `updateRequestConfiguration(RequestConfiguration(maxAdContentRating: 'G'))`, and only then sets readiness true and preloads. Every banner, interstitial and rewarded request is gated on `_ready`, so none can go out before G is set. The app config passes `AdContentRating.g` through `StudioServices.production`. Default for other apps stays PG (`ad_content_rating_test.dart`). No child-directed tag is set, which is correct for an 18+ audience.

## Checklist results

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` (36 on Flutter 3.50.1, as in boiler-shift). Play requires 36 from 2026-08-31. The CI log does not print the numeric value, so re-confirm 36 on the signed AAB.
2. [x] minSdk = `flutter.minSdkVersion`, as in the starter. Emulator smoke on API 24 passes (QA).
3. [x] Release is built as an AAB by release CI. Not built here (no signing). Re-check on the signed AAB.
4. [x] applicationId `com.vedroxlabs.roz_ek_sawal`: new, not reused.
5. [x] `version: 1.0.0+1`. First upload.
6. [x] No `android:debuggable` in the main manifest, no debug banner. Release is still signed with the debug key (release-guard). Release item.
7. [x] No crash or ANR in the QA run (`gates/qa.md` PASS).
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading.
10. [x] Works offline. No network code of our own.

### B. Permissions (exception: `RECORD_AUDIO`)
11. [x] Release APK permissions (run 48870881933, `release-manifest (story-chair)`): 12. They are the 9 AdMob and AndroidX merged ones, plus `RECORD_AUDIO`, `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`. Exception recorded in `studio/decisions/log.md:28` (matrix row 13, SC-0 to SC-14). Nothing else.
12. [x] No location, SMS, call log, contacts, camera, storage, accessibility, `QUERY_ALL_PACKAGES`, install-packages or exact-alarm permission. The microphone is the one allowed exception (SC-0). Checks:
    - The manifest has no service and no `FOREGROUND_SERVICE_MICROPHONE`.
    - Recording stops on Stop, Back, the 15-minute cap, audio-focus loss (calls) and any lifecycle change away from `resumed` (`recording_screen.dart:17-23,75-103`). It never records in the background.
    - The screen stays awake through a window flag (`wakelock_plus`), with no `WAKE_LOCK` use of our own.
13. [x] No foreground-service type. `FOREGROUND_SERVICE` is merged from Google SDKs, as in every ad app.
14. [x] `AD_ID` present and declared.
15. [x] No background activity. The reminder is a daily inexact `AlarmManager` repeat.
16. [x] No device identifiers in our code.
17. [x] No accessibility APIs.
18. [x] `POST_NOTIFICATIONS` is asked only after the user picks a reminder time and confirms the explanation (`reminder_flow.dart:23-39`). Off by default.

### Microphone and recording review (the extra items you asked for)
- **Rationale first:** the first Speak tap opens `MicExplainScreen` (full screen, no timer, no ad). It says the microphone is used only while recording and that nothing is sent unless you tap Send. The user chooses Continue or Not now, and Back counts as Not now (`speak_flow.dart`). Only then does the system dialog appear. It is bilingual (`strings.dart:134-137`). This meets SC-2 and the User Data prominent-disclosure bar.
- **Denied path:** one calm screen with Open settings, no re-prompt loop, and the rest of the app stays usable (SC-4).
- **No upload without a user Send:** grep of `lib/` for `http`, `Uri.`, `HttpClient`, `Socket`, `upload` and `launchUrl` finds no network code. The only outbound paths are `sendStory` and `sendAll` (`send.dart`). Each runs from a button tap, calls `share_plus` into the system chooser with no default recipient and no messenger intent, and deletes the zip afterwards.
- **No SDK access to audio:** the Mobile Ads SDK shares the process, but the app passes no audio to it. The Data safety notes say any added SDK needs a new compliance review.
- **Data safety for voice recordings:** declared **not collected, not shared**, on the user-initiated-transfer exemption (pre-build ruling, Help 10787469). That holds because the app itself never transmits the audio. I accept it. The policy says the same in plain words.
- **Backup:** `recordings/`, `cards/` and `cache/` are excluded from cloud backup in both `backup_rules.xml` (API 30 and lower) and `data_extraction_rules.xml` (API 31+). The device-to-device transfer may carry them. That is disclosed in the policy.
- **Delete:** one story (confirmed) and Settings, Delete all my recordings (confirmed).

### C. Ads
19. [x] `main.dart` calls `StudioBootstrap(services).run()` after `runApp`: session, `gatherConsent()`, then `ads.initialize()` only if `canRequestAds()`. `lib/` never imports `google_mobile_ads`.
20. [x] `StudioSettingsTiles` gives the Privacy options tile when UMP requires it, with immediate re-apply and `ads.disable()` on withdrawal.
21. [x] The only ad slot is a `ContentBanner(hideInFirstSession: true)` at the end of My Stories (`my_stories_screen.dart:85`). No ad in the first session. No ad on Today, Recording (mic explain screen says "no ad"), Saved or Settings.
22. [x] No interstitial, rewarded or app-open ad in the code (grep: no `maybeShowInterstitial` or `showRewarded`).
23. [x] No unexpected ad.
24. [x] The banner is below the Send all button, the story cards and the backup note, behind 32 dp of space. It is inside the scroll list, not floating. The risk of a mis-tap beside Send or Delete is low, and the pre-build SC-10 layout is followed.
25. [x] n/a: no rewarded ads.
26. [x] No ads in notifications. The notification text is "Today's question is waiting".
27. [x] Max ad content rating G, applied in code (see "G rating check"). It matters for a seniors audience.
28. [x] Real standalone value: a daily question with voice answers.
29. [x] Test IDs by default. Real IDs only from CI environment variables.
30. [x] No incentivised clicks.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the SDK behaviour and the 12-permission manifest verified above. It states the five Google rows. It states voice recordings, picture cards, first name and own questions as not collected and not shared, with local storage, backup exclusion and deletion routes.
32. [x] `privacy-policy.md` and `privacy-policy.hi.md` exist. They have a microphone and recordings section (when it records, storage, no receipt, sending, backup, deleting), a system text-to-speech section, the reminder section, AdMob, UMP and the children section. The policy says there are no ads in the first session and that the banner is the only ad, and the code agrees. The public URL, developer name and email are Founder placeholders.
33. [x] In-app policy tile in Settings, pointing at the placeholder URL (release item).
34. [x] No accounts or email. The optional first name goes only onto the card the user shares.
35. [x] Local data is recordings, cards and settings. Recordings are not encrypted on the phone. The listing makes no "secure" or "encrypted" claim (SC-13, grep clean).
36. [x] Target audience 18+ only. Not in Families. No child-directed flag.
37. [x] Art and copy are for older adults (maroon and ivory, large text). The listing has no children, toys, bedtime or "for kids" wording. Topics are childhood memories told by an adult, which does not make the app child-directed.
38. [x] IARC answers are in `store/listing.md`. I **confirm** "User interaction: no". The app has no in-app exchange between users. The share sheet hands a file to another app that the user picks. Expected result is Everyone or the equivalent. If Play's questionnaire asks specifically about sharing user-created content off the app, answer it truthfully as sharing only through the system sheet.
39. [x] No health, finance, gambling, dating, news or VPN features. No therapy or cognitive claims.
40. [x] No accounts, so account deletion is n/a.

### E. Content, spam, repetitive content
41. [x] Uniqueness gate PASS (`gates/uniqueness.md`). Text cosine against ghar-register is 0.253.
42. [x] 365 original questions in Hindi and English, at least 300 per language (`minQuestionsPerLanguage`). No scraped content.
43. [x] Not a webview wrapper, not a thin template.
44. [x] No impersonation.
45. [x] No third-party names, art or audio. The legal gate is separate (BLOCK on Founder items only, attempt 4). It still has to PASS for shipping.
46. [x] Nothing inappropriate.
47. [x] The description matches the code: Speak, Stop, Send, nothing sent without a tap, reminder off by default, one banner after the first session.
48. [x] Not scheduled. The listing keeps it off ghar-register's release day.
49. [x] No placeholder text in the app. Store placeholders are Founder items.
50. [x] Back works like Stop on the recording screen. The answer is saved, never lost.

### F. Store listing metadata
51. [x] Titles 28 characters each, no stuffing.
52. [x] Short descriptions 72 and 59 characters. Full description 2,535 characters.
53. [x] No third-party names, no messenger brands.
54. [x] No ranking, price or "free" in the title.
55. [x] No testimonials.
56. [x] Real app screenshots, hi and en sets.
57. [x] Icon 512x512, original.
58. [x] Feature graphic 1024x500.
59. [x] Lifestyle. Email and privacy URL are Founder placeholders.
60. [x] Release notes accurate. Audience 18+ agrees with D36 to D38.

## Hindi settings tiles
`settings_screen.dart` passes `StudioSettingsLabels.forLanguageCode(ctrl.lang.code)`, so the tiles follow the in-app language. Hindi gives गोपनीयता नीति, गोपनीयता विकल्प and ओपन-सोर्स लाइसेंस. The app uses `GlobalMaterialLocalizations.delegates`, so the licence page itself is Hindi.

## Evidence
- `gh run view 48870881933` and the `release-manifest` job log: 12 permissions.
- `AndroidManifest.xml`, `res/xml/backup_rules.xml`, `res/xml/data_extraction_rules.xml`.
- `lib/features/recording/{recording_screen,speak_flow,mic_explain_screen}.dart`, `lib/features/stories/send.dart`, `lib/features/reminder/reminder_flow.dart`, `lib/features/shelf/my_stories_screen.dart`, `lib/main.dart`, `lib/app/app_config.dart`.
- grep of `lib/` for `google_mobile_ads`, ad calls, `http`, `Uri.`, `Socket`, `upload`: nothing outside the above.
- `store/{data-safety,listing,privacy-policy,privacy-policy.hi}.md`; `gates/compliance-prebuild.md` (SC-0 to SC-14).

## Defects
None blocking.

## Notes (non-blocking)
1. **Stale text in `store/listing.md` (IARC paragraph):** it says "studio_core is still PG, platform-core request 03 pending". That is no longer true after 330f3af. It also asks compliance to confirm "user interaction", which is confirmed above. Owner: growth-publisher, before `ready-to-publish`.
2. **Listing tag "Family":** the tag list in `store/listing.md` includes "Family". Choose from Play's fixed list at upload and avoid any tag that suggests the Families programme or a children's audience. Not a defect today.
3. **`store/data-safety.md`** cites c9373da and run 47639827017. The permission set is identical in run 48870881933. Refresh the citation at listing time.
4. **US-state privacy section (Founder or counsel item):** the English section and its Hindi translation are unapproved by a human. The English text is word for word the float-rule section approved 2026-12-02. It is accurate only if AdMob publishes a US states regulations message. Status: **open, Founder item**. It blocks `ready-to-publish`, not this gate.
5. **Release items still open (Founder):** public privacy URL (English and Hindi), developer name and support email, real AdMob IDs and the US-states message, upload-key signing, and a signed-AAB re-check of the 12 permissions and targetSdk 36. Fluent Hindi review of listing, policy and in-app strings.
6. Any new SDK, or any change that records outside the Recording screen or uploads audio, needs a new compliance review, because `RECORD_AUDIO` is granted to the whole process.
