---
name: run-pipeline
description: Advance one app (or start a new concept) through the studio pipeline by delegating each stage to the right subagent. Use when asked to make, continue or unblock an app.
---

# Run the pipeline

The argument is either `new concept in <category>` or an existing `<slug>`.

1. **Check capacity.** Read `studio/registry/board.md`. If 3 apps are already between `spec` and
   `ready-to-publish`, finish or unblock one of them first. If 3 apps have already reached
   `ready-to-publish` this ISO week, do not start a new concept. The pilot pace is 2–3 per week.
2. **Find the stage.** For an existing slug, the stage is the first missing or failing file:
   `concept.md` → `gates/uniqueness-precheck.md` (PASS) → `spec.md` → `ASSETS.md` + `app/` →
   `gates/qa.md` (PASS) → `gates/compliance.md`, `gates/uniqueness.md`, `gates/legal.md`
   (all PASS) → `store/listing.md`.
3. **Delegate** to the owner from the table in `CLAUDE.md` with the Task/Agent tool. Pass the
   slug, the files to read, the file to write and the definition of done. Give one stage per
   delegation. The three ship gates are independent, so run them in parallel (see `/ship-gate`).
4. **Verify the output file exists** and follows its template. If a gate returned FAIL or BLOCK,
   route the numbered defects back to the stage that owns them (builder, art, spec or concept).
   After 3 failed loops on the same gate, kill the concept and record why in
   `studio/decisions/log.md`.
5. **Update** `studio/registry/board.md` (stage, owner, blocked-by, date) and the registry status
   column.
6. **Commit** on a branch named `app/<slug>` with message `<slug>: <stage> done`. Open a PR when
   the app reaches `ready-to-publish`.
7. Stop when the app is `ready-to-publish`. Publishing needs Founder-owned accounts.
