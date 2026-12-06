# Handoff 02: product-spec → asset-art + game-builder

- **App:** `boiler-shift` · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/boiler-shift/spec.md`: screens, rules, 30 shifts + Overtime, difficulty curve, reward economy, first 60 s, ads, data, visual/audio direction, 12 acceptance criteria. Precheck conditions appear as [C1–C7].
- `apps/boiler-shift/research/characters.md`: hero renamed **Ebba Fenwick** (from Ida). Records the rejected names, the checks done, and the open live web check.

## Definition of done (met?)
- [x] Pre-check PASS. All 7 binding conditions are mapped into rules and ACs: rename, no swing or hammer, no falling or rolling hazards, asymmetric off-axis rooms, store-copy bans, copper-led icon, character rules.
- [x] Difficulty curve, reward economy and first 60 s are defined.
- [x] Ads: none in the first session, never during play or over the play field, interstitial ≥ 180 s apart on leaving Results only, test IDs only.
- [x] Data collected by our code: none. No permissions added.
- [ ] Live web name check for "Ebba". Not possible in this session (no web tool). Owner: uniqueness-auditor or legal-screen, before listing.

## Open issues / risks
- **Audio dependency (platform-core).** Choose between `flame_audio` with pre-rendered WAVs from our own generator and a shared platform-core synth module. The builder should keep audio behind one interface so either choice slots in.
- **Content count.** 30 rooms, below the 50-level puzzle quota. I treat this as an Arcade action game, not a puzzle game, and 30 is the precheck-approved count. The Orchestrator should log the call.
- **Name fallback.** If the web check finds a conflict, the fallback name is "Wenna", which needs the same check. Changing the name only touches strings, not sprites.

## Asks of the receiver
1. **asset-art:** Ebba sprite sheet (16 × 24, about 24 frames; crank frames keep the wrench on the nut), original 8 × 8 tile set (flat catwalks, ladders, chutes, belts, vents, gauges, fuse box), faceless hazards, original 5 × 7 pixel font, icon (copper gauge on soot, no face, no "Fenwick"), feature graphic in its own layout (not a shared sibling template). Record everything in `apps/boiler-shift/ASSETS.md`.
2. **game-builder:**
   - Scaffold with `python3 scripts/new_app.py boiler-shift --name "Boiler Shift" --kind game` and build to the spec with Flame.
   - Keep the rules pure Dart in `lib/game/engine/`. Write a room-rules content test (AC 4) and a no-downward-hazard test (AC 3).
   - Write the scripted first-60-seconds test (AC 6).
   - Request audio from platform-core rather than adding a dependency on your own.
   - List any spec deviations in the QA handoff.
