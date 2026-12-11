---
gate: uniqueness
app: flyaway-ticket
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-11
attempt: 1
---

# Uniqueness gate (final, pre-ship): Flyaway Ticket (slug flyaway-ticket)

## Verdict
**PASS, 86/100** (80 needed). Every hard check passes and the precheck conditions hold (band renamed to Quillfen, post vault replaces the lamp-post swing, ticket not gold). The wind-field loop is distinct from the store and from every app of ours.

Scope: app at 5dab198 (`app/lib`, assets, 30 chases), store package at 405544b/ab8dc0e (`listing.md`, icon, feature graphic, 8 screenshots), `concept.md`, `ASSETS.md`, `research/characters.md`, `research/competitors.csv`, precheck conditions. Viewed: icon, feature graphic, screenshots 02 and 04, and the portfolio icons.

## Hard checks
| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | 0.058 (Boiler Shift, Cable Harp) PASS |
| Text similarity vs store competitors | < 0.60 | 0.232 (Like a Hat in the Wind) PASS |
| Icon pHash vs our icons (imagehash, 14 apps) | >= 12 | nearest 24 (pinhole-bench), hook-across 28, shaping-steps 28, boiler-shift 30, host-folio >= 26 PASS. Boiler Shift and Host Folio included. |
| Name not confusingly similar to a Play app | none | Web search `"Flyaway Ticket" OR "Fly Away Ticket" game Google Play app` (2026-12-11): no same-name app; nearest is "Fly Away - Seat Jam 3D" (puzzle, different name and genre). Listing title "Flyaway Ticket: Pixel Chase". PASS |
| No third-party IP | none | no Low Tides, lamp-post swing, rain, umbrella or gold ticket in listing or app (grepped) PASS |
| Registered in concepts.csv | yes | approved, icon_hash `94946a6acb9d3536` already set (no change needed) PASS |

Feature graphic pHash nearest float-rule 26, host-folio 26, story-chair 26 (all >= 26). Screenshot pHash nearest 6 (boiler-shift): the low values are flat dark letterboxed play fields with an on-screen pause or D-pad, which is shared studio chrome. Content, palette, HUD and flow differ (viewed), so this is not a reskin.

## Scorecard
| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 22 | Opponent is a visible wind field; you read tells and get under a dipping ticket. No rubber-banding, no pursuer, no combat. Runners are about escape; Like a Hat in the Wind and Gust Buster give you control of the object. |
| Content set | 20 | 17 | 30 chases over 5 fictional districts, wind-tell sets, own music and SFX. Nothing shared. Chases come from one generator, so not full marks. |
| Visual identity | 15 | 13 | Violet/pink/teal with a tilted-ticket icon is distinct. Violet near Host Folio navy: see ruling. |
| Screen flow / UX | 15 | 12 | District map, chase, caught/escape panel, Daily Gust. Shares the studio pause plus D-pad chrome with Boiler Shift. |
| Name & store copy | 10 | 9 | Distinct name and story hook (your ticket blew away). Not templated from siblings. |
| Audio / feel | 5 | 5 | Original 'Dusk Errand' tune and SFX, no reuse. |
| Audience / positioning | 10 | 8 | Retro arcade fans and casual chasers; clear hook, though the 90s retro line is shared with Boiler Shift. |
| **Total** | **100** | **86** | |

## Rulings
**Palette (violet near Host Folio navy).** Dusk violet #2B2140 is dE 6.8 from Host Folio navy #1B2340. Accepted. Both are dark generic grounds, but ours is violet and the lead identity is ticket pink #F25C8A plus a tilted ticket with teal-tipped motion lines; Host Folio is a linen plate, fork and knife with gold. Icon pHash is >= 24 from every other icon. Pink dE 18.1 from Round Repeat's coral and teal dE 13.0 from Boiler Shift's gauge teal sit on different icons and compositions (teal is secondary here). Lamp cream vs Ghar Register cream (dE 4.8) is a generic light and does not identify either app.

**Character originality (research/characters.md).** Tove Rundle: colour-block windbreaker, rolled cargos, pencil in hair, tote that animates with the wind. No cap, hoodie, headphones, skates or red accents, so not Jake, the Jet Set Radio lead, Faith, Vector or Sonic. No animals or traps, so not Road Runner. Chasing an object with no thief or combat, so not Street Chaser. "Tove Rundle" returned no game character (precheck search). Pedestrians and pigeons are faceless. The post vault is two-handed at bollards, lamp posts are scenery only, and there is no rain, umbrella or dance pose, so the Singin' in the Rain overlap is cleared.

**Band name "Quillfen".** I ran my own search on 2026-12-11: `"Quillfen" band OR music OR artist` returned only other "Quill" acts (The Quill, Quill, and similar). Nothing named Quillfen. The asset-art searches of 2026-12-07 (a NY company filing and a jacket product name, both non-music) agree. **Result: Quillfen is clear and stays. The Marrowlark fallback is not needed.** The name lives only in `BAND_NAME`, is not in the listing, and a formal trademark search remains a legal-screen item.

**Ticket.** Pink and cream, never gold, no face, no chocolate-factory or train wording (art asserts no mustard on the ticket).

## Evidence
- `python3 scripts/similarity_check.py apps/flyaway-ticket/concept.md --registry studio/registry/concepts.csv --competitors apps/flyaway-ticket/research/competitors.csv`: PASS (2026-12-11).
- `python3 scripts/similarity_check.py --icons apps/flyaway-ticket/store/icon-512.png`: PASS.
- Play name search: no same-name app.

## Notes
Sign-off holds only for the reviewed content. A change to the name, band name, icon or core loop reopens this gate.
