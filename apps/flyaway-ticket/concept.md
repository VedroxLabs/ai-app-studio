# Concept brief: Flyaway Ticket

- **Slug:** `flyaway-ticket`  ·  **Kind:** game  ·  **Tier:** game
- **Category (Play):** Arcade  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05

## One-line pitch
A pixel chase game set in a 1990s city at dusk. Your only concert ticket has blown out of your hand, and you chase it on foot through streets, markets and riverside docks, reading the wind from laundry lines, smoke and shop awnings to be under it when it dips, before it reaches the river.

## The gap
- **Chase runners are about escaping, or about beating someone up.** Subway Surfers (1B+, 4.6) and Vector (100M+, 4.6) are "escape the pursuer" games. Vector reviews complain about unskippable 20–30 s ads after every level, event modes locked behind ads or paywalls, and no personal best times. Street Chaser (iOS, 4.5) is the closest "you are the chaser" game. Its reviews say the thief's health "recovers quickly" when nearly caught (rubber-banding), that small contacts slow the player while the robber barges through, and that the streets look repetitive.
- **Obstacle runners are memorise-and-dodge.** Jetpack Joyride (100M+, 4.4) reviews complain about an ad after each run and about lost progress. None of these games asks you to *predict a moving target*.
- **Wind-and-paper games put you in control of the object.** Like a Hat in the Wind (itch, game jam) and Chase the Wind (itch, PC) let you steer the hat or paper plane. Gust Buster (1983) is balloon flight on wind currents. Nobody makes you read wind you *cannot control* to catch something on foot.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Subway Surfers (com.kiloo.subwaysurf) | 1B+ | 4.6 | 3D lane-dodging escape; ad-heavy menus; "lacks replayability" |
| Vector (com.nekki.vector) | 100M+ | 4.6 | Escape parkour; long forced ads; no best-time view |
| Jetpack Joyride (com.halfbrick.jetpackjoyride) | 100M+ | 4.4 | Dodge-only; ad after every run; progress loss complaints |
| Street Chaser (iOS id1190360439) | iOS, 763 ratings | 4.5 | Combat chase with rubber-banding thief; repetitive streets |
| Catch the Bus (iOS id1101675121) / Alex vs Bus (F-Droid, GPL) | small | 3.1 / n/a | Race a scheduled bus; fixed target, no prediction |

## Differentiator (why this is not a reskin)
The core loop is **read the wind → choose a height lane → be under the ticket at the dip → snatch.**
1. **The target obeys a visible wind field, not a script.** The ticket is driven by a simple 2D wind field (gusts, updrafts at chimneys, eddies behind buildings). Every gust is telegraphed 1–2 s early by environmental tells: laundry snapping, smoke bending, awnings flapping, leaves lifting. A skilled player predicts and does not memorise. There is no rubber-banding. The distance shown on the gap meter is the real distance. This answers the Street Chaser complaint directly.
2. **Three height lanes instead of three side lanes.** You move between street, awning/market-stall roofs and rooftops with jump, drop and lamp-post swing-ups. The ticket drifts between them. You can grab it only when it is within your reach band, and the grab is timed: a long-reach lunge that leaves you open for 0.5 s.
3. **Short authored districts with seeded wind.** A chase lasts 45–90 s across one district (Market Row, Tram Depot, Dockside, Old Arcade Street, Bridge). The layout is hand-made. The wind is seeded per attempt, with a fixed seeded "Daily Gust" that works offline.
4. **Near-misses are fair.** If the ticket reaches the river, the run ends. A "gust ghost" replay then shows the wind tells you missed, so the player learns the wind language.
5. **90s presentation:** a 16-colour dusk palette, a 4-channel procedural chiptune whose tempo rises as the gap closes, and pixel sprites made by us.

There is no combat, no thief and no pursuer. It is the only chase on this list where the "opponent" is weather.

## Character originality (full research note: research/characters.md)
| Character | Description | Closest existing found | What we changed to differ |
|---|---|---|---|
| **Tove Rundle**, record-shop clerk (only playable character) | Adult in their mid-20s. Lanky, long-limbed silhouette with an oversized colour-block windbreaker (teal, plum and mustard blocks) and loose cargo trousers rolled at the ankle. Messy mid-length hair tied back with a pencil through it, a canvas tote bag that flaps in the wind (a readable wind tell on the hero), and flat canvas shoes. Personality: deadpan, mutters at the wind. Signature moves: the **long-reach lunge** (full-body mid-air stretch with fingertips) and the **lamp-post swing-up** (one-arm swing around a post to climb a lane). | Subway Surfers Jake (hoodie, cap, graffiti, escaping a guard). Jet Set Radio protagonist (punk with headphones and inline skates, per the Wikipedia design history). Mirror's Edge Faith (parkour runner with red accents). Sonic (blue, red sneakers, speed). Road Runner (bird being chased). Vector (black-silhouette parkour runner). | No cap, hoodie, headphones, goggles, skates or red accents. The windbreaker blocks are teal, plum and mustard. Canvas flats, not sneakers. A human adult, not an animal. Lunge and post-swing replace slide, roll and wall-run. The motive is to catch a ticket, not escape or vandalise. |
| The ticket (object, not a character) | Small pink-and-cream paper admission ticket with a perforated stub. No face and no eyes. | Paper planes in Chase the Wind and RibbonChase (the player controls them) | It is never anthropomorphised and never player-controlled. The pink has no band or brand name on it. The "concert" is fictional ("The Low Tides, 9 pm"). |
| Passers-by (background) | Faceless 2-tone pedestrians, market sellers and pigeons as ambient obstacles | Generic crowd NPCs | No named NPCs and no recurring rivals, so there is nothing to confuse with a mascot. |

"Tove Rundle" was web-searched and no game or fictional character was found. The band name "The Low Tides" must be checked by legal-screen against real band names before use, and replaced if one exists.

## Monetization fit
Session length: 1–1.5 min per chase, 5–10 min per sitting. Sessions/day: 2–4 (Daily Gust plus retries). Natural ad breaks: an interstitial after every third chase result (never in the first session, minimum 3 min apart). Banner on the district map and results only. Rewarded hook: "Second Wind" (resume once from the last height lane after the ticket escapes) and a "wind tell slow-mo" replay of the last gust.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 5/5 | 2/5 | 4/5 | 5/5 | 4/5 | **20/25** (≥ 17 to proceed) |

- **Demand 5:** runners and chases are among the biggest casual categories on Play (1B+ and 100M+ titles).
- **Competition weakness 2:** the space is saturated and polished. We win only on the wind-reading loop and fairness, not on content volume.
- **Build cost 4:** a side-scroller on the Flame starter, a wind field (a grid of vectors plus noise), 5 tiled districts and about 30 player frames. The tells are particle and sprite toggles. It needs `flame_audio` (free).

## Rejection-rule check
- [x] Not aimed at under-13s (16+ declared; adult protagonist with a job and a concert night out, dry humour, no animal mascots, nostalgia framing)  - [x] No sensitive permissions (none; Daily Gust seeded by local date)  - [x] No third-party IP (fictional band, venue, city and tunes)
- [x] No paid API/backend (offline)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Uniqueness:** the listing must not use "runner", "surf", "dash" or "rush" as title words. The subtitle is descriptive ("Chase your ticket through a 90s city on the wind"). The name came after rejecting "Gust Chase" because of the 1983 title Gust Buster.
- **Palette:** dusk violet #2B2140, ticket pink #F25C8A, sky teal #5EC4C9, lamp cream #F4E9D0. Icon idea: a pink ticket mid-flip against a violet sky with three motion lines. No character on the icon.
