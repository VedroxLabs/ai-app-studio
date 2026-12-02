# Pipeline

```
           ┌────────────── rework loops (max 3 per gate, then kill) ───────────────┐
           ▼                                                                       │
concept ─▶ pre-check ─▶ spec ─▶ art ─▶ build ─▶ acceptance ─▶ QA ─▶ ship gates ───┤
(analyst)  (uniqueness) (spec)  (art)  (builder) (spec)       (qa)  compliance ┐   │
                                                                    uniqueness ├─▶ listing ─▶ ready-to-publish ─▶ live ─▶ kill review
                                                                    legal      ┘   (growth)    (needs accounts)
```

## Stages, owners and artifacts

| Stage | Owner | Reads | Writes | Exit criterion |
|---|---|---|---|---|
| concept | market-analyst | `studio/registry/concepts.csv` | `apps/<slug>/concept.md`, `research/competitors.csv`, registry row | Score ≥ 17/25, no rejection rule hit |
| pre-check | uniqueness-auditor | concept, registry, competitors | `gates/uniqueness-precheck.md` | PASS |
| spec | product-spec | concept | `spec.md` | One page, acceptance criteria testable |
| art | asset-art | spec | `app/assets/**`, `ASSETS.md` | Every asset has licence + source |
| build | flutter-builder / game-builder | spec, assets | `app/**` | format/analyze/test/build green |
| acceptance | product-spec | spec, app | "Acceptance" section in `spec.md` | All criteria met |
| qa | qa | app, `checklists/qa-release.md` | `gates/qa.md` | PASS |
| ship gates | compliance-gate, uniqueness-auditor, legal-screen (in parallel) | app, listing draft | `gates/{compliance,uniqueness,legal}.md` | All PASS |
| listing | growth-publisher | everything | `store/listing.md`, screenshots | Status `ready-to-publish` |
| publish | growth-publisher (+ Founder accounts) | – | release record | Closed test done, then production |

## Per-app folder

```
apps/<slug>/
  concept.md
  spec.md
  ASSETS.md
  research/competitors.csv
  handoffs/NN-<from>-to-<to>.md
  gates/uniqueness-precheck.md  qa.md  compliance.md  uniqueness.md  legal.md
  store/listing.md  data-safety.md  privacy-policy.md  screenshots/
  metrics.md            (after launch)
  app/                  (Flutter project, created by scripts/new_app.py)
```

## WIP and pace

- WIP limit: **3** apps between `spec` and `ready-to-publish`.
- Pace: **2–3 apps/week** reach `ready-to-publish`. Never batch-release similar apps on the
  same day.
- Mix target, from handbook §2.2: 50% simple, 30% mid, 20% games. For the first 5 pilot apps,
  use 3 simple, 1 mid and 1 game, all in one niche (matrix #8: 5-app pilot first).
