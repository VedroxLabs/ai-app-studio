---
gate: qa
app: float-rule
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 2
---

# QA gate: Float Rule

## Verdict
**PASS** at b4e880e, rework 1.
- Both attempt-1 defects are fixed:
  - Every stitch on every level is now at least 24 dp, from 320 dp phones upward.
  - Phones are locked to portrait. On large landscape screens, where Android 16 ignores the lock, the layout fits at 1.3× text.
- The studio's "no interstitial in the first session" rule is now in place.
- The rewarded-hint failure SnackBar works.
- The full suite is green locally and on CI: 87 tests, 0 skipped, all QA tests included.
- The APK builds, and the app launches and keeps running on API 24 and API 34.
- Every spec acceptance criterion and every ad rule passes.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 42 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 87 passed, 0 failed, 0 skipped. `test/qa` (8 tests) also passes on its own.
- [x] `dart run tool/gen_levels.dart --verify`: OK for 60 levels.
  - Regenerating changed nothing in the working tree, so the generator is deterministic.
  - Only level_051 to level_060 differ from 91ed6c5.
- [x] `flutter build apk --debug`: success. app-ci run 46820436214 at b4e880e, job "build (float-rule)": format 0 changed, analyze clean, 87 tests passed, `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46820436214/job/143252580523
- [x] `app-ci` emulator smoke test (same run): launched by monkey, and `pidof` still found the app after 20 s.
  - API 24 success (pid 4050): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46820436214/job/143254321504
  - API 34 success (pid 3666): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46820436214/job/143254321506

### Required tests exist
- [x] App boots to the home screen (app_test)
- [x] Every screen in spec.md is reachable: Menu, Pack, Play, Complete, Settings (app_test)
- [x] Consent completes before AdsService initialises:
  - ads_policy_test
  - `qa_startup_order_test.dart`, which starts the app before StudioBootstrap, the same order as `main()`
- [x] No ad on the first screen of the first session:
  - ads_policy_test
  - `qa_startup_order_test.dart`, with 2 cases
- [x] Interstitial frequency cap and first-session rule: ads_policy_test checks ≥ 90 s, ≥ 2 levels apart, never before L3, and none in the first session across 10 levels and 100 minutes. It also checks that the first-session flag is read on every call.
- [x] Games: the game boots and runs one tick (game_test), and levels load from JSON (game_test, levels_test)

### Manual / judgement
- [x] Every acceptance criterion checked (table below)
- [x] Back button: default pop on every screen. The attempt-1 probes still apply, because navigation code did not change: back with the tutorial open, back during the reveal, back after Next, and double-tapping Next.
- [x] Text fits at 1.3×. QA probed 320×568, 360×640, 411×891, 600×960 and 960×600 at 1.0× and 1.3×, on Play and on L60 Complete: no overflow. The builder's tests also cover 960×600 and 1280×800 landscape.
- n/a Dark mode: light only, by design.
- [x] Offline launch: all content is bundled, and the emulator launch had no network.
- [x] Settings has the privacy policy, privacy options (UMP), licences and Credits (Material Icons, CC BY 4.0).
- [x] No placeholder or debug UI. The example.com policy URL is a release-guard and compliance item.
- [x] Ad placement:
  - **Menu:** never shows an ad.
  - **Pack banner:** shown only after L3 and once ads are ready.
    - A 32 dp gap and a divider separate it from the grid.
    - The outer `SafeArea` takes the nav-bar inset, so the ad keeps its full 50 dp.
    - The same banner is kept across rebuilds.
    - No code here changed since attempt 1.
  - **Play, Complete, Settings:** no banner.
  - **Interstitial:** only at Complete → Next. It needs L3 done, ≥ 2 levels and ≥ 90 s since the last one, and never appears in the first session (studio decision, 2026-12-02).
  - **Rewarded hint:** offered only after L3, when the player is out of hints and below the cap. It is opt-in through "Not now" / "Watch ad".
    - If no ad shows within 10 s, a "No ad available right now, try again later" SnackBar appears and no hint is granted (app_test, rewarded_hint_test).
    - A late reward is still granted.
- [x] Persistence: stars, hints, settings and work in progress survive restarts. Corrupt or foreign saved data is ignored. Not changed since attempt 1.
- [x] Touch targets: every level has stitches of at least 24 dp at 320×568 and above (touch_target_test, `qa_touch_target_test.dart`).

### Regression: compact clue column and regenerated L51–60
- **When compact mode applies:** it switches on whenever wide clues would make stitches smaller than 30 dp.
  - It does not switch on for L1, or for any level on screens 600 dp wide or more.
  - It does switch on for L6 at 320 dp, L20 at 360 dp, and the 12-stitch levels.
- **Tap mapping:** at every probed size, taps at ±0.45 of a cell from the centre of each corner stitch land on the right stitch. A real tap on the last column changes that stitch.
  - In the probe, taps on L1, L21 and L41 were blocked by their tutorial overlays, as designed.
- **Clue column:** the 24 dp column shows the number, and a valid row shows a tick (`touch_target_test`).
- **L41–60:** all 12 stitches wide, max 3, in the round.
  - L51–60 are now 10–12 rows tall, with 29–52 anchors.
  - No two of the 60 level names repeat.
  - `--verify` passes for all of them.
- **12-row charts:** at 320×568 and 1.3× text they still get 24.2 dp stitches, because width sets the limit, not height.

### Performance
- [x] The board builds its layout once per resize and allocates nothing in `render`.
- [x] The solver at runtime is only used for single-row hints.
- [x] There is no ANR path.
- [x] The app was alive after 20 s on both emulator API levels.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `dart run tool/gen_levels.dart --verify` OK. levels_test runs the verifier over every shipped level. The tool is Dart, not the Python file named in the spec (documented deviation). |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | One overlay per level for L1–5 (app_test "first 60 seconds") |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test. Also no interstitial in the first session. |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | Every contrast stitch has a dot. Valid rows show a tick. game_test, app_test |
| 7 | Game passes checklists/qa-release.md | PASS | This report |

## Evidence
- Stitch size in dp at b4e880e, from QA probes (C = compact clue column):

  | Screen | L1 (6 sts) | L6 (8) | L20 (10) | L21–60 (12) | L60 Complete, 1.0× / 1.3× text |
  |---|---|---|---|---|---|
  | 320×568 | 34.4 | 36.3 C | 29.0 C | 24.2 C | 16.0 / 7.8 |
  | 360×640 | 39.1 | 31.7 | 33.0 C | 27.5 C | 22.0 / 19.3 |
  | 411×891 | 45.0 | 36.5 | 30.7 | 31.8 C | 31.8 / 31.8 |
  | 600×960 | 56.0 | 54.3 | 45.7 | 39.5 | 39.5 / 39.5 |
  | 960×600 (≥ 600 dp, lock ignored) | 56.0 | 56.0 | 40.8 | 34.0–51.0 | 21.3 / 20.2 |

- Portrait lock: `lockPortrait()` runs before `runApp` in `main()`, and the manifest sets `android:screenOrientation="portrait"`. Both are checked in `qa_portrait_lock_test.dart`, which replaces QA's attempt-1 landscape test as the attempt-1 report allowed.
- Release manifest (run 46820436214, "release-manifest (float-rule)", success):
  - Permissions are the same SDK-only set as in attempt 1: `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `AD_ID`, the three `ACCESS_ADSERVICES_*`, and `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  - The release APK is 51.9 MB.
- QA test files are now committed by the builder in b4e880e:
  - `qa_touch_target_test.dart`: unchanged; `minTarget` is still 24.
  - `qa_startup_order_test.dart`: unchanged.
  - `qa_portrait_lock_test.dart`: the builder's replacement for the landscape test. Reviewed, and it is not weaker: it checks the lock plus 1.3× text on 960×600 and 1280×800.
- The builder's test changes tighten the rules rather than loosen them:
  - The first-session test now asserts "never".
  - The pack 3 width check is now exactly 12.
  - New tests cover the no-fill SnackBar and the rewarded outcomes.

## Defects (required if not PASS)
None.

## Notes
1. **Smallest screen, largest text:** at 320×568 with 1.3× text, the Complete panel leaves the 12-row L51–60 motif at 7.8 dp per stitch. Nothing overflows, but the reward reveal is small. This is a polish item, not a blocker.
2. **Compact layout loses shapes:**
   - A broken row shows a rust chip, a rust outline and a white number, but no cross. The wide layout draws a cross.
   - Broken and open rows still differ clearly in brightness, and valid rows have a tick, so this is acceptable.
   - Adding the cross back in compact mode would be cheap.
3. **Clue numbers ignore the system text size:** they are drawn with `TextPainter` and do not follow it. This predates the rework.
4. **Grid near the screen edges:** in compact mode the grid starts 2 dp from the screen edges. Taps work. On gesture navigation, a swipe that starts on an edge stitch may trigger Back. Worth checking on a device.
5. **Rewarded SnackBar heuristic:**
   - It relies on the app lifecycle. If the user opens the notification shade within the 10 s, the SnackBar is suppressed. If an ad arrives after 10 s, it can show after the SnackBar, and the reward is still granted.
   - The builder's proposal to give `AdsService.showRewarded` a result value is a platform-core item.
6. **L51–60 difficulty:** they now match L41–50 in width and float limit and are taller. Difficulty grows through rows and the gap rule, not width. product-spec should refresh the spec's Acceptance notes, which still mention 16-stitch rows, and confirm that the curve is acceptable.
7. **For other gates:** the L51–60 motif names changed, which matters for uniqueness and the listing. Android lint's LockedOrientationActivity warning is noted for platform-core.
8. **release-guard** fails by design until accounts exist: policy URL, AdMob IDs and debug signing.
9. **Device coverage:** no physical devices yet. Firebase Test Lab waits until the Founder creates Firebase. A manual mis-tap check on a real 360 dp phone is still recommended once one is available.
10. **Not committed:** QA committed nothing in this attempt. The only working-tree change is this file.
