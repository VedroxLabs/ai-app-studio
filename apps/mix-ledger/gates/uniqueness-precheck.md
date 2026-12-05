---
gate: uniqueness-precheck
app: mix-ledger
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Mix Ledger

## Verdict
**PASS**: below every screening threshold. Every Android competitor is a development timer with a time database. Mix Ledger tracks the life of a reused batch (roll count in a format-equivalent unit, a user-set reuse rule, fixer clip-test exhaustion). That is a different core function, not a reskin of a timer. The nearest functional match, Chem Log, is web/iOS behind a membership and covers only a fixed C-41 rule for two kit sizes.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.090 vs meterless; hook-across 0.047; float-rule 0.042; round-repeat 0.021; pinhole-bench 0.011)
- [x] vs store competitors < 0.40 (highest 0.282 vs Chem Log (Analog.Cafe); Massive Dev Chart Timer 0.224; ColorDev Timer (iOS) 0.206; Dev it 0.180; Film Developer Pro 0.143)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.42 vs Meterless; store highest 0.36 vs Massive Dev Chart Timer / Film Developer Pro)
- [x] Manual review vs store: MDC, Dev it, Film Developer Pro, Analog.Lab, Latent and Darkroom Toolkit are timers with time/formula databases. Film Developer Pro files each developed film. Analog.Lab has free-text chemistry notes. Latent has basic inventory. None keeps a per-batch roll count across sessions, applies a reuse rule to give the next time, or detects fixer exhaustion from clip tests. Chem Log (web/iOS) links rolls to a chemical but hard-codes one C-41 rule for two kit sizes. Mix Ledger uses user-set rule shapes for any bath and adds format equivalence and the clip-test log. ColorDev Timer is iOS-only and timer-first.
- [x] Manual review vs own apps and batch siblings: no overlap in function. The craft apps (shaping-steps, yarn-runway, float-rule, hook-across, round-repeat) have no shared mechanics. The closest analogue is yarn-runway ("how much is left"), but its domain, inputs and output are unrelated (yarn grams vs chemistry batch capacity). Pinhole-bench (design + exposure + countdown) and meterless (game) share only film vocabulary. Mix Ledger has no exposure maths and no development timer.

## Evidence
- `python3 scripts/similarity_check.py apps/mix-ledger/concept.md --registry studio/registry/concepts.csv --competitors apps/mix-ledger/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-05)
- Web search for `"Mix Ledger" app darkroom OR film OR android` and `site:play.google.com "Meterless" OR "Mix Ledger"` (2026-12-05): no app with this name found. Results were other darkroom apps (Darkroom Toolkit, Analog.Lab, Film Lab 35, DarkroomFlow and others). Full store/trademark name check happens at the final uniqueness and legal gates.
- Web search for an Android app that tracks rolls per developer batch or fixer clip-test exhaustion (2026-12-05): none found. This agrees with the concept's gap claim.

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **No development timer.** There is no agitation, step or process timer, and no film/developer time database. The only timing element is the clip-test stopwatch, which measures clearing time. A dev timer would put the app in the same category as all six Android competitors.
  2. **The batch card and reuse rule are the home screen and the core loop.** The mix-to-tank dilution calculator already exists in MDC, Film Developer Pro, Darkroom Toolkit and Analog.Lab. It stays a secondary screen, and store copy must not present it as a differentiator.
  3. **No brand-named kit presets or bundled rule numbers.** Rule numbers come from the user. This keeps it apart from Chem Log's fixed C-41 rule and from database apps, and it is also the IP line.
  4. **No exposure, metering, reciprocity or pinhole features.** These belong to pinhole-bench and meterless.
  5. Palette (pale steel / deep teal / amber) and the graduate-with-tally-marks icon stay as registered. Do not use safelight red (meterless uses signal red as its accent).
- For the legal gate (not a uniqueness issue): "Ledger" is a registered mark of a crypto-wallet company in another class. The name was screened here only for app-store confusion. The final gate and legal-screen must run the trademark check.
- The final gate must be run independently, with the icon hash compared once art exists.
