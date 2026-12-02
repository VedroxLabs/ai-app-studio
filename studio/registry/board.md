# WIP board

Updated by the Orchestrator every session. WIP limit: **3** apps between `spec` and
`ready-to-publish`. Pace: **2–3** apps per week reach `ready-to-publish`.

| Slug | Kind | Stage | Owner agent | Blocked by | Gate attempts | Updated |
|---|---|---|---|---|---|---|
| shaping-steps | app (simple) | ship gates attempt 1: uniqueness PASS, compliance BLOCK (4), legal BLOCK (3) → rework | flutter-builder, platform-core, growth-publisher, asset-art | gate defects | 2 | 2026-12-02 |
| yarn-runway | app (simple) | listing drafted → pre-emptive fixes from shaping-steps gates, then ship gates | flutter-builder | – | 2 | 2026-12-02 |
| float-rule | game | spec done → art + build | asset-art, game-builder | – | 0 | 2026-12-02 |

## Registry status values
`proposed` → `approved` (pre-check PASS) → `in-build` → `shipped-ready` (all gates PASS) →
`ready-to-publish` (listing done) → `live` → `killed` · or `rejected` at any stage.
