# Concept brief: Shaping Steps

- **Slug:** `shaping-steps`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Lifestyle  ·  **Author:** market-analyst  ·  **Date:** 2026-12-02

## One-line pitch
For knitters and crocheters who hit "decrease 12 stitches evenly over the next 40 rows", Shaping Steps turns any increase or decrease instruction (within a row or spread across many rows) into a numbered, tickable row-by-row plan they follow on the needles.

## The gap
Android knitting calculators stop at the arithmetic. Users then copy the answer onto paper and track it by hand.
- Most calculators only spread changes across a **single row** (Knitting Helper 50K+, Knitting Calculator by J. Mulla 10K+, StitchEven 5K+). A StitchEven reviewer: it "only seems to place increases/decreases across one row" and they wanted row-spanning spacing.
- The one Android app that spreads shaping over many rows (Amidoria, 100+ installs) outputs compact notation ("2-1-10") with no way to follow it row by row.
- Ad and paywall friction: Knitting Helper (3.1★) "I paid to get no ads, but the ads kept coming"; Knit Tools locks 7 of 10 modules behind a subscription and hasn't updated since 2017.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Knitting Helper (com.keane1212.maskefelleren) | 50K+ | 3.1 | Single-row only, no plan to follow, ad complaints |
| Knitting Calculator (com.jmulla.ukc) | 10K+ | 4.1 | Single-row only, last updated 2021 |
| StitchEven (no.godtid.godtidstrikkekalkulator) | 5K+ | 4.5 | Single-row only; users ask for row-spanning |
| Knitting Calculator: Amidoria (com.gramshift.amidoria) | 100+ | n/a | Multi-row, but notation only, no tracker |
| My Row Counter (com.row_counter) | 1M+ | 4.8 | Great counter, but no shaping maths; settings pop-up ads annoy users |

## Differentiator
Calculator and tracker in one flow: type the instruction in plain numbers (start stitches, target stitches, over N rows, flat or in the round, knit or crochet), get a **row-by-row plan** ("Row 7: dec 1 at each end"), then work through it with a big tap-to-advance card that shows only the current row and the next shaping row. Plans are saved per project. Also covers balanced in-row spacing ("K4, M1 ×12") and buttonhole spacing. No accounts, works offline.

## Monetization fit
Session length: 5–20 min (open while knitting) · Sessions/day: 1–3 · Natural ad breaks: after generating a plan, on finishing a plan · Rewarded hook: none needed

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 5/5 | 3/5 | 4/5 | **19/25** (≥ 17 to proceed) |

Demand: shaping calculators hold 5K–50K installs each on Play, and the row-counter category reaches 1M+. Build: one calculator plus a list/tracker on the Flutter starter.

## Rejection-rule check
- [x] Not aimed at under-13s  - [x] No sensitive permissions  - [x] No third-party IP
- [x] No paid API/backend    - [x] Not a restricted category (health, finance, gambling, news, VPN)
