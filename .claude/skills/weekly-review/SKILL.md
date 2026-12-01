---
name: weekly-review
description: Produce the Weekly Business Review - the studio scorecard, pipeline health, blockers and next week's plan. Use once per week or when asked how the studio is doing.
---

# Weekly Business Review

1. Create `studio/reports/<YYYY>-W<ww>.md`.
2. Fill in every metric in `docs/scorecard.md`. Pipeline metrics come from
   `studio/registry/board.md` and `concepts.csv`. Live metrics come from `apps/*/metrics.md`, if
   any exist. Write "n/a (no accounts yet)" rather than inventing numbers.
3. Pilot exit gate: is the first-attempt approval rate ≥ 90% and has the studio sustained 2–3
   apps/week for 4 weeks? Say how far off each one is.
4. List the top 3 blockers, each with an owner agent and a next action.
5. List decisions taken this week from `studio/decisions/log.md`.
6. Plan for next week: which concepts enter the pipeline. Respect the WIP limit and pace.
7. If anything needs the Founder, link the escalation brief. Otherwise write "No Founder
   action needed."
