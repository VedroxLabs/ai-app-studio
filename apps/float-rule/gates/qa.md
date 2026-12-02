---
gate: qa
app: float-rule
verdict: BLOCK
reviewer: qa
date: 2026-12-02
attempt: 1
---

# QA gate: Float Rule

## Verdict
**BLOCK**: the builder's suite is green at 91ed6c5 (72 tests), the debug APK builds, the app launches and keeps running for 20 s on API 24 and API 34, the level verifier passes, and the ad rules hold. Two defects block the release:
1. On a 360 dp phone, stitch touch targets are 18 dp on the 16-stitch levels and 23 dp on the 12-stitch levels, and there is no zoom. That is 40 of the 60 levels.
2. Phones are not locked to portrait. In landscape the Complete panel squeezes the knitted motif to nothing, and at 1.3× text it overflows.

QA added 5 tests. 3 of them fail and record these defects, so the full suite is not green.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 38 files, 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test`: the builder's suite passes 72 of 72, with 0 skipped. With the QA tests added: 74 passed and **3 failed** (`test/qa/qa_touch_target_test.dart` 1, `test/qa/qa_landscape_test.dart` 2). See defects 1 and 2
- [x] `dart run tool/gen_levels.dart --verify`: "OK: 60 levels, every row has exactly one solution and line logic alone solves it."
- [x] `flutter build apk --debug`: success on CI. app-ci run 46818777185 at 91ed6c5, job "build (float-rule)": format 33/0 changed, analyze clean, 72 tests passed, `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46818777185/job/143247037729
- [x] `app-ci` emulator smoke test (same run): the app was launched with monkey and `pidof` still found it after 20 s
  - API 24 success: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46818777185/job/143248787921
  - API 34 success: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46818777185/job/143248787872
  - The emulator had no network connection ("not connected"), so this also covers an offline cold launch.

### Required tests exist
- [x] App boots to the home screen: app_test "menu boots with Play and three packs"
- [x] Every screen in spec.md is reachable (Menu, Pack, Play, Complete, Settings): app_test "first 60 seconds", "pack screen lists levels; settings has the studio tiles"
- [x] Consent completes before AdsService initialises: ads_policy_test, plus QA `qa_startup_order_test.dart`, which builds the app first and then runs StudioBootstrap, the same order as `main()`
- [x] No ad on the first screen of the first session: ads_policy_test "no banner on the menu", plus `qa_startup_order_test.dart` (first session, both before and after L3 is done: no BannerSlot, 0 banners, 0 interstitials)
- [x] Interstitial frequency cap respected: ads_policy_test (≥ 90 s, ≥ 2 levels apart, never before L3)
- [x] Games: boots and plays one tick (game_test), and levels load from JSON (game_test "levels load from the JSON assets", levels_test)

### Manual / judgement
- [x] Every acceptance criterion checked (table below)
- [x] Back button: default pop on every screen. QA probes found no crash and no lost progress in any of these cases:
  - back while the tutorial overlay is open
  - back during the reveal: the result is still recorded and Menu shows "Continue · Level 2"
  - back from the level opened by Next: returns to Menu with no duplicate route
  - double-tapping Next
- [ ] Text fits at 1.3×:
  - Portrait passes. Builder tests cover 320×568 and 411×891, and QA probed L60 Complete at 320×568.
  - **Landscape fails** (defect 2).
- n/a Dark mode: the app is light-only (`themeMode: light`) by design.
- [x] Offline launch: all content is bundled, the emulator launched without a network, and a failed asset load shows a friendly message, not a blank screen.
- [x] Settings has the privacy policy, privacy options (UMP), licences and Credits (Material Icons, CC BY 4.0).
- [x] No placeholder or debug UI. The policy URL default is still example.com (release-guard and compliance item).
- [x] Ad placement:
  - **First screen, first session:** Menu never has an ad, in any session.
  - **Banner:** only on the Pack screen, and only after L3 is complete and ads are ready.
    - Spacing: a 32 dp gap and a 1 dp divider sit between the level grid's viewport and the banner (tested).
    - Insets: the outer `SafeArea(top: false)` takes the nav-bar inset, so `BannerSlotFrame` sees no inset and the ad keeps its full 50 dp. The inset is not added twice.
    - Banner requests: the subtree around `BannerSlot` never changes shape, so store and readiness rebuilds keep the same banner. `keepAlive` is the default (true), though the slot is not in a lazy list.
  - **No banner** on Menu, Play, Complete or Settings (tested).
  - **Interstitial:** only on Complete → Next, which is a natural break.
    - It requires L3 to be complete, ≥ 2 levels since the last one and ≥ 90 s (shared pacer).
    - In a first session it also waits 90 s from session start. See note 1.
  - **Rewarded:** offered only when the player is out of hints, after L3, with ads ready, and below the 5-hint cap.
    - It is opt-in through a bottom sheet with "Not now" and "Watch ad". The reward is granted (tested).
- [x] Persistence: stars, hints, settings and the work-in-progress slot survive restarts (progress_store_test, app_test).
  - Corrupt stored stars or work are ignored, not a crash.
  - Saved work for a different level or size is rejected.
- [ ] Touch targets: **fail** (defect 1).

### Performance
- [x] The board builds its layout once per resize, and `render` allocates nothing per frame.
- [x] At runtime the solver is used only for single-row hints (`nextDeduction` on ≤ 16 stitches). The brute-force uniqueness count runs only in the tool and the tests.
- [x] Level loading is 61 small JSON assets, asynchronous, behind a loading screen. No ANR path was found.
- [x] Cold start: not timed separately. The app was alive at 20 s on both API levels.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `dart run tool/gen_levels.dart --verify` OK, and levels_test runs the verifier over every shipped level. The tool path changed from `tools/gen_levels.py` (documented deviation, product-spec to note) |
| 2 | Row validation catches count, float limit and wrap-around | PASS | test/logic/row_rules_test.dart |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | One overlay per level: count, float, anchor, gap, stars. L1 has no float badge. app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test "work in progress is restored" |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | A dot on every contrast stitch and on the clue swatch, and a tick or cross on row chips. The rules do not depend on the palette (game_test, app_test) |
| 7 | Game passes checklists/qa-release.md | **FAIL** | The 1.3× layout item fails in landscape, and the suite is red with the QA tests (defects 1 and 2) |

## Evidence
- Locally (Flutter at /home/user/sdk/flutter): format 0 changed, analyze clean, builder suite +72, `validate_repo.py` passed, verifier OK.
- Stitch size by screen, from QA probes:

  | Screen | 6 sts (L1) | 8 sts (L6) | 10 sts (L20) | 12 sts (L21–50) | 16 sts (L51–60) |
  |---|---|---|---|---|---|
  | 320×568 | 34.4 | 27.9 | 23.5 | 20.3 | 15.9 |
  | 360×640 | 39.1 | 31.7 | 26.7 | **23.0** | **18.1** |
  | 411×891 | 45.0 | 36.5 | 30.7 | 26.5 | 20.8 |
  | 640×360 (landscape, playing) | 52.0 | 28.0 | 16.8 | 21.0 | 16.8 (L60) |

- Landscape L60 after solving:
  - 640×360 at 1.0×: the game area is 40 dp tall and stitches are 1.6 dp.
  - 640×360 at 1.3×: the game area is 26 dp tall.
  - 568×320: the game area is 0 dp tall, and at 1.3× a "RenderFlex overflowed by 14 pixels on the bottom" error appears.
- Release manifest (run 46818777185, "release-manifest (float-rule)", success):
  - **Permissions:** `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `AD_ID`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`, and `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. All come from the SDKs; the app declares none.
  - **Release APK size:** 51.7 MB.
- QA test files (uncommitted, in `apps/float-rule/app/test/qa/`):
  - `qa_startup_order_test.dart`: 2 cases, both pass.
  - `qa_touch_target_test.dart`: 1 case, fails (defect 1).
  - `qa_landscape_test.dart`: 2 cases, both fail (defect 2).

## Defects (required if not PASS)
Addressed to **game-builder**.

1. **Stitch touch targets are below the minimum on 40 of 60 levels.**
   - **Problem:** on a 360×640 dp phone, the 12-stitch levels (L21–50) have 23.0 dp stitches and the 16-stitch levels (L51–60) have 18.1 dp stitches (about 2.9 mm).
     - On 320 dp phones they shrink to 20.3 dp and 15.9 dp.
     - There is no zoom or pan.
     - Every tap counts. A mis-tap that turns a row red becomes a mistake (−1 star) as soon as the player taps any other stitch.
   - **Judgement:** QA does not require Material's 48 dp for chart cells. A dense grid is the essential presentation of a picture-logic game, as in nonograms. But 24 dp, the WCAG 2.2 AA minimum (2.5.8), is the floor:
     - 18 dp, with a star at stake and no zoom, is a real usability and accessibility defect. Play's pre-launch accessibility report will also flag it.
     - The 12-stitch case misses the floor by 1 dp and can be fixed with layout alone. For example, a 2.0-stitch clue column and 8 dp padding give 24.6 dp at 360.
     - The 16-stitch levels cannot reach 24 dp at 360 dp by layout alone, because 344/16 is 21.5 dp even without clues.
   - **Fix:** give the 16-stitch levels a pinch-zoom/pan or a magnified row-focus mode in which each stitch is at least 24 dp. Any zoom mapping from taps to stitches must be tested.
   - **Alternative:** narrow L51–60 to ≤ 12 stitches. The spec allows 12–16 for L41–60. Regenerate and re-verify the levels, and tell uniqueness-auditor and asset-art.
   - **Acceptance:** `test/qa/qa_touch_target_test.dart` passes. If you add zoom, change `effectiveCell()` so it measures the zoomed size. Do not lower `minTarget`. Portrait 320×568 and 411×891 must still have no overflow.
2. **Landscape: the Complete screen hides the motif and overflows at 1.3× text.**
   - **Problem:** the activity is not locked to portrait. Nothing in the manifest or `SystemChrome` locks it.
     - Once a level is solved in landscape, `CompletePanel` takes the column's height. The knitted motif, which is the game's reward, shrinks to 0–40 dp: 1.6 dp stitches at 640×360.
     - At 568×320 with 1.3× text, the column overflows by 14 px, which shows an overflow stripe.
     - Play in landscape also gives 16.8 dp stitches on L20 and L60.
   - **Fix:** lock phones to portrait, using `SystemChrome.setPreferredOrientations` in `main()` or `screenOrientation` in the manifest. Android 16 ignores the lock only on displays ≥ 600 dp wide, which have room for the layout. Alternatively, make Play adapt to landscape by putting the panel beside the chart.
   - **Acceptance:** `test/qa/qa_landscape_test.dart` passes. If you lock the orientation, replace that test with one that asserts the lock (and the manifest entry, if you use one), and keep a 1.3× overflow check for a ≥ 600 dp-wide landscape surface.

## Notes
1. **Interstitial in the first session:**
   - Float Rule can show an interstitial in a first session at Complete → Next. That needs L3 complete, ≥ 2 levels this run, and ≥ 90 s since session start.
   - This meets pre-submission-policy §C 21 and 22 and the spec template ("never first session's first screen").
   - shaping-steps and yarn-runway are stricter: they show no interstitial at all in a first session.
   - QA does not count this as a defect. The orchestrator should decide whether the studio wants a single rule.
2. **Small portrait screens at 1.3× text:** at 320×568 the Complete panel leaves the L60 motif 98 dp tall (7.4 dp stitches). Nothing overflows, but the reward is small. It would be worth checking while fixing defect 2.
3. **Rewarded ads:** if the rewarded ad fails to load after the player taps "Watch ad", nothing happens and no message is shown. Minor UX; not blocking.
4. **release-guard** fails by design until accounts exist: privacy URL, AdMob IDs and debug signing.
5. **Device coverage:** no physical devices yet. Firebase Test Lab waits until the Founder creates Firebase. Defect 1 should also be checked by hand on a real 360 dp device after the fix.
6. **Not committed:** QA committed nothing. The three `test/qa/*.dart` files should go in with the builder's fix commit.
7. **product-spec:** please fill in "Acceptance (filled by product-spec after build)" and record the tool path change.
