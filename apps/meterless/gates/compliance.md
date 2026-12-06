---
gate: compliance
app: meterless
verdict: PASS
reviewer: compliance-gate
date: 2026-12-06
attempt: 2
---

# Compliance gate: Meterless

## Verdict
**PASS (scoped to `ready-to-publish` only), attempt 2 at ede0315 (app code 9b6eb3e)**: Defect 1 is fixed. Both rewarded entry points now open an offer sheet before any ad request. The sheet states the action ("Watch a short ad to …") and the reward, with **Watch ad** and **Not now** buttons. Not now, back and a tap outside spend nothing and request no ad. The listing, Data safety and privacy policy describe the sheet accurately. Nothing else in the attempt-1 review changed. This is **not** a release approval: RP-1 to RP-10 must be evidenced in a pre-upload attempt against the signed AAB.

_Attempt 1 verdict (superseded):_ **BLOCK**: the two rewarded entry points ("Spot meter" on Shoot, "Re-shoot one frame" on the Contact sheet) start an ad request on a single tap. They do not say in words, before the ad, that an ad will be watched or what the reward is. The only cue is a video icon. AdMob's rewarded policy requires "clear, accurate and conspicuous disclosure of the action(s) required and reward(s) offered" before each rewarded ad, and an affirmative, unambiguous opt-in. That is checklist C25. Our own precedent (float-rule) requires an explicit "Watch ad" step. Every other item passes or is n/a. See Defect 1 for the fix.

## Attempt 2 delta check (2026-12-06)
- **Scope:** `git diff 5e66b2f ede0315 -- apps/meterless packages starter`. Commits:
  - 9b6eb3e: offer sheet (game-builder)
  - e629b5f: store copy (growth-publisher)
  - ede0315: QA attempt 3 PASS

  `lib/` changes are limited to `strings.dart`, the new `features/ads/rewarded_offer.dart`, `shoot_screen.dart` and `contact_sheet_screen.dart`. There is no change to `android/`, `pubspec.yaml`, `pubspec.lock` or `packages/`. So consent order (C19), test IDs (C29), PG rating (C27) and permissions (B11 to B14) stand as verified.
- **C25 (fixed):**
  - `showRewardedOffer` is a modal bottom sheet. It returns true only on **Watch ad**.
  - `_spot()` (`shoot_screen.dart`) and `_reshoot()` (`contact_sheet_screen.dart`) call `requestRewarded` only after that, and they re-check `canSpot`/`canReshoot` and busy.
  - The offer text names the action and the reward:
    - `Strings.spotOffer`: "Watch a short ad to see a spot reading for this frame: the scene's base EV at ISO 100, before light direction. No setting is suggested. N left this roll."
    - `Strings.reshootOffer`: "Watch a short ad to shoot frame N again. One re-shoot per roll; the new frame is tagged re-shot and replaces the old one."
  - "Not now" (text button) and "Watch ad" (filled button) are both ≥ 48 dp and both visible. The filled primary button is the standard Material dialog pattern and nothing in it misleads or steers, as in float-rule.
  - An accidental tap on Spot meter next to the shutter now opens only the sheet, never an ad.
- **E47 (fixed):** the in-app disclosure now matches the description's "watch an optional video ad". The quoted "Spot meter" label was removed from the description (uniqueness ruling) and stays only as the in-app button.
- **Store files (e629b5f):**
  - Listing "Optional hints" (3,449 of 4,000 characters), Data safety basis and the privacy-policy Advertising section all describe the sheet correctly.
  - No data type, purpose or placement changed.
  - The screenshots are unchanged. The button label did not change, and the sheet is closed in 06, so they still show the real app. My attempt-1 note on 56 to retake them is withdrawn.
- **QA attempt 3:** PASS. 190 tests locally. The 12 new offer tests cover Not now, back, tap outside, timeout and Cancel then grant, plus layout at 2.0× text. QA reports no `expect` changed in the QA files.
- **Release manifest re-read myself:** app-ci run 47589256570, job 145891545598, at 9b6eb3e, success. It has the same 9 permissions as attempt 1. QA's "8 ads-SDK permissions" counts those 8 plus the AndroidX dynamic-receiver permission. There is no `foregroundServiceType`.
- **Checklist changes:** C25 [x] and E47 [x]. C19, C22, C23, C24 and C29 are re-confirmed. Every other item stands as in attempt 1.

## Scope and code state
- Reviewed HEAD 5e66b2f (store package). QA attempt 2 PASS at 266f5f2.
- `git diff --stat 266f5f2 5e66b2f -- apps/meterless/app packages starter` shows only `.gitignore`, the QA tests under `test/qa/`, the removed golden-failure PNGs and the `test_store/` screenshot harness. No change to `lib/`, the manifest, gradle or the lockfile. `packages/` was last changed at ec96485 (studio_base split), and that version was verified in earlier gates.
- Release manifest: I read the log of app-ci run 47575395654, job release-manifest 145847488138 (`gh api`), at 266f5f2.

## Checklist results
**Policy checks 2026-12-06 (WebFetch):**
- Play Console Help 11926878: new apps and updates must target API 36 from 2026-08-31.
- Play Ads policy (Help 9857753): no unexpected interstitials. The interstitial exemption applies only to rewarded ads "explicitly opted-in by users".
- AdMob rewarded ads policy (Help 7313578): affirmative, unambiguous opt-in, plus clear and conspicuous disclosure of the action and the reward before each rewarded ad.

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` = 36 (Flutter 3.50.1), which meets the requirement *(checked 2026-12-06)*. Re-confirm on the AAB.
2. [x] minSdk = `flutter.minSdkVersion` (24). The CI emulator smoke passed on API 24 and API 34.
3. n/a: no AAB until an upload key exists (RP-4).
4. [x] `com.vedroxlabs.meterless`, new.
5. [x] `1.0.0+1`, wired to Flutter's version values.
6. [x] The main manifest has no `android:debuggable`, and QA found no debug UI.
7. [x] QA attempt 2 PASS. The app is alive after 20 s on API 24 and API 34.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. `lib/` has no HTTP client, `dart:io` network use, `url_launcher` or direct `google_mobile_ads` import.
10. [x] Fully offline game (bundled JSON, date-seeded daily roll). QA checked offline behaviour and rewarded no-fill.

### B. Permissions & sensitive APIs
11. [x] The release manifest (CI log) has 9 permissions, all merged from the SDKs:
    - `AD_ID`, `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`
    - `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`
    - `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`

    This is the same baseline as our other ad-supported apps. The app's own manifest declares none.
12. [x] None of the prohibited permissions are present. No CAMERA (spec B1). The only `<queries>` entry is Flutter's PROCESS_TEXT.
13. [x] No `foregroundServiceType`. The CI components grep lists services and receivers, none of them typed.
14. [x] `AD_ID` is present and declared under Device or other IDs.
15. [x] No background work.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: the app has no notifications and no POST_NOTIFICATIONS.

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap(services).run()`. The bootstrap runs `ads.initialize()` only after `consent.canRequestAds()` (`bootstrap.dart:49`). The app reaches ads only through `AdsService`, `ContentBanner` and `AdBreaks`.
20. [x] Settings → `StudioSettingsTiles` (privacy policy, Privacy options, licences).
21. [x] All three banners (Home, Rolls, Field notes) use `hideInFirstSession: true`. `AdBreaks.leavingContactSheet` returns early in the first session. There is no ad on the splash screen. QA sweep is green.
22. [x] The single interstitial plays when the player leaves the Contact sheet, which is a natural break after the score screen. It never plays during a roll or in the first session, it is paced at ≥ 90 s, and it cannot start while a rewarded request is in flight (`cancelRewarded()` runs first; studio_core `FullScreenCoordinator`).
23. [x] The interstitial only follows the user's own Home or Next roll action. While the rewarded ad loads, a modal overlay with Cancel blocks the shutter and the dials.
24. [x] Banners are end-of-content `ContentBanner`s. None appear on Shoot, the Contact sheet or Settings, so nothing covers the play field. QA spacing sweep passes.
25. [x] *(attempt 2: fixed by the offer sheet at 9b6eb3e; see the delta above. Attempt-1 finding follows.)* **Rewarded labelling and disclosure failed (Defect 1).**
    - The flow is user-initiated, capped (2 and 1 per roll), honest (a shown ad always grants; cancel, no-fill and timeout spend nothing) and cannot be stored. All of that passes.
    - It fails on disclosure. `_SpotButton` (`shoot_screen.dart:343-383`) shows "Spot meter / 2 left this roll" with `Icons.ondemand_video_outlined`. The Re-shoot button (`contact_sheet_screen.dart:365-373`) shows "Re-shoot one frame" with the same icon.
    - No on-screen text says an ad will play or what the reward is (a base EV100 reading at ISO 100, before light direction). The disclosure exists only in the store description.
    - Tapping Spot meter starts the request at once (`_spot()` → `requestRewarded`). There is no offer or confirm step.
    - The Spot meter button is wide (≈ 70 % of the width) and sits right next to the shutter, the main gameplay control (screenshot 01). An accidental tap goes straight to "Loading ad…" and then a full-screen video.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg` (`ads_service.dart:128`).
28. [x] A real standalone game: 50 rolls, procedural scenes, scoring engine.
29. [x] The test App ID is the gradle default. `AdUnitIds` uses Google test banner, interstitial and rewarded IDs. release-guard flags the unset real IDs (CI job 145847488073 fails by design).
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and the SDKs (`play-services-ads` 25.5.0 and UMP 4.0.0 via `google_mobile_ads` 9.2.0):
    - Collected and shared, Required, all purposes, encrypted in transit: approximate location, app interactions, crash logs, diagnostics, device or other IDs.
    - No accounts. Not in Families.
    - The deletion answer "No" is consistent with the policy.
    - The rewarded format adds no data type.
    - `audioplayers` plays bundled assets only, with no network.
    - UMP adds no data type. Account identifiers map to Device or other IDs, as for our other apps.
    - The local-data table matches `progress_store.dart` and studio_core.
32. [x] `store/privacy-policy.md`:
    - It names AdMob and the same four data groups.
    - Its ad placements match the code: three formats, no banner or interstitial in the first session.
    - It covers Android backup, deletion routes and consent.
    - Children: 16+.
    - URL, developer name and email are placeholders (RP-1, RP-2). The US-state section is marked for human review (RP-5, RP-9).
33. [x] The privacy policy tile is present. The `example.com` default is release-guarded (RP-1, RP-8).
34. [x] Our code collects nothing. There are no text fields, and analytics is the debug stub.
35. [x] Local data is non-sensitive (stars, notes, daily results, toggles, session count). Auto Backup is on by default and disclosed.
36. [x] The listing says 16–17 and 18+, not in Families. The policy and Data safety agree.
37. [x] Adult photography hobby. Muted warm-grey palette, no characters, mascots or people, no "kids" or student wording (grep of `lib/` and `assets/`). I viewed screenshot 01.
38. [x] IARC answers are drafted, all none. Everyone / PEGI 3 is expected.
39. [x] No sensitive category (casual game). It does not output real-camera settings (B1).
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (not run yet). The pre-check PASSed with B1–B6, and the listing applies them.
42. [x] 50 rolls, 26 procedural archetypes, 816 frames with ≥ 500 distinct pairs, 19 notes. All original (QA content tests).
43. [x] Not a webview or thin template.
44. [x] Fictional films and cameras. No brand names (AC10 scan).
45. Deferred to the legal gate (name trademark check pending).
46. [x] No inappropriate content.
47. [x] *(attempt 2: fixed.)* In attempt 1 this was partly tied to Defect 1. The description promises "watch an optional video ad", but the app never says so on screen. Everything else matches the code.
48. [x] The release is not scheduled. The listing requires ≤ 3 releases per week and not the same day as mix-ledger or pinhole-bench (RP-7).
49. [x] No placeholder text in the UI. Store placeholders are tracked (RP-2).
50. [x] Back is handled: leave-roll dialog, and back acts as Cancel while an ad loads (QA).

### F. Store listing metadata
51. [x] "Meterless: Exposure by Eye", 26 characters.
52. [x] Short description 78 characters. Full description 3,378 characters.
53. [x] No third-party names.
54. [x] No ranking, price or promotional claims.
55. [x] No testimonials.
56. [x] Real app renders. No device frames. (Attempt 2: no retake needed, because the button label did not change.)
57. [x] `icon-512.png` is 512×512 and original (ASSETS.md).
58. [x] `feature-graphic.png` is 1024×500.
59. [x] Game → Casual is accurate. Email and policy URL are placeholders (RP-1, RP-2).
60. [x] Release notes are accurate. Rating and audience match D36–D38.

## Evidence
- `grep -rn "google_mobile_ads|MobileAds|BannerAd|InterstitialAd|AdWidget" lib` finds nothing. Ads reach the app only via `ContentBanner` (`home_screen.dart:158`, `roll_select_screen.dart:58`, `field_notes_screen.dart:48`), `AdBreaks.leavingContactSheet` (`contact_sheet_screen.dart:105`) and `requestRewarded` (`shoot_screen.dart:134`, `contact_sheet_screen.dart:134`).
- `Strings`: `spotMeter = 'Spot meter'`, `reshoot = 'Re-shoot one frame'`, `loadingAd = 'Loading ad…'`. No string offers an ad before the request.
- Compare `apps/float-rule/app/lib/app/strings.dart:24-28`: "Watch an optional ad for another hint…" with a "Watch ad" button. Compliance attempts 2 to 4 accepted that.
- CI run 47575395654 jobs: build, release-manifest and both emulator smokes passed. release-guard failed by design.
- The store images have the right sizes (`identify`).

## Defects (required if not PASS)
None open in attempt 2. Attempt-1 defect, now fixed:
1. **(Fixed at 9b6eb3e.) Rewarded ads lack pre-ad disclosure and an explicit opt-in step (C25, E47).**
   - **Problem:** "Spot meter" and "Re-shoot one frame" start a rewarded ad on one tap. The only sign that an ad follows is a video icon, and the reward is not described on screen. The Spot meter button also sits right next to the shutter.
   - **Fix (game-builder):** for both entry points, the first tap opens an offer (a bottom sheet or dialog) and makes no ad request. The offer states the action and the reward in words, for example:
     - "Watch a short ad to see this scene's base light value at ISO 100, before light direction. 2 left this roll."
     - "Watch a short ad to re-shoot one frame of this roll. The frame is marked 're-shot'."

     It has a **Watch ad** button and an equally visible **Not now** button. Only **Watch ad** calls `requestRewarded`. After that, the existing overlay, Cancel, caps and honesty rules stay as they are. Optional: add "· ad" to the button subtitles, for example "Ad · 2 left this roll".
   - **Tests (game-builder):** add tests that a tap on either button makes no ad request and shows the offer, that "Not now" spends nothing, and that "Watch ad" follows the current flow.
   - **Then:** QA re-runs the rewarded tests (`rewarded_test`, `qa_defects_test`, `qa_rewarded_inflight_test`, `qa_ad_overlay_test`). growth-publisher retakes screenshots 01 and 06 and checks that the "Optional hints" paragraph still matches. Compliance attempt 2 then does a delta check.
   - **Owner:** game-builder, then qa, then growth-publisher.

## Release preconditions (for the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console and in the release `--dart-define=PRIVACY_POLICY_URL`. The draft box is removed.
- **RP-2** `{{SUPPORT_EMAIL}}`, `{{PRIVACY_URL}}` and `{{Developer name}}` are replaced.
- **RP-3** The real AdMob App ID and the banner, interstitial and rewarded unit IDs come only from CI secrets.
- **RP-4** The release is a signed AAB. Re-confirm the 9 permissions and targetSdk 36 on it.
- **RP-5** AdMob Privacy & messaging has a published GDPR message and a US-states message.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`
  - Contains ads: yes
  - Target audience 16–17 and 18+, no Families
  - IARC as in `listing.md`
  - Advertising ID: yes
- **RP-7** ≤ 3 releases that week, and not the same day as mix-ledger or pinhole-bench.
- **RP-8** The upload job needs release-guard, or runs `scripts/release_check.py meterless`.
- **RP-9** Founder or counsel reviews the US-state section, recorded in `studio/decisions/`.
- **RP-10** On a device or Test Lab with a test rewarded unit: the offer, the load, Cancel and the grant all work. Airplane mode shows "No ad right now".

## Notes
- Attempt 1: this was the only blocking item. Consent order, test IDs, permissions, placements (no ad over the play field, none in the first session), Data safety, the policy and kids risk all pass.
- Portfolio: meterless, mix-ledger and pinhole-bench are three film-photography apps in one batch. The uniqueness gate should judge them together, and the release-spacing rule (RP-7) is binding.
