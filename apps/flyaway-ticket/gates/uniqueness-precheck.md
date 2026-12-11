---
gate: uniqueness-precheck
app: flyaway-ticket
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Flyaway Ticket

## Verdict
**PASS with binding conditions, including a required band-name replacement and a redesign of one move.** Text similarity is low against our portfolio (max 0.058) and the store (max 0.232, Like a Hat in the Wind). The loop is distinct:
- The opponent is an uncontrollable wind field that the player must read from telegraphed environmental tells.
- The runner set (Subway Surfers, Vector, Jetpack Joyride) is about escape and dodging.
- Street Chaser is a combat chase against a rubber-banding thief.
- The wind-and-paper games (Like a Hat in the Wind, Chase the Wind) and Gust Buster (1983) put the player in control of the object or the balloon.

I confirm the separation from all of these. The title is clear of Gust Buster (name ratio 0.24).

**Character ruling.** Tove Rundle (lanky adult, teal/plum/mustard windbreaker, pencil in hair, tote bag) is clearly distinct from Jake, the Jet Set Radio lead, Faith, the Vector runner, Sonic and Road Runner. No game character with this name was found. "Tove" is a common Scandinavian given name, so no change is needed. Two theme elements are too close and must change:
- **The placeholder band "The Low Tides".** Lowtide is an active Melbourne indie band (2010 to present, albums 2014 and 2018), and "Low Tide Trio" and "Low Tide String Band" also exist.
- **The "lamp-post swing-up"** as described (a one-arm swing around a street lamp post in weather) is the defining image of Gene Kelly's *Singin' in the Rain* dance. It is not a game, but the Founder's rule covers theme elements that are too close to existing ones.

## Checklist results
- [x] vs own portfolio < 0.30. Highest: boiler-shift 0.058, cable-harp 0.058, meterless 0.048, story-chair 0.030, hook-across 0.022.
- [x] vs store competitors < 0.40. Highest: Like a Hat in the Wind 0.232, Gust Buster 0.169, Street Chaser 0.105, Jetpack Joyride 0.039, Vector 0.037.
- [x] Name similarity < 0.85. The highest is 0.71, against "Flying Tickets". That is a 2014 arcade redemption cabinet, not a Play app and not the same genre. The final gate must re-run a Play name search. Highest against CSV competitors is 0.28.
- [x] Manual review vs store: there is a real differentiator (predict-a-target wind loop, height lanes, no rubber-banding).
- [x] Manual review vs batch siblings: different mechanics.
- [ ] Theme elements: **conditions 1 and 2**.

## Evidence
- `python3 scripts/similarity_check.py apps/flyaway-ticket/concept.md --registry studio/registry/concepts.csv --competitors apps/flyaway-ticket/research/competitors.csv` gave Verdict PASS, exit 0 (2026-12-05).
- Web search for `"The Low Tides" band` (2026-12-05), plus Wikipedia "Lowtide": an Australian band, active since 2010. Also found: Low Tide Trio, Low Tide String Band, Low Tide Drifters, The Tides.
- Web search for `"Flyaway Ticket" OR "Fly Away Ticket" game app` (2026-12-05): no same-name app. The nearest is "Flying Tickets" (nextquest.dev), an arcade redemption game.
- Web search for `"Tove Rundle"` (2026-12-05): no fictional or game character.
- Web search for wind-chase games (2026-12-05): Mighty Wind, Blown Away, Windblown, The Winds Path, Windy Walker. In all of them the player rides or controls the wind. None is a chase of an uncontrollable object on foot.
- Palette (ΔE): dusk violet #2B2140 is ΔE 6.8 from Host Folio navy #1B2340. Lamp cream is ΔE 4.8 from Ghar Register cream. Both are generic darks and lights. The signature ticket pink #F25C8A is ΔE 18.1 from Round Repeat's rose. Sky teal is ΔE 13.0 from Boiler Shift's gauge teal.

## Notes
**Binding conditions for spec, art and listing (the final gate will BLOCK if any is unmet):**
1. **Replace "The Low Tides" before any art or text is drawn.** The new fictional act must not contain "Tide" or "Tides". It must return no active band, artist or label on a web search of the exact name with "band" and with "music". Record the search in characters.md. Legal-screen re-checks it. Prefer a nonsense or compound name over a common phrase.
2. **Redesign the lamp-post move.** Rename it (for example "post vault" or "bollard hop") and make it a two-hand climb or vault onto the awning or roof lane, not a one-arm outward swing around the post. Never pair it with rain, an umbrella or a dance pose. Keep it out of the icon, the feature graphic and any screenshot as a hero pose.
3. **The ticket stays generic.** Pink and cream with a perforated stub. Never gold, never "golden ticket", no chocolate-factory or train-ticket wording or imagery, and no real venue, band, promoter or ticketing brand. The ticket has no face.
4. **Store copy:** do not use "runner", "surf", "dash", "rush" or "gust" as title words. Do not compare by name with Subway Surfers, Vector, Jetpack Joyride, Road Runner or Gust Buster. No "endless runner" keyword stuffing.
5. **Hero art** follows the characters.md rules: no cap, hoodie, headphones, skates, red accents, or blue with red. Pedestrians and pigeons stay faceless with no recurring rival. No coyote, bird mascot or predator-and-prey gag anywhere, including the fail screen.
6. **Districts are fictional.** No real city skyline or landmark. "Old Arcade Street" must not show real arcade cabinets, marquees or game logos.
7. **Sibling separation:** the icon leads with ticket pink on violet. Teal stays secondary. The store copy is not templated from the Boiler Shift or Cable Harp listings.

The formal trademark search remains a legal-screen item.
