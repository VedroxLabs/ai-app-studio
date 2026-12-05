---
gate: uniqueness
app: float-rule
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 3
---

# Uniqueness gate (final, pre-ship): Float Rule

## Verdict
**PASS**: every hard check passes, and the score is **88/100** (80 needed). Attempt 1 scored 84 and attempt 2 scored 87.
- The mirror gap from attempt 2 is fixed. `sharedRows` now allows for mirror, shift, colour swap and vertical offset.
- My independent check, which also allows for the mirror, finds no pair of levels sharing more than half its rows.
- The listing and icon are unchanged in substance. The listing still scores 0.218 vs shaping-steps, and the icon pHash is the same.

**Scope (at commit c051486):**
- **Re-checked for this attempt:**
  - handoffs/06 (the old → new name list)
  - `sharedRows` in app/lib/game/logic/verifier.dart
  - all 60 files in app/assets/levels/
  - app/tool/motifs.dart (unchanged since 65100e4)
  - the level names in ASSETS.md
  - store/listing.md (diff from 65100e4: screenshot captions and a copy-note line only)
  - store/icon-512.png and store/feature-graphic.png (unchanged)
- **Carried over from attempt 1:** concept, competitors, palette and screen flow are unchanged.
- **Portfolio comparison:**
  - shaping-steps: palette #F3ECE2;#1F5C5B;#C4673F, icon pHash `be9dc164915a3d85`, listing.
  - yarn-runway: palette #A9D3EE;#2E3338;#F2C230, icon pHash `b949c7b238cdc361`, listing.
- **Not read:** gates/compliance.md, gates/legal.md, and the QA attempt 3 BLOCK (the hint-sheet fix is UI, not uniqueness).

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: concept 0.146 (shaping-steps), 0.104 (yarn-runway). Store copy (short + full description): **0.218** vs shaping-steps and 0.153 vs yarn-runway. The full description alone scores 0.223 and 0.153. The short descriptions score 0.000 against both |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: concept highest 0.283 (Knitzle Sort: Yarn Puzzle). Store copy vs the competitors.csv summaries: highest 0.117 (Nonogram.com Color). Store copy vs the five extra store apps from attempt 1: highest 0.176 (Knithub: Colorwork Charts) |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `dbd92464d3931ccc`, unchanged. Distance 22 vs shaping-steps and 38 vs yarn-runway |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS** (unchanged from attempt 1): no app named "Float Rule" or "Colourwork/Colorwork Logic" on Play or the App Store. Nearest are Float Sort (Onetap, Android Puzzle, bath-toy match sort; name ratio 0.70 bare, 0.42 vs full title) and Float: Puzzle (iOS only; 0.78 bare, 0.44 full). The second word, the theme and the art all differ. Trademark clearance belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: all level names are original nature/geometric words drawn from the 26 original tiles. The listing's example names are real level names at c051486: Fir L2, Rain & Moss L7, Pine & Leaf L20, Fir & Snowflake L13. The screenshot captions match the level files: L12 "Lattice & Bird", L20 "Pine & Leaf", L25 "Twig & Moss", L45 "Ripple & Cross II", L8 "Ladder & Chain" |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `float-rule` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Unchanged. Each row is solved on its own from a row-end dark-stitch count, a float (max-run) limit and pinned stitches, with no column clues and with wrap-around rounds. Neither of our apps does this, and no knit/yarn store game does. Those are all sort, untangle, connect or match games, and no yarn sort mechanic is used here. It loses 4 points because the parts are familiar from public logic genres: the Takuzu/Binairo run-length limit with givens, and the nonogram row count. Knitgram (iOS) is a knit-themed nonogram |
| Content set | 20 | 19 | There are 60 levels, above the 50 quota. All come from 26 original tiles and none is shared with our other apps. <br>• **Independent repetition check:** <br>  – no two tiles are equivalent, even allowing for shift, mirror, colour swap or vertical rotation <br>  – no duplicate level names <br>  – no duplicate solutions, allowing for shift (round levels), mirror or colour swap <br>  – shared rows compared in line, under one whole-chart shift, mirror, colour swap and vertical offset, give **0 pairs over half**. The highest is exactly half (5 of 10), for L52 "Diamond & Seed" / L58 "Diamond & Chain", L54 / L55 and L51 / L55. <br>• It loses 1 point: L52 and L58 both open with the same 5-row Diamond band (L58's is colour-swapped). That sits at the rule's limit and is a named reuse of one tile. Pack 3's short-repeat rows (period of 4 or less) still score high on the looser row-by-row match (for example L52/L58 at 9 of 11), which is expected for small colourwork repeats |
| Visual identity (palette, typography, icon silhouette) | 15 | 11 | Unchanged. It loses 4 points: <br>• The icon is a knit-V diamond on indigo, at pHash distance 22 from shaping-steps' V-stitch staircase on oatmeal. Both use knit "V" stitches with a rust accent. <br>• Cream #F4EEDC and rust #B5532E are ΔE 4.1 and ΔE 7.5 from shaping-steps' #F3ECE2 and #C4673F. <br>• Both UIs sit on a pale beige page. <br>• Both use Roboto. <br>The indigo main colour is distinct |
| Screen flow / UX | 15 | 14 | Unchanged: Menu → Pack → Play → Complete → Next. This is not the starter list → input → result skeleton. It loses 1 point for the shared studio_core settings tiles. The hint sheet is now scrollable, which has no uniqueness impact |
| Name & store copy | 10 | 9 | The copy scores 0.218 vs shaping-steps and 0.153 vs yarn-runway, and the store-facing text is unchanged since attempt 2. It loses 1 point for "Float" being shared with Float Sort (Android Puzzle) |
| Audio / feel | 5 | 5 | Unchanged: only an optional platform click, and a calm, untimed deduction pace |
| Audience / positioning | 10 | 9 | Unchanged: adults who like logic puzzles and knitters. It loses 1 point because it is our third app in the knitting niche |
| **Total** | **100** | **88** | |

## Evidence
- `python3 scripts/similarity_check.py apps/float-rule/concept.md --registry studio/registry/concepts.csv --competitors apps/float-rule/research/competitors.csv` printed `Verdict: PASS` (exit 0). Own apps: 0.146 and 0.104. Top store app: 0.283.
- `python3 scripts/similarity_check.py --icons apps/float-rule/store/icon-512.png --json` printed `PASS`, hash `dbd92464d3931ccc`, distances 22 (shaping-steps) and 38 (yarn-runway). The icon, feature graphic, app/assets/icon and motifs.dart have no diff since 65100e4.
- Store copy: `similarity_check.features`/`cosine` on the extracted short + full description vs each listing and each competitor's summary + keywords. Results are in the table above.
- Repetition check: a scratch Python script, independent of the Dart verifier, read all 60 levels and tool/motifs.dart. It ran:
  1. **Tile equivalence.** Each tile pair was widened to a common width and compared allowing for cyclic shift, mirror, colour swap and vertical rotation. Result: none.
  2. **Duplicate names and solutions.** Result: none.
  3. **Aligned shared rows** with mirror, colour swap, vertical offset and cyclic shift (shift for round levels only), flagging pairs that share more than half the rows of either level. Result: 0 pairs. The maximum is exactly 0.5, in the pairs listed above.
  4. **A looser row-by-row LCS** with independent cyclic shifts, for context. The top pair is L52/L58 at 9 of 11 rows.

  The repo's `sharedRows` now includes the mirror and applies the shift to flat levels too, which is stricter than my check. Both agree that no pair goes over half.
- The level names in ASSETS.md match all 60 level files (0 mismatches).

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#2B2D6E;#F4EEDC;#B5532E` (UI page `#E9E3D1`; colour-blind alternate is black + cream with dots and black clue numbers)
- icon_hash: `dbd92464d3931ccc` (pHash, store/icon-512.png)
- differentiator: "Row-only deduction under a knitting float limit: dark-stitch count + max-run rule + pinned stitches, wrap-around rounds, no column clues; 60 levels from 26 original non-equivalent tiles"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- Optional, for a future level pass (game-builder): give L58 a different lead band than L52's Diamond band, or tighten the rule to "half or more". This is not required.
- Palette: future knitting apps from the studio should avoid the cream + rust/terracotta pair, which two of our three apps now use.
- Housekeeping: the "Fair Isle" (motifs.dart) and "Scandinavian" (theme.dart) code comments are not seen by users. The legal gate may still want them neutralised.
- A future "colourwork chart maker" (decisions log) must be checked against this app, and its name must avoid "Colourwork Logic".
- Keep the release plan's rule: never ship on the same day as shaping-steps or yarn-runway.
- Re-run this gate if the title, icon, description or level set changes before upload.
