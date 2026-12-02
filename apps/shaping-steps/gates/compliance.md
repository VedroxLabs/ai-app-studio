---
gate: compliance
app: shaping-steps
verdict: PASS
reviewer: compliance-gate
date: 2026-12-02
attempt: 2
---

# Compliance gate: Shaping Steps

## Verdict
**PASS (scoped to `ready-to-publish` only)**: all four attempt-1 defects are fixed and independently verified at head 2d79930. This PASS is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB with RP-1 to RP-10 evidenced.

## Treatment of account-dependent items (unchanged from attempt 1)
Some items can only be met once the Founder creates accounts or reviews text:
- the public privacy-policy URL
- the support email and developer name
- real AdMob IDs and UMP messages
- the upload key
- the Play Console declarations
- human review of the policy

These are **release preconditions**, not defects. The pipeline target is `ready-to-publish`, and no app-team agent can satisfy them. They are mechanically enforced in two ways:
- `scripts/release_check.py` fails today on placeholder URL, test IDs and debug signing (verified below).
- A compliance re-run against the signed AAB is mandatory before upload.

Anything about the app's own code, layout, copy or manifest followed "any doubt → don't ship".

### Release preconditions (all must be evidenced in the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL is in the listing, in Play Console, and in the release build (`--dart-define=PRIVACY_POLICY_URL=...`). The "Draft status" box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in `store/privacy-policy.md` and `store/listing.md`.
- **RP-3** The real AdMob App ID and unit IDs come only from CI secrets. Nothing is committed.
- **RP-4** The release is a signed AAB built with an upload key from CI secrets. Today `build.gradle.kts` still signs release with the debug key. The keystore is never committed.
- **RP-5** AdMob Privacy & messaging has a published **GDPR message** (EEA/UK/CH) **and a US states regulations message**. The policy's US-state opt-out paragraph is only true with the latter.
- **RP-6** Play Console declarations match the store files:
  - Data safety
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers
  - Advertising ID: yes, for advertising and analytics
  - No foreground-service declaration is needed (see B13).
- **RP-7** The release week has ≤ 3 releases, and the release is not on the same day as `yarn-runway`.
- **RP-8** The future release/upload CI job must `needs:` the `release-guard` job, or run `python3 scripts/release_check.py shaping-steps` as a step before `flutter build appbundle`, so it cannot build on a failed guard. Today the guard is a standalone dispatch job, and a local `flutter build appbundle --release` is not blocked.
- **RP-9** The Founder or counsel reviews `store/privacy-policy.md` once, including the section marked **HUMAN REVIEW REQUIRED** ("US state privacy rights"). The review is recorded in `studio/decisions/`.
- **RP-10** growth-publisher replaces the stale "Manifest permissions: **unverified**" line in `store/data-safety.md` ("Must stay consistent with") with the verified nine-permission list below. This is a housekeeping fix: no Data safety answer changes.

## Checklist results
Policy checks (2026-12-02):
- The Play Policy Center index (play.google.com/about/developer-content-policy/) still could not be fetched (robots.txt unreachable in attempt 1).
- Checked instead:
  - Play Console Help "Target API level requirements" (answer 11926878): API 36 is required from 2026-08-31.
  - Play Console Help "Foreground service requirements" (answer 13392821): the declaration is triggered by the foreground service *types* declared when targeting Android 14+, not by the plain permission.
  - AdMob "Google Play data disclosure" (re-read in attempt 1, same day).

### A. Technical / platform
1. [x] targetSdk 36 (Flutter default, `FlutterExtension.kt:34`). This meets Play's API 36 requirement *(checked 2026-12-02)*.
2. [x] minSdk 24, the starter value. QA's CI emulator runs passed on API 24 and 34.
3. n/a: no release AAB until an upload key exists (RP-4). The release APK builds in CI (run 46811267813).
4. [x] `com.vedroxlabs.shaping_steps`. This is the only legal form of the hyphenated slug. It is new.
5. [x] `1.0.0+1`, wired to `flutter.versionCode`/`versionName`.
6. [x] No `android:debuggable`, and `debugShowCheckedModeBanner: false`. The new `lint { checkReleaseBuilds = false }` is a build-tooling workaround with no policy effect. Debug signing is covered by RP-4/RP-8.
7. [x] `gates/qa.md` attempt 4 is PASS.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading.
10. [x] Fully local, and ads are simply absent offline.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has these 9 permissions, all from libraries, none declared by the app:
    - `AD_ID`
    - `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (androidx.core, signature-level)
    - `INTERNET`
    - `FOREGROUND_SERVICE`
    - `ACCESS_NETWORK_STATE`
    - `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`
    - `ACCESS_ADSERVICES_ATTRIBUTION`
    - `ACCESS_ADSERVICES_TOPICS`

    All come from the ads SDK and its androidx dependencies, which is within item 11's "any the ads SDK merges in". I verified this myself from the CI job log (not only QA's summary), and confirmed that `apps/shaping-steps/app/android`, `pubspec.yaml` and `pubspec.lock` are unchanged between the inspected sha d5d1d6e and head 2d79930.
12. [x] None of the prohibited permissions are present: no location, SMS, call log, contacts, camera, microphone, all-files storage, accessibility, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES`, exact alarm, or `RECEIVE_BOOT_COMPLETED`.
13. [x] There are no `FOREGROUND_SERVICE_<TYPE>` permissions and no `foregroundServiceType` attribute in the merged manifest (the grep over all 5 `<service>` elements is empty). The plain `FOREGROUND_SERVICE` comes from a library (androidx.work via play-services-ads) and is not used by app code. Per answer 13392821, no Play foreground-service declaration is required *(checked 2026-12-02)*.
14. [x] `com.google.android.gms.permission.AD_ID` is present. Data safety declares Device or other IDs. The Advertising ID declaration is "yes" (RP-6).
15. [x] No background work of our own. Keep-screen-on is window-scoped.
16. [x] No IMEI, serial or MAC.
17. [x] No accessibility APIs.
18. n/a: no notifications, and no `POST_NOTIFICATIONS`.

### C. Ads policy
19. [x] `main.dart` uses `StudioBootstrap.run()`. The sequence is: session start, then UMP `gatherConsent`, then `canRequestAds()`, then `ads.initialize()`. The bootstrap additions only register licences locally. The app never imports `google_mobile_ads`.
20. [x] The Privacy options tile shows when UMP reports it is required, and it applies withdrawal immediately.
21. [x] No banner on the first screen of the first session (`home_screen.dart`, `enabled: !session.isFirstSession`). No splash ads.
22. [x] Interstitials appear only after save or after leaving a completed Work mode. Never in the first session. 90 s cap.
23. [x] Both triggers follow navigation the user started.
24. [x] **Fixed (attempt-1 Defect 1).**
    - **Home:** divider above the banner. The FAB is wrapped in 16 dp padding on top of the Scaffold's 16 dp margin, so it sits at least 32 dp above the banner. The empty state has 48 dp bottom padding.
    - **New plan:** divider. The scroll view's 40 dp bottom padding keeps Make plan at least 32 dp above the banner.
    - **Plan result:** the banner moved into the scrolling header, after the Stitch check card, with 24 dp + divider + 24 dp above it and 24 dp below. Nothing tappable is adjacent. The pinned action bar has no ads, and its divider + 24 dp top padding keeps the buttons at least 24 dp from the banner wherever it scrolls.
    - `BannerSlot` is now `AutomaticKeepAlive`, so scrolling does not trigger new ad requests and there is no user-driven refresh faster than 30 s.
    - `test/ad_spacing_test.dart` and `test/qa_banner_scroll_test.dart` ran locally: 9/9 passed.
25. n/a: no rewarded ads.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg`.
28. [x] Real standalone utility.
29. [x] Test IDs are the defaults, and real IDs come only from CI secrets. `release_check.py` refuses the test publisher ID.
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] The data types and purposes match Google's Mobile Ads SDK disclosure. UMP adds no type (attempt-1 finding, unchanged). **Fixed (attempt-1 Defect 2):** the consent wording now says that declining personalised ads can still result in limited ads, and collection stays "Required". The new `ACCESS_ADSERVICES_*` (Privacy Sandbox) permissions add no data type beyond the declared Device or other IDs and App interactions, for advertising and analytics. The stale permission line in the internal notes is RP-10.
32. [x] The policy names the SDK and its data, gives the deletion route, and covers consent (now accurate). The new US-state "sale/share" section discloses sharing with Google for advertising and the Privacy options opt-out. It is consistent with the code: the tile is shown whenever UMP reports privacy options as required. It is consistent with data-safety.md. Human review and the US message are RP-9/RP-5. The URL and contact are RP-1/RP-2.
33. [x] Settings links to the policy. The placeholder URL is blocked for release by `release_check.py` (RP-1, RP-8).
34. [x] Our code collects nothing.
35. [x] Local data is non-sensitive. Auto Backup is still accepted (attempt-1 reasoning, disclosed in the policy).
36. [x] The declared audience is 16–17 and 18+ (Orchestrator pilot decision), which is stricter than 13+. Not in Families. The policy says "16 and over" and "not directed to children under 13", which is consistent.
37. [x] Adult craft theme. No child-appeal art or copy.
38. [x] IARC answers are drafted.
39. [x] No sensitive category.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (not read, per instructions). Shipping needs a unanimous `gate_status.py` PASS.
42. n/a for a quota (tools app). Original algorithms.
43. [x] Not a wrapper or a thin template.
44. [x] No impersonation.
45. Deferred to the legal gate (not read). The Material Icons CC BY 4.0 credit was added to Credits, and licences are registered.
46. [x] No inappropriate content.
47. [x] The description matches the features.
48. [x] Not scheduled (RP-7).
49. [x] No placeholder text in the UI. The only placeholder is the policy URL, which is guarded.
50. [x] Back behaviour is OK (QA).

### F. Store listing metadata
51. [x] "Shaping Steps: Knit Row Plans" is 29/30 characters, with no stuffing.
52. [x] Short description 79/80. Full description about 2,116/4,000.
53. [x] No other brands or people.
54. [x] No ranking or price claims in the title or icon.
55. [x] No testimonials.
56. [x] Screenshots show real app widgets. They predate the banner moves, but screenshots show no ad slots, so they are not misleading.
57. [x] Icon 512×512, original.
58. [x] Feature graphic 1024×500.
59. [x] Category and tags are accurate. Email and URL are RP-1/RP-2.
60. [x] Release notes are accurate. Audience and rating are consistent.

## Evidence
- `git diff 9285477 2d79930`:
  - `home_screen.dart`, `new_plan_screen.dart`, `plan_result_screen.dart`: spacing, dividers, banner relocation
  - `packages/studio_core/lib/src/ads/banner_slot.dart`: keep-alive, `hideInFirstSession`
  - `bootstrap.dart`: licence registration only
  - `main.dart`: `registerStudioLicenses()`
  - `build.gradle.kts`: lint block only
  - Working tree equals head for shaping-steps. `git status` shows only an untracked yarn-runway test.
- `git diff d5d1d6e 2d79930 -- apps/shaping-steps/app/android .../pubspec.yaml .../pubspec.lock` is empty, so the manifest evidence applies to head.
- `gh run view --job 143221851813 --log` (run 46811267813, job `release-manifest (shaping-steps)`):
  - "Built build/app/outputs/flutter-apk/app-release.apk (53.6MB)"
  - The permission list shown in B11
  - The components grep returned only `<service` lines 168/241/247/254/405 with no `foregroundServiceType`
- `flutter test test/ad_spacing_test.dart test/qa_banner_scroll_test.dart` (local, Flutter SDK at /home/user/sdk/flutter): "All tests passed!" (9 tests). The assertions are FAB/button-to-banner ≥ 32 dp on Home, the empty state and New plan; banner not in the pinned bar, ≥ 24 dp from the Stitch check and the heading; no banner re-request on scroll.
- `python3 -I scripts/release_check.py shaping-steps` exits 1 with 5 failures: the policy URL is unset, the App ID, banner and interstitial IDs are unset, and release is debug-signed. `pytest scripts/tests/test_release_check.py`: 15 passed.
- `.github/workflows/app-ci.yml:158-182`: the `release-guard` job (dispatch with `release_inspect`) reads secrets and the dispatch URL input. No values are printed.
- Store files re-read: `store/privacy-policy.md` (Consent section text matches attempt-1 remediation, plus the US-state section and audience 16+), `store/data-safety.md` (consent note updated, audience 16+, permission line still "unverified": RP-10), `store/listing.md` (title, audience, IARC).
- WebFetch 2026-12-02: support.google.com/googleplay/android-developer/answer/13392821. The FGS declaration is tied to FGS types for Android 14+, not the plain permission.

## Defects (required if not PASS)
None. Attempt-1 defects 1 to 4 are resolved. Remaining items are the release preconditions RP-1 to RP-10 above.

## Notes
- **Auto Backup:** still accepted (attempt-1 reasoning). **UMP:** still adds no Data safety type. **Account identifiers:** still mapped to Device or other IDs. Re-check all three if the SDK versions change or Google publishes a UMP disclosure.
- **Data deletion answer "No"** is still consistent. The policy's "contact us and we will help" is a courtesy, not a deletion channel. If the support email becomes a formal channel, change both files together.
- **Pre-upload re-run scope:**
  - apkanalyzer on the *signed release AAB* built with real IDs (permissions must match B11)
  - a passing `release_check.py` run
  - RP-1 to RP-10 evidence
  - a fresh target-API and Data-safety policy check
- **Portfolio:** template-farm risk belongs to the uniqueness gate. The Orchestrator keeps the release-day separation from `yarn-runway` and `float-rule`.
- **Shared code:** studio_core `BannerSlot` keep-alive changes affect all apps. Other apps' compliance gates should note it.
