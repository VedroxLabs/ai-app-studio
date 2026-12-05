# Concept brief: Mix Ledger

- **Slug:** `mix-ledger`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Photography  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05

## One-line pitch
For home film developers who reuse their chemistry, Mix Ledger keeps an offline ledger of every mixed bath (developer, blix, fixer), counts the rolls and sheets that have gone through it, tells you the next development time under the rule you set, and says when to dump it, including a fixer clip-test log that detects exhaustion.

## The gap
Android darkroom apps are all **timers plus a development-time database**. None of them track the life of a reused batch, which is the part home developers actually lose track of ("is this roll 9 or 10 in the C-41 kit?", "is my fixer still good?").
- **Massive Dev Chart Timer** (10K+, 4.3): a reviewer asks for a way to work out fixer and stop-bath quantities without creating a dummy recipe. Others report the database has not been updated since 2022 and that recipes can't be shared. Nothing in the app tracks a batch across sessions.
- **Dev it** (50K+, 4.6): favourites and sharing need registration ("uninstalled… favourites required signing in"). Saved combinations are hard to find and the timer counts up instead of down.
- **Film Developer Pro** (5K+, 4.7): files each developed film, but has no per-batch roll count or exhaustion state. It also crashes on launch after a phone switch, and declares app-activity collection.
- **Demand is proven outside Android.** Analog.Cafe's Chem Log (web/iOS, Gold membership) links rolls to a chemical and extends C-41 time by 2% per extra roll, but only for two kit sizes. ColorDev Timer tracks roll and chemical usage and is iOS-only. 35mmc ran an article on "saving money in your home lab" with exactly this workflow.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Massive Dev Chart Timer (com.digitaltruth.mdc) | 10K+ | 4.3 | Timer + stale database; no batch life, no fixer/stop quantities |
| Dev it – darkroom timer (it.devit.android) | 50K+ | 4.6 | Account needed for favourites; no reuse tracking |
| Film Developer Pro (photography.darkroom.pro) | 5K+ | 4.7 | Files films, not batches; crash reports; collects app activity |
| Analog.Lab (com.analog.lab) | 100+ | n/a | "Chemistry notes" are free text; no counts, rules or exhaustion |
| Latent (com.latent.darkroom) | 10+ | n/a | Basic inventory only; paid after 30-day trial |

Off-Android reference: Chem Log (Analog.Cafe, membership, fixed C-41 rule for two kit sizes) and ColorDev Timer (iOS only).

## Differentiator
A **batch ledger, not another timer**. It runs offline with no account and ships no third-party database.
1. **Batch card.** Each mixed bath has a type, a mix date, a volume and a one-shot or reusable flag. The card shows the rolls processed, the age in days, and a status (fresh / in use / near limit / dump).
2. **Format-aware counting.** Logging "2 × 120 + 4 sheets 4×5" is converted into 135-36 equivalents using an editable equivalence table (default 1 × 120 = 1 × 135-36 = 4 × 4×5). Capacity limits are counted in that unit.
3. **User-set reuse rule, applied automatically.** The user picks a rule shape: "+x % per roll after roll n", "+y s per roll", "fixed time until capacity", or "replenish z ml per roll". The user copies the numbers from their own kit's instructions. The app shows the next development time and highlights when the rule says to stop. It ships no brand presets.
4. **Fixer clip-test log.** The user records the clearing time of a film clip at each session. The app shows the recommended fixing time (a user-set multiple of the clearing time, default 2×). It flags the fixer as exhausted when the clearing time reaches double the fresh value. No other Android app does this.
5. **Mix-to-tank calculator.** Takes a dilution ratio (1+n) and a tank fill volume and gives stock and water amounts, for any bath, including stop and fixer (the MDC request).
6. **Dump reminders.** Optional local notification at a shelf-life date the user sets. There is no timer, which keeps it distinct from every competitor.

## Monetization fit
Session length: 1–3 min per developing day (log the run, read the next time), plus a quick check before mixing. Sessions/week: 1–4 for active home developers. Natural ad breaks: interstitial after saving a session log (capped, never in a first session). Banner on the batch list and calculator. Rewarded hook: none. Ads never appear on the clip-test stopwatch.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 5/5 | 2/5 | 4/5 | **18/25** (≥ 17 to proceed) |

- **Demand:** the home-developing audience is shown by Dev it at 50K+ and MDC at 10K+. Chem Log and ColorDev Timer are building the same idea on iOS and the web.
- **Competition weakness:** no Android app tracks batch life or fixer exhaustion.
- **Build cost:** local lists, a rule evaluator and two calculators on the Flutter starter. Local notifications only.
- **Ad fit 2:** sessions are short and only a few per week.

## Rejection-rule check
- [x] Not aimed at under-13s (adult home darkroom users handling photo chemistry)  - [x] No sensitive permissions (local notifications only; no storage, camera or location)  - [x] No third-party IP (no film/developer database, no brand-named kit presets; the user types their kit's rule)
- [x] No paid API/backend (fully offline)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Compliance/legal:** the app gives no chemical safety, disposal-law or health guidance. It shows a static line ("follow your chemistry's own instructions and local disposal rules"). Rule numbers come from the user. Brand names may appear only in text the user enters themselves.
- **Data:** all on the device. No new data category.
- **Palette:** pale steel #E6ECEF background, deep teal #1D4E5F primary, amber #F2A93B accent. Icon idea: a measuring graduate with tally marks on its side. No safelight-red background.
