# Handoff 01: market-analyst → uniqueness-auditor

- **App:** `ghar-register` · **Stage:** concept → uniqueness pre-check · **Date:** 2026-12-05

## Delivered
- apps/ghar-register/concept.md: concept brief, score 19/25
- apps/ghar-register/research/competitors.csv: store competitors for similarity_check.py
- studio/registry/concepts.csv: row `ghar-register`, status `proposed`

## Definition of done (met?)
- [x] Score ≥ 17/25
- [x] No rejection rule hit (adult audience, no forbidden permissions, no third-party IP, offline, $0)
- [x] At least 5 competitors researched from public store and review pages
- [x] similarity_check.py run: PASS (max own 0.103 story-chair; max store 0.241 Milk Diary & Daily Grocery)

## Open issues / risks
- New portfolio line (mass market, India first). The closest idea on Play is Doorbell: Daily Tracker (10+ installs, English, multi-service). Our angles are the vendor bill check, date-range marking, Hindi-first UI and the Hisaab card.
- Hindi strings need a fluent review before listing. Other Indian languages are deferred to v1.1.
- Must stay out of Finance: no UPI/payment links, no lending or credit wording.

## Asks of the receiver
1. Run the pre-check and write apps/ghar-register/gates/uniqueness-precheck.md.
2. Confirm the differentiators against Doorbell and Milk Diary & Daily Grocery, since those are the nearest store apps.
3. Advise on the name ("Ghar Register" is generic) and whether a Hindi subtitle helps uniqueness.
