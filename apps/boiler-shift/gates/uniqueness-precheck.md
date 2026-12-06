---
gate: uniqueness-precheck
app: boiler-shift
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Boiler Shift

## Verdict
**PASS with binding conditions, including a required character rename.** Text similarity is low against our portfolio (max 0.074, Cable Harp) and the store (max 0.174, the 1984 Novotrade boiler game). The core loop is real: several rising gauges on one screen, plus platform traversal, where each bleed fires a steam jet that blocks or opens the route. Cooking Fever has no traversal. Dan the Man and Leap Day have no multi-target upkeep. The boiler-upkeep ancestors (Novotrade 1984, Under Pressure LD51) have no body to move and no routing. This is not a reskin.

**Character ruling.** The design of Ida Fenwick (long grey coat, grey bob, round spectacles, orange gauntlets, copper wrench, older woman) is clearly distinct from Mario, the TF2 Engineer, Rosie the Riveter and Bob the Builder. **The first name is not acceptable.** "Ida" is the protagonist of *Monument Valley* (ustwo, "the princess Ida"), one of the best-known mobile game characters on the same store. Under the Founder's rule ("names fully original") and "any doubt → don't ship", the character must be renamed.

## Checklist results
- [x] vs own portfolio < 0.30. Highest: cable-harp 0.074, ghar-register 0.047, round-repeat 0.041, flyaway-ticket 0.035, meterless 0.033.
- [x] vs store competitors < 0.40. Highest: Novotrade 1984 0.174, Animal Bar Stockroom Scramble 0.131, Under Pressure 0.121, Cooking Fever 0.113, Leap Day 0.104.
- [x] Name similarity < 0.85. Highest is 0.36 vs Cable Harp. "Boiler Room" is 0.61, but it is a room in Blue Prince, not an app title. A web search for "Boiler Shift" game found no title with that name.
- [x] Manual review vs store and classics: there is a real differentiator (pressure-as-enemy routing). The single-screen ladder-and-catwalk layout has well-known ancestors: the 1981 barrel-and-girder game, the 1983 plumber single-screen game, and the fix-it handyman cabinet from a 2012 film. The exclusions in concept.md already cover most of these. Further exclusions are in the conditions below.
- [x] Manual review vs batch siblings: the mechanics differ. Shared retro, pixel and chiptune vocabulary only.
- [ ] Character name: **condition 1** (Monument Valley's "Ida").

## Evidence
- `python3 scripts/similarity_check.py apps/boiler-shift/concept.md --registry studio/registry/concepts.csv --competitors apps/boiler-shift/research/competitors.csv` gave Verdict PASS, exit 0 (2026-12-05).
- Web search for `"Ida Fenwick" character` (2026-12-05): only unrelated stage and literary characters named Ida. No game character.
- Wikipedia, Monument Valley (game): "The player leads the princess Ida through mazes of optical illusions…"
- Web search for `"Boiler Shift" game` (2026-12-05): only jam posts, the Novotrade review, Under Pressure and the Blue Prince "Boiler Room". No same-name title.
- Palette (CIE76 ΔE vs the registry): soot #16161D is ΔE 5.3 from Meterless ink #151515, and steam white is ΔE 3.8 from Meterless warm grey. Both are generic neutrals. The signature accent copper #C26A2E is at least ΔE 28.6 from every other app's colour. Gauge teal #3FA7A0 is ΔE 13.0 from sibling Flyaway Ticket's sky teal. See condition 6.

## Notes
**Binding conditions for spec, art and listing (the final gate will BLOCK if any is unmet):**
1. **Rename the character's first name. Required.** It must not be "Ida", and must not be any well-known game or mascot name (check: Monument Valley, TF2, Overwatch, Fallout and Bioshock casts). product-spec picks the name and web-searches it with "game" and "character". It must leave a note in characters.md. Keeping "Fenwick" as a surname is acceptable. Do not use "Fenwick" in the title or icon, because it is a UK retailer's brand.
2. **No hammer, and the tool is never swung at anything.** The wrench is used only on valves. No striking motion, no fix-by-tapping of windows or panels (to stay clear of the film handyman cabinet game). There is no Gordon Freeman-style read: no orange full suit, no crowbar shape, no rectangular glasses with goatee.
3. **No falling-object hazards on one-screen layouts**: no rolling or thrown objects, no oil-drip catching (to stay clear of the 1982 LCD handheld oil-catching game), no enemies coming out of pipes, and no "POW"-style block. Steam jets come from wall vents or valve heads, never from green or warp-style tube mouths.
4. **Room layouts are original.** No room may reproduce the 1981 or 1983 arcade screen arrangements (stacked sloped girders, a top-centre goal, four-tier symmetric floors with exits at both bottom corners). Asset-art and level design keep catwalks asymmetric, and every room has at least 3 gauges placed off-axis.
5. **Store copy and listing:** never use "plumber", "pipe" or "pipes", "Mario", "Kong", "barrel", "girder", or any classic game name. Do not say "like [game]". Say "valves", "gauges" and "catwalks".
6. **Sibling separation:** the icon and feature graphic lead with copper and soot. Teal is only a gauge-face detail, so the icon does not read like Flyaway Ticket's teal sky. Do not reuse one shared "90s retro" store-copy template across the three batch siblings.
7. The character art follows the characters.md rules (no hat, no red/blue pairing, faceless hazards). The icon has no character face.

The formal trademark and character search remains a legal-screen item.
