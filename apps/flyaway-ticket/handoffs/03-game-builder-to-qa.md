# Handoff 03: game-builder → qa

- **App:** `flyaway-ticket` · **Stage:** build → qa · **Date:** 2026-12-07

## Delivered
- `apps/flyaway-ticket/app/`: Flutter + Flame game, scaffolded with `python3 scripts/new_app.py flyaway-ticket --name "Flyaway Ticket" --kind game` (ads starter, Google test IDs only).
- `app/lib/game/engine/`: pure-Dart rules. `wind.dart` (seeded gusts with tells, chimney updrafts, eddies, still air under the gallery, crosswind; the ticket path is integrated once at load from seed + time and never reads Tove), `chase_sim.dart` (fixed 60 Hz step: lanes, post vault, hop/alley leap, drop, lunge 0.35 s + 0.5 s recovery, stumble 0.4 s, river line, Second Wind, missed-tell list), `rules.dart` (reach ring 12 px, stars, score), `chase_bot.dart` (scripted player for tests), `daily.dart` (Daily Wind: seed = local date yyyymmdd, district rotates daily).
- `app/lib/game/render/`: sprite sheets + `drawRawAtlas` batches with fixed buffers (no per-frame allocation); Tove row chosen from the local wind (-2..+2) so tote and hem show the wind.
- `app/lib/features/`: Title, District map (5 x 6 + Daily Wind), Chase (controls only in the side gutters, all 64 dp), Results (600 ms input gate, gust-ghost replay of the last 20 s with missed tells ringed), Settings (Music, SFX, vibration, reduce particles, reset, studio tiles, credits), rewarded offer sheet, AdBreaks.
- `app/assets/levels/chase_01.json … chase_30.json`: written and verified by `app/tool/gen_chases.dart`.
- `app/assets/**`, launcher mipmaps, `app/lib/theme/ft_palette.dart`, `ft_ticket_text.dart`: copied unchanged from `art/` (commit 91cdc06). Band name read only from `kTicketBand`; ticket text drawn from the separate `ticket_card_text.png` layer.
- `apps/flyaway-ticket/ASSETS.md`: asset-art rows kept; level-file row and dependency table added (flame 1.38.2 MIT, flame_audio 2.12.2 MIT, audioplayers 6.8.1 MIT, shared_preferences 2.5.6 BSD-3).
- Tests: 88 in `app/test/` (engine, content, app, audio, store, boot-and-tick Flame test).

## Definition of done (met?)
- [x] `dart format`, `flutter analyze` clean, `flutter test` 88/88 pass (also re-run against the committed `packages/` in a clean worktree, since `packages/` has uncommitted changes awaiting a Founder decision).
- [x] `python3 scripts/validate_repo.py` passes.
- [x] AC 1: band only via `kTicketBand`; no "Tide/Tides" (scan). AC 2: vault only at bollards/crate stacks, two-hand `vault_hands` snap; lamp tiles `*_scenery`, never vault points, obstacles kept 16 px clear; no rain/umbrella/dance asset (scan). AC 3: ticket PNG pixel check (pink/cream/pink-dark only, no yellow), text layer dusk violet only.
- [x] AC 4: same seed, two input scripts → identical ticket trajectory; gap meter = true distance. AC 5: every gust in 30 chases + 10 Daily Wind seeds has its tell 1.0–2.0 s ahead (2.0/1.8/1.6/1.4 by district, Ferry Steps 1.0–1.4).
- [x] AC 6: lunge timing/offsets, ring, stumble + grace, river-line escape, star thresholds, score. AC 7: 30 files, lanes, vault point in every awning section, every roof reachable, 45–90 s escape, bot catches every chase. AC 8: cold start → chase 1 → Results, no escape before 60 s, hints in order, catch at 30–60 s, zero ads in session 1.
- [x] AC 9: no ad widget on the chase screen; interstitial only on leaving Results, every 3rd chase, ≥ 180 s, never session 1; banner ≥ 32 dp sweep (4 sizes x 2 text scales, incl. escaped Results); rewarded only after the offer sheet, cancel, timeout, "No ad right now", nothing stored.
- [x] AC 10/11: copy scan (banned title words, competitor names, venues/ticket brands, cabinet terms, landmarks, "Bridge"); Tove uses no brick or pink-dark; 16-colour palette.
- [x] AC 12: all 17 WAVs re-render byte-identically from `audio/sounds.json` (checked 2026-12-07); Music/SFX toggles and background pause tested; tempo switches only on loop boundaries.
- [x] AC 13: boot-and-tick Flame test; sim + paint ≤ 4 ms/frame on the host with 24 particles, no batch overflow. The 60 fps low-end device run is yours (profile run).
- [x] app-ci run 47764919690 on commit 9d76a21: build (debug + release APK) success, emulator-smoke API 24 and API 34 success, release-manifest success; release-guard failed by design (placeholder privacy URL, test AdMob IDs, debug signing).

## Open issues / risks (spec deviations, for product-spec to confirm)
- **Offer buttons say "Watch ad" / "Not now"** (Orchestrator's studio wording), not the spec's "No thanks". Equal width, 32 dp apart.
- **Interstitial counter counts every finished chase** (caught or escaped), since both reach the Results card.
- **Market Row (chases 1–6) has no roof sections**, per the difficulty curve ("street + awning"); every file still uses the 3-lane schema. The content test reads AC 7's "three lanes" that way.
- **Added movement:** ▲ on the street away from a vault point is a short hop (clears pedestrians, carts, crates; trams cannot be cleared), and running off an awning/roof with enough speed leaps a short alley instead of dropping. Neither is a post vault or a lamp interaction.
- **Chase 1** uses authored gusts plus an authored height track (hover) so the first 60 s follow the spec beats; all other chases are seeded.
- **Intro flip (0–3 s, skippable)** plays on every chase, not only chase 1.
- **Pigeons** take off when Tove is within ~28 px; they only cause a stumble in the first 0.25 s after taking off.
- **Daily Wind** reuses each district's chase 6 layout with the date seed; river distance is fixed, so its length varies (tested 40–120 s, bot-catchable for 10 seeds).
- **Difficulty for humans** is tuned by numbers and an oracle bot only; a hands-on play pass on a device is needed (catch windows, sprint vs ticket speed 42–52 px/s base, tram stumbles).

## Asks of the receiver
1. Run `checklists/qa-release.md` on the app-ci APK and emulator; do the low-end 60 fps profile run with particles on.
2. Play chases 1, 7, 13, 19, 25 and one Daily Wind by hand; check that tells are readable before gusts, that the vault looks two-handed on bollards and crate stacks, and that lamp posts never react.
3. Check the escaped Results card: ghost replay, Slow-mo ghost offer, banner clearance on a small landscape phone.
4. Write `apps/flyaway-ticket/gates/qa.md`.
