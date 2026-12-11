---
gate: uniqueness
app: round-repeat
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-03
attempt: 1
---

# Uniqueness gate (final, pre-ship): Round Repeat

## Verdict
**PASS**: every hard check passes, all four pre-check boundary conditions hold, and the score is **83/100** (80 needed).
- One of the 37 library motifs (Checks 4, the plain 2×2 checkerboard) matches float-rule's "Ring" tile once both are tiled. This is a generic primitive, not a reused asset. It is noted and cost points, but it does not block.
- The palette and the starter screen skeleton cost the other points.

**Scope (at commit d519e93):**
- **round-repeat:**
  - concept.md, spec.md (out-of-scope and AC8), research/competitors.csv (now including knitcalcs and the Tapestry Crochet Repeat Calculator), gates/uniqueness-precheck.md, gates/qa.md (header), ASSETS.md
  - app/lib/data/motifs.dart (all 37 motifs, rebuilt in Python from their formulas), app/lib/strings.dart, app/lib/engine/solver.dart and seam.dart, app/lib/features/seam/seam_screen.dart, app/lib/app/theme.dart, app/test/strings_test.dart (the banned-word list)
  - store/listing.md, store/icon-512.png, store/feature-graphic.png, and store/screenshots (01, 03 and 04 viewed)
- **Portfolio comparison:**
  - shaping-steps: listing, icon, palette #F3ECE2;#1F5C5B;#C4673F
  - yarn-runway: listing, icon, palette #A9D3EE;#2E3338;#F2C230
  - float-rule: listing, icon, palette #2B2D6E;#F4EEDC;#B5532E, and the 26 tiles in app/tool/motifs.dart
  - hook-across: concept.md only, because it has no listing yet; icon and palette #EEE8F4;#4A2545;#6FC2A0
- **Not read:** gates/compliance.md and gates/legal.md (written by other gates during this run; not reviewed here).

## Pre-check boundary conditions (all must hold, or BLOCK)

| # | Condition | Result |
|---|---|---|
| 1 | No float checker, float rule or puzzle/deduction mode, and no "float" in store copy | **Holds**: <br>• No "float" anywhere in the title, short or full description, release notes or feature graphic. <br>• Inside the app, `strings_test` bans float, tracker, increase and decrease in lib/strings.dart and assets/. <br>• A grep of app/lib finds "float" only in the Flutter API name `floatingActionButtonTheme` and one code comment ("Pinned, not floating"). Users see neither. <br>• No puzzle, deduction or solve-to-win mode exists. The listing names float-rule only by description, and only in internal notes |
| 2 | No row tracker, work mode or increase/decrease plan output | **Holds**: <br>• No tracker, row counter, current-row or work-mode strings or screens. <br>• The solver (`engine/solver.dart`) returns stitch counts, a repeat, a practical flag and one-stitch fixes (widen a band, or a seam filler with the stitches left over). It produces no increase or decrease plan. <br>• The copy describes only counts and left-over stitches |
| 3 | The multi-band solver and the seam view are present | **Holds**: <br>• `solve()` takes several bands of different widths. Screenshot 03 shows a 6/13/8-st stack, "Repeat: every 312 sts", "not practical", and three one-stitch fixes with Apply. <br>• The Seam view (`seam_screen.dart`, `seam.dart`) unrolls the round at gauge proportions, with the start-of-round coral line and the breaking band outlined. Screenshot 04 shows "Diamond: 3 sts left over". <br>• Both are covered by QA (AC2, AC3 and AC4) |
| 4 | The icon does not reuse float-rule's V-stitch diamond | **Holds**: <br>• The icon is a bottle-green ring holding three flat horizontal bands (dots, coral squares, x-crosses) with a coral start-of-round tick, on sage. It has no V-stitch glyphs and no diamond. <br>• pHash `b9c996964f33388c` is at distance 22 from float-rule (`dbd92464d3931ccc`) |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**. <br>• Concept vs registry: 0.132 float-rule, 0.108 shaping-steps, 0.040 yarn-runway, 0.016 hook-across. <br>• Store copy (short + full description) vs each listing: 0.254 float-rule, 0.232 shaping-steps, 0.115 yarn-runway. <br>• Store copy vs hook-across: 0.112 (against its concept.md, because it has no listing). <br>• Short description: 0.150 vs float-rule, 0.000 vs the others. <br>• All are below the 0.30 review line |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**. <br>• Concept: highest 0.262 (knitcalcs), then 0.243 (Stitch Fiddle). <br>• Store copy vs each competitor's summary + keywords: highest 0.249 (knitcalcs), then 0.128 (Tapestry Crochet Repeat Calculator) and 0.104 (Knitting Chart). <br>• All are below the 0.40 review line |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `b9c996964f33388c`. Distances: 22 float-rule, 30 shaping-steps, 32 yarn-runway, 38 hook-across |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**. <br>• No app named "Round Repeat", or titled with "Hat & Yoke Bands" or "Yoke Bands", was found on Play or the App Store. <br>• The searches turned up knitting toolkits and counters: KnitsThatFit Hats (iOS, plain hat pattern generator, no colourwork), Knitting Buddy (iOS, counters), KnitHub: Your Knitting Toolkit (iOS, calculators, no charts), knitCompanion, and row counters. <br>• Title ratio vs our titles is at most 0.29 (Yarn Runway: Enough Yarn?) and 0.28 vs "Float Rule: Colourwork Logic". <br>• Vs competitors it is at most 0.41 (Tapestry Crochet Repeat Calculator, from the shared word "Repeat", a web page and not a Play app). <br>• Trademark clearance belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. <br>• The 37 motifs are generated by formula from 8 generic geometric families (dots, cross, checks, zigzag, steps, diamond, solid diamond, peaks), and ASSETS.md has a row for each. <br>• No regional style names or designer names appear in app/lib, the listing or the motif names. <br>• The icon and feature graphic are original (hand-written SVG). <br>• There is no audio. <br>• The screenshots show only the app's own screens and library motifs |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `round-repeat` present (status `in-build`), already holding the palette and icon hash |

## Motifs vs float-rule's tiles
- **Method:** a scratch script rebuilt all 37 motifs from the formulas in `motifs.dart`. Each was reduced to background vs contrast and compared with each of float-rule's 26 tiles. Both sides were tiled to a common width and height and compared allowing for cyclic shift, vertical rotation, mirror, vertical flip and colour swap.
- **Result:**
  - **One exact match: "Checks 4" (2×2 blocks) equals float-rule's "Ring" tile once both are tiled.** Repeated, Ring is the same 2×2 checkerboard. This is the most generic two-colour pattern there is and is not a reused asset. Float-rule's own "Checks" tile is a different shape (1-row checks) and does not match.
  - Every other pair has a contrast-cell overlap (Jaccard) of 0.70 or less. The next highest are Checks 4 vs Leaf (0.70) and Checks 4 vs Rain (0.67).
  - No two round-repeat motifs are equivalent to each other.
- The family display names Cross, Checks, Zigzag and Diamond are plain geometric words that float-rule's tile names also use. The shapes differ, except Checks 4 above.
- **Judgement: not near-duplicates.** Round-repeat's motifs are larger (4–24 sts, 4–19 rows), mostly formula outlines in up to two contrast colours, and they are library starting points the user edits. Float-rule's tiles are 2–6 st one-contrast repeats inside puzzles.

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | You stack bands of different repeat widths, and the app solves for counts that every band divides into. It suggests one-stitch fixes (widen a band, or a seam filler) and shows a seam view at gauge proportions with the start-of-round break marked. None of our apps does this: float-rule is a deduction game, shaping-steps writes shaping plans, yarn-runway estimates yarn and hook-across converts terms. No store app found combines a multi-band solver with a chart maker. It loses 4 points: <br>• Chart drawing is a commodity (Stitch Fiddle, Knithub, Patternum, Knitting Chart, StitchSketch). <br>• Single-repeat stitch-count calculators exist (knitcalcs, the tapestry crochet repeat page) |
| Content set | 20 | 17 | 37 original motifs, generated by formula and each listed in ASSETS.md. It loses 3 points: <br>• The families are generic geometric shapes. <br>• Checks 4 matches float-rule's Ring tile when tiled. <br>• Four family names are shared with float-rule's tile vocabulary |
| Visual identity (palette, typography, icon silhouette) | 15 | 12 | The palette is sage #DCE6D9, bottle green #1F4A3A and coral #E36F7A. The icon (ring + bands + start tick) shares no silhouette with our other icons, at pHash 22–38. The feature graphic is bottle green with the icon on a sage tile on the right and a motif strip. It loses 3 points: <br>• The sage ground is close to the light neutrals of shaping-steps (#F3ECE2, ΔE 7.2) and float-rule (#F4EEDC, ΔE 7.4). <br>• Bottle green is ΔE 12.6 from shaping-steps' teal #1F5C5B. <br>• Coral is distinct from everything (ΔE 27 or more). <br>• It uses Roboto, like all our apps |
| Screen flow / UX | 15 | 12 | Its own screens: Band stack with palette and count chip, Band editor (pencil, fill, mirror, flip, shift), Fit (counts plus one-stitch fixes), Seam view (zoom and pan) and Library (width chips). It loses 3 points because the entry is the starter skeleton our utilities share: a saved-items home list with settings, then a detail screen, with bottom primary CTAs |
| Name & store copy | 10 | 8 | "Round Repeat: Hat & Yoke Bands" is distinct and project-specific. The copy is original and not templated. It loses 2 points: <br>• The copy is at 0.254 vs float-rule and 0.232 vs shaping-steps. Both are below 0.30, but this is our most overlapping listing, through shared craft words ("stitch(es)", "chart", "count", "round"). <br>• "Repeat" is a generic word shared with web repeat calculators |
| Audio / feel | 5 | 5 | No audio. A calm design-tool feel, and the coral start-of-round marker carries from the icon to the Seam view |
| Audience / positioning | 10 | 8 | Knitters designing round colourwork (hats, cowls, yokes), with a clear reason to pick it: they can check the repeat arithmetic and the seam before casting on. It loses 2 points: <br>• It is our fifth app in the knitting/crochet niche. <br>• It shares the colourwork audience with float-rule |
| **Total** | **100** | **83** | |

## Evidence
- `python3 scripts/similarity_check.py apps/round-repeat/concept.md --registry studio/registry/concepts.csv --competitors apps/round-repeat/research/competitors.csv` printed `Verdict: PASS` (exit 0).
  - Own apps: 0.132 float-rule, 0.108 shaping-steps, 0.040 yarn-runway, 0.016 hook-across.
  - Store: 0.262 knitcalcs, 0.243 Stitch Fiddle, 0.185 Knitting Chart, 0.178 StitchSketch, 0.175 Tapestry Crochet Repeat Calculator.
  - Highest name ratio is 0.39, below the 0.85 name threshold.
- `python3 scripts/similarity_check.py --icons apps/round-repeat/store/icon-512.png --json` printed `PASS`, hash `b9c996964f33388c`. Nearest: float-rule 22, shaping-steps 30, yarn-runway 32, hook-across 38.
- Store copy: I used `similarity_check.features`/`cosine` on the extracted short + full description against:
  - the float-rule, shaping-steps and yarn-runway listings
  - hook-across's concept.md
  - each competitors.csv summary + keywords

  Titles were compared with `name_ratio`. Most of the overlap with float-rule comes from "stitches", "one", "stitch", "every" and "chart".
- Boundary words: a grep of store/ and app/lib for float, tracker, work mode, increase, decrease, inc/dec, puzzle, row counter and current row. It returned only internal listing notes that describe float-rule as "our colourwork puzzle game", plus the two Flutter API/comment hits noted above. app/test/strings_test.dart enforces AC8.
- Palette: CIELAB ΔE of each colour against all four other palettes, as quoted above.
- Web searches on 2026-12-03 (no logins):
  - `"Round Repeat" app knitting`
  - `site:play.google.com "Round Repeat" OR "Yoke Bands" OR "Hat & Yoke"`
  - `colorwork yoke chart app stitch count multiple pattern repeats calculator android`

  Store pages opened: KnitsThatFit Hats, Knitting Buddy, and KnitHub: Your Knitting Toolkit. None has a multi-band repeat solver or a colourwork chart editor, and none uses this name.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#DCE6D9;#1F4A3A;#E36F7A` (dark theme `#131C18` / `#8CC4AC` / `#F29CA4`; already in the row as "sage #DCE6D9 / bottle green #1F4A3A / coral #E36F7A")
- icon_hash: `b9c996964f33388c` (pHash, store/icon-512.png; matches the registry row)
- differentiator: "Multi-band common-count solver with one-stitch fixes (widen or seam filler) and a gauge-true seam view marking breaks at the start of round, inside a 2–4 colour band chart maker; no tracker, no float puzzle"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- Optional (flutter-builder or asset-art, not required): replace "Checks 4" with a 2×1 or offset check, so the library has no pattern that float-rule's Ring tile also produces. If the library changes, re-run this gate's motif check.
- When hook-across gets a listing, re-measure round-repeat's copy against it (now 0.112 against its concept).
- The listing copy is the closest of our five to its neighbours (0.254 float-rule, 0.232 shaping-steps). Keep later edits from adding craft filler words, and re-measure after any change.
- Release plan: never ship on the same day as float-rule (shared colourwork audience) or the other craft apps.
- Palette: the next knitting-niche app should avoid both the light neutral ground and the dark green/teal primary.
- Re-run this gate if the title, icon, description or motif library changes before upload.
