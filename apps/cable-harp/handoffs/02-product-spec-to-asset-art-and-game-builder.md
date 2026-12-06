# Handoff 02: product-spec → asset-art + game-builder

- **App:** `cable-harp` · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/cable-harp/spec.md`: screens, swing/pitch/rhythm rules, 30 spans + Long Span, difficulty curve, reward economy, first 60 s, ads, data, visual/audio direction, 14 acceptance criteria. Precheck conditions appear as [C1–C6].
- `apps/cable-harp/research/characters.md`: Halvard Nye recoloured (oatmeal jumper dominant, lime on straps only), with the rejected colours and the pixel test.

## Definition of done (met?)
- [x] Pre-check PASS. All 6 binding conditions are mapped into rules and ACs: hero recolour, no bells/chimes/castle, varied cable spacing with no trapeze or pit screens, fictional bridge with no "Human Harp" and no quoted tunes, music-first copy (no night-shift opener), faceless hazards and no grapple.
- [x] Difficulty curve, reward economy and first 60 s are defined.
- [x] Ads: none at all in the first session, never during play, over the play field or on the Melody card; interstitial on leaving the Melody card every 2nd span ≥ 180 s apart; rewarded only behind an offer sheet; test IDs only.
- [x] Data collected by our code: none. No permissions. Share uses the system share sheet from app cache. No compliance pre-approval needed.
- [x] Audio per docs/retro-audio.md, with the ~50 ms latency check as AC 6 (QA item).

## Open issues / risks
- **Latency (main build risk).** If tap-to-sound is worse than ~50 ms or notes drop, platform-core evaluates a PCM-streaming plugin (docs/retro-audio.md "Revisit trigger"). Keep audio behind one interface.
- **Content count.** 30 spans + Long Span, below the 50-level puzzle quota; same call as Boiler Shift. The Orchestrator should log it.
- **APK size.** About 114 note/chord WAVs (~0.35 s each) plus 3 loops: roughly 2 MB at 8-bit 22.05 kHz. Acceptable; flag if it grows.

## Asks of the receiver
1. **asset-art:** Halvard sprite sheet (16 × 24, about 20 frames; oatmeal jumper dominant, lime straps only, no hunch, no hat brim), fictional bridge tiles (tapered dusk-grey towers with unequal crossbeams; no real-bridge silhouette), cables, cradles, fog, faceless gulls, pixel staff/score UI, original 5 × 7 font, icon (three cables as a staff, one plucked into a wave, no character), feature graphic in its own layout. No bell imagery anywhere. Record everything in `apps/cable-harp/ASSETS.md`.
2. **game-builder:**
   - Scaffold with `python3 scripts/new_app.py cable-harp --name "Cable Harp" --kind game` and build to the spec with Flame.
   - **First:** run the latency check (AC 6) with a pre-rendered note set and `AudioPool` on the slowest profile; record it for QA, and raise a platform-core request if it fails.
   - Keep the rules pure Dart in `lib/game/engine/`. Write the span-rules content test (AC 3), the hero-colour test (AC 1) and the first-60-seconds test (AC 8).
   - Audio: write `audio/sounds.json` (pitch sets, chord tones, 3 loops, pluck UI sounds; no bells), render with `scripts/chiptune.py`, add `flame_audio` (check MIT). Share WAV by mixing the note WAVs in Dart; use `share_plus` as other studio apps do.
   - List any spec deviations in the QA handoff.
