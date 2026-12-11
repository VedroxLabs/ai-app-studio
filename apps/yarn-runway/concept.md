# Concept brief: Yarn Runway

- **Slug:** `yarn-runway`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Lifestyle  ·  **Author:** market-analyst  ·  **Date:** 2026-12-02

## One-line pitch
For knitters and crocheters racing to the end of a ball, Yarn Runway uses a kitchen scale to tell them, before they start the next row, how many rows the remaining yarn will really cover and whether it will finish the piece.

## The gap
Existing yarn calculators answer "how many skeins should I buy?" from generic tables. The anxious question crafters actually ask mid-project ("will this last ball make it to the bind-off?") is answered by folk method: weigh the ball, knit a row, weigh again, do the maths on paper.
- Android yarn calculators (Knitting Calculator by J. Mulla, Amidoria) only convert skeins, metres and grams, or estimate whole-project quantity.
- iOS has single-purpose estimators (Yarn Amount Calculator, Yarn Yardage, StashBot) but nothing comparable is strong on Play, and none track a live "runway" as you go.
- Rows also get longer or shorter with shaping, which paper maths ignores.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Knitting Calculator (com.jmulla.ukc) | 10K+ | 4.1 | Unit conversion only, stale since 2021 |
| Knitting Calculator: Amidoria (com.gramshift.amidoria) | 100+ | n/a | Whole-project quantity only |
| My Row Counter (com.row_counter) | 1M+ | 4.8 | No yarn maths at all |
| StashBot (iOS id928131718) | iOS only | n/a | Whole-project estimate; not on Android |
| Yarn Amount Calculator (iOS id6446603086) | iOS only | n/a | Buy-ahead estimate only |

## Differentiator
A "runway" check built around weighing, not tables: (1) weigh the ball, (2) work one row (or one round, or one stripe), (3) weigh again. The app shows rows left, rows still needed, and a clear verdict: "Makes it with ~4 rows spare" or "Short by ~6 rows: start the bind-off at row 52". It handles rows that grow or shrink with shaping, multiple colours in stripes, and a "play it safe" margin. Re-weigh anytime to update the runway. Also a quick swatch-weight project estimate for buying yarn. Offline, no accounts.

## Monetization fit
Session length: 2–5 min · Sessions/day: 1–2 during an active project · Natural ad breaks: after a runway result, between checks · Rewarded hook: none

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 5/5 | 3/5 | 4/5 | **19/25** (≥ 17 to proceed) |

Demand: "how much yarn do I need" is an evergreen query with dedicated web calculators and several iOS apps, and the "running out of yarn on the last row" moment is a known community meme.

## Rejection-rule check
- [x] Not aimed at under-13s  - [x] No sensitive permissions  - [x] No third-party IP
- [x] No paid API/backend    - [x] Not a restricted category (health, finance, gambling, news, VPN)
