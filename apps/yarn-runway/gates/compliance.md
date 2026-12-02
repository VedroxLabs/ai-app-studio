---
gate: compliance
app: yarn-runway
verdict: PASS
reviewer: compliance-gate
date: 2026-12-02
attempt: 2
---

# Compliance gate: Yarn Runway

## Verdict
**PASS (scoped to `ready-to-publish` only)**: attempt-1 Defect 1 is fixed. The listing, privacy policy and Data safety now all declare 16+ and the verified 9-permission list. The app is unchanged since attempt 1 (head c35dd1d), and every other item passed in attempt 1. This is **not** a release approval. Uploading to any Play track needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced.

## Attempt 2 re-check (2026-12-02)
- Scope: `git diff` of the uncommitted working tree against c35dd1d touches only `apps/yarn-runway/store/{data-safety,listing,privacy-policy}.md` (plus an unrelated Founder checklist under `studio/decisions/`). Nothing under `apps/yarn-runway/app/` or `packages/` changed, so the attempt-1 code, manifest and ad findings still apply.
- `listing.md`: Target audience is now "16–17, 18+ (pilot decision: 16+; not in the Families programme)". Open item 6 is closed and points to the decision log.
- `privacy-policy.md`, Children section: "The App is intended for people aged 16 and over. It is not directed to children under 13, and we do not knowingly collect information from children. The App does not ask for your age." This matches shaping-steps.
- `data-safety.md`:
  - The Families row now reads "declared target audience 16+".
  - The permission bullet lists the verified 9 permissions and cites CI job 143225026412. It matches B11.
- `grep -i "13+|13–15|teen" store/*.md` finds only the struck-through, closed open item.
- Items D31, D32, D36 and F60 now pass. Data safety, the policy and the listing are mutually consistent.

## Treatment of account-dependent items (same framing as shaping-steps)
The following can only be completed once the Founder creates accounts or reviews text:
- the public privacy-policy URL
- the support email and developer name
- real AdMob IDs and UMP messages
- the upload key
- Play Console declarations
- human review of the policy

These are **release preconditions, not defects**. The pipeline target is `ready-to-publish`, and no app-team agent can complete them. They are enforced mechanically in two ways:
- `scripts/release_check.py` fails today: CI job `release-guard (yarn-runway)` in run 46812203876 concluded `failure`, as designed.
- A compliance re-run against the signed release AAB is mandatory before any upload.

A future PASS from this gate covers `ready-to-publish` only. Anything about the app's own code, layout, copy or manifest follows "any doubt → don't ship".

### Release preconditions (all must be evidenced in the pre-upload compliance attempt)
- **RP-1** A public privacy-policy URL exists. The same URL appears in the listing, in Play Console, and in the release build (`--dart-define=PRIVACY_POLICY_URL=...`). The "Draft status" box is removed from the hosted text.
- **RP-2** `{{SUPPORT_EMAIL}}` and `{{Developer name}}` are replaced in `store/privacy-policy.md` and `store/listing.md`.
- **RP-3** The real AdMob App ID and unit IDs come only from CI secrets. Nothing is committed.
- **RP-4** The release is a signed AAB using an upload key from CI secrets. `build.gradle.kts` still signs release with the debug key. The keystore is never committed.
- **RP-5** AdMob Privacy & messaging has a published GDPR message (EEA/UK/CH) **and** a US states regulations message. The policy's US-state opt-out paragraph is only true with the latter.
- **RP-6** Play Console declarations match the store files:
  - Data safety
  - Contains ads: yes
  - Target audience 16–17 and 18+, with no Families opt-in
  - IARC answers
  - Advertising ID: yes (advertising and analytics)
  - No foreground-service declaration is needed (see B13)
- **RP-7** The release week has ≤ 3 releases, and the release is **not on the same day as `shaping-steps`** (same niche, so portfolio spam risk).
- **RP-8** The future release/upload CI job must `needs:` the `release-guard` job, or run `python3 scripts/release_check.py yarn-runway` as a step before `flutter build appbundle`.
- **RP-9** The Founder or counsel reviews `store/privacy-policy.md` once, including the section marked **HUMAN REVIEW REQUIRED** ("US state privacy rights"). The review is recorded in `studio/decisions/`.

## Checklist results
Policy checks (2026-12-02):
- The Play Policy Center index could not be fetched (robots.txt unreachable).
- Checked the same day instead:
  - Play Console Help "Target API level requirements" (answer 11926878): API 36 is required from 2026-08-31.
  - Play Console Help "Foreground service requirements" (answer 13392821): the declaration is triggered by declared foreground service *types* on Android 14+.
  - AdMob "Google Play data disclosure" for the Mobile Ads SDK.

### A. Technical / platform
1. [x] targetSdk 36 (Flutter 3.50.1 default `flutter.targetSdkVersion`). This meets Play's API 36 requirement *(checked 2026-12-02)*.
2. [x] minSdk 24, the starter value. The CI emulator smoke test passed on API 24 and API 34 (run 46812203876).
3. n/a: no release AAB until an upload key exists (RP-4). The release APK builds in CI.
4. [x] `com.vedroxlabs.yarn_runway`. This is the only legal form of the hyphenated slug. It is new.
5. [x] `1.0.0+1`, wired to `flutter.versionCode` and `flutter.versionName`.
6. [x] No `android:debuggable`. The debug banner is off. The `INTERNET` permission in the debug manifest is debug-only. `lint { checkReleaseBuilds = false }` is a tooling workaround with no policy effect.
7. [x] `gates/qa.md` attempt 5 is PASS: 108 tests, no crash or ANR path.
8. [x] Flutter default ABIs.
9. [x] No dynamic code loading. `MainActivity` is a bare `FlutterActivity`.
10. [x] Fully local. Ads are simply absent offline.

### B. Permissions & sensitive APIs
11. [x] The merged release manifest has 9 permissions:
    - `AD_ID`
    - `INTERNET`
    - `FOREGROUND_SERVICE`
    - `ACCESS_NETWORK_STATE`
    - `WAKE_LOCK`
    - `ACCESS_ADSERVICES_AD_ID`
    - `ACCESS_ADSERVICES_ATTRIBUTION`
    - `ACCESS_ADSERVICES_TOPICS`
    - `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (signature-level, from androidx.core)

    All come from the ads SDK and its androidx dependencies. The app manifest declares none. I verified this from the CI job log myself (job 143225026412, run 46812203876 at 2d79930). Between 2d79930 and c35dd1d there are no changes to `apps/yarn-runway/app/android`, `pubspec.yaml`/`pubspec.lock`, or studio_core's `pubspec.yaml`.
12. [x] None of the prohibited permissions are present: no location, SMS, call log, contacts, camera, microphone, all-files storage, accessibility, `QUERY_ALL_PACKAGES`, `REQUEST_INSTALL_PACKAGES`, exact alarm, or `RECEIVE_BOOT_COMPLETED`.
13. [x] No `foregroundServiceType` and no `FOREGROUND_SERVICE_<TYPE>` (the CI components grep shows 5 `<service>` lines, none typed). The plain `FOREGROUND_SERVICE` permission comes from a library. No Play FGS declaration is required *(checked 2026-12-02)*.
14. [x] `AD_ID` is present. Data safety declares "Device or other IDs". The Advertising ID declaration is "yes" (RP-6).
15. [x] No background work of our own.
16. [x] No IMEI, serial or MAC access.
17. [x] No accessibility APIs.
18. n/a: no notifications.

### C. Ads policy
19. [x] `main.dart` calls `runApp`, then `StudioBootstrap.run()`. The order is: session start, UMP `gatherConsent`, `canRequestAds()`, then `ads.initialize()`. The app never imports `google_mobile_ads`. It reaches ads only through `ContentBanner` → `BannerSlot` and `leftVerdict` → `AdsService.maybeShowInterstitial`. `qa_startup_order_test.dart` covers this.
20. [x] Settings uses `StudioSettingsTiles`, so the Privacy options tile appears when UMP requires it and withdrawal applies immediately.
21. [x] On Projects, `ContentBanner(hideInFirstSession: true)` reads the session lazily. There is no splash ad.
22. [x] The only interstitial fires when leaving Verdict (back or "Re-weigh later" lands on Projects; this is not an app exit). `leftVerdict` returns early in the first session. The pacer enforces 90 s and at most 6 per session.
23. [x] The interstitial follows a user-initiated pop, never mid-input.
24. [x] All banners sit at the end of the scrolling content (`content_banner.dart`): 32 dp, a divider, a reserved 320×50 area, a divider, then 32 dp.
    - The pinned action bars (Projects "New check", Verdict "Re-weigh") have a divider and 32 dp top padding.
    - Projects has no floating FAB over the ad.
    - On Verdict, the banner follows the margin slider and the "Weighed once" text, with at least 32 dp between them.
    - QA's sweep checks ≥ 32 dp at every 10 dp of scroll on every ad screen, plus `qa_banner_scroll_test.dart`.
    - Keep-alive and a GlobalKey prevent new ad requests triggered by scrolling or by adding or deleting projects.
    - Edge-to-edge insets are kept out of the ad box (`qa_banner_inset_test.dart`).
25. n/a: no rewarded ads.
26. [x] No ads outside the app.
27. [x] `MaxAdContentRating.pg` (studio_core).
28. [x] Real standalone utility.
29. [x] Test IDs are the defaults (manifest App ID and `AdUnitIds`). Real IDs come only from CI secrets. `release_check.py` rejects the test publisher.
30. [x] No click-inducing copy.

### D. Privacy, Data safety, children
31. [x] (attempt 2: fixed) The data types and purposes match Google's Mobile Ads SDK disclosure, and the UMP SDK adds no type (same finding as for shaping-steps: Google publishes no UMP disclosure, and the declared set is a superset). The consent note is accurate ("no ad is requested until the UMP step has completed"; US opt-out is restricted data processing, but collection continues).
    **However:**
    - The overview row says "Families: No (... target audience 13+)".
    - "Must stay consistent with" lists only 3 expected permissions and says "Compliance-gate confirms". The verified list is 9.

    → Defect 1.
32. [x] (attempt 2: fixed) The policy names the SDK and its data, covers deletion, and its consent wording is correct ("may still show ... limited ads"). The US-state section discloses possible sale/sharing and is marked for human review (RP-9, RP-5). The Android backup paragraph is accurate. URL and contact are RP-1/RP-2.
    **However**, Children says "The App is for teenagers and adults". That conflicts with the 16+ decision. → Defect 1.
33. [x] Settings links to the policy. The `example.com` default is blocked for release by `release_check.py` (RP-1, RP-8).
34. [x] Our code collects nothing. Analytics events carry no parameters beyond the studio defaults, and debug analytics print only.
35. [x] Local data is non-sensitive: weights, row counts, project and colour names, unit settings, the session counter and UMP state.
    **Auto Backup (allowBackup unset): accepted**, for the same reasons as shaping-steps:
    - the data is non-sensitive;
    - it goes to the user's own encrypted Google backup;
    - we cannot access it;
    - it is disclosed in the policy;
    - restoring it weakens no ad rule.
36. [x] (attempt 2: fixed, now 16–17 and 18+) `store/listing.md` declares the target audience as "13–15, 16–17, 18+". The settled pilot decision (decision log) is **16+**. Listing open item 6 explains why: some US-state laws, such as CCPA, require opt-in before data of under-16s is "sold/shared". This app's policy concedes that Google ad data may count as sharing. → Defect 1.
37. [x] Adult craft theme. The "playful runway" metaphor is a finish flag on muted sky blue and charcoal. There are no characters or mascots, and the copy is aimed at knitters (I viewed `feature-graphic.png` and `03-verdict-makes-it.png`).
38. [x] IARC answers are drafted (Everyone/PEGI 3 expected). That is consistent with a 16+ *target audience*, which is a separate declaration.
39. [x] No sensitive category. "Buy estimate" is a yarn-quantity estimate, not finance.
40. [x] No accounts.

### E. Content, spam & repetitive content
41. Deferred to the uniqueness gate (not read, per instructions). The pre-check was PASS. The listing records a 0.19 similarity against the shaping-steps listing text. Shipping needs a unanimous `gate_status.py` PASS.
42. n/a for a quota (tools app). Original maths.
43. [x] Not a wrapper or a thin template.
44. [x] No impersonation. Competitor names appear only in internal notes, not in the description.
45. Deferred to the legal gate (not read). The Material Icons CC BY 4.0 credit and licence registration are present.
46. [x] No inappropriate content.
47. [x] The description's claims map to tested features (AC1–AC5, stripes ≤ 6 colours, margin 0–15 %, bind-off 1–3). "No banner on the home screen and no full-screen ads in the first session" matches the code. Results are flagged as estimates.
48. [x] Not scheduled (RP-7).
49. [x] No placeholder text in the UI. The only placeholder is the guarded policy URL.
50. [x] Back behaviour is OK (QA).

### F. Store listing metadata
51. [x] "Yarn Runway: Enough Yarn?" is 25/30 characters, with no stuffing.
52. [x] Short description 78/80. Full description about 2,715/4,000.
53. [x] No other brands or people in the metadata.
54. [x] No ranking or price claims in the title or icon. "Free, with ads" appears only as a disclosure in the body.
55. [x] No testimonials.
56. [x] Screenshots are rendered from real app widgets at 1080×1920. They show no ad slots and no device frames.
57. [x] `store/icon-512.png` is 512×512 and original.
58. [x] `store/feature-graphic.png` is 1024×500.
59. [x] Category and tags are accurate. Email and URL are RP-1/RP-2.
60. [x] (attempt 2: fixed) Release notes are accurate, but the audience doesn't match D36 (see Defect 1).

## Evidence
- `git log`: head is c35dd1d. `git status`: only `apps/yarn-runway/app/test/qa/qa_banner_inset_test.dart` is untracked. QA says it should be committed with the next commit.
- Files inspected:
  - `apps/yarn-runway/app/android/app/src/main/AndroidManifest.xml`: no `uses-permission` and no `allowBackup`; App ID placeholder `${admobAppId}`.
  - `android/app/build.gradle.kts`: test App ID default, Flutter SDK levels, release signed with the debug key.
  - `lib/main.dart`, `lib/app/app_config.dart`: `example.com` default.
  - `lib/features/ads/content_banner.dart`, `ad_breaks.dart`.
  - `lib/features/home/projects_screen.dart:91-175`, `lib/features/verdict/verdict_screen.dart:60-95, 280-300`, `lib/features/settings/settings_screen.dart:80`, `lib/features/storage/app_store.dart:21-24`.
- `grep -rn "google_mobile_ads|MobileAds|http|url_launcher|dart:io|MethodChannel" lib/`: no direct SDK, network or native use.
- `git diff 2d79930 c35dd1d -- packages/studio_core/lib`: only `BannerSlot` layout changes (the `inline` / `BannerSlotFrame` inset handling). Consent and ads ordering are unchanged.
- `gh run view --job 143225026412 --log` (release-manifest, yarn-runway): "Built build/app/outputs/flutter-apk/app-release.apk (54.3MB)", the permission list above, and `<service` at lines 168/241/247/254/405 with no `foregroundServiceType`.
- Run 46812203876 job list:
  - build: success
  - release-manifest: success
  - **release-guard: failure** (placeholders, as designed)
  - emulator-smoke API 24 and 34: success
- Store files read: `data-safety.md`, `privacy-policy.md`, `listing.md`. PNG headers: icon 512×512, feature graphic 1024×500, 6 screenshots at 1080×1920.

## Defects (required if not PASS)
None. Attempt-1 Defect 1 (store package declared 13+, and Data safety had a stale permission line) is resolved in the working tree. growth-publisher must commit these store-doc changes together with this gate file. Remaining items are release preconditions RP-1 to RP-9.

## Notes
- **UMP:** adds no Data safety type. **Account identifiers:** mapped to Device or other IDs. **Data deletion answer "No":** consistent with the policy. These are the same conclusions as for shaping-steps. Re-check them if the SDK versions change or Google publishes a UMP disclosure.
- **Portfolio:** yarn-runway and shaping-steps are both knitting-niche utilities from the same developer. The listings are deliberately differentiated (title, structure, palette, feature graphic). Template-farm risk is owned by the uniqueness gate. The Orchestrator must keep the release-day separation (RP-7).
- **Shared code:** studio_core `BannerSlot` changed after shaping-steps' compliance attempt 2 (inline inset handling, layout only). It does not affect compliance, but shaping-steps QA should confirm the change.
- **Before upload:** run a further compliance attempt against the signed release AAB with RP-1 to RP-9 evidenced. It must include apkanalyzer permissions matching B11, a passing `release_check.py`, and fresh target-API and Data-safety policy checks.
- **Commit hygiene:** the store-doc fixes, this gate file and `app/test/qa/qa_banner_inset_test.dart` are all uncommitted or untracked. The gate status is only valid once they are committed together.
