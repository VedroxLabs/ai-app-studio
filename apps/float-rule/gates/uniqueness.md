---
gate: uniqueness
app: float-rule
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 2
---

# Uniqueness gate (final, pre-ship): Float Rule

## Verdict
**PASS**: every hard check passes, and the score is **87/100** (80 needed). Attempt 1 scored 84.
- The defects from attempt 1 are fixed:
  - The Snowflake tile is no longer a copy of Diamond.
  - The L52/L55/L60 duplicates are gone.
  - The store copy now sits well under the review line.
- One small content-variety gap remains. It does not block (see Content set and Notes).

**Scope (at commit 65100e4):**
- **Re-checked for this attempt:**
  - handoffs/05
  - app/tool/motifs.dart
  - the similarity rules in app/lib/game/logic/verifier.dart
  - all 60 files in app/assets/levels/
  - the level names in ASSETS.md
  - store/listing.md (diff from d6cda4d)
  - store/icon-512.png (unchanged since attempt 1)
  - store/screenshots/02 (viewed)
- **Carried over from attempt 1:** everything else is unchanged since d6cda4d. That covers concept, competitors, icon, feature graphic, palette and screen flow. The app/lib diff only touches strings, the clue colour and the verifier.
- **Portfolio comparison:**
  - shaping-steps: palette #F3ECE2;#1F5C5B;#C4673F, icon pHash `be9dc164915a3d85`, listing.
  - yarn-runway: palette #A9D3EE;#2E3338;#F2C230, icon pHash `b949c7b238cdc361`, listing.
- **Not read:** gates/compliance.md and gates/legal.md.

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: concept 0.146 (shaping-steps), 0.104 (yarn-runway). Store copy (short + full description): **0.218** vs shaping-steps (0.282 at attempt 1) and 0.153 vs yarn-runway. The full description alone scores 0.223 and 0.153. The short descriptions score 0.000 against both |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: concept highest 0.283 (Knitzle Sort: Yarn Puzzle). Store copy vs the competitors.csv summaries: highest 0.117 (Nonogram.com Color). Store copy vs the five extra store apps from attempt 1: highest 0.176 (Knithub: Colorwork Charts) |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `dbd92464d3931ccc`, unchanged. Distance 22 vs shaping-steps and 38 vs yarn-runway |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS** (unchanged from attempt 1): no app named "Float Rule" or "Colourwork/Colorwork Logic" on Play or the App Store. Nearest are Float Sort (Onetap, Android Puzzle, bath-toy match sort; name ratio 0.70 bare, 0.42 vs full title) and Float: Puzzle (iOS only; 0.78 bare, 0.44 full). The second word, the theme and the art all differ. Trademark clearance belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: the redrawn Snowflake tile (`#...#.` / `.#.#..` / `#.#..#` / `.#.#..` / `#...#.`) is an original X-shaped flake. The level names are original nature/geometric words. The new hint strings name no third party. The listing's example names are real level names: Fir L2, Rain & Moss L7, Pine & Leaf L20, Fir & Snowflake L13 |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `float-rule` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Unchanged. It loses 4 points: <br>• Each row is solved on its own from a row-end dark-stitch count, a float (max-run) limit and pinned stitches, with no column clues and with wrap-around rounds. Neither of our apps does this, and no knit/yarn store game does. Those are all sort, untangle, connect or match games, and no yarn sort mechanic is used here. <br>• But the parts are familiar from public logic genres: the Takuzu/Binairo run-length limit with givens, and the nonogram row count. Knitgram (iOS) is a knit-themed nonogram |
| Content set | 20 | 18 | There are 60 levels, above the 50 quota. All come from 26 original tiles and none is shared with our other apps. <br>• **Re-run of the repetition check:** <br>  – no two tiles are equivalent, even allowing for shift, mirror, colour swap or vertical rotation after widening to a common width <br>  – no duplicate level names <br>  – no duplicate solutions, allowing for shift (round levels), mirror or colour swap <br>  – the builder's own rule (shared aligned rows under one whole-chart shift, colour swap and vertical offset) finds **0** pairs that share more than half their rows. <br>• It loses 2 points because the verifier leaves out the **horizontal mirror**. The tile check allows for it, but the level check does not. Allowing for the mirror, 4 pairs go over the more-than-half line: <br>  – L25 "Twig & Moss" / L27 "Twig & Moss II": 5 of 8 rows (flat, mirrored and colour-swapped) <br>  – L43 "Cross & Snowflake" / L48 "Snowflake & Cross": 5 of 8 <br>  – L46 "Rain & Fir" / L60 "Leaf & Rain II": 5 of 9 <br>  – L47 "Lattice & Seed II" / L53 "Zigzag & Lattice": 6 of 9 <br>• Each of these pairs shares a named tile, so it reads as the same band reused, not a copied level. The clues and pins differ, and so do the other bands. <br>• Most pack 3 rows have a period of 4 or less (167 of 196), which explains why its looser row-by-row matches score high. That is a feature of short-repeat colourwork, not duplication |
| Visual identity (palette, typography, icon silhouette) | 15 | 11 | Unchanged. It loses 4 points: <br>• The icon is a knit-V diamond on indigo, at pHash distance 22 from shaping-steps' V-stitch staircase on oatmeal. Both use knit "V" stitches with a rust accent. <br>• Cream #F4EEDC and rust #B5532E are ΔE 4.1 and ΔE 7.5 from shaping-steps' #F3ECE2 and #C4673F. <br>• Both UIs sit on a pale beige page. <br>• Both use Roboto. <br>The indigo main colour is distinct. The colour-blind clue numbers are now black (new `clueText`), which is an accessibility fix and has no identity impact |
| Screen flow / UX | 15 | 14 | Unchanged: Menu → Pack → Play → Complete → Next. This is not the starter list → input → result skeleton. It loses 1 point for the shared studio_core settings tiles |
| Name & store copy | 10 | 9 | The copy now scores 0.218 vs shaping-steps (0.282 before), with room under the 0.30 line. The four requested wording changes were applied in full, the copy is still accurate, and the release notes are unchanged. It loses 1 point for "Float" being shared with Float Sort (Android Puzzle) |
| Audio / feel | 5 | 5 | Unchanged: only an optional platform click, and a calm, untimed deduction pace |
| Audience / positioning | 10 | 9 | Unchanged: adults who like logic puzzles and knitters. It loses 1 point because it is our third app in the knitting niche |
| **Total** | **100** | **87** | |

## Evidence
- `python3 scripts/similarity_check.py apps/float-rule/concept.md --registry studio/registry/concepts.csv --competitors apps/float-rule/research/competitors.csv` printed `Verdict: PASS` (exit 0). The figures are the same as attempt 1, because the concept is unchanged.
- `python3 scripts/similarity_check.py --icons apps/float-rule/store/icon-512.png --json` printed `PASS`, hash `dbd92464d3931ccc`, nearest shaping-steps at distance 22 and yarn-runway at 38. The icon, the feature graphic and app/assets/icon are unchanged since d6cda4d.
- Store copy: `similarity_check.features`/`cosine` on the extracted short + full description of each listing and on each competitor's summary + keywords. That gives 0.218 vs shaping-steps, 0.153 vs yarn-runway and 0.117 for the top competitor.
- Repetition check: a scratch script, independent of the Dart verifier, read all 60 levels and tool/motifs.dart. It ran:
  1. **Tile equivalence.** Each tile pair was widened to a common width and compared allowing for cyclic shift, mirror, colour swap and vertical rotation. Result: none.
  2. **Duplicate names and solutions.** Result: none.
  3. **The builder's aligned rule:** one whole-chart shift (round levels only), a colour swap and a vertical offset, counting pairs that share more than half their rows. Result: 0 pairs.
  4. **Check 3 plus a horizontal mirror.** Result: the 4 pairs listed above.
  5. **A looser row-by-row LCS** allowing independent cyclic shifts, for context. In pack 3 the top pair is L58/L60 at 9 of 11 rows. This is driven by period-4 rows, and neither the aligned check nor the mirror check flags that pair.
- The level names in ASSETS.md match all 60 level files (0 mismatches). Screenshot 02 shows L20 "Pine & Leaf", as the listing says.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#2B2D6E;#F4EEDC;#B5532E` (UI page `#E9E3D1`; colour-blind alternate is black + cream with dots and black clue numbers)
- icon_hash: `dbd92464d3931ccc` (pHash, store/icon-512.png)
- differentiator: "Row-only deduction under a knitting float limit: dark-stitch count + max-run rule + pinned stitches, wrap-around rounds, no column clues; 60 levels from 26 original non-equivalent tiles"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- **Mirror gap (game-builder, non-blocking, next level regeneration):**
  - Add the horizontal mirror to `sharedRows` in app/lib/game/logic/verifier.dart, so that it matches `duplicateTiles()`.
  - Then regenerate and resolve L25/L27, L43/L48, L46/L60 and L47/L53.
  - Any regeneration of levels must come back through this gate.
- Palette: future knitting apps from the studio should avoid the cream + rust/terracotta pair, which two of our three apps now use.
- Housekeeping: the "Fair Isle" (motifs.dart) and "Scandinavian" (theme.dart) code comments are not seen by users. The legal gate may still want them neutralised.
- A future "colourwork chart maker" (decisions log) must be checked against this app, and its name must avoid "Colourwork Logic".
- Keep the release plan's rule: never ship on the same day as shaping-steps or yarn-runway.
- Re-run this gate if the title, icon, description or level set changes before upload.
- Not part of this gate: `apps/float-rule/app/test/qa/zz_probe_test.dart` is untracked in the working tree. It was not created by this gate.
