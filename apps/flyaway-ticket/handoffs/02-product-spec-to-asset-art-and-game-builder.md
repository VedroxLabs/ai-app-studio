# Handoff 02: product-spec → asset-art + game-builder

- **App:** `flyaway-ticket` · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/flyaway-ticket/spec.md`: screens, wind-field rules, 30 chases + Daily Wind, difficulty curve, reward economy, first 60 s, ads, data, visual/audio direction, 14 acceptance criteria. Precheck conditions appear as [C1–C7].
- `apps/flyaway-ticket/research/characters.md`: band renamed **Quillfen** (from "The Low Tides"), lamp-post swing-up replaced by a two-hand **post vault**. Records rejected names and the checks done.

## Definition of done (met?)
- [x] Pre-check PASS. All 7 binding conditions are mapped into rules and ACs: band rename, post vault with no rain/umbrella/dance pose, generic pink ticket (never gold), banned title words, hero art rules, fictional districts with no arcade cabinets, pink-on-violet icon.
- [x] Difficulty curve, reward economy and first 60 s are defined.
- [x] Ads: none at all in the first session, never during a chase or over the play field, interstitial on leaving Results every 3rd chase ≥ 180 s apart, rewarded only behind an offer sheet, test IDs only.
- [x] Data collected by our code: none. No permissions added. No compliance pre-approval needed.
- [x] Audio per docs/retro-audio.md (chiptune.py WAVs + flame_audio).
- [ ] Live web search for "Quillfen" with "band" and "music". Not possible in this session (no web tool). Owner: uniqueness-auditor or legal-screen, before ticket art is final.

## Open issues / risks
- **Band name.** If the web check hits, switch to the fallback "Marrowlark" (same check). Only the ticket sprite text and strings change, so asset-art should keep the ticket text on its own layer.
- **Content count.** 30 chases, below the 50-level puzzle quota. Arcade action game with seeded replay, same call as Boiler Shift. The Orchestrator should log it.
- **District rename.** "Bridge" became "Ferry Steps" to keep clear of sibling Cable Harp's bridge.
- **Music intensity.** Pre-rendered WAVs cannot change tempo live, so the spec uses three loops (120/135/150 BPM) switched on loop boundaries.

## Asks of the receiver
1. **asset-art:** Tove sprite sheet (16 × 24, about 30 frames; post vault is two-handed; tote and hem wind frames), original 8 × 8 tile sets for 5 fictional districts (no real landmarks, no arcade cabinets), wind-tell sprites (laundry, smoke, awnings, leaves), faceless pedestrians and pigeons, ticket (pink/cream, stub, "QUILLFEN · 9 PM" on a separate layer, never gold), original 5 × 7 font, icon (pink ticket mid-flip on violet, no character), feature graphic in its own layout. Record everything in `apps/flyaway-ticket/ASSETS.md`. No rain, umbrella or dance pose anywhere.
2. **game-builder:**
   - Scaffold with `python3 scripts/new_app.py flyaway-ticket --name "Flyaway Ticket" --kind game` and build to the spec with Flame.
   - Keep the wind field and rules pure Dart in `lib/game/engine/`. Write the no-rubber-banding test (AC 4), the tell-lead test (AC 5), the content test (AC 7) and the first-60-seconds test (AC 8).
   - Audio: write `audio/sounds.json`, render with `scripts/chiptune.py`, add `flame_audio` (check the MIT licence), as in docs/retro-audio.md.
   - List any spec deviations in the QA handoff.
