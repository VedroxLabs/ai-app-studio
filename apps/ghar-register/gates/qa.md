---
gate: qa
app: ghar-register
verdict: PASS
reviewer: qa
date: 2026-12-11
attempt: 3
---

# QA gate: Ghar Register

Current verdict: **PASS** at 1c151f4 (attempt 2, below). Attempt 1 follows unchanged.

## Verdict (attempt 1)
**FAIL** at 839d5b7. The core loop, the bill arithmetic, range marking, the Hisaab check, the first-session ad rules and permissions all pass. Three defects fail:
- the rewarded year PDF has no offer sheet (D1);
- leaving Settings while the rewarded ad loads shows the ad over Aaj and skips the PDF (D2);
- the Hindi Aaj screen overflows at 1.5× font scale and above (D3).

AC10 (size and performance) is also unverified (D4).

**Tests:** the builder's 61 tests plus 26 new QA tests, 87 in all. 84 pass. The 3 that fail are the D1–D3 tests in `app/test/qa/`. They are not committed and are left for the builder. They must pass unchanged.

## Checklist results (`checklists/qa-release.md`)

### Automated
- [x] `dart format --set-exit-if-changed lib test`: 47 files, 0 changed (including test/qa).
- [x] `flutter analyze`: no issues (including test/qa).
- [!] `flutter test`: 84 pass, 3 fail (D1, D2, D3). None skipped. The builder's 61 tests all pass.
- [x] `flutter build apk --debug`: app-ci run 47639144286, job `build (ghar-register)` 146049288422, success.
- [x] `app-ci` emulator smoke (run 47639144286): API 24 (job 146050744280) and API 34 (job 146050744298) both succeed. The app was launched and its process was still alive after 20 s.

### Required tests exist
- [x] Boots to home: `qa_flow_test` (fresh install → Aaj) and `app_flow_test`.
- [x] Every spec screen is reachable (1–9): `qa_flow_test` "fresh install reaches every spec screen".
- [x] Consent completes before AdsService initialises, in the app's own start-up order: `qa_consent_test` (log `gatherConsent, canRequestAds, ads.initialize`, and no banner before bootstrap).
- [x] No ad on the first screen of the first session, and no ad or ad request anywhere in the first session, including the year PDF: `qa_flow_test` and `ads_test`.
- n/a: interstitial frequency cap. v1 has no interstitial. `ads_test` "no interstitial code path" scans `lib/`.
- n/a: games.

### Manual / judgement
- [x] Back behaviour: every pushed screen (Month, Hisaab check → card via pushReplacement, vendor form, Away sheet) pops back to its tab. Tabs never stack.
- [x] 1.3× on 360 × 640: no overflow in Hindi or English (`layout_test`).
- [!] 2.0× (requested for this review): English is clean on every screen, Month included. Hindi Aaj overflows (D3).
- n/a: dark mode (light theme only).
- [x] Offline: no network code of our own (`qa_flow_test` scans pubspec and lib). Data is local SQLite. A load failure shows a bilingual message, never a blank screen.
- [x] Settings has the privacy policy, privacy options and licences (StudioSettingsTiles), plus credits.
- [x] No debug UI (`debugShowCheckedModeBanner: false`). The privacy URL is still the example.com placeholder. release-guard flags it, which is expected in Phase 0.

### Specific checks requested by the Orchestrator
- [x] Zero-tap Aaj: usual entries are pre-filled. A usual day writes no entries. Unopened days count as usual.
- [x] Marking: −/+, Didn't come and Leave each take one tap and can be undone. The 7-day strip edits past days.
- [x] Range marking:
  - 12–20 Dec for 2 of 3 vendors gives 18 entries, even with the dates entered in reverse.
  - A range across the year end skips days before a vendor's start.
  - A range that overwrites a changed day is restored exactly by undo.
- [x] Hisaab arithmetic. Hand-worked figures in `qa_bill_arithmetic_test`:
  - Quantity, ₹60 → ₹64 from the 10th, with 3 marked days: ₹2768. The explanations add up to it: 2790 − 90 + 32 − 96 + 132.
  - "All usual" hint at ₹2922. "₹64 whole month" hint at ₹2816.
  - Count vendor in Feb 2027: ₹138.
  - Presence, 2 free leaves, 4 off days: ₹2800. With the "no deduction" switch: ₹3000.
  - Leap Feb 2028: ₹2800.
  - Presence rate change on the 16th: ₹3150.
  - Away 12–20 Dec on a presence vendor: register ₹2323 (difference 677).
  - A leave and a rate change on the same day: both lines are listed and the total is ₹2046.
- [x] Year PDF: rasterised pages, one per vendor. Shared through the chooser and the cache file is deleted. Made without an ad in the first session.
- [x] Notifications are off by default. No permission request or schedule during first run or normal use. The permission is asked only from the toggle, after a bilingual explanation. The schedule is inexact. The text is generic.
- [x] Data stays local. The only ways out are user share and Auto Backup. No network packages.
- [x] Ads:
  - No ad in the first session.
  - Banner only on Aaj and Vendors, with the ≥ 24 dp sweep.
  - No banner on Hisaab list or check, card, Month, Settings or Away.
  - No interstitial.
  - Test IDs only.
  - [!] Rewarded: no offer sheet (D1) and an in-flight ad can leak (D2).
- [x] Tap targets: the `androidTapTargetGuideline` (48 dp) passes on Aaj, Away, Vendors, Hisaab, Settings and Hisaab check. The Aaj −/+/Didn't come/Leave controls are ≥ 56 dp at 1.0× and 2.0× (spec).
- [x] Hindi/English: switching from Settings works both ways and persists. A Hindi device skips the picker. Hindi numerals work on Aaj and the card.

## Acceptance criteria (spec.md)
| # | Criterion | Result |
|---|---|---|
| 1 | Zero-tap day | PASS |
| 2 | Exceptions | PASS |
| 3 | Range marking | PASS |
| 4 | Bill maths | PASS |
| 5 | Hisaab check + hints | PASS |
| 6 | Card and PDF (GR-6, GR-7) | **FAIL**: D2 breaks "always grants"; D1 fails the opt-in offer rule |
| 7 | Scope guard | PASS |
| 8 | Permissions | PASS: release-manifest job 146049288436 lists the 9-permission AdMob/UMP set + POST_NOTIFICATIONS + RECEIVE_BOOT_COMPLETED. No exact alarm, storage, contacts, SMS, camera or location. VIBRATE is removed |
| 9 | Ads | PASS for banners, first session and interstitial (the rewarded issues are under AC6) |
| 10 | Low-end (size, 60 fps, cold start) | **NOT VERIFIED** (D4). The universal release APK is 60.0 MB, which is not the per-ABI AAB download size |
| 11 | Language | PASS: every string is in Hindi and English, numerals toggle, no overflow at 1.3× |
| 12 | Copy (GR-8) | PASS |
| 13 | qa-release checklist | **FAIL** (D1–D4) |

## Evidence
- Local Flutter at /home/user/sdk/flutter, clean worktree at 839d5b7.
- app-ci run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47639144286 (workflow_dispatch, emulator + release_inspect):
  - build: success.
  - emulator-smoke API 24 and API 34: success.
  - release-manifest: success.
  - release-guard: failure, as expected in Phase 0. PRIVACY_POLICY_URL, ADMOB_* IDs and the upload signing key are not set. These are account items, not QA defects.
- `lib/features/settings/settings_screen.dart` `_yearPdf()` calls `showRewarded` directly on tile tap. There is no `dispose` and no `cancelRewarded`. After the await, `if (!mounted) return;` drops the PDF.
- Overflow probe, Hindi Aaj on 360 × 640: `aaj_screen.dart:103` Row overflows 31 px at 1.5×, 72 px at 1.7× and 135 px at 2.0×. `aaj_screen.dart:40` Column overflows 48 px at the bottom at 2.0×. English is 0 at every scale.

## Defects
1. **No rewarded offer sheet (studio rule, GR-6 opt-in).** Tapping "Watch an ad to make the year PDF" requests the ad at once. → Show an offer sheet that states the reward ("Watch a short ad to make the {year} PDF"), with **Watch ad** and **Not now**. Only Watch ad calls `showRewarded`. Not now, back or a scrim tap make no request. Follow the boiler-shift or meterless `rewarded_offer.dart` pattern. Test: `test/qa/qa_rewarded_test.dart` "offer sheet". → owner: flutter-builder
2. **The rewarded ad leaks after the user leaves Settings, and the reward is lost.** Steps: tap the year-PDF tile, then switch to the Aaj tab while the ad loads. The ad appears over Aaj, which has a banner, and the PDF is never made because the `!mounted` return fires. → Call `ads.cancelRewarded()` in `SettingsScreen.dispose()`, or keep the request inside the modal offer flow so the tabs cannot change mid-load. If an ad was shown, the PDF must still be made, and the work must not depend on the Settings state being mounted. Test: `qa_rewarded_test.dart` "leaving Settings mid-load". → owner: flutter-builder
3. **Hindi Aaj overflows at large text (≥ 1.5×).** The date + "बाहर जा रहे हैं" Away row (`aaj_screen.dart:103`) does not wrap. At 2.0× the fixed header (strip + date row + banner) also overflows the Column by 48 px. → Let the row wrap: use Wrap, or Flexible with maxLines/ellipsis on the date and a Flexible button label. Make the strip and header shrink or scroll with the list at large scales. Test: `qa_accessibility_test.dart` "QA hi at 2.0×". → owner: flutter-builder
4. **AC10 has no evidence.** → Add free measurements:
   - `flutter build appbundle` plus `bundletool get-size total` per ABI in app-ci (target ≤ 15 MB);
   - `am start -W` cold-start time in the emulator smoke job, as indicative evidence.

   The 60 fps and 2 GB-device cold start stay pending until Firebase Test Lab exists. Record that in the handoff. → owner: flutter-builder (CI change via platform-core if the shared workflow changes)

## Notes
- Known pending item, not a QA defect: max ad content rating G (studio_core is still PG) and the Hindi labels on StudioSettingsTiles. Both wait on platform-core request 03.
- Builder choices I accept:
  - a vendor's register starts on the 1st of the month it is added;
  - for presence vendors, "Didn't come" counts against the free-leave allowance;
  - the year PDF is ad-free in the first session or when consent blocks ads.
- Hindi strings, the reminder explanation and the privacy copy still need a fluent review before listing.
- QA test files (uncommitted): `apps/ghar-register/app/test/qa/` contains `qa_flow_test.dart`, `qa_bill_arithmetic_test.dart`, `qa_rewarded_test.dart`, `qa_accessibility_test.dart` and `qa_consent_test.dart`.

---

# Attempt 2 (2026-12-06): PASS at 1c151f4

## Verdict
**PASS.** D1–D3 are fixed. D4 is handled as below, and it does not block.

## Automated (clean worktree at 1c151f4)
- [x] `dart format --set-exit-if-changed lib test`: 48 files, 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 88 pass, none skipped. The total includes all 26 QA tests. I diffed the five files in `test/qa/` against the attempt-1 originals and they are byte-identical.
- [x] The `ads_test` GR-6 change is legitimate. It now goes through the offer sheet, and a new test checks that Cancel on the loading overlay discards a late ad. Nothing was weakened.
- [x] app-ci run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47640355943 (workflow_dispatch, head 1c151f4):
  - build (job 146053147311): success. 88 tests pass and the debug APK builds.
  - emulator-smoke API 24 (job 146054594256): success.
  - emulator-smoke API 34 (job 146054594260): success.
  - release-manifest (job 146053147274): success. The permissions are unchanged: the 9-permission AdMob/UMP set + POST_NOTIFICATIONS + RECEIVE_BOOT_COMPLETED.
  - release-guard: failure, expected in Phase 0. The privacy URL, AdMob IDs and upload key are not set.

## Defect re-check
1. **D1 fixed.** `features/ads/rewarded_offer.dart` shows a bottom sheet before any request. It states the reward ("Watch a short ad to make your {year} PDF", in Hindi and English) and has **Watch ad** / **Not now**. Not now, back or a scrim tap make no request. Test: `qa_rewarded_test` "offer sheet".
2. **D2 fixed.**
   - `SettingsScreen.dispose()` calls `cancelRewarded()`.
   - A loading overlay with Cancel and a PopScope blocks back.
   - Once an ad has shown, the PDF is made from captured services, so a mounted State is no longer needed.
   - Test: `qa_rewarded_test` "leaving Settings mid-load", where the late ad is discarded and none is shown.
3. **D3 fixed.** The Hindi and English 2.0× sweeps on 360 × 640 are clean on every screen, Month included. The 48 dp and 56 dp tap-target tests still pass.
4. **D4 (AC10): non-blocking open item**, handled as for meterless and pinhole-bench.
   - Size: CI reports a universal release APK of **60.1 MB** (arm, arm64 and x86_64 in one file). That is not the per-ABI Play download that AC10 limits to 15 MB, and no CI step measures that figure yet.
   - Recommendation: add `flutter build appbundle` + `bundletool get-size total` to app-ci before listing.
   - Cold start ≤ 2 s and 60 fps on Aaj are device-only checks, owed to Firebase Test Lab once Firebase exists.

## Acceptance criteria (attempt 2)
AC1–9, 11 and 12: PASS (AC6 now passes). AC10: open, non-blocking (D4 above). AC13: PASS.

## Still pending (not QA defects)
- Max ad content rating G and the Hindi labels on StudioSettingsTiles wait on platform-core request 03.
- Hindi copy and the privacy text still need a fluent review before listing.

## Attempt 3 (2026-12-11, delta 69ad921..749c666)

**Verdict: PASS.** No defects.

### Automated (clean detached worktree at origin HEAD c092ce2)
- [x] `dart format --set-exit-if-changed lib test`: 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 96 pass, none skipped, none deleted or weakened. Temporary probe tests I wrote for the large-text check were removed again and are not committed.
- [x] app-ci run 48870878060 (builder-reported, not re-run by me): build with debug APK and emulator-smoke API 24 and 34 success. release-guard fails by design (Phase 0).

### Change review
- G ad rating: `AppConfig.maxAdContentRating = AdContentRating.g`, passed to `StudioServices.production(...)` in `lib/main.dart`.
- Hindi tiles: `StudioSettingsLabels.forLanguageCode(Localizations.localeOf(context).languageCode)` in `settings_screen.dart`. The Hindi credits line now names the Hindi licences tile, and the credits fix 3455717 (Material Icons CC BY 4.0) is in. New tests cover the Hindi tile label, the credits text and the credits legal D1 group. All 96 pass.

### Is the G-rating wiring really effective? Yes. A stronger test is optional.
Chain read in `packages/studio_core`: `StudioServices.production(maxAdContentRating:)` (`bootstrap.dart`) builds `GoogleAdsService(maxAdContentRating:)`. Its `requestConfiguration` getter builds `RequestConfiguration(maxAdContentRating: 'G')`. `initialize()` calls `MobileAds.instance.updateRequestConfiguration(requestConfiguration)` right after SDK init and before `_preloadInterstitial()` and any rewarded load, so no ad request precedes it. The core test `packages/studio_core/test/ad_content_rating_test.dart` covers production-to-`GoogleAdsService` pass-through, the G and PG SDK strings and the PG default.
The app-level test only checks the constant and that `main.dart` contains the wiring string. That is a source-text check, so it would still pass if the line sat in a comment or the call were moved. It is acceptable because the remaining links are covered in core and `main()` cannot be run in a unit test. Residual gap: the real SDK call is not exercised without a device. Optional stronger test, for platform-core or the builders: a `StudioServices.production` seam (a factory taking `AppConfig`) or a one-line app test that builds `StudioServices.production(maxAdContentRating: AppConfig.maxAdContentRating)` and asserts `(ads as GoogleAdsService).requestConfiguration.maxAdContentRating == 'G'`. Not blocking.

### Hindi tile labels at large text
I ran a throw-away probe (Hindi, 2.0x text scale, 360 x 640): the privacy-policy and licences tiles are laid out, wrap to several lines, `didExceedMaxLines` is false and there are no overflow exceptions. Measured sizes: policy 280 x 108, licences 280 x 162 dp. The "Privacy options" tile (with its subtitle) only appears when UMP says privacy options are required (EEA), so it was not shown in the probe. It is the same `ListTile` widget with wrapping text, so I expect it to behave the same, but I did not see it. It needs a device or an emulator with an EEA consent state.

### Notes
- Release-guard fails by design in Phase 0.
- Hindi copy still needs a fluent review before listing (unchanged).
