---
gate: uniqueness-precheck
app: yarn-runway
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness-precheck gate: Yarn Runway

## Verdict
**PASS**: below every screening threshold, and the differentiator is a different core loop, not a reskin.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.202)
- [x] vs store competitors < 0.40 (highest 0.290 vs Yarn Amount Calculator (iOS))
- [x] Name similarity < 0.85 vs every own and listed store app
- [x] Manual review: mid-project weigh-and-check runway with shaping-aware rows; store apps are buy-ahead estimators or unit converters

## Evidence
- `python3 scripts/similarity_check.py apps/yarn-runway/concept.md` → Verdict: PASS (2026-12-02)
- Web search for the exact name with "app knitting" (2026-12-02): no app with this name found. Full store/trademark name check happens at the final uniqueness and legal gates.

## Notes
Pre-check run in the same session as the concept. The final gate must be run independently by the uniqueness-auditor subagent.
