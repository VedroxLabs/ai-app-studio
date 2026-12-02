# Spec: Float Rule (`float-rule`)

Author: product-spec · Builder: game-builder · Date: 2026-12-02
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS)

## Goal
A calm, deduction-only logic puzzle where solving rows of stitches under the colourwork float rule reveals an original knitted motif.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Menu | Continue / packs | Continue button, pack list with progress, settings | none on first session |
| 2 | Pack | Level grid | 1–60 tiles with stars, locked state | banner |
| 3 | Play | Solve the chart | Grid (rows × stitches), per-row clue at the right end ("4 contrast"), float limit badge ("max 3"), anchor stitches pre-filled, tap cycles empty → main → contrast → empty, row turns green when valid, undo, hint button (rewarded) | **no banner** during play |
| 4 | Complete | Reveal | Grid morphs into knitted-stitch texture motif, stars (no hints / no mistakes), Next | interstitial before Next (natural break) |
| 5 | Settings | Studio tiles | sound (system click, no audio assets), colour-blind palette, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Read the clues → place stitches by deduction → row validates → finish grid → motif reveal and stars → next level.

## Rules (canonical, for the solver and the tutorial)
1. Each cell is main (M) or contrast (C). 2. Each row shows the number of C cells. 3. No row may contain a run of the same colour longer than the pack's float limit N. 4. Anchors are fixed. 5. "In the round" packs: runs wrap from the last stitch to the first. 6. Three-colour pack: per-row counts for C1 and C2, and the float rule applies to each colour.
Every level must have exactly **one** solution, reachable without guessing (solver uses only line logic).
"Line logic" = count rule, float rule, and the gap-capacity rule (min/max contrast each empty gap can hold next to its fixed neighbours, summed against the clue). All are sound. The verifier also brute-forces exactly one solution per row.

## Content set
Type: levels · Count: **60** at launch (min quota 50) in 3 packs (Flat 2-colour N=3, Flat N=2 tighter, In the round). Pack 4 (3-colour) is a post-launch update. Source: **generated** by `app/tool/gen_levels.dart` (Dart, so it shares the game's solver used for hints; deterministic, seeded). Motifs: 26 original "peerie" tiles (geometric/nature) defined in `app/tool/motifs.dart`, stacked in bands Fair Isle-style. Under max 3 / max 2 floats the charts are banded textures, not large pictures. Store listing must not promise "pictures". Anchors are added until the solver confirms a unique, logic-only solution. Stored at: `assets/levels/*.json` (same folder and `index.json` pattern as the starter, new per-level schema: rows, stitches, floatLimit, round, clues, anchors, solution).

## Games only
- Difficulty curve: L1–5 tutorial (6–8 stitch rows, 4–6 rows, many anchors, one rule introduced per level; L1 float limit = width, badge hidden, so it teaches rule 2 alone); L6–20 8–10 sts, max 3; L21–40 fewer anchors, 12 sts, max 2; L41–60 in the round, max 3, 12 sts (L41–50 8–10 rows; L51–60 10–12 rows; narrowed from 16 sts after QA attempt 1 so stitches stay ≥ 24 dp on a 320 dp phone). Extra overlays at L21 (max 2) and L41 (round).
- Reward economy: stars = 1 for finishing, +1 no hints, +1 no mistakes (a mistake = leaving a row red and moving to another stitch or taking a hint). Stars unlock the next pack (40 stars for pack 2, 90 for pack 3); levels unlock in order inside a pack. Hints: reveal-and-pin one stitch (fixes a wrong stitch first, else the next line-logic deduction); 3 free, +1 per rewarded ad (opt-in, offered only when out of hints and after L3), cap 5 held.
- First 60 seconds: menu → "Play" → L1 overlay explains rule 2 with one animated row → player solves a 6×4 grid in ~30 s → reveal → L2 introduces the float limit. No ads before L3 completes.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Pack screen only (never Menu), after L3 completes | – |
| Interstitial | Complete → Next | ≥ 90 s and ≥ 2 levels apart, never before L3 |
| Rewarded | "Get a hint" button, opt-in | user-initiated |

## Data
Collected by our code: **none**. Stored locally: progress, stars, hints, settings.

## Visual direction (for asset-art)
Mood: quiet, cosy, Scandinavian colourwork. Palette idea: cream main + deep indigo contrast (default), plus colour-blind-safe alternate. Stitch texture via simple vector "V" stitches, no photos. Icon: a small two-colour V-stitch motif. Must differ from: shaping-steps, yarn-runway, and every yarn-sort game listed in `research/competitors.csv` (no 3D yarn balls or spools).

## Acceptance criteria
1. `cd apps/float-rule/app && dart run tool/gen_levels.dart --verify` confirms all 60 levels have exactly one solution solvable by line logic alone.
2. Row validation catches each rule (count, float limit, wrap-around in round packs) with unit tests.
3. A full playthrough of L1–5 needs no text outside the tutorial overlays.
4. No ad appears before L3 completes; interstitial respects ≥ 90 s and ≥ 2 levels.
5. Progress, stars and hints persist across restarts.
6. Colour-blind palette keeps every level solvable (shape markers on contrast stitches).
7. Game passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
| 1 Unique, line-logic-only levels | PASS | `verifier.dart` checks clues, float rule, anchors, brute-force exactly-1 completion per row, and a full solve with the standard line-logic config. Generator also forces each level to need its curve's rule (L2–3 float, L4+ gap). Run by `test/levels_test.dart` and by builder's `--verify` (60 OK). Product-spec reviewed the code but did not re-run it. QA re-runs it. |
| 2 Row validation per rule, unit-tested | PASS | `test/logic/row_rules_test.dart` covers count (too many C / M), float (main and contrast runs, caught mid-row), wrap-around in the round. |
| 3 L1–5 need only the overlays | PASS (QA to confirm by hand) | One rule per level: count, float, anchor, gap, stars. L1 solvable by count alone, L2 needs float (`levels_test`). The first-60-s flow is covered in `app_test`. Other on-screen text is labels only (clues, badge, buttons). |
| 4 No ad before L3; ≥ 90 s and ≥ 2 levels | PASS | `ProgressStore.adsAllowed` gates interstitial, rewarded and banner. `AdBreaks` adds ≥ 2 levels on top of the shared 90 s pacer (`ads_policy_test`). No banner during play. |
| 5 Progress, stars, hints persist | PASS | `progress_store_test` (restart) and `app_test` (WIP restore). WIP keeps one slot (accepted). |
| 6 Colour-blind palette solvable | PASS | Logic is colour-independent. Cream + black with a dot on every contrast stitch and clue swatch, and tick/cross on rows (`game_test` L41, `app_test`). |
| 7 Passes `checklists/qa-release.md` | PENDING | No `gates/qa.md` yet. `flutter build apk --debug` and the emulator smoke test still need confirming on `app-ci`. |

**Spec deviations (handoff 03) all accepted. None of them weakens the differentiator** (deduction from row-end counts + float rule, no cross clues, knitted reveal): (1) Dart generator at `app/tool/gen_levels.dart`; (2) motifs in code as peerie bands. These are authentic colourwork under max 2–3 floats and still original geometric/nature motifs; (3) line-logic definition (sound, plus brute-force uniqueness); (4) L1 float limit = width; (5) pack 3 at max 3, 12/16 sts; (6) star rules; (7) hint = reveal-and-pin, fixes a wrong stitch first; (8) in-order level locking; (9) system-click sound, and no Menu banner, with the Pack banner waiting until after L3 (both stricter than the spec).

**Verdict:** ACCEPTED for QA. Rework cycle 0, with no rework items. Update after QA attempt 1: L51–60 narrowed to 12 stitches and a compact clue column added, so every level has ≥24 dp stitches on a 320 dp phone (`test/touch_target_test.dart`). Phones are locked to portrait.
