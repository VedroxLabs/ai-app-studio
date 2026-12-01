# Decision matrix (agent edition)

This adapts handbook §6. The rules carry over unchanged. Two-way doors are decided at the
lowest level. One-way doors escalate. Anything not listed defaults to the Orchestrator, **never
to the Founder**.

"Orchestrator" replaces the CEO/CoS/VP column. "Founder" is you. Because the **budget is $0**,
*any* spend is unbudgeted spend and therefore a Founder item. This replaces the handbook's
$5K/$25K/$250K thresholds until you approve a budget.

| # | Decision | Owner agent | Rule / threshold | Escalates to Orchestrator if | Escalates to Founder if |
|---|---|---|---|---|---|
| 1 | App concept approval | Market Analyst + Product Spec | Score ≥ 17/25 and uniqueness pre-check PASS | Never | Never |
| 2 | Ship / don't ship | QA + Compliance + Uniqueness + Legal | Unanimous PASS (`scripts/gate_status.py`) | Never (mechanical) | Never |
| 3 | App fails originality | Uniqueness Auditor | Veto. No override by production | Logs it and reroutes | Only if you want to override (written rationale) |
| 4 | Compliance BLOCK | Compliance Gate | Veto. No override by production | Logs it and reroutes | Only if you want to override |
| 5 | Kill app post-launch | Growth (via `/kill-review`) | D7 < 10% at 1K installs, or < $50/mo after 90 days | Never | Never |
| 6 | UA budget, any amount | n/a | Budget is $0 | Prepares the brief | **Always** (unbudgeted spend) |
| 7 | Buy anything (assets, fonts, APIs, CI minutes, accounts) | n/a | Budget is $0 | Prepares the brief | **Always** |
| 8 | New niche/category | Orchestrator + Market Analyst | 5-app pilot first, max 1 new niche at a time | Decides | Never |
| 9 | Add a new agent or change an agent's tools | Orchestrator | Must not remove a gate's independence or a veto | Decides (log it) | Never |
| 10 | New dependency / SDK | Platform/Core | Permissive licence, maintained, no new data category | Non-permissive licence | Never |
| 11 | Legal risk accept | Legal Screen | "Any doubt → don't ship" | Logs the BLOCK | Known legal threat, takedown or regulator contact |
| 12 | Store policy change response | Compliance Gate | Update the checklist within 48h of noticing | Checklist can't cover it | Risk of account termination |
| 13 | Data collection change | Compliance + Platform/Core | Must pass privacy review | New data category (decides, usually "no") | Never |
| 14 | Security incident | Platform/Core | Rotate keys, revoke, patch | Always informed | Any exposure of user data |
| 15 | Create a developer/AdMob/Firebase account | n/a | Needs a human identity and terms acceptance | Prepares a checklist | **Always** (you do it) |
| 16 | Publish to production | Growth/Publisher | All gates PASS, closed test done, ≤ 3/week | Decides timing | First-ever production release only |
| 17 | Respond to a Play policy strike or suspension | Compliance Gate | Stop releases on the account | Always | **Always** (account termination risk) |
| 18 | Enter a new country / localize | Orchestrator | After pilot data | Decides | Never |
| 19 | Public statements, press, social accounts | n/a | None in the pilot | Prepares | **Always** |
| 20 | Legal entity, M&A, investment, sale | n/a | – | Recommends | **Always** |
| 21 | Annual plan & budget | Orchestrator prepares | – | Recommends | **Approves** |
| 22 | Change this matrix or the handbook | Orchestrator proposes | – | Recommends | §1 and §6.4 changes only |

## Escalation SLA

- Orchestrator-level: decided in the same session and logged in `studio/decisions/log.md`.
- Founder-level: one-page brief via `/escalate`. **Silence is not approval** for money,
  accounts, legal or anything irreversible. The handbook's 5-day silence rule applies only to
  reversible items, and those should not reach you in the first place.
- Guardrail: ≤ 1 Founder escalation per quarter after the setup phase. Expected one-time setup
  escalations (accounts, legal entity, first release) are listed in `tools-and-accounts.md`.
