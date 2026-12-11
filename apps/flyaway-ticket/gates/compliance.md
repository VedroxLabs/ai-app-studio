---
gate: compliance
app: flyaway-ticket
verdict: PASS
reviewer: compliance-gate
date: 2026-12-11
attempt: 1
---

# Compliance gate: Flyaway Ticket

## Verdict
**PASS.** No defects. Code (5dab198), merged release manifest (CI run 48803990429), ad placements, consent order, Data safety and privacy policy agree with each other. Open items are release items only (below). Not reviewed: QA attempt 2 (running in parallel). Uniqueness and legal gates are still pending; E41 and E45 depend on them.

## Policy checks
- Play Console Help 11926878 (WebFetch, 2026-12-11, stored copy dated 2026-12-10): new apps and updates must target API 36 from 2026-08-31. The Policy Center root was not re-fetched. Ads and rewarded rules follow the 2026-12-06 Boiler Shift and Meterless checks (Help 9857753, 7313578).
- `flutter.targetSdkVersion` is 36 on the studio Flutter. Re-confirm on the signed AAB.

## Evidence
- Manifest: the app declares no `uses-permission`. CI run 48803990429 jobs build, release-manifest and both emulator smokes (API 24, 34) passed. Merged release permissions are the standard 9: AD_ID, INTERNET, FOREGROUND_SERVICE, ACCESS_NETWORK_STATE, WAKE_LOCK, ACCESS_ADSERVICES_AD_ID, ACCESS_ADSERVICES_ATTRIBUTION, ACCESS_ADSERVICES_TOPICS, DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION. Plain FOREGROUND_SERVICE comes from a library with no `foregroundServiceType`, the same precedent as the earlier gates.
- The run's overall conclusion is "failure" only because `release-guard` fails by design (no PRIVACY_POLICY_URL, no real AdMob IDs yet). This is a release item, not a compliance defect.
- Start-up: `main.dart` builds `StudioServices` and runs `StudioBootstrap`: session, then UMP `gatherConsent`, then `ads.initialize()` only if `canRequestAds()`. No direct `google_mobile_ads` import anywhere in `lib/`; only `AdsService` and `ContentBanner`. The settings screen uses `StudioSettingsTiles`, which gives Privacy options and the policy link.
- Ad content rating: `GoogleAdsService` defaults to `AdContentRating.pg`, and this app does not override it. **The studio_core ad-rating (G) change is NOT needed for this game.** The audience is 16+, so PG is correct.
- Test ad IDs are the default; real IDs come only from CI secrets or dart-defines. The AdMob App ID is `${admobAppId}`, with a test default.

## Checklist
A. 1 [x] target 36. 2 [x] minSdk from Flutter (24), smoke on 24 and 34. 3 [x] AAB built by CI (release flow). 4 [x] `com.vedroxlabs.flyaway_ticket`. 5 [x] 1.0.0+1. 6 [x] no debuggable flag. 7 [x] smoke alive; QA attempt 2 pending, not mine. 8 [x] Flutter default. 9 [x] none. 10 [x] chases are bundled, offline play.
B. 11 [x] merged set is the AdMob/UMP set. 12 [x] none of the banned ones. 13 [x] no foregroundServiceType. 14 [x] AD_ID present and declared. 15 [x]. 16 [x]. 17 [x]. 18 [x] no notifications.
C. 19 [x] bootstrap order above. 20 [x] Privacy options tile. 21 [x] banners use `hideInFirstSession`; `AdBreaks` returns early in the first session; no ad on splash. 22 [x] interstitial only in `AdBreaks.leavingResults()` (Results exit), every 3rd completed chase, gap 180 s (`AdBreaks` and `InterstitialPacer(minInterval: 180 s)`), never mid-chase, exceptions swallowed. 23 [x] runs after the player taps a Results exit. 24 [x] banners: Title, District map, Results only, with 32 dp clear space; none on the Chase screen. 25 [x] rewarded: `runRewarded` shows the offer sheet (Watch ad / Not now, equal size, 32 dp apart). Back or a tap outside loads nothing. Then a loading dialog with Cancel (`cancelRewarded`) and a studio_core load timeout. Reward only if `onReward` fired. "No ad right now" if unavailable. 26 [x]. 27 [x] PG. 28 [x] standalone game with 30 chases. 29 [x]. 30 [x] no "click the ad" text.
   - Second Wind is offered on an escape panel on the Chase screen, but it is opt-in and the chase has already ended. No banner or interstitial is ever shown during play. This is consistent with the "no ads on chase screen" rule and with the disclosed wording.
D. 31 [x] data-safety.md matches (device IDs, approximate location, app interactions, crash logs, diagnostics; collected and shared; no accounts). 32 [x] policy names AdMob, covers deletion and has a contact placeholder. 33 [x] policy link in Settings (`StudioSettingsTiles`, `AppConfig.privacyPolicyUrl`). 34 [x]. 35 [x] stars, scores, times, settings and the Daily Wind date, all local. 36 [x] 16+, not Families. 37 [x] adult hero, no mascots. 38 [x] IARC answers drafted. 39 [x]. 40 [x] no accounts.
   - Privacy policy US-state section: diffed against Float Rule's approved text, **identical**. It is also identical to Boiler Shift's. Its opt-out description is valid only once the AdMob US-states message exists (open item H2-3).
   - No child-directed signal: grep of `lib/` and the listing found none. The policy says 16+ and not directed to under 13.
E. 41 [ ] pending uniqueness gate (precheck PASS with conditions). 42 [x]. 43 [x]. 44 [x]. 45 [ ] pending legal gate. 46 [x]. 47 [x] the ad disclosure matches the code, with the first-session wording from the Boiler Shift fix (no banner or interstitial; optional rewarded). 48 [x] one retro game per batch. 49 [x] no placeholder text in the app; `{{...}}` appear only in the draft store files, as release items. 50 [x] PopScope on Play and Results; back on the escape panel is Let it go.
F. 51 [x] "Flyaway Ticket: Pixel Chase" is 27 characters. 52 [x] short description 80/80, full 3,458/4,000. 53 [x]. 54 [x] "Free, with ads" appears only in the body, not the title or icon. 55 [x]. 56 [x] screenshots come from the real renderer (regenerated in 5dab198). 57 [x] 512x512. 58 [x] 1024x500. 59 [ ] email and privacy URL are placeholders (Founder items F-12, F-13). 60 [x].

E41, E45 and F59 are open for external reasons, not defects: the two gates and the Founder items. They must be closed before `ready-to-publish`.

## Defects
None.

## Notes and open release items
- RP-1 privacy policy URL, support email and developer name (F-12, F-13).
- Real AdMob IDs and the US-states message (H2-3). If H2-3 is not set up, rewrite the US-state paragraph before release.
- Signed-AAB re-check of the 9 permissions and targetSdk 36.
- Remove the draft box from the privacy policy before hosting.
- Cosmetic note for QA, from the listing: Title screen ticket art overlaps the tagline at small landscape sizes.
