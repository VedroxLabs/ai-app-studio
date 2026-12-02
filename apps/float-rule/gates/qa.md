---
gate: qa
app: float-rule
verdict: BLOCK
reviewer: qa
date: 2026-12-02
attempt: 3
---

# QA gate: Float Rule

## Verdict
**BLOCK** at 17ace93 (polish round, handoff 05).

**What passes**
- The builder's suite is green locally and on CI: 92 tests, 0 skipped.
- The APK builds, and the app launches and stays running on API 24 and API 34.
- `--verify` passes, and the generator is deterministic.
- The 29 regenerated levels are all uniquely solvable by line logic, and the difficulty curve has no early spike.
- The touch-target, portrait and first-session checks still pass.

**What blocks:** a new QA test, `test/qa/qa_hint_sheet_test.dart`, found one layout regression. The new, longer rewarded-ad offer text overflows the "Out of hints" bottom sheet at 1.3× text on a 320×568 phone with a three-button navigation bar. With the QA test included, the suite has 107 passed and 1 failed.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test`: the builder's suite passes 92 of 92, 0 skipped. With the QA tests: **107 passed, 1 failed**. The failing case is `qa_hint_sheet_test.dart` "sheet fits: Size(320.0, 568.0) x1.3 nav=48.0 offer=true" (defect 1).
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. Regenerating left the working tree unchanged, so the output is deterministic.
- [x] `flutter build apk --debug`: success. app-ci run 46824001902 at 17ace93, job "build (float-rule)": format 0 changed, analyze clean, 92 tests passed, `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46824001902/job/143264498769
- [x] `app-ci` emulator smoke test (same run): launched with monkey, and `pidof` still found the app after 20 s.
  - API 24 success (pid 3932): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46824001902/job/143265878184
  - API 34 success (pid 3916): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46824001902/job/143265878053
  - release-guard and release-manifest were not requested in this dispatch, so they were skipped. There are no Android or manifest changes since b4e880e (`git diff b4e880e 17ace93` touches nothing under `android/`), so run 46820436214's manifest evidence still applies.

### Required tests exist
- [x] App boots to the home screen; every spec screen is reachable (app_test)
- [x] Consent completes before AdsService initialises (ads_policy_test, `qa_startup_order_test.dart`)
- [x] No ad on the first screen of the first session (ads_policy_test, `qa_startup_order_test.dart`)
- [x] Interstitial frequency cap and the "no interstitial in the first session" rule (ads_policy_test)
- [x] Games: the game boots and runs one tick, and levels load from JSON (game_test, levels_test)

### Re-checks requested for attempt 3
- [x] **Touch targets:** `qa_touch_target_test` and `touch_target_test` pass. Every level has stitches of at least 24 dp on 320×568 and 360×640. Level sizes are unchanged: the regenerated levels keep their old width and height.
- [x] **Portrait:** `qa_portrait_lock_test` passes. It checks the `SystemChrome` lock before `runApp`, the manifest entry, and that large landscape screens fit at 1.3× text.
- [x] **First session:** ads_policy_test "studio rule: never in the first session" and `qa_startup_order_test` pass.

### Regression check on the 29 regenerated levels
- [x] **Solvability:** `--verify` brute-forces exactly one solution per row and a full line-logic solve. QA also ran the game's `solveRow` independently on the starting state of every shipped level, and every row was solved.
- [x] **Content rules:** `verifyCatalogue` and `content_variety_test` find no duplicate tiles and no "too similar" level pair. The new `sharedRows` and `tooSimilar` code runs only in the tool and the tests; it is never called at runtime, so it adds no start-up cost.
- [x] **Difficulty curve:** QA compared b4e880e with 17ace93 per level, using three metrics: empty stitches, rows that need the gap rule, and anchor %.
  - **Tutorials and pack openers:** L1–5 and the openers L21 and L41 are identical.
  - **Pack 1 (L6–20):** gap-rule rows stay between 1 and 3 per level in the new set. The old L15 spike (6 of 9 rows) is now 2 of 9, so the early curve is smoother than before. No level from L6 to L20 needs more work than the old set's maximum for that stage.
  - **Pack 2:**
    - L24 and L25 rise from 4 to 6 of 8 gap rows, the same as L22 and L26.
    - L35 drops from 8 to 3 of 10, with 41% anchors. This makes a dip at L35, an easier level in the middle of the pack, not a spike.
  - **Pack 3:**
    - L46 rises from 2 to 6 of 9 gap rows (80 empty stitches). That is in line with L45 and L49 (5 and 6 gap rows) and is not an early spike.
    - L60 is now the hardest level in pack 3 (106 empty, 8 of 12 gap rows), which suits a finale.
  - **Names:** five levels kept their chart and changed only their name (L27, L31, L36, L44, L49).
- [x] **Colour-blind clue numbers:** clue numbers on unfinished rows are black in the colour-blind palette and indigo in the standard one (content_variety_test).

### Manual / judgement
- [x] Every acceptance criterion checked (table below)
- [x] Back button: no navigation changes since attempt 2.
- [ ] **Text fits at 1.3×:** fails in the "Out of hints" sheet (defect 1). Play, Complete, Pack, Menu and Settings still pass. The builder's 1.3× tests and QA's attempt-2 probes cover those screens.
- n/a Dark mode: light only, by design.
- [x] Offline launch: content is bundled, and the emulator launched without a network.
- [x] Settings has the privacy policy, privacy options, licences and Credits.
- [x] No placeholder or debug UI.
- [x] Ad placement:
  - No code changed since attempt 2 apart from the offer text and the "hints are used up" text.
  - The new wording is clearer: it says the ad is optional and that logic still works. It does not reward clicks, and it makes no "click the ad" claim.
- [x] Persistence: unchanged since attempt 2.

### Performance
- [x] Unchanged at runtime. The new verifier code is used only by the tool and the tests.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `--verify` OK. levels_test runs the verifier, and QA ran an independent solver pass. |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | L1–5 unchanged; app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test. Also no interstitial in the first session. |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | Every contrast stitch has a dot, clue numbers are black, and valid rows show a tick. |
| 7 | Game passes checklists/qa-release.md | **FAIL** | The 1.3× text item fails, and the suite is red with the QA test (defect 1). |

## Evidence
- "Out of hints" sheet on 320×568, measured with real Roboto metrics (not the square test font):

  | Text | Nav bar | Offer shown | Sheet height (cap 319.5) | Result |
  |---|---|---|---|---|
  | 1.0× | 0 | yes | 240 | fits |
  | 1.3× | 0 | yes | 292 | fits |
  | 1.3× | 48 dp | no | 288 | fits |
  | 1.3× | 48 dp | yes | 319.5 | **overflow** |

- **Where the overflow comes from:**
  - The offer text is now 113 characters, up from 55. At 1.3× on a 272 dp line it wraps to 4 lines (104 dp tall) instead of 2.
  - The modal sheet defaults to a cap of 9/16 of the screen height, which is 319.5 dp here.
  - The content needs about 340 dp: the button row ends at 516.5, plus 24 dp of padding and the 48 dp SafeArea inset.
  - The old text fits by about 30 dp, so this is a regression from this round.
- **With Flutter's default square test font** (used by every other widget test), the same sheet also overflows at 360×640 with 1.3× text when the offer is shown, and at 320×568 with 1.3× text even without the offer. QA treats the Roboto results as the device-accurate ones.
- **Difficulty data** comes from QA's per-level solver run over both level sets, compared side by side. The script was temporary and is not in the repo.
- **QA test files:**
  - New in this attempt, not committed: `test/qa/qa_hint_sheet_test.dart`, 16 cases, 1 failing.
  - Unchanged and passing: `qa_touch_target_test`, `qa_startup_order_test`, `qa_portrait_lock_test`.

## Defects (required if not PASS)
Addressed to **game-builder**.

1. **The "Out of hints" sheet overflows at 1.3× text on small phones** (regression from the new `Strings.hintAdOffer`).
   - **Problem:** on a 320×568 phone with 1.3× text and a 48 dp three-button navigation bar, the sheet with the rewarded-ad offer runs into its 9/16 height cap and overflows at the bottom.
     - This sheet is the opt-in ad prompt, so "Not now" and "Watch ad" must always be fully visible.
     - The builder's 1.3× tests never open this sheet.
   - **Fix:** make the sheet's content scroll. Pass `isScrollControlled: true` to `showModalBottomSheet` in `play_screen.dart`, and wrap the content in a `SingleChildScrollView`, or use `DraggableScrollableSheet`. Optionally, put the buttons in an `OverflowBar` so they stack instead of overflowing sideways.
     - Shortening the text alone is not enough: other locales and 2.0× text would bring the problem back.
   - **Acceptance:** all 16 cases of `test/qa/qa_hint_sheet_test.dart` pass. They cover 320×568 and 360×640, 1.0× and 1.3× text, 0 and 48 dp nav bars, and offer and no offer.
     - Each case requires no overflow, and both buttons inside the visible screen above the nav bar.
     - Do not delete or weaken the test.

## Notes
1. **For uniqueness-auditor:** 29 levels changed and 24 names changed. The auditor should re-check content repetition on this level set, as handoff 05 asks.
2. **For product-spec:** the L35 dip (3 of 10 gap rows, 41% anchors) is a gentle breather in the middle of pack 2. QA does not see it as a defect, but product-spec may want to check it.
3. **QA miss in earlier attempts:** attempts 1 and 2 did not open this sheet under 1.3× text. Under the square test font it also overflowed at 320×568 before this round. It is now covered.
4. **Still open from attempt 2:**
   - The L51–60 Complete motif is small at 320×568 with 1.3× text.
   - Compact rows that break a rule show no cross.
   - Clue numbers do not follow the system text size.
   - The rewarded SnackBar uses an app-lifecycle heuristic.
   - A manual mis-tap check on a real 360 dp device is still pending.
5. **release-guard** fails by design until accounts exist. It was skipped in this dispatch.
6. **Not committed:** QA committed nothing. `test/qa/qa_hint_sheet_test.dart` should go in with the builder's fix.
