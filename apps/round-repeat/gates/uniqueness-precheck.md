---
gate: uniqueness-precheck
app: round-repeat
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness-precheck gate: Round Repeat

## Verdict
**PASS**: below every screening threshold. It shares the colourwork theme with float-rule and the stitch-count theme with shaping-steps, but its function, category and mechanics are distinct from both. Against store chart editors, the multi-band common-count solver and the seam view are a real differentiator.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.132 vs float-rule; shaping-steps 0.108)
- [x] vs store competitors < 0.40 (highest 0.243 vs Stitch Fiddle; Knitting Chart 0.185; StitchSketch 0.178)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.36 vs Float Rule)
- [x] Manual review vs float-rule: float-rule is a Puzzle game whose loop is deduction under a float-length constraint with row-end clues. Round Repeat is an Art & Design creation tool with free drawing, a repeat-fitting solver and export. There is no puzzle, no float checking and no deduction mode. "Float" is excluded from the listing, and the V-stitch diamond icon motif is excluded. The palette (sage/bottle green/coral) differs.
- [x] Manual review vs shaping-steps: shaping-steps turns increase and decrease instructions into a tickable row-by-row plan. Round Repeat only outputs a target stitch count that every band divides into, and explicitly writes no increase/decrease plan and has no tracker or work mode. The functions are adjacent but do not overlap.
- [x] Manual review vs store: Patternum, Knithub, Stitch Fiddle, Knitting Chart and StitchSketch are single-grid editors. None found solves several band repeat widths at once with one-stitch fixes, or marks a band break at the start of the round in a gauge-true unrolled view.

## Evidence
- `python3 scripts/similarity_check.py apps/round-repeat/concept.md --registry studio/registry/concepts.csv --competitors apps/round-repeat/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-02)
- Web search for `"Round Repeat" knitting colourwork chart app` and `site:play.google.com "Round Repeat"` (2026-12-02): no app with this name found. Full store/trademark name check happens at the final uniqueness and legal gates.
- Web search for colourwork repeat or stitch-count calculators (2026-12-02): found single-purpose web calculators (knitcalcs "Fair Isle Calculator", a "Tapestry Crochet Repeat Calculator" page) and designer worksheets and blog methods. None is a chart maker or a multi-band solver on Android. These are not in research/competitors.csv.

## Notes
- **Boundary conditions for spec (all must hold, or the final gate will BLOCK):**
  1. No float checker, float rule or puzzle/deduction mode, and no "float" in store copy (keeps it apart from float-rule).
  2. No row tracker, work mode or increase/decrease plan output (keeps it apart from shaping-steps).
  3. Keep the multi-band solver and the seam view. Without them this is a generic chart grid and a reskin of Stitch Fiddle, Knithub or Patternum. The concept score (17/25) is also at threshold.
  4. The icon must not reuse float-rule's V-stitch diamond. The final gate compares icon hashes.
- The market-analyst should add the web repeat calculators above to research/competitors.csv before the final gate, and store copy should not claim the "only" stitch-count calculator. The claim that is defensible is the combined multi-band solver inside a chart maker.
- The final gate must be run independently.
