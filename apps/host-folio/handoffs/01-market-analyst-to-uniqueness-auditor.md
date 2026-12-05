# Handoff 01: market-analyst → uniqueness-auditor

- **App:** `host-folio` · **Stage:** concept → uniqueness pre-check · **Date:** 2026-12-05

## Delivered
- apps/host-folio/concept.md: concept brief, score 18/25
- apps/host-folio/research/competitors.csv: store competitors for similarity_check.py
- studio/registry/concepts.csv: row `host-folio`, status `proposed`

## Definition of done (met?)
- [x] Score ≥ 17/25
- [x] No rejection rule hit (adult audience, no forbidden permissions, no third-party IP, offline, $0)
- [x] At least 5 competitors researched from public store and review pages
- [x] similarity_check.py run: PASS (max own 0.036 story-chair; max store 0.258 The Host)

## Open issues / risks
- New portfolio line (premium paid, no ads). The Host (iOS, subscription) already tracks guest history and what was served. Our angles are Android, buy-once, the served-before guard, monogrammed guest-visible cards and signed numbered edition codes.
- Founder items: F-16 merchant profile before listing; a studio Ed25519 signing key generated and held by the Founder off the repo; distributing codes to real people needs a Founder decision (rule 7). F-17 can be answered with offline codes for v1.
- Needs a platform-core way to build without the ads module (no fork of studio_core).

## Asks of the receiver
1. Run the pre-check and write apps/host-folio/gates/uniqueness-precheck.md.
2. Confirm the differentiators against The Host and Menu Memory (iOS), plus the Android party planners.
3. Judge the edition-seal mechanic for any 'fake scarcity' or misleading-claims risk in the listing wording (the run must truly be capped at 300).
