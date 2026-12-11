---
gate: compliance
app: cable-harp
verdict: PASS
reviewer: compliance-gate
date: 2026-12-11
attempt: 1
---

# Compliance gate: Cable Harp

## Verdict
**PASS**: manifest, consent order, ad placements, rewarded flow, Data safety, privacy policy and listing all match the code. The US-state section is word for word the approved Float Rule text. No defects.

## Scope and code state
- App code at 419177d (QA D1 sound fix; QA attempt 2 runs in parallel and is not used here). Store package at 992c157.
- `git diff be6d186 419177d` for `apps/cable-harp` and `packages/`: only `game_audio.dart`, a QA test, store-screenshot test and store files. No ads, consent, data or manifest change. `packages/` is unchanged.
- The D1 fix keeps one `FlameAudio.play` call (`game_audio.dart:252`, the not-yet-loaded fallback). It disposes its player after the clip length, so no leak and no data impact.
- `ad content rating`: the game is not kid-targeted (16+). `main.dart` builds `GoogleAdsService(pacer: ...)` with the PG default. **The studio_core ad-rating (G) change is not needed for this game.** PG matches what the privacy policy and listing say.

## Policy checks (WebFetch, 2026-12-11)
- Play Console Help 9857753 (Ads policy), fetched 2026-12-11 (the tool returned a stored copy dated 2026-12-09; no "last updated" shown on the page).
  - Interstitials may not appear unexpectedly or at the start of a game level. Ours show only when leaving the Melody card (score screen), which the page names as a permitted point ("after a game's score screen").
  - Rewarded ads the user explicitly opts into are exempt from the interstitial rules.
  - Ads must be dismissible without penalty. The rewarded flow has Not now and Cancel, with no penalty.
- Play Policy Center root was not re-fetched. Target API follows the 2026-12-06 checks (Help 11926878: API 36 from 2026-08-31).

## Checklist results
### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` (Flutter 3.50.1 in CI, API 36). Re-confirm on the signed AAB (release item).
2. [x] minSdk = `flutter.minSdkVersion` (24). Emulator smoke passed on API 24 and 34 (run 48802771147).
3. n/a: no AAB until the upload key exists (release item).
4. [x] `com.vedroxlabs.cable_harp`: new, never used before.
5. [x] `1.0.0+1`, wired to Flutter versionCode/versionName.
6. [x] No `android:debuggable` in the manifest. `debugShowCheckedModeBanner: false` (QA).
7. [x] CI at 419177d: build, analyze, test and emulator smoke (24, 34) succeeded. QA attempt 2 is separate.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. No HTTP client in `lib/`. Spans are bundled JSON.
10. [x] Fully offline play. Ads fail silently, and the rewarded flow shows "No ad right now".

### B. Permissions & sensitive APIs
11. [x] I read the release-manifest job log of run 48802771147 (head 419177d) myself. It lists 9 permissions, all merged from SDKs: `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, `com.vedroxlabs.cable_harp.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Identical to Boiler Shift's set. The app manifest declares none itself.
12. [x] No prohibited permission. The only `<queries>` entry is Flutter's PROCESS_TEXT. share_plus needs no storage permission.
13. [x] `<service` at lines 191, 264, 270, 277, 428 of the merged manifest, none with `foregroundServiceType`. The plain `FOREGROUND_SERVICE` is library-merged, same precedent as the earlier gates.
14. [x] `AD_ID` present and declared under Device or other IDs.
15. [x] No background work of our own.
16. [x] No IMEI/serial/MAC access in `lib/`.
17. [x] No accessibility APIs.
18. n/a: no notifications.

### C. Ads policy
19. [x] `main.dart`: `runApp`, then `StudioBootstrap(services).run()`. `ads.initialize()` runs only after `consent.canRequestAds()` (`bootstrap.dart:53-55, 81-93`). `UmpConsentService` is used. No `google_mobile_ads` import in `lib/`; only `AdsService`/`GoogleAdsService` from studio_core. QA's `ads_policy_test.dart` checks the call order.
20. [x] `settings_screen.dart:164` includes `StudioSettingsTiles` (privacy policy, privacy options, licences). The Settings screen shows no ad.
21. [x] All 3 `ContentBanner`s (Title, Bridge map, Melodies) have `hideInFirstSession: true`. Loading and Play screens build no ad.
22. [x] One interstitial (`AdBreaks.leavingMelodyCard`): not in the first session, only after 2 or more completed spans, at least 180 s apart (AdBreaks and `InterstitialPacer(minInterval: 180 s)`), never after the share sheet, never mid-span, never at launch. It follows the score (Melody card) screen.
23. [x] The Melody card ignores input for 600 ms (`melody_card.dart:25`). The ad fires only after a tap on a card button or back from the card. Same precedent as Boiler Shift's Results card.
24. [x] Banners sit in content below the buttons (32 dp clearance swept by QA's `ads_policy_test.dart`, also at 1.3x text). None on Play or the Melody card.
25. [x] Rewarded (Safety Line, Mode preview) goes only through `runRewarded`: offer sheet "Watch a short ad to ..." naming the reward, equal-size Watch ad / Not now buttons 32 dp apart. Not now, back or a tap outside request no ad. A loading dialog has Cancel (`cancelRewarded`), and studio_core times the load out. The reward is granted only via `onReward`. Safety Line is offered only while the span is halted on the lanyard panel.
26. [x] No ads outside the app.
27. [x] PG via `GoogleAdsService` default (`maxAdContentRating = AdContentRating.pg`, `ads_service.dart:112`). Appropriate for a 16+ pixel music game.
28. [x] A full game: 30 spans, Long Span, melody keep/share.
29. [x] Test App ID in `build.gradle.kts` and test unit IDs by default. Real IDs come only from env (release-guard fails by design in CI).
30. [x] No click incentives; no "click the ad" text (QA copy scan).

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the Mobile Ads SDK disclosure: device/other IDs, approximate location, app interactions, crash logs, diagnostics; collected and shared; purposes advertising, analytics, fraud prevention. The "No" deletion answer matches the policy. All three ad formats are described correctly.
32. [x] `store/privacy-policy.md` names AdMob and its data use, covers deletion and has a contact (placeholder, Founder item F-12; URL is F-13).
33. [x] Privacy policy link is in Settings via `StudioSettingsTiles` (`AppConfig.privacyPolicyUrl`; default is a placeholder, release-guard enforces the real URL).
34. [x] Own code collects nothing: no accounts, no network code. The only text field (`melodies_screen.dart:200`) renames a melody and stays on the device.
35. [x] Local data: stars, bests, combos, up to 20 melodies (note lists plus a name), settings, session count. All non-sensitive and listed in data-safety.
36. [x] Audience 16+, not in Families. Policy "Children" section is consistent.
37. [x] Adult rigger hero, night-palette pixel art, no mascots, no "kids/family" framing (listing and QA AC 1/11).
38. [x] IARC answers drafted in `listing.md` (no violence, a fall onto a lanyard with no injury).
39. [x] No sensitive categories.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. [x] Uniqueness precheck PASS on file. Uniqueness gate is separate (listing text cosine at most 0.252 against siblings, per the listing's own screen). Do not ship before the uniqueness gate PASS.
42. [x] 30 original spans (seeded generator, shipped as fixed files, described as "made by our studio"), original audio generated from `sounds.json`, no samples, no scraped content.
43. [x] Not a wrapper or template.
44. [x] No impersonation. The bridge is fictional (QA AC 3). Name and "Halvard Nye" are for legal-screen.
45. [x] Legal gate pending; no IP issue seen.
46. [x] No violence, injury, sexual content or full-screen flash.
47. [x] Listing matches the code, including: no banners or interstitials in session 1 and an optional rewarded ad may play ("a video you opt into may still play"); "No ad right now" is not misdescribed; interstitial 2 spans / 180 s / not after share matches `AdBreaks`; Safety Line once per attempt and preview that does not unlock match `play_screen.dart` and `bridge_map_screen.dart`.
48. [x] Not scheduled. Listing says not the same day as Boiler Shift or Flyaway Ticket and at most 3 releases a week. Orchestrator must keep that.
49. [x] No TODO, lorem or FIXME in `lib/`. Placeholders exist only in store files and are tracked Founder items.
50. [x] Back from Play pauses, then resumes. The lanyard panel offers End span / Safety Line. Other screens pop. No trap (QA).

### F. Store listing metadata
51. [x] "Cable Harp: Swing Melodies" (26 characters), no keyword stuffing.
52. [x] Short description is 80 characters per listing (limit 80), full description 3,468 characters.
53. [x] No third-party names (QA copy-scan test covers `store/`).
54. [x] No ranking, price or promotional claims in the title.
55. [x] No testimonials.
56. [x] Screenshots come from the real renderer and real sim (seven, 1920x1080). No ad slot is shown.
57. [x] Icon 512x512 original.
58. [x] Feature graphic 1024x500.
59. [x] Game, Music. Email and privacy URL are Founder placeholders.
60. [x] Release notes are accurate. Audience (16+) and ratings match D36 to D38.

## Privacy-policy diff check
- The "US state privacy rights (including California)" section was extracted from `apps/float-rule`, `apps/boiler-shift` and `apps/cable-harp` `store/privacy-policy.md` and compared with `diff`. All three are 2,281 bytes and the Cable Harp text is **identical** to the approved Float Rule text.
- Condition from the approved text still stands: the opt-out paragraph is accurate only if AdMob publishes a US-states regulations message (Founder item H2-3, open).

## Evidence
- `git pull --no-rebase`: already up to date. `git diff be6d186 419177d` as above.
- `gh run view 48802771147` (head 419177d): build, analyze, test, release-manifest, emulator-smoke 24 and 34 all succeeded. release-guard fails by design (placeholder URL, test AdMob IDs, debug signing).
- `gh run view 48802771147 --log --job 150045073229`: 9 permissions, services list without `foregroundServiceType`.
- Files read: `lib/main.dart`, `features/ads/ad_breaks.dart`, `features/ads/rewarded_offer.dart`, `features/play/play_screen.dart`, `features/map/bridge_map_screen.dart`, `features/melody/melody_card.dart`, `features/melodies/melodies_screen.dart`, `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `packages/studio_core/lib/src/bootstrap.dart`, `ads/ads_service.dart`, and the three store files.
- Greps: no `google_mobile_ads` import in `lib/`; no TODO/lorem.

## Defects
None.

## Notes
- `store/data-safety.md` (last bullet) and `listing.md` open item 6 still say the merged permission list is unconfirmed. It is now confirmed (9 permissions, run 48802771147). growth-publisher may update the wording; not a defect.
- Open release items, not defects: privacy-policy URL (F-13), developer name and support email (F-12), real AdMob IDs and the US-states message (H2-3), signed AAB re-check of the permissions and targetSdk, and the uniqueness and legal gates.
- QA attempt 2 may change `lib/`. If it changes anything in ads, consent, data, permissions or the store copy, compliance needs a delta check.
- Cable Harp must not release on the same day as Boiler Shift or Flyaway Ticket (portfolio spam rule).
