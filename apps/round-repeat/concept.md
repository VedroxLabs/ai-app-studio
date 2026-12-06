# Concept brief: Round Repeat

- **Slug:** `round-repeat`  ·  **Kind:** app  ·  **Tier:** mid
- **Category (Play):** Art & Design  ·  **Author:** market-analyst  ·  **Date:** 2026-12-02

## One-line pitch
For knitters and tapestry crocheters designing stranded colourwork for hats, cowls and yokes, Round Repeat lets them stack motif bands with different repeat widths, finds the stitch counts that every band divides into, and previews the whole round at their real gauge proportions, so they see where a band would break at the start of the round before casting on.

## The gap
Colourwork hats and yokes are built from stacked bands (a 6-stitch border, an 8-stitch star, a 12-stitch main motif). Each band only works if the round's stitch count is a multiple of its repeat. Designers currently work out common multiples on paper and redraw. Chart apps draw a grid but leave this fitting maths to the user.
- **Grid-only tools.** Patternum (50K+, 3.1★) reviewers: "you can only create diagrams on a basic grid of rows, not in rounds", and it is "extremely limited in its ability to draft patterns". Last updated in March 2024.
- **Subscriptions and social features.** Knithub (500+) puts unlimited charts, PDF export and saved palettes behind Knithub Pro, and adds a social feed, comments and photo-to-chart. Its data-safety label lists location and personal info.
- **iOS-only or account-based.** Knitting Chart (iOS, 4.3★) charges a £19.99 Pro unlock for gauge, and reviewers report paid features they could not use. Stitch Fiddle supports gauge proportions and repeats but is web-first and needs an account to sync. Neither solves several band repeats at once.
- **Squashed motifs.** Knitted stitches are wider than they are tall, so motifs drawn on square grids come out squashed (Knotions, Stitch Fiddle help). Most mobile grids are square by default.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Patternum (app.patternum) | 50K+ | 3.1 | Flat row grid only, "not in rounds"; stale since 2024 |
| knitCompanion (com.create2thrive.knitcompanion) | 100K+ | 3.5 | Follows charts, cannot design them; paid tiers |
| Knithub: Colorwork Charts (nl.knithub.app) | 500+ | n/a | Single grid, social feed, Pro subscription, broad data collection |
| Stitch Fiddle (web + Android app) | unknown | n/a | Web-first, account sync, premium; no multi-band common-count solver |
| Knitting Chart (iOS id1251317736) | iOS only | 4.3 | Not on Android; £19.99 Pro for gauge |

## Differentiator
**The multi-band repeat solver.** No competitor found does this.
1. **Band stack.** The piece is a vertical stack of bands. Each band is a small grid (up to 24 stitches × 20 rows, 2–4 colours) with its own repeat width. Tools: pencil, fill, mirror, flip, shift-left/right, duplicate band.
2. **Common-count solver.** The user enters a target stitch count, or a circumference plus gauge. The app lists the nearest stitch counts that every band divides into. Where no practical count exists (for example, a 7-stitch band with an 8-stitch band needs a multiple of 56), it suggests one-stitch fixes per band: widen 7→8 with a background stitch, or centre the band with a filler stitch, showing what is left over. It only tells the user the count to reach. It does not write increase or decrease plans (that is shaping-steps).
3. **Seam view.** The round is unrolled at true gauge proportions, using the user's stitches and rows per 10 cm instead of square cells. The start of round is marked, and any band that breaks there is outlined. A wrap preview shows the piece as a simple tube.
4. **Export.** The full chart, or a compact "one repeat per band" chart, is exported as a PNG through the share sheet or saved via MediaStore. No storage permission is needed.
5. **Original starter library.** About 40 small geometric borders and motifs that we draw ourselves. There is no photo-to-chart, so there are no camera or storage permissions and no risk of users charting copyrighted characters.

**Not in scope, to keep clear of our other apps:**
- No float-limit puzzle, float rule or deduction mode (that is float-rule's game). There is no float checker in v1, and "float" stays out of the listing.
- No row-by-row tracker or work mode (that is shaping-steps' tracker).
- No social publishing or comments (no UGC).

## Monetization fit
Session length: 10–30 min of design. Sessions/day: 1–2 while planning a project, so frequency is lower than for tools used during knitting. Natural ad breaks: interstitial on export (capped), and a banner on the band list and library (never over the drawing grid). Rewarded hook: opt-in to unlock an extra motif pack for 24 h, or a high-resolution export.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 3/5 | 3/5 | 4/5 | **17/25** (≥ 17 to proceed) |

- **Demand:** chart tools reach 50K–100K+ on Play (Patternum, knitCompanion), and Stitch Fiddle is the go-to web tool. Colourwork hats and yokes are a staple project type, but designers are a narrower group than people who only follow patterns.
- **Build cost:** mid tier. A custom-painted grid editor, the solver (LCM plus nearest-count search, easy to unit-test), a gauge-scaled renderer and PNG export on the Flutter starter. No backend.
- **Ad fit:** sessions are long but infrequent.
- **Status:** **at the threshold.** If pre-check or spec trims the solver or seam view, this drops below 17 and should be parked.

## Rejection-rule check
- [x] Not aimed at under-13s (adult colourwork designers; technical gauge/stitch-count tool, no characters)  - [x] No sensitive permissions (no camera, no photo import, MediaStore save only)  - [x] No third-party IP (starter motifs are original geometric designs; no traditional named-designer patterns copied)
- [x] No paid API/backend (offline, deterministic maths)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Uniqueness vs our own apps:** shares the colourwork theme with float-rule. Function, category (Art & Design vs Puzzle), mechanics and icon must stay distinct. Run `scripts/similarity_check.py` and keep "float" out of the listing text.
- **Palette (must differ from our apps; no cream+rust, no indigo):** sage mist #DCE6D9 background, bottle green #1F4A3A primary, coral pink #E36F7A accent. Icon idea: three stacked bands of small diamonds and dots inside a ring outline (a round), drawn flat. Do not use the V-stitch diamond icon motif, because float-rule uses it.
