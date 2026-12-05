---
gate: compliance
app: float-rule
verdict: PASS
reviewer: compliance-gate
date: 2026-12-02
attempt: 4
---

# Compliance gate: Float Rule

## Verdict
**PASS (scoped to `ready-to-publish` only), attempt 4 at 3de2520**: attempt-3 Defect 1 is fixed. studio_core (cd98a9f) now allows only one full-screen ad at a time:
- no interstitial while a rewarded request is loading or showing;
- no rewarded request while an interstitial is showing;
- `cancelRewarded()` disposes a load that completes after cancel.

The Play screen (3de2520) makes the rewarded load modal, with Cancel and `PopScope`, and cancels on solve, Next, Levels, Restart, back and dispose. The opt-in offer, consent gating and test-ID-only handling are unchanged. shaping-steps' and yarn-runway's interstitials keep their rules and gain only a stricter "not while another full-screen ad is in progress" check, and their CI is green. Release preconditions RP-1 to RP-9 still apply before any upload.

_Attempt 3 verdict (superseded):_ **BLOCK (attempt 3, delta check of the rewarded flow at 99e3f6c)**: the on-demand rewarded request can still be loading while the rest of the app carries on. Nothing stops an interstitial, a level change or a screen change during that load. So a rewarded full-screen ad can appear stacked on or right after an interstitial, or pop up on a screen the user has moved to. That is a surprise or back-to-back full-screen ad (checklist C22/C23; AdMob's unexpected-ad rules). The rest of the rewarded change passes: the offer is opt-in, consent is gated, only test IDs are used, late loads are discarded and only one request can run at a time. Fix Defect 1 (platform-core + game-builder), then re-run QA and compliance.

_Attempt 2 verdict (superseded):_ **PASS (scoped to `ready-to-publish` only), attempt 2 at dedd50a (app code as QA-verified at 4fae284)**: the handoff 05/06 changes (new rewarded-offer text, scrollable out-of-hints sheet, corrected `hintsLater` text, colour-blind clue colour, regenerated levels, refreshed listing and screenshots) change no ad placement, no ad gating, no SDK, no permission and no data flow. The opt-in flow is intact, and the listing, Data safety and policy are still consistent. Attempt 1 follows: all 60 items pass or are n/a with a reason, checked against the app at 39cbbe7 (no shipped code changed after the QA-verified b4e880e) and the store package committed by growth-publisher in cf907b2. The code, the merged release manifest, Data safety, the privacy policy and the listing agree with each other. This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced (same scope as `apps/yarn-runway/gates/compliance.md` and the 2026-12-02 decision-log entry).

## Attempt 4 delta check: fixes (a) and (b) (2026-12-02)
- **Scope:** `git diff 99e3f6c 3de2520`. Commits:
  - cd98a9f: studio_core `FullScreenCoordinator` and `cancelRewarded` (handoff 09)
  - 76023bd: QA attempt 6 BLOCK on SnackBar inset, not a compliance item
  - 3de2520: float-rule modal load with Cancel, cancel wiring, and a measured SnackBar margin (handoff 10)

  HEAD is 3de2520. The working tree has only this file and QA attempt 7's untracked `test/qa/qa_ad_loading_overlay_test.dart`. QA attempt 7 is running in parallel and was not read.
- **Unchanged (diff empty):**
  - `ad_unit_ids.dart`
  - `bootstrap.dart`
  - `consent/`
  - studio_core `pubspec.yaml`
  - float-rule `android/`, `pubspec.yaml` and `pubspec.lock`

  So consent-before-ads (C19), test IDs (C29) and permissions (B11 to B13) are as verified before.
- **(a) studio_core, `full_screen_coordinator.dart` and `ads_service.dart`:**
  - `GoogleAdsService` holds a single `FullScreenCoordinator`.
  - `maybeShowInterstitial` returns `false` if `isBusy` (a rewarded request is in flight or an interstitial is showing), checks the pacer, then `tryBeginInterstitial()`.
  - Busy is cleared only in the interstitial's dismissed or failed callbacks, or if `show()` throws, which now returns `false` instead of throwing.
  - `showRewarded` goes through `requestRewarded`. It returns `unavailable` with no load if not ready or busy, so there is no second rewarded request and no rewarded during an interstitial.
  - `RewardedAttempt.onSettled` clears the in-flight state synchronously on every outcome (rewarded, not rewarded, unavailable, cancelled, timeout).
  - `cancel()` before load settles as `cancelled` and makes a later `adLoaded()` return `false`, so the late ad is disposed. Once the ad is showing, `cancel()` is a no-op, which is correct: a displayed ad is not retracted, and the user is not interacting with the app meanwhile.
  - Failure modes fail safe: a stuck busy state means fewer ads, never more.
  - Tests: `full_screen_coordinator_test` (13 cases) and `fake_ads_full_screen_test` (9) cover each direction, cancel, timeout, throw and consent withdrawal mid-load. `FakeAdsService` uses the same coordinator, so app tests exercise the production rules.
- **(b) float-rule `play_screen.dart`:**
  - While `_adLoading` is set, `_AdLoadingOverlay` (a non-dismissible `ModalBarrier` over the whole Scaffold, AppBar included) blocks the board, Undo, Hint, Restart and How to play. It shows "Loading ad…" with **Cancel**.
  - `PopScope(canPop: !loading)` turns system or predictive back into Cancel.
  - `_cancelRewarded()` runs on Cancel, `_onSolved`, `_next` (before `beforeNextLevel`), `_levels`, `_restart` and `dispose()`.
  - Tests in `rewarded_modal_test` cover modal blocking, Cancel with a late load discarded, the three attempt-3 sequences (Watch ad, solve, Next: no overlap; Watch ad, back or leave: no ad over Pack; interstitial showing: rewarded unavailable) and Restart/Levels cancel. `qa_rewarded_inflight_test` passes.
- **Sequences from attempt 3:**
  1. Solving or tapping Next during a load is impossible because the board is blocked. Even if it happened, `_next` cancels and the coordinator refuses the interstitial while busy.
  2. Leaving the screen means back cancels, dispose cancels, and the late load is disposed.
  3. Mid-tap during load is impossible because the screen is modal.

  After a rewarded ad closes, the player must keep solving (the reward is only a hint) before Next can offer an interstitial, so the two are never back-to-back.
- **Opt-in (C25, C30):** unchanged. A request is made only after "Watch ad". The offer text is as in attempt 2. `cancelled` and `notRewarded` show no message, and `unavailable` shows the floating SnackBar.
- **Impact on shaping-steps and yarn-runway:**
  - Both call `maybeShowInterstitial(isFirstSession: false)` from `naturalBreak` / `leftVerdict`, after their own `isFirstSession` early return. That is unchanged and correct.
  - Neither uses rewarded ads, so the only new refusal for them is "an interstitial is already on screen". That is stricter and harmless.
  - `show()` throwing now returns `false` instead of propagating, which is safer.
  - The `AdsService` interface gained `isFullScreenBusy` and `cancelRewarded`. The only implementers are `GoogleAdsService` and `FakeAdsService`. Every test fake in the repo `extends FakeAdsService`, and neither app's `lib/` implements `AdsService`.
  - Pacer, placement, first-session and banner code are unchanged, so their compliance C21 to C24 results stand.
  - CI at 3de2520:
    - app-ci 46896230528 (workflow_dispatch): build and tests success for yarn-runway, float-rule and shaping-steps, plus emulator smoke on API 24 and API 34 for all three.
    - app-ci 46896248051 (PR): build success for all three.
    - starter-ci 46896248250: core, starter app and starter game success.
    - studio-checks 46896248093: success.
- **Checklist changes in attempt 4:** C22 [x] and C23 [x] restored. C19, C25, C29 and C30 [x] re-confirmed. All other items stand as in attempts 1 and 2.

## Attempt 3 delta check: rewarded flow (2026-12-02)
- **Scope:** `git diff dedd50a 99e3f6c`. Commits:
  - a803bc6: studio_core `showRewarded` returns `RewardedResult`, with load/show callbacks and late-ad discard (handoff 07)
  - 602f0a4: QA attempt 5 BLOCK
  - 99e3f6c: float-rule single in-flight guard and "Loading ad…" state (handoff 08)

  Other commits in the range touch other apps, decisions and the registry. The working tree is clean apart from this file. QA attempt 6 is running in parallel and was not read.
- **Unchanged (diff empty):**
  - `packages/studio_core/lib/src/ads/ad_unit_ids.dart`
  - `bootstrap.dart`
  - `consent/`
  - `packages/studio_core/pubspec.yaml`
  - float-rule `android/`, `pubspec.yaml` and `pubspec.lock`

  So permissions (B11 to B13), the startup order and test-ID handling are as verified in attempts 1 and 2. No app or starter outside float-rule calls `showRewarded`. shaping-steps and yarn-runway have no rewarded format.

### Passes
- **Opt-in only (C25):** still passes.
  - The only call site is `_hint()`, after an explicit "Watch ad" (`pop(true)`) in the out-of-hints sheet. The offer text is the attempt-2 wording.
  - `requestRewarded` is now a thin wrapper and never throws.
  - The reward goes through `attempt.earned()` to `store.addHint`, at most once per attempt.
  - When no ad shows, the floating SnackBar appears. "Not rewarded" shows no message.
- **No unsolicited retry or repeat:**
  - `_adLoading` disables Hint (`onPressed: null`) and `_hint()` returns early while it is set, so only one request runs.
  - There is no automatic retry, and no ad request is made without a tap.
- **Consent before ads (C19):**
  - `showRewarded` returns `unavailable` unless `_ready`, which is set only by `initialize()` after `canRequestAds()`.
  - `RewardedAttempt.adLoaded()` re-checks `isReady()`, so an ad that loads after consent is withdrawn (`disable()`) is disposed, not shown.
  - Covered by `consent_withdrawal_test` and `rewarded_attempt_test`.
- **Test IDs only (C29):** `AdUnitIds` is unchanged: test rewarded `ca-app-pub-3940256099942544/5224354917` by default, and real IDs only via `--dart-define` from CI secrets (RP-3). `release_check.py` still rejects an unset `ADMOB_REWARDED_ID`.
- **Late loads (C23, partly):** an ad that loads after the 10 s `RewardedAttempt.defaultLoadTimeout` is disposed, never shown. Before a803bc6 a late load could show at any time, so this is a real improvement. Once loaded, the ad shows at once and has no watch timeout, which is correct.

### Defect found (code path, verified by reading)
During the load window of up to 10 s, the following stay live, from `play_screen.dart` (only Hint reads `_adLoading`):
- the board (`GameWidget`)
- Restart
- the AppBar and system back (no `PopScope`)
- once the chart is solved, the `CompletePanel`'s **Next** and **Levels**

`CompletePanel` *replaces* `_Controls`, so the "Loading ad…" indicator disappears as soon as the chart is solved. `GoogleAdsService.maybeShowInterstitial` checks only `_ready`, a preloaded interstitial and the `InterstitialPacer`. It has no knowledge of an in-flight rewarded request, and the pacer does not count rewarded ads. Leaving the Play screen does not cancel the `RewardedAttempt`, because `showRewarded` has no cancel.

This gives three reachable sequences:
1. **Interstitial, then a stacked rewarded ad:**
   - The user taps Watch ad and fills the last stitch(es). The reveal plays and the indicator is gone. The user taps Next.
   - `AdBreaks.beforeNextLevel` shows an interstitial if one is eligible (not first session, ≥ 90 s, ≥ 2 levels).
   - The rewarded ad finishes loading and `ad.show()` runs, over the interstitial or right after it, on the next level.
   - Result: back-to-back full-screen ads. The second appears while the user is no longer waiting for it.
2. **Rewarded ad on another screen:** the user taps Watch ad, then back or Levels. The rewarded ad appears over the Pack screen, which carries the banner, or over the next level after Next even with no interstitial. The hint is still granted (store-level), but the ad appears with no on-screen cue.
3. **Rewarded ad during play:** the user keeps placing stitches during the load, and the full-screen ad lands mid-tap. This is mitigated by the visible "Loading ad…" label, so it is acceptable on its own once 1 and 2 are fixed. The modal fix below removes it anyway.

The window is bounded (10 s) and fills are usually fast, but sequences 1 and 2 are reachable. Any doubt means BLOCK. This race already existed at attempts 1 and 2, with no timeout at all. I missed it then because I checked only the gating of each ad format separately, not overlap between formats.

### Checklist changes in attempt 3
- **C22** [!]: an interstitial can fire while a rewarded request is in flight (sequence 1).
- **C23** [!]: a rewarded full-screen ad can appear on a screen or level the user moved to (sequences 1 and 2).
- **C19, C25, C29** [x], re-confirmed above.
- Every other item is unchanged from attempts 1 and 2. The store package is untouched in this range. The listing's "you can choose to watch an optional ad for another hint when one is available" stays accurate after the fix.

## Attempt 2 re-check (2026-12-02)
- **Scope:** head dedd50a (QA attempt 4 PASS at 4fae284; c051486 listing and screenshot refresh; uniqueness attempt 3). The working tree is clean apart from this file.
  - `git diff --stat cf907b2 HEAD` under `apps/float-rule/app/lib` touches only:
    - `strings.dart` (offer and out-of-hints text; unused `hintsFull` removed)
    - `play_screen.dart` (hint sheet layout)
    - `board_component.dart` and `stitch_palette.dart` (clue colour per palette)
    - `verifier.dart` (offline level-similarity check)
  - Assets: 35 level files (`level_*.json` and `index.json`).
- **No ad or permission change:**
  - `git diff --stat b4e880e HEAD -- apps/float-rule/app/android apps/float-rule/app/pubspec.yaml apps/float-rule/app/pubspec.lock packages/studio_core` is empty, so the merged manifest inputs are identical to the CI-verified release manifest of attempt 1 (job 143252580561).
  - app-ci run 46825245118 at 4fae284 skipped `release-manifest` and `release-guard` (dispatch-only, `app-ci.yml:186`). B11 to B13 therefore stand on the unchanged inputs. Build and emulator smoke tests on API 24 and API 34 succeeded.
  - `git diff b4e880e HEAD -- apps/float-rule/app/lib | grep -E "ads|Ads|Banner|interstitial|Rewarded|google_mobile|session|adsAllowed"` finds nothing. `ad_breaks.dart`, `rewarded_hint.dart`, `pack_screen.dart`, `main.dart` and `progress_store.dart` are untouched. No new imports and no network.
- **Ad-offer wording (C25, C30):** the new text "Watch an optional ad for another hint, or keep solving with logic. You can hold up to 5 hints." passes.
  - It says plainly that it is an ad and optional, and states the reward and the cap. The no-ad path is presented as equal.
  - There is no click incentive, and the button is still "Watch ad" with the video icon.
- **Opt-in flow (C25):** unchanged in logic.
  - The offer appears only with 0 hints, after L3, with ads ready, and below the cap (`canOfferRewardedHint`).
  - "Not now" pops `false`. Dismissing the sheet (scrim tap, drag or back) pops `null`. Only "Watch ad" pops `true` and calls `requestRewarded`.
  - The sheet now has `isScrollControlled` with a `SingleChildScrollView`, and an `OverflowBar` stacks the buttons. Both choices stay reachable at 1.3x text (QA `qa_hint_sheet_test`, 16 cases).
  - The reward is still granted through `store.addHint`, and the no-fill SnackBar is unchanged.
- **Attempt-1 note 1 is resolved:** `hintsLater` now reads "Hints are used up. Keep solving with logic: count the gaps." This is accurate, because hints are never regenerated.
- **Listing (E47, F51–F60):**
  - The title, short description (77/80), target audience (16–17, 18+), IARC and release notes are unchanged.
  - Full description 2,537/4,000 (measured).
  - The new hint sentence, "you can choose to watch an optional ad for another hint when one is available, holding up to 5", matches the code and the in-app text.
  - The quoted motif names exist and are unique among the 60 level names: Fir L2, Rain & Moss L7, Pine & Leaf L20, Fir & Snowflake L13.
  - The screenshot captions match the level files (L12 Lattice & Bird, L25 Twig & Moss, L45 Ripple & Cross II, L8 Ladder & Chain).
  - The 7 screenshots are 1080x1920 RGB. I viewed `06-colour-blind.png`: a real Play screen, no ad slot, black clue numbers. The feature graphic and icon are unchanged.
- **Data safety and policy (D31, D32):** `store/data-safety.md` and `store/privacy-policy.md` are unchanged since cf907b2. They are still accurate: no data type, SDK, permission, storage key or ad rule changed. The policy's rewarded description ("you may choose to watch a rewarded video ad to receive one hint ... 'Not now' closes the offer") still matches.
- **Content (D37, E42, E46):** the regenerated levels have botanical and geometric names only (for example Wave & Pine, Ladder & Snowflake, Chain & Ring). There are 60 files with 60 unique names, and nothing aimed at children. QA re-ran `--verify` (OK).
- All attempt-1 results below stand, except where they are updated by this section. Release preconditions RP-1 to RP-9 are unchanged.

## Scope and code state (attempt 1)
- HEAD is cf907b2 (growth-publisher: store files, screenshots, a screenshot harness and board update). `git diff --stat 39cbbe7 HEAD -- apps/float-rule/app/{lib,android,assets,pubspec.yaml,pubspec.lock} packages` is empty. The only app-tree addition is `app/test_store/store_screenshots_test.dart`, which sits outside `lib/` and is not compiled into the release.
- `git diff b4e880e 39cbbe7` touches only `gates/qa.md`, so app-ci run 46820436214 (head b4e880e) is evidence for the current code.
- `packages/studio_core` has no changes since c35dd1d, where yarn-runway's compliance verified consent and ads ordering. I re-read `bootstrap.dart` anyway.
- Lockfile: `google_mobile_ads` 9.2.0, `shared_preferences` 2.5.6, `url_launcher` 6.3.3. These are the same SDK versions as yarn-runway, so the Data-safety basis carries over.

## Treatment of account-dependent items (same framing as yarn-runway / shaping-steps)
These items can only be completed once the Founder creates accounts or reviews text:
- the public privacy-policy URL
- the support email and developer name
- real AdMob IDs and UMP messages
- the upload key
- Play Console declarations
- human review of the policy

They are **release preconditions, not defects**. They are enforced mechanically:
- CI job `release-guard (float-rule)` (143252580728, run 46820436214) concluded `failure`, as designed. It flagged `PRIVACY_POLICY_URL`, `ADMOB_APP_ID`, `ADMOB_BANNER_ID`, `ADMOB_INTERSTITIAL_ID` and `ADMOB_REWARDED_ID` as unset, and the release build as signed with the debug key.
- A compliance re-run against the signed AAB is mandatory before any upload.

### Release preconditions (all must be evidenced in the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release build (`--dart-define=PRIVACY_POLICY_URL=...`; `AppConfig` still defaults to `https://example.com/privacy`). The "Draft status" box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in `store/privacy-policy.md` and `store/listing.md`.
- **RP-3** The real AdMob App ID and the banner, interstitial **and rewarded** unit IDs come only from CI secrets. Nothing is committed.
- **RP-4** The release is a signed AAB using an upload key from CI secrets. `build.gradle.kts` still signs release with the debug key. The keystore is never committed.
- **RP-5** AdMob Privacy & messaging has a published GDPR message (EEA/UK/CH) **and** a US states regulations message. The policy's US-state opt-out paragraph is only true with the latter.
- **RP-6** Play Console declarations match the store files:
  - Data safety as in `store/data-safety.md`
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers as in `store/listing.md`
  - Advertising ID: yes (advertising and analytics)
  - No foreground-service declaration is needed (see B13)
- **RP-7** The release week has ≤ 3 releases, and the release is **not on the same day as `shaping-steps` or `yarn-runway`** (same craft niche, so portfolio spam risk). Recommendation: put float-rule in a different week from the other two knitting apps, or at least space them several days apart.
- **RP-8** The future release/upload CI job must `needs:` the `release-guard` job, or run `python3 scripts/release_check.py float-rule` as a step before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews `store/privacy-policy.md` once, including the section marked **HUMAN REVIEW REQUIRED** ("US state privacy rights"). The review is recorded in `studio/decisions/`.

## Checklist results
Policy checks (2026-12-02):
- The Play Policy Center index (play.google.com/about/developer-content-policy/) could not be fetched: the fetch tool reported that robots.txt was unreachable. yarn-runway's check that day hit the same problem.
- Checked the same day instead:
  - Play Console Help "Target API level requirements" (answer 11926878): new apps and updates must target API 36 from 2026-08-31. The optional extension ran to 2026-11-01 and has expired.
  - Play Console Help "Foreground service requirements" (answer 13392821): the declaration is triggered by declared foreground service *types* (Android 14+), not by the plain `FOREGROUND_SERVICE` permission.
  - AdMob "Google Play data disclosure" for the Mobile Ads SDK: IP address (approximate location), user product interactions, diagnostics, and device and account identifiers. All are collected and shared for advertising, analytics and fraud prevention, and encrypted in transit.

### A. Technical / platform
1. [x] targetSdk 36 (Flutter 3.50.1 default `flutter.targetSdkVersion`; CI uses `FLUTTER_VERSION: 3.50.1`). This meets Play's API 36 requirement *(checked 2026-12-02)*. Re-confirm with `apkanalyzer manifest target-sdk` on the AAB (RP-6/pre-upload).
2. [x] `minSdk = flutter.minSdkVersion` (24, the starter value). Emulator smoke tests passed on API 24 (job 143254321504) and API 34 (job 143254321506).
3. n/a: there is no release AAB until an upload key exists (RP-4). The release APK builds in CI (51.9 MB).
4. [x] `com.vedroxlabs.float_rule` (namespace and applicationId). This is the only legal form of the hyphenated slug, and it is new. The Gradle template `// TODO` comment is not user-visible.
5. [x] `1.0.0+1`, wired to `flutter.versionCode` and `flutter.versionName`.
6. [x] No `android:debuggable` in the main manifest, and no debug banner. The `INTERNET` permission in `src/debug/AndroidManifest.xml` is debug-only. `lint { checkReleaseBuilds = false }` is the studio tooling workaround and has no policy effect.
7. [x] `gates/qa.md` attempt 2 is PASS: 87 tests, app alive after 20 s on API 24 and API 34, and no ANR path.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. `MainActivity` is a bare `FlutterActivity`. `grep -rnE "MethodChannel|dart:io|http" lib/` finds only the `example.com` policy-URL default.
10. [x] All 60 levels are bundled assets. Offline launch was verified by QA. Ads (and the rewarded offer) are absent offline. The rewarded path shows "No ad available right now, try again later" and grants nothing.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has 9 permissions:
    - `AD_ID`
    - `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (signature-level, from androidx.core)
    - `INTERNET`
    - `FOREGROUND_SERVICE`
    - `ACCESS_NETWORK_STATE`
    - `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`
    - `ACCESS_ADSERVICES_ATTRIBUTION`
    - `ACCESS_ADSERVICES_TOPICS`

    All come from the ads SDK and its androidx dependencies. The app's own manifest declares no `uses-permission`. The set is identical to yarn-runway's verified set.
    - Source: I read job 143252580561 ("release-manifest (float-rule)", success) myself with `gh api .../actions/jobs/143252580561/logs`. That step prints `apkanalyzer manifest permissions` for `app-release.apk` verbatim.
    - The artifact zip (id 15575756296) is listed by the API, but its download redirects to `productionresultssa2.blob.core.windows.net`. The egress proxy refuses that host (HTTP 403), so I used the log instead.
12. [x] None of the prohibited permissions are present: no location, SMS, call log, contacts, camera, microphone, all-files storage, accessibility, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES`, exact alarm, or `RECEIVE_BOOT_COMPLETED`. The manifest's `<queries>` block is only Flutter's `PROCESS_TEXT` intent, not package visibility.
13. [x] No `foregroundServiceType` and no `FOREGROUND_SERVICE_<TYPE>`. The CI components grep (`<service|foregroundServiceType|<receiver|<provider`) shows `<service` at lines 169, 242, 248, 255 and 406, none typed. The plain `FOREGROUND_SERVICE` permission comes from a library. No Play FGS declaration is required *(checked 2026-12-02)*.
14. [x] `AD_ID` is present. Data safety declares "Device or other IDs". The Advertising ID declaration is "yes" (RP-6).
15. [x] No background work of our own.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: no notifications and no `POST_NOTIFICATIONS`.

### C. Ads policy
19. [x] Startup order and ads access:
    - `main.dart` calls `lockPortrait()` and `runApp`, then `StudioBootstrap(services).run()`. The order inside it is: session start, UMP `gatherConsent`, `canRequestAds()`, then `ads.initialize()`.
    - `grep -rnE "google_mobile_ads|MobileAds" lib/` finds nothing. Ads are reached only through studio_core:
      - `BannerSlot` (`PackBanner`)
      - `AdsService.maybeShowInterstitial` (`AdBreaks.beforeNextLevel`)
      - `AdsService.showRewarded` (`requestRewarded`)
    - Covered by `test/qa/qa_startup_order_test.dart` and `ads_policy_test`.
20. [x] Settings embeds `StudioSettingsTiles`. It shows the privacy-policy link, a Privacy options tile whenever `isPrivacyOptionsRequired()` is true, and licences. `applyConsent()` turns ads off immediately on withdrawal.
21. [x] The first screen is Menu, which never shows an ad. No ad of any kind appears before L3 is finished (`ProgressStore.adsAllowed`). There is no splash or loading ad. The "Casting on…" loading state has no ad.
22. [x] There is exactly one interstitial placement: Complete → Next (a natural break after the level is solved).
    - `AdBreaks.beforeNextLevel` requires all of the following:
      - `adsAllowed`
      - not `isFirstSession`, read lazily on every call
      - ≥ 2 levels since the last interstitial
      - the shared `InterstitialPacer`: ≥ 90 s, first session refused again
    - It never runs on launch, on exit, on back, or during play.
23. [x] The interstitial follows the user's own Next tap on a finished chart. It never fires mid-chart or mid-input. QA probed double-tapping Next.
24. [x] The banner appears only on the Pack screen, as `bottomNavigationBar`, and only when `adsAllowed && ads.isReady`.
    - Layout from top to bottom: the 32 dp `bannerGap`, a 1 dp divider, the ad, then the `SafeArea` nav-bar inset.
    - The level grid scrolls above it with 16 dp padding, so the nearest tile is at least 48 dp from the ad.
    - No FAB or button is pinned next to it. The AppBar back button is at the top.
    - The children are stable, so rebuilds do not re-request ads.
    - Menu, Play, Complete and Settings have no banner (QA ad table).
25. [x] Rewarded ads are opt-in, clearly labelled, and grant the reward:
    - The offer appears only when the player taps Hint with 0 hints, after L3, with ads ready and below the 5-hint cap.
    - The bottom sheet reads "Out of hints / Watch a short ad to get 1 hint. You can hold up to 5." with "Not now" and an "ondemand_video" "Watch ad" button.
    - `onReward` calls `store.addHint` (persisted). The reward is honoured even if it arrives late.
    - With no fill, the SnackBar appears and no hint is granted.
    - Covered by `rewarded_hint_test` and `app_test`.
26. [x] No ads outside the app.
27. [x] `RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg)` is set in studio_core `GoogleAdsService.initialize`.
28. [x] The ads are secondary: the app is a full deduction puzzle with 60 verified levels.
29. [x] Test IDs are the defaults: the manifest App ID `ca-app-pub-3940256099942544~3347511713` and `AdUnitIds` test banner, interstitial and rewarded. Real IDs come only from CI env and secrets. `release_check.py` rejects all four when unset (RP-3).
30. [x] No click-inducing copy. `grep -rniE "click (the|an|on) ad|tap the ad" lib/` finds nothing. "Watch ad" is a reward offer, not a click incentive.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` matches the code and Google's SDK disclosure *(checked 2026-12-02)*:
    - Data types: approximate location (IP), app interactions, crash logs and diagnostics, and Device or other IDs.
    - All types are collected and shared, Required, and declared for all three purposes. Encrypted in transit.
    - No account. Not in Families, audience 16+.
    - The deletion answer is "No", with the reason given. This is consistent with the policy.
    - Rewarded adds no type, which is correct: the reward is a local counter.
    - The local-data table matches `progress_store.dart` keys (`float_rule.stars/hints/work/sound/colour_blind`) and `studio.session_count`.
    - The permission list matches B11 exactly.
    - UMP adds no type (same conclusion as for shaping-steps and yarn-runway).
    - **Account identifiers** are mapped to Device or other IDs.
32. [x] `store/privacy-policy.md`:
    - It names Google AdMob / Mobile Ads SDK and lists the same four data groups.
    - It states no developer collection and lists the local storage.
    - It discloses Android Auto Backup and covers deletion routes.
    - Its consent wording is correct ("may still show ... limited ads").
    - It describes the three ad formats, the "nothing before level 3" rule, and "never in your first session" for full-screen ads, all of which match the code.
    - The US-state section concedes possible sale/sharing and is marked for human review (RP-9, RP-5). The URL and contact are RP-1/RP-2.
33. [x] The Settings → "Privacy policy" tile comes from `StudioSettingsTiles` and opens `services.privacyPolicyUrl`. The `example.com` default is blocked for release by `release_check.py` (RP-1, RP-8).
34. [x] Our code collects nothing. There are no text fields and no network calls. Analytics events (`app_start`, `level_end` {level, stars}) go to `DebugAnalyticsService`, which prints only.
35. [x] Local data is non-sensitive: stars, hints, one work-in-progress chart, sound and palette settings, the session counter and UMP state.
    **Auto Backup (`allowBackup` unset): accepted**, for the same reasons as yarn-runway and shaping-steps:
    - the data is non-sensitive;
    - it goes to the user's own Google backup;
    - we cannot access it;
    - it is disclosed in the policy;
    - restoring it can only skip ad-free onboarding, which loosens no user protection.
36. [x] `listing.md` Target audience is "16–17, 18+ (pilot decision: 16+ ...; not in the Families programme)". The privacy policy (Children) and Data safety (Families row) both say 16+. `grep -niE "13\+|13–15|teen|kid|child" store/*.md` finds only the policy's "not directed to children under 13" sentence.
37. [x] The theme is clearly adult or teen, with no characters, mascots or cartoon style. It uses the colourwork vocabulary of floats, stitches and charts, on a muted indigo, cream and rust palette. The level names are botanical and geometric (Fir, Rain & Moss, Snowflake & Fern). I viewed:
    - `store/icon-512.png`
    - `store/feature-graphic.png`
    - `screenshots/02-motif-complete.png`
    - `screenshots/07-packs.png`

    The concept targets adult crafters and logic-puzzle players.
38. [x] IARC answers are drafted in `listing.md`, all "none" (Everyone / PEGI 3 expected). Stars and hints have no random rewards and no loot boxes. Contains ads: yes, PG max. This is consistent with a 16+ *target audience*, which is a separate declaration.
39. [x] No sensitive category. It is a puzzle game with no simulated gambling.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (not run yet; the pre-check was PASS). Compliance view: float-rule is a Game/Puzzle with a deduction mechanic, unlike the two knitting *utilities* (shaping-steps, yarn-runway). I see no template-farm signal. Listing similarity per growth-publisher: 0.18 vs yarn-runway and 0.28 vs shaping-steps. Shipping needs a unanimous `gate_status.py` PASS.
42. [x] 60 levels against a minimum quota of 50. They are generated by the studio's own `gen_levels.dart`, verified unique and solvable by line logic (QA re-ran `--verify`), and use original motifs. Nothing is scraped. All 60 level names are unique.
43. [x] Not a webview or thin template.
44. [x] No impersonation. Competitor names appear only in internal notes in `listing.md`, not in the description, title or graphics.
45. Deferred to the legal gate (not run yet). ASSETS.md lists every asset as original. The Material Icons CC BY 4.0 credit appears in Credits and on the licence page.
46. [x] No inappropriate content.
47. [x] Every description claim maps to shipped, tested code. I spot-checked:
    - the tap cycle
    - Undo, Restart and "How to play" (`play_screen.dart:161-173, 269`)
    - 3 free hints, cap 5, rewarded only after L3 "when one is available"
    - 40/90-star unlocks
    - the ad caps
    - the colour-blind palette

    The copy says "small repeating bands", not "pictures", as the spec requires.
48. [x] Not scheduled (RP-7).
49. [x] No placeholder or debug text in the UI. The only placeholder is the guarded policy URL. Note 1 covers a copy inaccuracy that is not a placeholder.
50. [x] Back behaviour is OK (QA attempt 1 probes are still valid: tutorial open, reveal, after Next, double Next).

### F. Store listing metadata
51. [x] "Float Rule: Colourwork Logic" is 28/30 characters (en-US variant 27/30), with no stuffing, emoji or ALL CAPS.
52. [x] Short description 77/80 (measured). Full description 2,535/4,000 (measured; 2,537 at attempt 2).
53. [x] No other brands or people in the metadata. The SDK vendor is named only in the policy and Data safety.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body (same as yarn-runway).
55. [x] No testimonials.
56. [x] 7 screenshots at 1080×1920, 24-bit RGB, rendered from real app widgets with real level files. They show no ad slots and no device frames. They have no status bar, which Play does not require.
57. [x] `store/icon-512.png` is 512×512, RGB, original (ASSETS.md), and unlike system icons.
58. [x] `store/feature-graphic.png` is 1024×500, RGB, with no alpha.
59. [x] Game → Puzzle, and the tags are accurate. Email and URL are RP-1/RP-2.
60. [x] Release notes are accurate (60 charts, three packs, offline, local progress). The rating and audience match D36–D38.

## Evidence
- `git log`: cf907b2 (store) on top of 39cbbe7 (QA PASS). `git status --short` is clean.
- `git diff --stat 39cbbe7 HEAD -- apps/float-rule/app/{lib,android,assets,pubspec.*} packages` is empty. `git diff --stat b4e880e 39cbbe7` changes only `gates/qa.md`. `git diff --stat c35dd1d HEAD -- packages/studio_core` is empty.
- Files inspected:
  - `app/android/app/src/main/AndroidManifest.xml`: no `uses-permission`, `screenOrientation="portrait"`, App ID placeholder `${admobAppId}`, no `allowBackup`.
  - `android/app/build.gradle.kts`: test App ID default, Flutter SDK levels, release signed with the debug key.
  - `src/debug/AndroidManifest.xml`, `MainActivity.kt`, `pubspec.yaml`, `pubspec.lock`.
  - `lib/main.dart`, `lib/app/app_config.dart`, `lib/app/orientation.dart`, `lib/app/strings.dart`.
  - `lib/features/ads/ad_breaks.dart`, `lib/features/ads/rewarded_hint.dart`.
  - `lib/features/pack/pack_screen.dart` (PackBanner), `lib/features/play/play_screen.dart:66-150`, `lib/features/play/complete_panel.dart`.
  - `lib/features/settings/settings_screen.dart`, `lib/features/progress/progress_store.dart`.
  - `packages/studio_core/lib/src/bootstrap.dart`, plus a grep of `ads_service.dart`, `banner_slot.dart`, `interstitial_pacer.dart`, `ad_unit_ids.dart`, `session_tracker.dart` and `settings/`.
- `gh api repos/.../actions/runs/46820436214`: head b4e880e, conclusion `failure` because of release-guard only. Jobs:
  - detect: success
  - build: success
  - release-manifest: success
  - **release-guard: failure** (placeholders and debug signing, as designed)
  - emulator-smoke API 24 and API 34: success
- `gh api .../actions/jobs/143252580561/logs`: "Built build/app/outputs/flutter-apk/app-release.apk (51.9MB)", the permission list above, and components with no `foregroundServiceType`.
- `gh api .../actions/artifacts/15575756296/zip`: refused by the egress proxy (blob host, HTTP 403). The log was used instead, as above.
- `gh api .../actions/jobs/143252580728/logs`: the release-guard failure reasons quoted above.
- Store files read: `data-safety.md`, `privacy-policy.md`, `listing.md`. PNG IHDR: icon 512×512, feature graphic 1024×500, 7 screenshots at 1080×1920, all colour type 2 (RGB).
- WebFetch 2026-12-02: Play Policy Center index (robots unreachable), Play Console Help 11926878 and 13392821, and the AdMob Play data disclosure page.

## Defects (required if not PASS)
None open. Attempt-3 Defect 1 was **resolved in attempt 4** (cd98a9f + 3de2520; see the attempt-4 section). Its original text is kept below for the record.

1. **(Resolved) A rewarded ad can overlap or follow an interstitial and can appear on a screen the user has left (attempt 3, C22/C23).**
   - **What is wrong:** during the rewarded load window, nothing stops the user from finishing the chart and tapping Next (an interstitial can fire, and the rewarded ad then shows over or after it), or from leaving the Play screen (the rewarded ad then shows on Pack or the next level). The "Loading ad…" indicator vanishes when the Complete panel replaces the controls.
   - **Remediation, all three required:**
     - **(a) platform-core, `packages/studio_core/lib/src/ads/ads_service.dart` and `rewarded_attempt.dart`:**
       - Track a single "full-screen busy" state in `GoogleAdsService`. It is set from the start of `showRewarded` until its `RewardedAttempt.result` completes, and while an interstitial is showing (from `show()` until dismissed or failed).
       - `maybeShowInterstitial` returns `false` while busy.
       - `showRewarded` returns `RewardedResult.unavailable` while an interstitial is showing.
       - Add cancellation: give `RewardedAttempt` a `cancel()` that settles the attempt as `unavailable` and makes a later `adLoaded()` return `false`, so the ad is disposed. Expose it from `showRewarded`, for example via an optional `bool Function() stillWanted` checked in `adLoaded()`, or a returned handle.
       - Unit tests: (i) interstitial refused while a rewarded request is in flight; (ii) rewarded refused while an interstitial is showing; (iii) a load arriving after `cancel()` is disposed and not shown.
     - **(b) game-builder, `apps/float-rule/app/lib/features/play/play_screen.dart`:** make the loading state modal.
       - While `_adLoading` is set, block board input, Restart and the overflow and How-to-play actions (for example an `AbsorbPointer` or `ModalBarrier` over the body, showing "Loading ad…" with a **Cancel** button).
       - Wrap the screen in `PopScope(canPop: !loading)`. Back while loading equals Cancel.
       - Cancel, and `dispose()`, cancel the in-flight attempt through (a).
       - Do not let the chart reach Complete/Next while loading; this follows from the input block.
       - Widget tests with a fake `AdsService` whose load never completes: board taps ignored, back cancels, a load completing after cancel shows nothing, and no `maybeShowInterstitial` call during loading.
     - **(c) QA:** extend `qa_rewarded_inflight_test.dart` with sequences 1 and 2 from the attempt-3 section, then re-run QA. Then send compliance attempt 4 as a delta check of (a) and (b).
   - **Owner:** platform-core (a), game-builder (b), qa (c).

## Notes
1. **(Resolved in attempt 2, 17ace93.)** **In-app copy inaccuracy (non-blocking, owner: game-builder, two-way door):** `Strings.hintsLater` reads "Hints come back as you play further. Try counting the gaps."
   - The sheet shows this text when a player with 0 hints cannot be offered an ad: before L3, or when ads are not ready.
   - Nothing in the code regenerates hints. The only source is the rewarded ad (`addHint` has one caller), so for a player who never has ads ready (offline, or no consent possible) hints never come back.
   - This is not a Play policy or listing issue, because the listing only claims "You start with 3 hints", so it does not block.
   - Fix it in the next build touch, for example: "No hints left for now. Try counting the gaps." The unused `Strings.hintsFull` can be removed at the same time.
2. **First-session banner:** the Pack banner does not use `hideInFirstSession`, so a player who finishes L3 in their first session can see the Pack banner in that session. This complies with C21 (Menu is the first screen and is ad-free) and with the studio rule, which is about interstitials only (decision log, 2026-12-02). The policy and listing only promise "no full-screen ad in the first session", which is accurate.
3. **Empty banner area on no-fill:** the 32 dp gap and divider show once ads are ready, even if the banner gets no fill. This is cosmetic only.
4. **App-tree addition after QA:** growth-publisher's `app/test_store/store_screenshots_test.dart` was added in cf907b2. It is not compiled into the app. QA may want to confirm that `flutter analyze` is still clean at cf907b2 (the listing says it is).
5. **Portfolio:** float-rule is the third knitting-niche app from the same developer. Different Play category and mechanic, and a deliberately different palette and title pattern. Template-farm risk belongs to the uniqueness gate. The Orchestrator must keep release-day separation from both shaping-steps and yarn-runway (RP-7).
6. **Before upload:** run a further compliance attempt against the signed release AAB with RP-1 to RP-9 evidenced. It must include:
   - apkanalyzer permissions and target-sdk that match B11/A1 (download the artifact from an environment that can reach GitHub's blob storage, or print it in the log as now)
   - a passing `release_check.py`
   - fresh target-API and Data-safety policy checks
7. **Commit:** the attempt-2 edits to this gate file are uncommitted. The Orchestrator commits them.
10. **Attempt 4 portfolio note:** the full-screen coordinator now ships in studio_core for shaping-steps and yarn-runway. CI is green for both (builds, tests, emulator smoke). Their next QA or pre-upload compliance pass should cite cd98a9f as the studio_core version they were checked against. No compliance re-run is needed for them now: the change only adds a refusal and does not alter placement, pacing or first-session rules.
9. **Attempt 3 portfolio impact:** fix (a) changes shared studio_core interstitial gating. shaping-steps and yarn-runway have no rewarded format, so for them the "busy" state is never set by a rewarded request. Their QA should still re-run the studio_core tests when they pick up the change.
8. **Outside float-rule (attempt 2):** 65100e4 re-encoded the yarn-runway and shaping-steps store PNGs to RGB (growth-publisher calls it lossless). Their compliance F56–F58 results cite PNG headers only, so this does not reopen them. A quick visual check is still prudent at their pre-upload compliance attempt.
