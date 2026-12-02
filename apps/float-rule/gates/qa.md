---
gate: qa
app: float-rule
verdict: PASS
reviewer: qa
date: 2026-12-02
attempt: 4
---

# QA gate: Float Rule

## Verdict
**PASS** at 4fae284 (rework 3, handoff 06).
- **Defect fixed:** the attempt-3 defect is gone. The "Out of hints" sheet now scrolls, and its buttons stack instead of overflowing sideways. All 16 cases of `qa_hint_sheet_test` pass locally and on CI. On CI the test found Roboto through `FLUTTER_ROOT` and ran; it did not error.
- **Tests and build:**
  - The full suite is green locally and on CI: 108 tests, 0 failed, 0 skipped. All 24 QA tests are included.
  - `--verify` passes, and the generator is deterministic.
  - The APK builds, and the app launches and keeps running on API 24 and API 34.
- **Regenerated levels:** all 26 are uniquely solvable by line logic and pass the mirror-aware similarity rule.
- **Difficulty curve:** it has no blocking problem. Two curve observations go to product-spec (notes 1 and 2).

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test tool`: 44 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 108 passed, 0 failed, 0 skipped. `test/qa` (24 tests) also passes on its own.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. Regenerating left the working tree unchanged.
- [x] `flutter build apk --debug`: success. app-ci run 46825245118 at 4fae284, job "build (float-rule)": format 0 changed, analyze clean, "108 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/46825245118/job/143268660350
  - **Hint-sheet test on CI:** the log shows 16 "✅ … qa_hint_sheet_test.dart: sheet fits …" lines and no `StateError`. The runner exports `FLUTTER_ROOT=/opt/hostedtoolcache/flutter/stable-3.50.1-x64/flutter`, so the Roboto lookup succeeded.
  - If the font had not been found, `setUpAll` would have thrown and every case would have failed. So Roboto loaded and the cases really ran.
- [x] `app-ci` emulator smoke test (same run): launched with monkey, and `pidof` still found the app after 20 s.
  - API 24 success (pid 3520): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46825245118/job/143270542479
  - API 34 success (pid 3333): https://github.com/VedroxLabs/ai-app-studio/actions/runs/46825245118/job/143270542698
  - release-guard and release-manifest were not requested in this dispatch. No Android or manifest files have changed since b4e880e, so the manifest evidence from run 46820436214 still applies.

### Required tests exist
- [x] App boots to the home screen; every spec screen is reachable (app_test)
- [x] Consent completes before AdsService initialises (ads_policy_test, `qa_startup_order_test`)
- [x] No ad on the first screen of the first session (ads_policy_test, `qa_startup_order_test`)
- [x] Interstitial frequency cap; no interstitial in the first session (ads_policy_test)
- [x] Games: the game boots and runs one tick, and levels load from JSON (game_test, levels_test)

### Earlier QA checks, re-run
- [x] **Touch targets:** `qa_touch_target_test` and `touch_target_test` pass. Every stitch is at least 24 dp on 320×568 and 360×640. Level sizes are unchanged.
- [x] **Portrait:** `qa_portrait_lock_test` passes. It covers the `SystemChrome` lock before `runApp`, the manifest entry, and 1.3× text on large landscape screens.
- [x] **First session:** ads_policy_test "never in the first session" and `qa_startup_order_test` pass.
- [x] **Hint sheet:** all 16 cases of `qa_hint_sheet_test` pass. They cover 320×568 and 360×640, 1.0× and 1.3× text, 0 and 48 dp nav bars, and offer and no offer, using Roboto metrics.
  - The test's 16 cases and assertions are the same as QA's version. Only `_fontsDir()` changed: it tries more SDK locations and still fails loudly, never skips.
  - The fix (`isScrollControlled`, `SingleChildScrollView` with the safe-area padding, `OverflowBar`) also removes the old 9/16 height cap.

### Regression check on the 26 regenerated levels
- [x] **Uniqueness and solvability:** `--verify` brute-forces exactly one solution per row and does a full line-logic solve. QA's own run of the game's `solveRow` over every level's starting state found 0 unsolved rows.
- [x] **Similarity:** `sharedRows` now also tries a horizontal mirror. `verifyCatalogue` (levels_test) and `content_variety_test`, including the new mirror cases, report no too-similar pair. The 11 pairs listed in handoff 06 were resolved by regenerating.
- [x] **Difficulty curve:** QA compared 17ace93 with 4fae284 per level, using empty stitches, rows that need the gap rule, and anchor %.
  - **Tutorials:** L1–8, including tutorials L1–5, are identical. The pack openers L21 and L41 are identical.
  - **Pack 1:** L9 (2 of 7 gap rows), L11 and L12 changed by 3 empty stitches or fewer. L16 and L17 go up slightly (3 of 9) but stay below L18. **L15 goes back to 6 of 9 gap rows**: see note 1.
  - **Pack 2:** **L36 is now the hardest level in pack 2** (94 empty, 9 of 10 gap rows, 22% anchors). L39 and L40 drop to 4 and 3 of 10: see note 2. L26, L27 and L31 got slightly easier, and L34 and L37 slightly harder. These stay inside the pack's normal range.
  - **Pack 3:**
    - L43, L45 and L49 rise a little, and L47, L48 and L51 shift by 1–2 gap rows. All stay within the pack's normal range.
    - L58 (4 of 11) and L60 (89 empty, 4 of 12) got easier. L59 (102 empty, 7 of 12) is now the toughest level at the end of the pack. The finale is softer, but there is no spike.
- [x] **Names:** no repeated names across the 60 levels. ASSETS.md rows were updated by the builder.

### Manual / judgement
- [x] Every acceptance criterion checked (table below)
- [x] Back button: no navigation changes. The sheet still closes with back or swipe, which returns null, so no ad is shown.
- [x] Text fits at 1.3×: the hint sheet is fixed. Other screens are unchanged since attempt 2 and covered by the builder's 1.3× tests.
- n/a Dark mode: light only, by design.
- [x] Offline launch: content is bundled, and the emulator launched without a network.
- [x] Settings has the privacy policy, privacy options, licences and Credits.
- [x] No placeholder or debug UI.
- [x] Ad placement: unchanged since attempt 2. The opt-in sheet always shows "Not now" and "Watch ad" fully on screen (`qa_hint_sheet_test`).
- [x] Persistence: unchanged.

### Performance
- [x] No change at runtime. The mirror check doubles the cost of `sharedRows`, but it runs only in the tool and the tests.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Generator `--verify`: all 60 levels have exactly one solution, solvable by line logic alone | PASS | `--verify` OK; levels_test; QA's independent solver pass |
| 2 | Row validation catches count, float limit and wrap-around | PASS | row_rules_test |
| 3 | L1–5 playthrough needs no text outside the tutorial overlays | PASS | L1–8 unchanged; app_test "first 60 seconds" |
| 4 | No ad before L3 completes; interstitial ≥ 90 s and ≥ 2 levels apart | PASS | ads_policy_test, app_test, qa_startup_order_test. Also none in the first session. |
| 5 | Progress, stars and hints persist across restarts | PASS | progress_store_test, app_test |
| 6 | Colour-blind palette keeps every level solvable (shape markers on contrast stitches) | PASS | Every contrast stitch has a dot, clue numbers are black, and valid rows show a tick. |
| 7 | Game passes checklists/qa-release.md | PASS | This report |

## Evidence
- Local: Flutter at /home/user/sdk/flutter. Format, analyze, +108 tests, `--verify` OK, and regenerating produced no diff.
- CI: run 46825245118. The build job log is described above; the test reporter lists 16 passing `qa_hint_sheet_test` cases.
- Difficulty comparison: a temporary QA script, not in the repo, ran `solveRow` over both level sets. The figures are quoted above.
- QA test files: all four are committed in 4fae284 and pass. `qa_hint_sheet_test` has the builder's font-lookup change; the others are unchanged.

## Defects (required if not PASS)
None.

## Notes
1. **L15 is a mid-pack-1 technique bump** (two-way door, for product-spec/game-builder). 6 of its 9 rows need the gap rule, against 1–3 for every other level from L6 to L20.
   - The amount of work is in line with its neighbours: 53 empty stitches and 35% anchors.
   - The same level was already in the b4e880e set that passed in attempt 2. Attempt 3 had smoothed it to 2 of 9, and this round brought it back.
   - It is not a QA defect. To fix it, the generator could cap gap-rule rows in L6–20 (for example at 4).
2. **The end of pack 2 is softer than its middle.** L36 (9 of 10 gap rows, 22% anchors) is the hardest level in pack 2, while L39 and L40 (40–41% anchors) are among the easiest. Similarly, L60 is easier than L59. Product-spec may want the generator to order levels within a pack by difficulty. This does not block.
3. **For uniqueness-auditor:** 26 levels were regenerated (24 renamed), so it should re-check content repetition (handoff 06, ask 2).
4. **Still open from attempt 2:**
   - The L51–60 Complete motif is small at 320×568 with 1.3× text.
   - Compact rows that break a rule show no cross.
   - Clue numbers do not follow the system text size.
   - The rewarded SnackBar relies on an app-lifecycle heuristic.
   - A manual mis-tap check on a real 360 dp device is still pending.
5. **release-guard** fails by design until accounts exist. It was not part of this dispatch.
6. **Not committed:** QA committed nothing in this attempt.
