---
name: ship-gate
description: Run the unanimous ship decision for an app - QA plus the three independent gates (compliance, uniqueness, legal) - and report ship or no-ship. Use when a build has passed acceptance.
---

# Ship gate (handbook matrix #2: unanimous checklist pass)

1. Confirm `apps/<slug>/gates/qa.md` exists with `verdict: PASS`. If it doesn't, delegate to `qa`
   first.
2. Delegate **in parallel** to `compliance-gate`, `uniqueness-auditor` (final gate) and
   `legal-screen`. Tell each one to read only the app's files and to write only its own gate
   file. The gates must not see each other's verdicts before writing, so they stay independent.
3. Run `python3 scripts/gate_status.py <slug>`.
4. If it reports **SHIP**, hand off to `growth-publisher`.
5. If it reports **NO-SHIP**, collect every numbered defect into one handoff for the owning
   stage. Vetoes from Compliance or Uniqueness cannot be overridden. Don't argue with a gate;
   fix the app or kill it.
6. Record the outcome in `studio/registry/board.md`. The approval-rate KPI counts first-attempt
   ship-gate passes too.
