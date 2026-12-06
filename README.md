# AI App Studio

An Android-first mobile app and game studio run by Claude agents. It is based on the
studio's Operating Handbook v1.0. The handbook's org of 59 roles plus a CEO is replaced by 12
Claude Code agents. You, the Founder, decide only the one-way doors in §6.4 of the handbook.

> Status: **Phase 0 pilot (setup).** There are no developer accounts or legal entity yet, and
> the budget is **$0**. Nothing in this repo spends money or publishes anything on its own.

**Want to run an app?** See [docs/run-on-android.md](docs/run-on-android.md). Open
`apps/<app-name>/app` in Android Studio, not the repo root.

## How it works

```
concept ─▶ spec ─▶ build ─▶ QA ─▶ ┌ Compliance Gate   ┐ ─▶ store listing ─▶ publish ─▶ kill rules
 (Market    (Product  (Flutter/      │ Uniqueness Auditor │    (Growth/ASO +    (Founder's   (D7 <10% at 1K
  Analyst)   Spec)     Game Builder)  └ Legal Screen      ┘     Publisher)        account)     installs, or
                                          all PASS to ship                                       <$50/mo at 90d)
```

The **Orchestrator** is the main Claude Code session. `CLAUDE.md` defines its role. It moves each
app through the pipeline by delegating to the subagents in `.claude/agents/`. Every handoff is a
file written from `templates/`, and every gate verdict is a file in `apps/<slug>/gates/`. This
follows handbook policy 7: "If it's not in the handbook or a checklist, it doesn't exist."

## Repo map

| Path | What it is |
|---|---|
| `CLAUDE.md` | Orchestrator instructions and studio rules, loaded by every session |
| `.claude/agents/*.md` | The 11 specialist subagents, each with scoped tools |
| `.claude/skills/*/SKILL.md` | Repeatable procedures: run the pipeline, run ship gates, escalate, weekly review, kill review |
| `.claude/settings.json` | Shared permissions (deny-list for secrets, publishing and spending) |
| `docs/agent-roster.md` | How the handbook's 59 roles map to the 12 agents |
| `docs/decision-matrix.md` | The handbook §6 matrix rewritten for agents |
| `docs/pipeline.md` | Stage-by-stage flow, WIP limits and handoff files |
| `docs/tools-and-accounts.md` | Free tools per agent, plus the accounts you will need to create later |
| `docs/scorecard.md` | Weekly scorecard and pilot exit gate |
| `checklists/` | Pre-submission policy, originality scorecard, legal screen, QA release |
| `templates/` | Concept brief, app spec, handoff, gate report, escalation brief, store listing, privacy policy |
| `studio/registry/` | Concept registry (used to prevent self-cloning) and the WIP board |
| `apps/<slug>/` | One folder per app: concept, spec, gates, store listing, Flutter code |
| `packages/studio_core/` | Shared Dart package: consent → ads bootstrap, ad pacing, test ad IDs, settings compliance tiles, analytics facade |
| `starter/flutter_app/` | Flutter starter for simple and mid-tier apps (ads, consent, analytics, theming) |
| `starter/flame_game/` | Flutter + Flame starter for games |
| `scripts/` | `new_app.py` scaffolder, `similarity_check.py`, `gate_status.py`, `validate_repo.py` |
| `.github/workflows/` | CI: repo validation, starter builds, per-app builds |

## Quick start

```bash
# 1. Open the repo in Claude Code. CLAUDE.md makes the session act as the Orchestrator.
claude

# 2. Ask it to start a pilot app:
/run-pipeline new concept in the "utility" category

# 3. Or scaffold an app manually:
python3 scripts/new_app.py my-app-slug --name "My App" --kind app   # or --kind game
```

Running the starters locally needs the Flutter SDK (stable channel) and the Android SDK.
Both are free.

## Before the first real publish

See `docs/tools-and-accounts.md`. In short, you will need to create a **Google Play Console**
account ($25 one-time, **not bought yet**), an **AdMob** account (free), and a **Firebase** project
(free Spark plan). You will also need somewhere public to host privacy policies. New personal Play
accounts must run a closed test with at least 12 testers for 14 days before their first production
release. Plan the pilot around that.
