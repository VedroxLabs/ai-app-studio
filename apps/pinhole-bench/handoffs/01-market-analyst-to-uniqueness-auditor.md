# Handoff 01: market-analyst → uniqueness-auditor

- **App:** `pinhole-bench` · **Stage:** concept → uniqueness pre-check · **Date:** 2026-12-05

## Delivered
- apps/pinhole-bench/concept.md: concept brief, score 18/25
- apps/pinhole-bench/research/competitors.csv: store competitors for similarity_check.py
- studio/registry/concepts.csv: row `pinhole-bench`, status `proposed`

## Definition of done (met?)
- [x] Score ≥ 17/25
- [x] No rejection rule hit (adult audience, no sensitive permissions, no third-party IP, offline, /bin/bash)
- [x] At least 5 competitors torn down from live store pages
- [x] similarity_check.py run: REVIEW (store text 0.444 Pinhole Exposure Meter, 0.412 Pinhole Camera Calculator; name 0.51–0.58 on the shared word 'Pinhole'; max own 0.128 meterless)

## Open issues / risks
- New pilot niche (film photography), the second niche after craft. Batch siblings: mix-ledger, pinhole-bench, meterless. All three share film/exposure vocabulary, but they have different core loops (ledger, design+timer, game).
- The REVIEW comes from shared niche vocabulary and the word 'Pinhole' in names. The core loop (design → measured hole → meter transfer → custom reciprocity → countdown) is not offered by those apps. Two competitor pages (com.pinhole, anidea.pinhole) could not be fetched, so their summaries are thin.

## Asks of the receiver
1. Run the pre-check and write apps/pinhole-bench/gates/uniqueness-precheck.md.
2. Judge the REVIEW manually. If the name collision is the issue, propose a working name without 'Pinhole' and keep 'pinhole' in the keywords.
