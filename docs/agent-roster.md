# Agent roster: handbook roles → Claude agents

The handbook describes 59 people plus a CEO. In the pilot, 12 Claude agents fill those seats:
the Orchestrator (the main Claude Code session) plus 11 subagents in `.claude/agents/`.
Subagents cannot start other subagents, so all delegation goes through the Orchestrator. This
also enforces the handbook's "route everything" rule.

| # | Agent | File | Handbook roles covered | Tools (scoped) | Veto? |
|---|---|---|---|---|---|
| 0 | **Orchestrator** | `CLAUDE.md` + skills | CEO, Chief of Staff, VP Production, Production Ops, CCO (override register only), CFO (budget = $0 guard) | all; delegates | – |
| 1 | Market Analyst | `market-analyst.md` | Market/Niche Analyst ×2 | read/write files, web search/fetch | – |
| 2 | Product Spec | `product-spec.md` | Product Manager ×2, Game Designer (spec side) | read/write files only | accept/reject builds |
| 3 | Flutter Builder | `flutter-builder.md` | Flutter Assembler ×6 | files + shell (flutter) | – |
| 4 | Game Builder | `game-builder.md` | Unity Gameplay Dev ×4 (now Flutter + Flame), Game Designer (tuning) | files + shell | – |
| 5 | Platform/Core | `platform-core.md` | CTO, Flutter Core Architect, Core Library Eng ×2, Unity Framework Lead, DevOps/SRE, Security Eng, Backend Eng (deferred) | files + shell + web fetch | security veto on data practices |
| 6 | Asset/Art | `asset-art.md` | UI/Reskin Artist ×3, Game Artist ×2, Sound Designer | files + shell + web | – |
| 7 | QA | `qa.md` | QA Tester ×3, QA Automation Engineer | files + shell | FAIL blocks ship |
| 8 | Compliance Gate | `compliance-gate.md` | Guidelines Reviewer, Privacy & Compliance Officer | read + write own report, shell, web fetch (**no Edit**) | **Yes** |
| 9 | Uniqueness Auditor | `uniqueness-auditor.md` | Uniqueness Auditor | files + shell + web | **Yes** |
| 10 | Legal Screen | `legal-screen.md` | Product/IP Counsel, Paralegal, General Counsel (screening only) | read + write own report, shell, web (**no Edit**) | BLOCK on any doubt |
| 11 | Growth/ASO + Publisher | `growth-publisher.md` | VP Growth, ASO ×2, Copywriter, Store Publisher, Content Creator ×2, Social, Media Buyer ×2 (dormant: $0 UA) | files + shell + web | – |

## Roles deliberately not automated

| Role | Why | Who covers it |
|---|---|---|
| Founder / Board | Owns the company and the one-way doors | **You** |
| Developer Account Manager | Creating accounts, identity verification and payment profiles legally need a human | You, when ready (see `tools-and-accounts.md`) |
| General Counsel (final say) | An AI is not a lawyer | Legal Screen blocks on doubt. You or counsel give one-time sign-off on templates and handle any real legal matter |
| CFO / Finance / HR / Recruiter | No money, payroll or people in the pilot | Orchestrator refuses spend. Anything with money is escalated |
| Backend Engineer, Data Engineer | Pilot apps are offline-first with no backend; data needs live apps | Deferred to Phase 1. Platform/Core picks them up |
| Media Buyer | UA budget is $0 | Dormant inside Growth |

## Why these boundaries

- **Gates are separate agents with read-only code access** (no `Edit`). An agent that can fix
  the code it is judging stops being an independent check. Gates report; builders fix.
- **Builders cannot touch `packages/studio_core`.** Shared modules have one owner (Platform/Core). This
  matches the handbook's "template library reuse ≥ 80%" KPI.
- **Asset/Art is separate from builders** so every asset arrives with provenance in `ASSETS.md`,
  which is what the Legal Screen audits.
