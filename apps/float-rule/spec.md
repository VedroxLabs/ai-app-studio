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
| 5 | Settings | Studio tiles | sound, colour-blind palette, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Read the clues → place stitches by deduction → row validates → finish grid → motif reveal and stars → next level.

## Rules (canonical, for the solver and the tutorial)
1. Each cell is main (M) or contrast (C). 2. Each row shows the number of C cells. 3. No row may contain a run of the same colour longer than the pack's float limit N. 4. Anchors are fixed. 5. "In the round" packs: runs wrap from the last stitch to the first. 6. Three-colour pack: per-row counts for C1 and C2, and the float rule applies to each colour.
Every level must have exactly **one** solution, reachable without guessing (solver uses only line logic).

## Content set
Type: levels · Count: **60** at launch (min quota 50) in 3 packs (Flat 2-colour N=3, Flat N=2 tighter, In the round). Pack 4 (3-colour) is a post-launch update. Source: **generated** by `tools/gen_levels.py` (original geometric/nature motifs drawn as small bitmaps by asset-art, then anchors chosen by the generator until the solver confirms a unique, logic-only solution). Stored at: `assets/levels/*.json` (same folder and `index.json` pattern as the starter, new per-level schema: rows, stitches, floatLimit, round, clues, anchors, solution).

## Games only
- Difficulty curve: L1–5 tutorial (6–8 stitch rows, 4–6 rows, many anchors, one rule introduced per level); L6–20 8–10 sts; L21–40 fewer anchors, 12 sts; L41–60 in the round, 12–16 sts.
- Reward economy: up to 3 stars per level; stars unlock next pack (40 stars for pack 2, 90 for pack 3). Hints: 3 free, +1 per rewarded ad (opt-in), cap 5 held.
- First 60 seconds: menu → "Play" → L1 overlay explains rule 2 with one animated row → player solves a 6×4 grid in ~30 s → reveal → L2 introduces the float limit. No ads before L3 completes.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Pack screen only | – |
| Interstitial | Complete → Next | ≥ 90 s and ≥ 2 levels apart, never before L3 |
| Rewarded | "Get a hint" button, opt-in | user-initiated |

## Data
Collected by our code: **none**. Stored locally: progress, stars, hints, settings.

## Visual direction (for asset-art)
Mood: quiet, cosy, Scandinavian colourwork. Palette idea: cream main + deep indigo contrast (default), plus colour-blind-safe alternate. Stitch texture via simple vector "V" stitches, no photos. Icon: a small two-colour V-stitch motif. Must differ from: shaping-steps, yarn-runway, and every yarn-sort game listed in `research/competitors.csv` (no 3D yarn balls or spools).

## Acceptance criteria
1. `tools/gen_levels.py --verify` confirms all 60 levels have exactly one solution solvable by line logic alone.
2. Row validation catches each rule (count, float limit, wrap-around in round packs) with unit tests.
3. A full playthrough of L1–5 needs no text outside the tutorial overlays.
4. No ad appears before L3 completes; interstitial respects ≥ 90 s and ≥ 2 levels.
5. Progress, stars and hints persist across restarts.
6. Colour-blind palette keeps every level solvable (shape markers on contrast stitches).
7. Game passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
