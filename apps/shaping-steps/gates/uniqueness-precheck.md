---
gate: uniqueness-precheck
app: shaping-steps
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness-precheck gate: Shaping Steps

## Verdict
**PASS**: below every screening threshold, and the differentiator is a different core loop, not a reskin.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.174)
- [x] vs store competitors < 0.40 (highest 0.313 vs Knitting Helper)
- [x] Name similarity < 0.85 vs every own and listed store app
- [x] Manual review: calculator + live row-by-row tracker, multi-row shaping; store apps are single-row calculators or counters without shaping maths

## Evidence
- `python3 scripts/similarity_check.py apps/shaping-steps/concept.md` → Verdict: PASS (2026-12-02)
- Web search for the exact name with "app knitting" (2026-12-02): no app with this name found. Full store/trademark name check happens at the final uniqueness and legal gates.

## Notes
Pre-check run in the same session as the concept. The final gate must be run independently by the uniqueness-auditor subagent.
