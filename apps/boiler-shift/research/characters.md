# Character research: Boiler Shift

Author: market-analyst · Date: 2026-12-05 · Status: pre-design research (before any sprite work)

## Method
- Web searches for the name, the role (boiler or steam engineer in games) and the look (worker with a wrench and goggles).
- Checked the iconic "worker hero" characters that a player or reviewer would compare against.
- No formal trademark database search has been done. USPTO, EUIPO and WIPO character-mark searches remain a **legal-screen item**.

## Character 1: Ida Fenwick (playable)
**Design (as proposed):** a woman in her 50s, tall and upright. Knee-length slate-grey dust coat, short grey bob, small round spectacles, safety-orange gauntlet gloves, heavy boots, oversized copper wrench over her shoulder, tea flask on her belt. Personality: unflappable, dry. Moves: wrench spin (bleed valve) and steam hop (ride a vent jet). She never attacks anything.

| Closest existing | Why it is close | Source | Change made |
|---|---|---|---|
| Mario (Nintendo) | Pipes and a working-class hero on platforms | General knowledge; Wikipedia "Mario" (en.wikipedia.org/wiki/Mario) | No cap, no moustache, no overalls, no red or blue. Pipes are never warps. No jumping on enemies, no mushrooms, no coins. A woman in her 50s in a long coat. |
| TF2 Engineer (Valve) | Wrench, goggles, industrial worker | teamfortress.fandom.com/wiki/Engineer (yellow hard hat, welding goggles, overalls, one work glove, wrench) | No hard hat, no welding goggles (round spectacles instead), no overalls, orange gauntlets on both hands, no building of turrets. |
| Rosie the Riveter (WWII poster) | Female industrial worker icon | General knowledge (red polka-dot bandana, blue work shirt, flexed arm) | No bandana, no blue shirt, no flexed-arm pose in any art or the icon. |
| Bob the Builder (Mattel/HIT) | Worker with tools; also a kids' property, so avoid it for the Families policy as well | General knowledge (yellow hard hat, tool belt) | No hard hat, no tool belt, an older adult, muted palette. |
| Ape and barrel arcade game (1981) | Single-screen climbing on industrial structures | General knowledge | No sloped girders, no barrels, no ape, no rescue. Hazards are steam and soot. |
| Boiler-management games: 1984 Novotrade ZX Spectrum title; "Under Pressure" (LD51, itch.io) | Same premise (keep boilers under pressure) | blog.spectrumcomputing.co.uk/reviews/614; teanan.itch.io/under-pressure | Neither has a named character design. Ours adds platform traversal and steam that reshapes the route. The premise is generic, but the characters do not overlap. |

Name check: searching for "Ida Fenwick" together with game or character terms found no fictional or game character (2026-12-05). "Boiler Shift" found no game of that name. "Valve Shift" was rejected because "Valve" is a games company's trademark.

## Rename: Ida → Ebba Fenwick (product-spec, 2026-12-06)
Required by uniqueness-precheck condition 1 ("Ida" is the protagonist of *Monument Valley*). The design above is unchanged except where `spec.md` says otherwise. In particular, the "wrench spin" is replaced by a valve crank with no swing (precheck condition 2).

**Chosen first name: Ebba.** It is short, reads well in a pixel UI and is easy to say in English and Hindi. The surname Fenwick stays, as the precheck allows. Neither name appears in the title or on the icon, because Fenwick is a UK retailer's brand.

**Rejected candidates**
| Name | Reason |
|---|---|
| Ardith | Too close to Ardyn (Final Fantasy XV). |
| Merrin | Star Wars Jedi: Survivor character. |
| Elspeth | Magic: The Gathering planeswalker. |
| Nessa | Pokémon gym leader. |
| Edna | Edna & Harvey game, and Edna Mode in *The Incredibles*. |
| Dagny, Hedda, Gerda, Briony, Hester, Maude | Each is a novel, play or film protagonist. |
| Ingrith | *Maleficent: Mistress of Evil*. |
| Wenna | Kept as the fallback name. |

**Checks done (2026-12-06)**
- **Required casts (product-spec's own knowledge).** "Ebba" is not in any of them:
  - Monument Valley: Ida, Ro, Totem.
  - TF2: the nine classes, Miss Pauling, Saxton Hale, the Administrator.
  - Overwatch: the full hero roster, real names included.
  - Fallout 3/4/NV/76: companions and major NPCs.
  - BioShock 1/2/Infinite: Elizabeth, Eleanor, Tenenbaum, Lutece and others.
- **Wider check, same method.** Product-spec knows no game protagonist, mascot or well-known fiction protagonist named Ebba. The known people with the name are real, such as a Swedish politician and a medieval saint.
- **Repo check.** `grep -ri "ebba"` over the repository found no other studio app or concept using the name.
- **Not done: the live web search.** The search for `"Ebba Fenwick" game`, `"Ebba" game character` and `"Ebba" video game protagonist` was **not run**, because this product-spec session had no web-search tool. This is an open item. uniqueness-auditor (final gate) or legal-screen must run those searches and record the result here before the store listing is written. Under "any doubt → don't ship", a hit on a known game or fiction protagonist switches the name to the fallback, Wenna, which needs the same check. The sprite is unaffected, because the name appears only in UI text and the store copy.

## Rules for asset-art
1. Silhouette test: at 16×24 px her coat hem and the wrench over her shoulder must read. She must not read as a short, round, capped figure.
2. Banned palette pairings on the character: red with blue, yellow hard hat, red polka dots.
3. No face or eyes on any hazard.

## Orchestrator name check: "Ebba" (2026-12-06)
Web search for "Ebba Fenwick" and "Ebba" as a game protagonist: no character named Ebba Fenwick. "Ebba" exists only as a minor non-player character in an Assassin's Creed wiki entry, not a protagonist or mascot, with no shared look or role (boiler engineer). Kept; the uniqueness and legal gates re-check at listing. Fallback name: Wenna.
