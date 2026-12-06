---
gate: uniqueness-precheck
app: cable-harp
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Cable Harp

## Verdict
**PASS with binding conditions, including a required recolour of the hero.** Text similarity is low against our portfolio (max 0.081, Boiler Shift) and the store (max 0.199, Pixel Rope). The loop is distinct. Cable length sets the pitch in a safe scale, on-beat catches add harmony, and the player keeps the melody the run composed. Stickman Hook and Pixel Rope have no musical payoff. Magic Tiles 3 and Geometry Dash have you follow a fixed track. A search found only jam prototypes of rope-plus-rhythm (for example "Rope Waves", gamedev.js 2025), and none in which catches compose a melody.

**Hunchback (1983) and the Circus Charlie trapeze stage.** Dropping the bells, the castle and the hunch is enough on theme and goal. One overlap remains in the character: a **predominantly green** figure swinging between hanging lines is the defining image of the 1983 hero. The bottle-green jumper with the lime harness still reads as a green swinger at 16×24 px. That is too close under the Founder's rule, so the hero must be recoloured (condition 1). The trapeze stage is cleared as long as the level rule in condition 3 holds.

**Name ruling.** "Cable Harp" is clear of the harp instrument apps (name ratios: Harp Sim 0.44, Harp Real 0.42, harpSampler 0.38) and of Boiler Shift (0.45). It is 0.60 against the "Human Harp" art project. That is not an app or game, so it is acceptable, provided the listing never says "Human Harp". "Halvard Nye" returned no fictional or game character.

## Checklist results
- [x] vs own portfolio < 0.30. Highest: boiler-shift 0.081, flyaway-ticket 0.069, meterless 0.044, hook-across 0.036, story-chair 0.036.
- [x] vs store competitors < 0.40. Highest: Pixel Rope 0.199, Stickman Hook 0.144, Hunchback 0.126, Curse Crackers 0.088, Geometry Dash Lite 0.083.
- [x] Name similarity < 0.85. Highest is 0.46 vs Boiler Shift. Against CSV competitors the highest is 0.35 (Stickman Hook).
- [x] Manual review vs store and classics: there is a real differentiator (compose-by-traversal).
- [x] Manual review vs batch siblings: the mechanics differ. Note that two siblings now share a "night-shift industrial worker" hero (see condition 5).
- [ ] Character colour: **condition 1**.

## Evidence
- `python3 scripts/similarity_check.py apps/cable-harp/concept.md --registry studio/registry/concepts.csv --competitors apps/cable-harp/research/competitors.csv` gave Verdict PASS, exit 0 (2026-12-05).
- Web search for `"Cable Harp" app OR game` (2026-12-05): only harp instrument apps (harpSampler, Harp Real, Harp Melodies, Harp Sim). No same-name title.
- Web search for musical rope-swing games (2026-12-05): Rope Waves (jam rhythm game), the ITP 2013 student project and generic rope-swing apps. Nothing in which catches compose a melody.
- Web search for `"Halvard Nye"` (2026-12-05): no fictional or game character.
- Palette (ΔE): night navy #101A2E is ΔE 7.8 from Host Folio navy, and the warm white is ΔE 4.9 from Flyaway Ticket's lamp cream. Both are generic neutrals. The signature harness lime #A8D13B is at least ΔE 38.8 from every other app's colour.

## Notes
**Binding conditions for spec, art and listing (the final gate will BLOCK if any is unmet):**
1. **Recolour the hero. Required.** Green must not be the dominant colour of the sprite. Change the jumper to a non-green main colour (for example rust, oatmeal or slate) and keep lime only on the harness straps. Silhouette test at 16×24: he must not read as a green figure on a rope. He stays upright and stocky with no hunch, and no tunic or hood. Update characters.md.
2. **No bells anywhere.** No bell sounds, bell icons, bell towers, chimes or "ring to finish". No castle, ramparts, knights, rescue or Esmeralda-like figure. A span ends at a tower or anchorage, never at a bell.
3. **Levels are not evenly spaced swing-to-swing screens.** Cable spacing and length vary within every span, as pitch requires. There are no fixed-height bars in a row (the trapeze stage), no single rope over a pit with a wall at each side (the 1983 screens), and no circus props, clown, big top or safety-net bounce.
4. **Bridge and copy.** The bridge is fictional. No recognisable real-bridge silhouette (Clifton, Golden Gate red towers, Brooklyn gothic arches, Tower Bridge). The listing never says "Human Harp" and never names Hunchback, Circus Charlie, Stickman Hook, Magic Tiles or Geometry Dash. Melodies are generated, and no preset melody may quote an existing tune, including nursery and public-domain tunes. They are made from our scales and seeds only.
5. **Sibling separation from Boiler Shift.** Do not open the store copy with "night-shift worker" framing, because Boiler Shift already owns "night engineer". Lead with the music-making hook. The protagonists' outfit colours, poses and icon compositions must not mirror each other. Neither icon shows a character.
6. Gulls, cradles and fog stay faceless. The hero has no grapple device, web line, vine or hat brim.

The formal trademark search (musical-instrument and app class marks for "Cable Harp") remains a legal-screen item.
