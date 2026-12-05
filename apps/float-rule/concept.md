# Concept brief: Float Rule

- **Slug:** `float-rule`  ·  **Kind:** game  ·  **Tier:** game
- **Category (Play):** Puzzle  ·  **Author:** market-analyst  ·  **Date:** 2026-12-02

## One-line pitch
A calm logic puzzle for adults where you knit a two-colour pattern stitch by stitch under the real colourwork rule that no colour may "float" more than N stitches behind the work, so each grid is solved by deduction and finishes as a knitted motif.

## The gap
Yarn games on Play are a crowded wave of colour-sort and untangle games (Wool Knit, Knit Craze, Yarnation, Knitzle Sort, Yarn Loop, Knit Away). They use yarn as a skin over sorting mechanics, with no puzzle depth and heavy ads. Colour nonograms (Pic-a-Pix, Nonogram.com Color) offer depth but no craft theme. Nothing uses a real knitting constraint as the core logic.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Wool Knit: Sort Colors | high (hypercasual) | n/a | Sort mechanic, no logic depth |
| Yarnation: Unravel Flow | high (hypercasual) | n/a | Untangle skin, ad-heavy |
| Knitzle Sort: Yarn Puzzle | new | n/a | Sort mechanic |
| Nonogram.com Color | 10M+ class | high | Generic picture logic, no craft theme |
| Pic-a-Pix Color | 1M+ class | high | Same; clue-only deduction |

## Differentiator
Core loop: each row is a strip of empty stitches. Clues are given only at the row ends (how many stitches of the contrast colour) plus the **float rule** (no run of one colour longer than N) and a few fixed "anchor" stitches. Players deduce the row, and finished rows reveal a knitted motif with stitch texture. Later packs add a third colour, mirrored rows and "in the round" wrap-around rows where the float rule crosses the edge. No row-and-column cross clues, so it plays differently from nonograms. Motifs are original geometric and nature patterns (no third-party IP). Levels are generated and verified for a unique solution by a script.

## Monetization fit
Session length: 5–15 min · Sessions/day: 2–4 · Natural ad breaks: between puzzles (interstitial, capped) · Rewarded hook: opt-in "reveal one stitch" hint

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 4/5 | 3/5 | 3/5 | 5/5 | 4/5 | **19/25** (≥ 17 to proceed) |

Demand: logic puzzles and yarn games are both large Play segments. Build: Flame starter plus a grid component and an offline level generator/solver (50+ levels needed).

## Rejection-rule check
- [x] Not aimed at under-13s (adult crafters and logic-puzzle players; calm, text-light, no cartoon characters)  - [x] No sensitive permissions  - [x] No third-party IP
- [x] No paid API/backend    - [x] Not a restricted category (health, finance, gambling, news, VPN)
