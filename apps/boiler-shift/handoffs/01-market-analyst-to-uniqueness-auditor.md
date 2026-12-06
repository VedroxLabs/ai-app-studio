# Handoff 01: market-analyst → uniqueness-auditor

- **App:** `boiler-shift` · **Stage:** concept → uniqueness pre-check · **Date:** 2026-12-05

## Delivered
- apps/boiler-shift/concept.md: concept brief, score 20/25, with a Character originality section
- apps/boiler-shift/research/competitors.csv: store and classic competitors for similarity_check.py
- apps/boiler-shift/research/characters.md: pre-design character research (closest existing characters, sources, changes)
- studio/registry/concepts.csv: row `boiler-shift`, status `proposed`

## Definition of done (met?)
- [x] Score ≥ 17/25
- [x] No rejection rule hit (16+ nostalgia positioning, adult protagonist, no sensitive permissions, offline, $0, original IP)
- [x] At least 5 competitors torn down from live store pages, plus classic or jam ancestors
- [x] Character researched before design; Founder rule (2026-12-05) applied
- [x] similarity_check.py run: PASS (max own 0.074 cable-harp; max store 0.174 1984 Novotrade boiler game)

## Open issues / risks
- New portfolio line: 90s retro games. Batch siblings: boiler-shift, flyaway-ticket, cable-harp. They share retro, pixel and chiptune vocabulary but have different core mechanics (single-screen upkeep platformer, wind chase, swing that composes music).
- Visual association risk with plumber and barrel platformers. The exclusions are listed in concept.md and characters.md, and the store copy must avoid "plumber" and "pipes".
- No formal trademark database search yet (legal-screen). Audio needs `flame_audio` (free, MIT) or a platform-core synth module.

## Asks of the receiver
1. Run the pre-check and write apps/boiler-shift/gates/uniqueness-precheck.md.
2. Judge the single-screen layout and character against the 1981 barrel-and-girder arcade game and the plumber platformers; name any further exclusions.
