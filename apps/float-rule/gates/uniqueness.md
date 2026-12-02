---
gate: uniqueness
app: float-rule
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness gate (final, pre-ship): Float Rule

## Verdict
**PASS**: every hard check passes, and the score is **84/100** (80 needed). The cross-app and store checks are clear. Three findings cost points but do not block: two motif tiles that are really one, a palette close to shaping-steps' palette, and store copy that sits just under the review line.

**Scope (at commit cf907b2):**
- **float-rule:** concept.md, spec.md (difficulty line), research/competitors.csv, gates/uniqueness-precheck.md, gates/qa.md (header), handoffs/04, ASSETS.md, app/lib (theme.dart, game/stitch_palette.dart, play_screen.dart sound call), app/tool/motifs.dart, all 60 files in app/assets/levels/ plus index.json, store/listing.md, store/icon-512.png, store/feature-graphic.png, and store/screenshots (01, 02 and 07 viewed).
- **Portfolio comparison:**
  - shaping-steps: palette #F3ECE2;#1F5C5B;#C4673F, icon pHash `be9dc164915a3d85`, listing, icon, screenshot 01.
  - yarn-runway: palette #A9D3EE;#2E3338;#F2C230, icon pHash `b949c7b238cdc361`, listing.
- **Not read:** gates/compliance.md (it exists, PASS per gate_status.py, but I did not review it) and gates/legal.md (does not exist yet).

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: concept 0.146 (shaping-steps), 0.104 (yarn-runway). Store copy (short + full description) 0.282 vs shaping-steps' listing and 0.182 vs yarn-runway's listing. The full description alone scores 0.281 and 0.178. The short descriptions score 0.000 against both |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: concept highest 0.283 (Knitzle Sort: Yarn Puzzle). Store copy vs the competitors.csv summaries: highest 0.114 (Nonogram.com Color). Store copy vs five more store apps found at this gate: highest 0.216 (Knithub: Colorwork Charts, a chart-design tool) |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `dbd92464d3931ccc`. Distance 22 vs shaping-steps (`be9dc164915a3d85`) and 38 vs yarn-runway (`b949c7b238cdc361`) |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**: no app named "Float Rule", "FloatRule" or "Colourwork/Colorwork Logic" was found on Play or the App Store. Nearest names: **Float Sort** (Onetap Global, `onetap.game.floatsort`, Android Puzzle, 3D bath-toy match-3 sort; ratio 0.70 vs "Float Rule", 0.42 vs the full title) and **Float: Puzzle** (iOS only, tile fill; 0.78 bare, 0.44 full). "Float" is a common word and is the knitting term the game is built on. The second words differ (Rule vs Sort/Puzzle), and the full title adds "Colourwork Logic". Theme and art differ completely, so there is no store confusion. Trademark clearance belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: the icon and SVGs are hand-written originals (ASSETS.md). The 26 motif tiles in tool/motifs.dart are original small geometric/nature repeats, and the 60 levels are generated from them. There are no regional style names or brand names in level names, store copy or graphics. "Fair Isle" and "Scandinavian" appear only in code comments (motifs.dart:5, theme.dart:5), which users never see. Audio is only the platform `SystemSound.click`. The screenshots and feature graphic show only the app's own widgets |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `float-rule` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Each row is solved on its own from three things: a dark-stitch count at the row end, a max-run "float" limit, and pinned stitches. There are no column clues, and pack 3 adds wrap-around rows. Finished rows render as knitted stitches. Neither of our apps is a game. Every knit/yarn game found on the store is a sort, untangle, connect or match game: Wool Knit, Knitzle Sort, Knit Craze, Yarnation, Yarn Loop, Yarnzle Stitch, Knit Puzzle (Brew), Float Sort, Color Pump/Weave. None uses yarn-sort mechanics, and the game avoids them. It loses 4 points because the rules are built from public logic-genre parts: a run-length limit with pre-filled cells is the Takuzu/Binairo rule (e.g. Binaire: "no more than two identical numbers together", but with equal counts and column rules), and the row count clue comes from nonograms. Knitgram (iOS) already puts a knit skin on a nonogram. The combination is new, but each piece is familiar |
| Content set | 20 | 16 | There are 60 levels, above the 50 quota. All are generated from 26 original tiles. No two solutions are identical, even allowing for shift, mirror or colour swap. Every level is verified to have one unique solution (QA re-ran `--verify`). Nothing is shared with our other apps. It loses 4 points because of the regenerated L51–60: **the "Snowflake" tile is the "Diamond" tile moved 3 stitches sideways** (motifs.dart; each row is an exact 3-stitch rotation). In round rows that shift makes no visible difference. As a result: (a) L52 "Diamond & Seed" and L55 "Snowflake & Seed" are the same motif pair. All 10 rows of L52 appear in L55 when colours are swapped, and L55 adds one row. (b) The top band of L60 "Snowflake & Fern" (rows 1–5) is identical byte for byte to L52's top band. (c) The shared tile also appears in L12, L47 and L56. Band reuse inside pack 3 is also high: L58 "Cross & Wave" and L59 "Fir & Wave" share 10 of 11 rows in order (allowing for shift and colour swap). The puzzles still differ (clues and pins differ), so this is a variety defect, not a uniqueness breach |
| Visual identity (palette, typography, icon silhouette) | 15 | 11 | The icon is a cream knit-V diamond with a rust plus-shaped centre on deep indigo. Shaping-steps' icon is a teal/terracotta V-stitch staircase on oatmeal. pHash distance is 22, and at thumbnail size one icon reads dark and the other light. The feature graphic is indigo with the icon on the left; shaping-steps' is light oatmeal. It loses 4 points: <br>• Both icons use a knit "V" stitch grid with a rust accent. <br>• Two of the three palette colours are near-duplicates of shaping-steps' palette (CIELAB ΔE): cream #F4EEDC vs #F3ECE2 is ΔE 4.1, and rust #B5532E vs #C4673F is ΔE 7.5. <br>• Both UIs sit on a pale beige page (#E9E3D1 vs #F3ECE2). <br>• Both use Roboto. <br>The primary/ground colour (indigo #2B2D6E) is distinct from both other apps. Nothing comes close to yarn-runway |
| Screen flow / UX | 15 | 14 | The game flow is Menu (knitted band, Continue) → Pack → Play (board, float badge, clue chips, Undo/Hint) → Complete panel (motif name, stars) → Next. This is not the starter list → input → result skeleton that shaping-steps and yarn-runway share. It loses 1 point for the shared settings/consent tiles from studio_core |
| Name & store copy | 10 | 8 | "Float Rule" is distinct within our portfolio (title ratios 0.18 and 0.34). The copy is written from the game's own strings and is not templated: the section structure and wording differ from shaping-steps. It loses 2 points: <br>• "Float" is also the first word of Float Sort, a Puzzle game on Android. <br>• The copy scores 0.282 vs shaping-steps, only 0.018 under the 0.30 review line (see Notes) |
| Audio / feel | 5 | 5 | There is no SFX set, only an optional platform click. The calm, untimed, no-lives deduction pace suits the knitting theme, and finished rows turn into stitches |
| Audience / positioning | 10 | 9 | Adults who like logic puzzles and knitters who know colourwork. The reason to pick it is clear: real deduction instead of hypercasual sorting. It loses 1 point because it is our third app in the knitting niche |
| **Total** | **100** | **84** | |

## Evidence
- `python3 scripts/similarity_check.py apps/float-rule/concept.md --registry studio/registry/concepts.csv --competitors apps/float-rule/research/competitors.csv` printed `Verdict: PASS` (exit 0).
  - Own apps: 0.146 shaping-steps (name 0.26), 0.104 yarn-runway (name 0.38).
  - Store: 0.283 Knitzle Sort, 0.256 Knit Craze, 0.227 Wool Knit, 0.223 Yarn Loop (name 0.44), 0.220 Pic-a-Pix Color.
- `python3 scripts/similarity_check.py --icons apps/float-rule/store/icon-512.png --json` printed `PASS`, hash `dbd92464d3931ccc`, nearest `apps/shaping-steps/store/icon-512.png` at distance 22, then yarn-runway at 38.
- Store copy: I used `similarity_check.features`/`cosine` on the extracted short and full descriptions of all three listings and on the competitors.csv summary + keywords. Titles were compared with `name_ratio`. Results are in the table above.
  - The overlap with shaping-steps is almost all one word: "row" contributes 117 of the dot product (9 uses here, 13 in shaping-steps). Next come "one" (45), "stitch" (24) and "every" (21).
- Level content: a scratch script read all 60 level files, compared solutions under cyclic shift (round levels only), global colour swap and row-order LCS, and checked the tile list in tool/motifs.dart for equivalent tiles.
  - The only equivalent tile pair is Diamond = Snowflake.
  - No duplicate level names. No duplicate solutions. Strict matching found no near-duplicate levels in packs 1–2.
  - The pack 3 pairs listed above are the only ones with 80% or more shared rows.
  - L51–60 names in the level files match ASSETS.md, and L1–50 are unchanged since build (handoff 04).
- Web searches on 2026-12-02 (no logins):
  - `"Float Rule" game app`
  - `site:play.google.com "Float Rule" OR "FloatRule" OR "Colourwork Logic" OR "Colorwork Logic"`
  - `site:play.google.com knitting logic puzzle colorwork chart game`
  - `knit puzzle yarn game Google Play top 2026 Knit Out Yarn Sort`
  - `knitting nonogram logic puzzle app stitch chart deduction game android`
  - `Takuzu Binairo app Google Play ...`

  Store pages I opened:
  - Knithub: Colorwork Charts (Play, Art & Design, a design tool)
  - Yarnzle Stitch (sort)
  - Knit Puzzle by Brew Games (drag/connect)
  - Color Pump Puzzle (sort)
  - Knitgram (iOS knit nonogram)
  - Binaire: Binary Puzzle (Takuzu)
  - Float Sort (Onetap, Android)
  - Float: Puzzle (iOS only)

  None of these uses a float limit with row-only count clues.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#2B2D6E;#F4EEDC;#B5532E` (UI page `#E9E3D1`; colour-blind alternate is black + cream with dots)
- icon_hash: `dbd92464d3931ccc` (pHash, store/icon-512.png)
- differentiator: "Row-only deduction under a knitting float limit: dark-stitch count + max-run rule + pinned stitches, wrap-around rounds, no column clues"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- **Listing copy vs shaping-steps (0.282):** retuning is not required for this gate, because the score is under 0.30. I recommend it anyway (growth-publisher, copy only). The margin is 0.018, and any later edit that adds "row" would push the score into manual review. These four wording changes lower it to **0.222**, and I re-measured them:
  1. "How a row works" → "How to solve a chart"
  2. drop ", row by row," from the first paragraph
  3. "Every row is worked out on its own" → "Each line is worked out on its own"
  4. "A row turns green" → "A line turns green", and "The number at the end of a row" → "The number at the end of each line"

  Making only the first three changes gives 0.241. Re-run the cosine after any edit.
- **Content variety fix (game-builder, non-blocking, do before v1.1 or during any level regeneration):**
  - Redraw or remove the "Snowflake" tile in tool/motifs.dart so it is no longer the Diamond tile shifted by 3 stitches. Then regenerate the levels that use it (L47, L55, L60; L12/L52/L56 use Diamond).
  - Consider a rule in gen_levels.dart that rejects tile pairs that are equal up to rotation, and levels that share 80% or more of their rows with an earlier level.
  - If L60's name changes, update the listing's example "Snowflake & Fern" and ASSETS.md to match.
  - Any regeneration of levels must come back through this gate.
- Palette: future studio apps in the knitting niche should avoid the cream + rust/terracotta pair. That pair is now used by two of our three apps.
- Housekeeping, not a defect: the code comments "Fair Isle" (motifs.dart:5) and "Scandinavian" (theme.dart:5) do not reach users. The legal gate may still want them neutralised.
- The decisions log mentions a future "colourwork chart maker". It must be checked against this app: it is the same niche, it would also show charts, and the name must avoid "Colourwork Logic".
- Keep the release plan's rule: never ship on the same day as shaping-steps or yarn-runway.
- Re-run this gate if the title, icon, description or level set changes before upload.
