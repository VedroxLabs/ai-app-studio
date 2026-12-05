# Decision log

One line per Orchestrator decision not mechanically covered by the matrix, plus links to Founder
escalation briefs (`YYYY-MM-DD-<topic>.md` in this folder).

| Date | Decision | Matrix row | Decided by | Link |
|---|---|---|---|---|
| 2026-12-01 | Pilot setup: 12 agents, Android-first, $0 budget, 2–3 apps/week, Founder approves only §6.4 one-way doors | – | Founder | handbook §6.4 |
| 2026-12-02 | Pilot niche: knitting & crochet (adult hobby, offline tools, weak Android competition). First 3 of 5 pilot apps: shaping-steps (simple), yarn-runway (simple), float-rule (game). Remaining slots: 1 simple (US/UK crochet term translator) and 1 mid (colourwork chart maker), after these ship | 1, 8 | Orchestrator | apps/*/concept.md |
| 2026-12-02 | WIP is at the limit (3 in spec→publish). Order of build: shaping-steps, yarn-runway, then float-rule | – | Orchestrator | studio/registry/board.md |
| 2026-12-02 | Declared Play target audience for the pilot apps is 16+ (not 13–15), to avoid CCPA opt-in for known under-16 users while apps carry AdMob | – | Orchestrator | apps/yarn-runway/store/listing.md |
| 2026-12-02 | Compliance PASS covers `ready-to-publish` only; a new compliance run on the signed release bundle with release preconditions RP-1…RP-7 evidenced is required before any upload | 16 | Orchestrator | apps/shaping-steps/gates/compliance.md |
| 2026-12-02 | shaping-steps legal gate waits only on Founder items H1 (WIPO/TMview searches) and H2 (first-release policy sign-off); not §6.4, no escalation | 11 | Orchestrator | studio/decisions/2026-12-02-founder-checklist-first-release.md |
- 2026-12-02: Studio-wide rule: no interstitial anywhere in a user's first session (float-rule aligned with shaping-steps/yarn-runway). Float Rule phones locked to portrait; chart cells floor 24 dp.
- 2026-12-02: float-rule: mirror-aware level similarity (4 pairs over threshold incl. mirror) deferred to next level regeneration; uniqueness PASS 87/100 without it.
- 2026-12-02: float-rule difficulty ordering within packs (L15 gap-rule bump, soft pack ends) deferred to v1.1; not a ship defect per QA attempt 4.
- 2026-12-02: Founder 'good to go' recorded as name acceptance + H2 sign-off; trademark-search completion being confirmed before legal attempt 3.
- 2026-12-03: Founder directed 'go ahead for next thing' (coordinator: build hook-across and round-repeat now). WIP limit raised to 5 for building only; publishing pace stays 2-3/week and still waits on Founder legal items.
- 2026-12-03: yarn-runway's ContentBanner moves to studio_core (platform-core) instead of being copied into new apps.
- 2026-12-03: hook-across D3: mm→US hook letter only in hook context (word 'hook' nearby, or a hook-size list); other mm sizes are left unchanged.
- 2026-12-03: hook-across D3 reconciliation accepted (a size-only line counts as hook context); synchronous body-file IO accepted.
- 2026-12-03: Release plan rule: one craft app per release day, ≤3 releases/week, round-repeat and float-rule in different weeks; portfolio uniqueness check before any 6th craft concept.
- 2026-12-04: Next craft app's feature graphic must not reuse round-repeat/hook-across layout (dark bg, text left, icon right); uniqueness flagged visual convergence.
- 2026-12-05: Founder directive: never hold production for Founder items. Gated apps wait in the warehouse; one running list studio/FOUNDER-INPUTS.md, cleared weekly. Build pace stays 2-3 new apps/week (Play spam-risk rule applies to publishing cadence too). Next batch moves to a non-craft niche to avoid audience concentration (5 craft apps).
- 2026-12-05: Second niche: film photography / home darkroom (adult, offline, weak Android competition). Batch for week of 2026-12-07: mix-ledger, pinhole-bench (similarity REVIEW on shared 'pinhole' vocabulary; auditor decides, rename allowed), meterless (game). Matrix #8, Orchestrator.
- 2026-12-05: Founder portfolio direction (approved via coordinator): upcoming batches mainly mass-market apps for lower/middle class (daily value, easy, pride; Hindi/Indian languages) and senior-citizen apps (large text, simple flows); occasional trending app only if it outlasts the trend; a premium line (paid, invite-only, scarcity/shareability/peer status). Kids (<13) deferred until a legal entity exists (CLAUDE.md rule 5). Pace and uniqueness rules unchanged. Founder items F-16 to F-18.
- 2026-12-05: Batch for week of 2026-12-14: ghar-register (mass market India, Hindi/English), story-chair (seniors; mic permission + local recordings go to compliance-gate before build per rule 4), host-folio (premium paid US$12.99/₹999, offline signed codes, no ads; platform-core to add an ads-free build path without forking studio_core).
- 2026-12-05 (matrix row 13): story-chair exempted from checklist items B11/B12 for RECORD_AUDIO (foreground, user-started recording only), POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED, under compliance pre-build conditions SC-0..SC-14.
- 2026-12-05 (matrix row 13): ghar-register may add POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED (inexact daily reminder) under GR-1..GR-10. Same allowance recorded for mix-ledger and pinhole-bench reminders (plus VIBRATE for pinhole-bench); compliance confirms at the full gate.
- 2026-12-05: Premium "invite-only paid" model = a normal paid Play app anyone can buy + free cosmetic numbered codes; codes are never sold (Payments policy). host-folio needs an ads-free studio_core path (HF-1, platform-core).
- 2026-12-05: mix-ledger v1 ships with dump reminders off (no notification permissions); AC9 accepted as partial. Turn on in v1.1 after compliance approves the permissions.
- 2026-12-05: meterless spec gaps accepted as built (daily roll Field camera 1/3-stop, free-play modifier ±1/3, dials carry over, re-shoot pick-then-ad, Box camera fixes shutter only).
- 2026-12-05: Orchestrator decision: rename mix-ledger before launch to drop 'Ledger' (live class 9 marks held by an enforcing owner; any doubt -> don't ship). Cheap now; uniqueness and legal re-run on the new name. Founder items F-21/F-22 become moot once renamed.
- 2026-12-05: Founder: pause the factory until the warehouse is ready. Read as: no new concepts/specs/builds; finish in-flight apps (Needle Hour, Meterless) into the warehouse, then resume. Daily run disabled meanwhile; next batch (ghar-register, story-chair, host-folio) waits at approved.
- 2026-12-05 19:48Z: Founder's 'warehouse' = the App Warehouse showcase (other thread), now published. Factory resumed per the Founder's own condition; daily run re-enabled.
- 2026-12-05: Founder request: a line of 90s-nostalgic games (simple, engaging; runner/platform/chase/timing mechanics, pixel art, chiptune feel). Rule: fully original names, characters, art, music and levels; nothing from Mario, Road Runner, Circus Charlie or any real game (trademark/store risk). Mix: one retro game per weekly batch. Week of 2026-12-14: ghar-register, story-chair, first retro game; host-folio moves to week of 2026-12-21.
- 2026-12-05: App Warehouse artifact (Founder request): web previews of every built app, ads and consent off, built on a scratch copy by scripts/build_warehouse.py so gated app code is untouched. Keep studio/warehouse/catalog.json in step with board.md and republish when an app lands or changes status.
