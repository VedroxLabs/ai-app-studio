# WIP board

Updated by the Orchestrator every session. Production never waits on the Founder (directive 2026-12-05):
an app whose only open items are Founder items is stored here as **warehouse** and the next app starts.
Founder items live in `studio/FOUNDER-INPUTS.md`. WIP limit: **3** apps between `spec` and
`ready-to-publish` (raised to 5 for building only on 2026-12-03, see log). Pace: **2–3** apps per week reach `ready-to-publish`.

| Slug | Kind | Stage | Owner agent | Blocked by | Gate attempts | Updated |
|---|---|---|---|---|---|---|
| shaping-steps | app (simple) | QA, compliance, uniqueness PASS; warehouse; legal waits on Founder items H1–H2 | Founder | studio/decisions/2026-12-02-founder-checklist-first-release.md | 4 | 2026-12-02 |
| yarn-runway | app (simple) | QA, compliance, uniqueness PASS; warehouse; legal waits on Founder items H1-5, H1-6, H2 | Founder | studio/decisions/2026-12-02-founder-checklist-first-release.md | 5 | 2026-12-02 |
| float-rule | game | QA, compliance, uniqueness PASS; warehouse; legal waits on Founder items H1-7, H1-8, H2 | Founder | studio/decisions/2026-12-02-founder-checklist-first-release.md | 1 | 2026-12-02 |
| hook-across | app (simple) | QA, compliance, uniqueness PASS; warehouse; legal waits on Founder items H1-11, H1-12, H2-5 | Founder | studio/decisions/2026-12-02-founder-checklist-first-release.md | 3 | 2026-12-04 |
| round-repeat | app (mid) | QA, compliance, uniqueness PASS; warehouse; legal waits on Founder items H1-9, H1-10, H2-4 | Founder | studio/decisions/2026-12-02-founder-checklist-first-release.md | 1 | 2026-12-04 |
| mix-ledger (Soup Count) | app (simple) | warehouse; QA, compliance, uniqueness PASS; legal waits on Founder items F-23, F-24, F-25 | Founder | studio/FOUNDER-INPUTS.md | 4 | 2026-12-05 |
| pinhole-bench (Needle Hour) | app (simple) | warehouse; QA, compliance, uniqueness PASS; legal waits on Founder items F-26, F-27, F-28 | Founder | studio/FOUNDER-INPUTS.md | 5 | 2026-12-05 |
| meterless | game | warehouse; QA (attempt 3), compliance (attempt 2), uniqueness (attempt 2) PASS; legal waits on Founder items F-29, F-30, F-31 | Founder | studio/FOUNDER-INPUTS.md | 3 | 2026-12-06 |
| boiler-shift (Boiler Shift) | game | warehouse; QA (attempt 4), compliance (attempt 2), uniqueness PASS; legal (attempt 2) waits on Founder items F-34, F-35, F-36 | Founder | studio/FOUNDER-INPUTS.md | 4 | 2026-12-06 |
| ghar-register | app (simple) | gates; QA, uniqueness PASS; legal (attempt 2) Founder items only (F-32, F-33, F-36, F-38); compliance waits on the G ad-rating platform commit | Orchestrator | Founder card on studio_core commit | 2 | 2026-12-06 |
| story-chair (Roz Ek Sawal) | app (simple) | build; renaming from Baithak Voice + emulator smoke fix; then store, uniqueness, legal, compliance | flutter-builder | - | 2 | 2026-12-06 |
| host-folio | app (ads-free) | build | flutter-builder | - | 0 | 2026-12-06 |
| flyaway-ticket | game | art (spec done) | asset-art | - | 0 | 2026-12-06 |
| cable-harp | game | art (spec done) | asset-art | - | 0 | 2026-12-06 |

## Registry status values
`proposed` → `approved` (pre-check PASS) → `in-build` → `shipped-ready` (all gates PASS) →
`ready-to-publish` (listing done) → `live` → `killed` · or `rejected` at any stage.

### Approved backlog
Film-photography batch (mix-ledger, pinhole-bench, meterless) moved to build on 2026-12-05. A sixth craft concept needs a portfolio uniqueness check first.

- 2026-12-06 Founder direction: no new concepts; finish the six apps above into the warehouse, then discuss.
- Week of 2026-12-07: ghar-register, story-chair (Baithak Voice), boiler-shift (first retro game, hero Ebba Fenwick). Spec + art done 2026-12-06 (art staged under apps/<slug>/art/); builds started Sun 2026-12-06 at the Founder's request; they count as the week of 2026-12-07.
- Week of 2026-12-14: host-folio (ads-free; spec + art started 2026-12-06) plus the next concepts.
- Retro backlog (precheck PASS with conditions): flyaway-ticket, cable-harp. One retro game per weekly batch.
