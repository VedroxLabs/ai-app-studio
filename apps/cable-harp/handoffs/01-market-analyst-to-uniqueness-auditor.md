# Handoff 01: market-analyst → uniqueness-auditor

- **App:** `cable-harp` · **Stage:** concept → uniqueness pre-check · **Date:** 2026-12-05

## Delivered
- apps/cable-harp/concept.md: concept brief, score 19/25, with a Character originality section
- apps/cable-harp/research/competitors.csv: store and classic competitors for similarity_check.py
- apps/cable-harp/research/characters.md: pre-design character research (closest existing characters, sources, changes)
- studio/registry/concepts.csv: row `cable-harp`, status `proposed`

## Definition of done (met?)
- [x] Score ≥ 17/25
- [x] No rejection rule hit (16+ nostalgia positioning, adult protagonist, no sensitive permissions, offline, $0, original IP)
- [x] At least 5 competitors torn down from live store pages, plus classic or jam ancestors
- [x] Character researched before design; Founder rule (2026-12-05) applied
- [x] similarity_check.py run: PASS (max own 0.081 boiler-shift; max store 0.199 Pixel Rope (iOS))

## Open issues / risks
- New portfolio line: 90s retro games. Batch siblings: boiler-shift, flyaway-ticket, cable-harp. They share retro, pixel and chiptune vocabulary but have different core mechanics (single-screen upkeep platformer, wind chase, swing that composes music).
- Closest design ancestor is Hunchback (1983). The bell theme was dropped for that reason. Low-latency synthesis is the main build risk.
- No formal trademark database search yet (legal-screen). Audio needs `flame_audio` (free, MIT) or a platform-core synth module.

## Asks of the receiver
1. Run the pre-check and write apps/cable-harp/gates/uniqueness-precheck.md.
2. Confirm the separation from Hunchback (1983) and from the Circus Charlie trapeze stage; check the title against harp instrument apps.
