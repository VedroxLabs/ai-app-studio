# WIP board

Updated by the Orchestrator every session. WIP limit: **3** apps between `spec` and
`ready-to-publish`. Pace: **2–3** apps per week reach `ready-to-publish`.

| Slug | Kind | Stage | Owner agent | Blocked by | Gate attempts | Updated |
|---|---|---|---|---|---|---|
| shaping-steps | app (simple) | ship gates: uniqueness PASS, legal BLOCK, compliance pending | orchestrator | legal defects 1–3 | 2 | 2026-12-02 |
| yarn-runway | app (simple) | QA PASS (attempt 2) → listing + ship gates | growth-publisher | – | 2 | 2026-12-02 |
| float-rule | game | spec done → art + build | asset-art, game-builder | – | 0 | 2026-12-02 |

## Registry status values
`proposed` → `approved` (pre-check PASS) → `in-build` → `shipped-ready` (all gates PASS) →
`ready-to-publish` (listing done) → `live` → `killed` · or `rejected` at any stage.
