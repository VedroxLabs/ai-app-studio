---
gate: compliance
app: boiler-shift
verdict: PASS
reviewer: compliance-gate
date: 2026-12-06
attempt: 2
---

# Compliance gate: Boiler Shift

## Verdict
**BLOCK**: the code, manifest, consent order, ad placements and Data safety are all compliant. But the store description and the privacy policy both say there are no ads in the first session, while the code lets an opt-in rewarded ad (a full-screen ad) play in the first session. The listing also says "the sheet says so" when no ad is available, and the app actually shows a "No ad right now" snackbar after the sheet has closed. These are E47/F60 accuracy failures in the ads disclosure. The fix is copy only (Defect 1). No app-code change is needed.

## Scope and code state
- Reviewed HEAD at 292535d app code (QA attempt 3 PASS) plus the store package (2b6f23d).
- Uncommitted work in progress by game-builder, not reviewed:
  - `app/lib/game/engine/shift_sim.dart`
  - `app/test/content/rooms_test.dart`
  - `art/tools/make_art.py`

  This is the self-scald fix. A grep of the diff finds no ads, analytics, network, prefs or import changes. Attempt 2 must re-check the committed delta, and E56 if `make_art.py` changes the sprites (listing open item 8).

## Policy checks (WebFetch, 2026-12-06)
- The Play Policy Center root (play.google.com/about/developer-content-policy/) did not respond to the fetch (robots unreachable). I relied on the Help pages below and on the 2026-12-06 Meterless checks for the Play Ads policy (Help 9857753).
- Play Console Help 11926878: new apps and updates must target API 36 from 2026-08-31.
- AdMob rewarded policy (Help 7313578):
  - The user must give an affirmative, unambiguous opt-in.
  - Before each ad, the app must clearly disclose the action required and the reward.
  - The disclosure text must not push the user toward a choice.

## Checklist results
### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion` (36 on the studio's Flutter 3.50.x, same as Meterless) *(checked 2026-12-06)*. Re-confirm on the signed AAB (RP-4).
2. [x] minSdk = `flutter.minSdkVersion` (24). The CI emulator smoke passed on API 24 and API 34 (run 47641237318).
3. n/a: no AAB until the upload key exists (RP-4).
4. [x] `com.vedroxlabs.boiler_shift`: new, never used before.
5. [x] `1.0.0+1`, wired to Flutter's versionCode and versionName.
6. [x] No `android:debuggable`. `debugShowCheckedModeBanner: false`.
7. [x] QA attempt 3 PASS. The app is alive after 20 s on API 24 and API 34.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. No HTTP client, and no direct `google_mobile_ads` import in `lib/`.
10. [x] Offline game: the rooms are bundled JSON. Ads fail silently and rewarded shows "No ad right now".

### B. Permissions & sensitive APIs
11. [x] I read the release-manifest job log of run 47641237318 myself (`gh run view --log`). It lists 9 permissions, all merged from the SDKs:
    - `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`
    - `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`

    The app manifest declares none, and `audioplayers` adds none.
12. [x] None of the prohibited permissions are present. The only `<queries>` entry is Flutter's PROCESS_TEXT.
13. [x] The components grep shows `<service` at lines 169, 242, 248, 255 and 406, none with a `foregroundServiceType`. The plain `FOREGROUND_SERVICE` comes from a library, so no Play FGS declaration is needed. This follows the same precedent as the 8 earlier gates.
14. [x] `AD_ID` is present and is declared under Device or other IDs.
15. [x] No background work of our own.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: no notifications.

### C. Ads policy
19. [x] `main.dart` calls `runApp` and then `StudioBootstrap(services).run()`. `ads.initialize()` runs only after `canRequestAds()` (`packages/studio_core/lib/src/bootstrap.dart`). The app uses `GoogleAdsService` only through `StudioServices`/`AdsService`.
20. [x] The Settings screen includes `StudioSettingsTiles` (privacy policy, privacy options, licences).
21. [x] All 3 `ContentBanner`s use `hideInFirstSession: true`. The loading screen has no ads.
22. [x] There is one interstitial (`AdBreaks.leavingResults`). It is skipped in the first session and needs 2 or more completed shifts and at least 180 s since the last one (the 180 s gap is checked by both AdBreaks and `InterstitialPacer`). It is never shown mid-shift, on launch or on exit.
23. [x] The interstitial fires only after a tap on a Results button, with a 600 ms input guard on the card.
24. [x] Banners sit in content below the buttons, with 32 dp clearance swept by QA. `PlayScreen` builds no ad, so no banner is ever over the play field.
25. [x] `runRewarded`: an offer sheet names the action and the reward ("Watch a short ad to continue this shift with that gauge back at 50 %. Once per attempt." / the preview text). It has **Watch ad** and **Not now**. Not now, back or a tap outside request no ad. The reward is granted only via `onReward`.
26. [x] No ads outside the app.
27. [x] `maxAdContentRating` uses the PG default in `GoogleAdsService`.
28. [x] A full game with 31 rooms.
29. [x] Test App ID and test unit IDs are the defaults. Real IDs come only from the environment (release-guard lists them as missing).
30. [x] No click incentives.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the SDK disclosure: approximate location, app interactions, crash logs, diagnostics, device IDs; collected and shared; for advertising, analytics and fraud prevention. Its "No" answer to deletion matches the policy.
32. [x] `store/privacy-policy.md` names AdMob and its data, and covers deletion. The placeholders (developer name, email, URL) are Founder items, not defects here.
33. [x] The privacy policy is linked from Settings (`StudioSettingsTiles`). The URL is a placeholder until RP-1.
34. [x] Our own code collects nothing: no text input and no network.
35. [x] Local storage holds stars, bests and settings only.
36. [x] Target audience 16+, not in Families.
37. [x] Adult night-engineer protagonist, industrial soot-and-copper art, no mascots. I inspected the icon and screenshot 01: no appeal to children.
38. [x] IARC answers are drafted.
39. [x] No sensitive categories.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. [x] Uniqueness precheck PASS. The full uniqueness gate is pending.
42. [x] 31 original rooms, plus original art and audio (per ASSETS.md and the credits).
43. [x] Not a wrapper or a template.
44. [x] No impersonation. "Fenwick" is kept out of the title and graphics (precheck C1).
45. [x] Legal gate is pending. No IP issue seen.
46. [x] No violence: steam knock-back only, no injury, blood or death. Sparks flash at most 3 per second and there is no full-screen flash.
47. [!] **The description does not match the functionality on ads in the first session or on no-fill (Defect 1).**
48. [x] Week of 2026-12-07 has 3 releases (ghar-register, story-chair, boiler-shift), and boiler-shift must not ship the same day as the other retro games.
49. [x] No placeholder text in `lib/`. The store placeholders are tracked Founder items.
50. [x] Back from play pauses, then resumes. There is no trap.

### F. Store listing metadata
51. [x] "Boiler Shift: Retro Arcade" (26 characters).
52. [x] Short description 78 characters, full description 3,056.
53. [x] No third-party names.
54. [x] No ranking or price claims.
55. [x] No testimonials.
56. [x] Screenshots come from the real renderer and real sim. Recapture if the scald fix changes the visuals.
57. [x] Icon is 512×512, original.
58. [x] Feature graphic is 1024×500.
59. [x] Game → Arcade. Email and privacy URL are Founder placeholders.
60. [!] The ads disclosure in the description and the privacy policy is inaccurate (Defect 1).

## Evidence
- `gh run view 47641237318 --log`: release-manifest (boiler-shift) gives the 9 permissions and the services/receivers/providers grep. No `foregroundServiceType` appears.
- `lib/main.dart`, `packages/studio_core/lib/src/bootstrap.dart`, `ads_service.dart` (PG, pacer, consent).
- `lib/features/ads/ad_breaks.dart`, `rewarded_offer.dart`, `play/play_screen.dart` (no ad, `_spare`), `results/results_screen.dart`, `title/title_screen.dart`, `shifts/shift_select_screen.dart`.
- `runRewarded` and `GoogleAdsService.showRewarded` have no first-session check. The only first-session gates are `ContentBanner(hideInFirstSession)` and the interstitial `isFirstSession`. The Spare gauge is offered on any burst, including shift 1 of session 1.

## Defects
1. **The first-session and no-fill ad statements do not match the code (E47, F60).**
   - **Problem:**
     - Listing full description: "Your opening session has none." An opt-in rewarded ad (Spare gauge or Shift preview) can play in the first session.
     - Listing: "If no ad is available, the sheet says so". The sheet closes first, then a loading dialog appears, then a "No ad right now" snackbar.
     - Privacy policy: "No banner and no full-screen ad is shown in your first session". Rewarded ads are full-screen. ("At any time you may choose…" softens this but does not fix it.)
   - **Fix (copy only):**
     - In the listing, replace "Your opening session has none." with "Your opening session shows no banners and no interstitial ads; the only ad you can see then is an optional one you choose."
     - In the listing, replace "If no ad is available, the sheet says so and nothing is used." with "If no ad is available, the game says \"No ad right now\" and nothing is used."
     - In the privacy policy, change "No banner and no full-screen ad is shown in your first session" to "No banner and no interstitial ad is shown in your first session (an optional rewarded ad you choose may be)". Make the same change to the "count of how many times…" bullet: "keep banners and interstitial ads out of your first session".
     - In data-safety.md, make the same change to the local-data row wording ("no banner or interstitial in the first session"). That row is already accurate, so this is consistency only.
     - Re-run the C5 copy scan and the character counts.
   - **Owner:** growth-publisher.
   - **Note:** the alternative is to suppress rewarded in the first session in code. That would cut the first-session continue, so it is not recommended.

## Notes
- Spec AC 6 says "no ad appears anywhere in the first session". The rewarded flow is user-initiated, so that is acceptable, but product-spec should reword it to "no banner or interstitial". This is not blocking.
- Attempt 2 should be a delta check: the copy fix plus the committed scald-fix diff (no ads or data impact expected). Recapture 01, 05 and the feature graphic if the sprites change.
- Founder or release items stay open: RP-1 (privacy URL), developer name and email, real AdMob IDs, the US-states message (H2-3), signed AAB re-check of the 9 permissions and targetSdk 36.

---

# Attempt 2 (HEAD cda155b, 2026-12-06)

## Verdict
**PASS**: Defect 1 is fixed in all three store files. The scald fix (992fc5e) has no effect on ads, data, permissions or content rating.

## Delta check
- **Scope:** `git diff 292535d cda155b -- apps/boiler-shift packages starter`.
  - Commit 992fc5e changes:
    - `shift_sim.dart`: the stance goes on the side away from the jet, and the player is immune to their own jet.
    - 4 room JSONs: vent phase only.
    - `rooms_test.dart` and `tool/gen_rooms.py`.
    - `make_art.py`: it now writes a draft to `art/design/` and no longer overwrites `store/feature-graphic.png`.
  - Commit cda155b changes the copy only.
  - The 992fc5e diff of `lib/` has no change to imports, ads, analytics, prefs or network. There is no change to `android/`, `pubspec.*` or committed `packages/`.
  - So B11–B14, C19–C30 and D31–D35 stand as verified in attempt 1, against the 9 permissions in the CI log.
- **E47 and F60 now [x]:**
  - `listing.md:55` now reads "shows no banners and no interstitial ads; the only ad you can see then is an optional one you choose".
  - `listing.md:52` now reads 'the game says "No ad right now"'.
  - Privacy policy lines 37–38 and 61 now say "banners and interstitial ads" and "(an optional rewarded ad you choose may be)".
  - data-safety.md lines 99 and 114 are now consistent with the above.
  - The full description is 3,162 of 4,000 characters.
  - The US-state section is unchanged: the privacy-policy diff touches only those 2 lines.
- **E46 and D37:** unchanged. The scald is still a knock-back with no injury shown, so the IARC answers stand.
- **E56 [x]:** the screenshots and feature graphic are unchanged and were made with the real renderer. Shots 01 and 05 may now show Ebba on the other side of a valve compared with the new stance logic. That is still real gameplay and not misleading. Recapturing them with the harness is optional (listing open item 8).

## Notes
- **Uncommitted working-tree changes (not reviewed):** `packages/studio_core` (`ads_service.dart`, `bootstrap.dart`, settings tiles) and `packages/studio_base` hold uncommitted platform-core work.
  - The PG evidence in attempt 1 (C27) was read from that working tree.
  - At HEAD, `ads_service.dart` hard-codes `MaxAdContentRating.pg`, so C27 holds either way, and Boiler Shift does not override the default.
  - When that work is committed, it touches consent and ads code, so every ad-supported app needs a compliance delta check.
- **QA has not run on 992fc5e.** QA attempt 3 was at 292535d. The Orchestrator should get a QA re-run on 992fc5e. That is QA's gate, not a compliance item.
- **Release items still open:** RP-1 (privacy URL), developer name and email, real AdMob IDs, H2-3, and the signed-AAB re-check of the 9 permissions and targetSdk 36.
