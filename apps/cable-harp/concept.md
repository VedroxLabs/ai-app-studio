# Concept brief: Cable Harp

- **Slug:** `cable-harp`  ·  **Kind:** game  ·  **Tier:** game
- **Category (Play):** Music  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05

## One-line pitch
A one-touch pixel swing game for adults. You are a night-shift bridge rigger swinging hanger cable to hanger cable across a vast suspension bridge, and every cable you catch plucks a note, so a clean run plays its own chiptune melody that you can replay and keep.

## The gap
- **Swing games have no musical payoff and are flooded with ads.** Stickman Hook (100M+, 4.1) reviews complain about "an ad roughly every 10-second level", 15 s ads with three close buttons, full-length ads after each match, and few levels. Pixel Rope (iOS only, 38 ratings) is the only retro-pixel swing game found and has had no update since 2018. There is no pixel swing game of note on Play.
- **Music games make you follow someone else's song.** Magic Tiles 3 (500M+, 4.5) reviews complain about ads before songs and on revive, offline play locked to premium, taps not registering, and covers instead of originals. Geometry Dash Lite (500M+, 4.4) syncs jumps to fixed tracks, and reviews mention missed taps and ads restarting levels.
- **Nobody lets you *make* the tune by playing well.** Players of both genres ask for more replay value and fewer ads. A run that leaves you with a unique melody is a reason to come back that costs no content.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Stickman Hook (com.mindy.grap1) | 100M+ | 4.1 | Ad every level; few levels; no audio payoff |
| Magic Tiles 3 (com.youmusic.magictiles) | 500M+ | 4.5 | Follow-the-song only; offline paywalled; licensed covers |
| Geometry Dash Lite (com.robtopx.geometryjumplite) | 500M+ | 4.4 | Fixed soundtrack; very hard; ad crashes |
| Pixel Rope (iOS id1008382178) | iOS only, 38 ratings | 4.7 | Not on Android; abandoned 2018; score only |
| Hunchback (1983 arcade; Ocean home ports) | classic, not on Play | n/a | Not a competitor on Play, but the closest *design* ancestor (rope swing plus bell ringing). Listed so we can stay clear of it, see below |

## Differentiator (why this is not a reskin)
The core loop is **hold to grab → swing → release on the beat you want → catch the next cable → it plucks a note.**
1. **Cable length is pitch.** Each hanger cable's length maps to a note in a scale chosen per span (pentatonic, Dorian or Mixolydian), so a catch can never sound "wrong". Short cables near the tower top are high notes and long mid-span cables are low notes. Your route choice therefore chooses your melody.
2. **Timing is rhythm without a track.** A soft procedural bass and drum loop plays at the span's tempo. Catching on a beat adds a "clean" chord tone and builds a combo. Catching off-beat still works, but it adds no harmony. This rewards musical timing without failing you for it, unlike follow-the-tiles games.
3. **Wind sway as the obstacle.** Cables sway with gusts, maintenance cradles slide along the deck below, and fog banks hide the far cables. There are no enemies.
4. **Keepsake melodies.** At the end of each span your run is shown as a 16-bar pixel score. You can replay it, keep up to 20 favourites locally, and share a short WAV through the Android share sheet (no account, no server, no storage permission).
5. **Clear of the 1983 rope-and-bell game.** There are no bells, no castle ramparts, no knights, no hunched protagonist, no rescue and no "ring the bell to finish" goal. The swing is continuous cable-to-cable traversal over a modern bridge, not a single rope over a pit. It is also clear of the circus trapeze stages in 80s circus arcade games: no trapeze bars, no clown and no big top.

## Character originality (full research note: research/characters.md)
| Character | Description | Closest existing found | What we changed to differ |
|---|---|---|---|
| **Halvard Nye**, bridge rigger (only playable character) | Man in his 30s. Compact, stocky silhouette (deliberately unlike lanky swing heroes), bottle-green cable-knit jumper, lime-green climbing harness with two clinking carabiners, charcoal rolled beanie, short dark beard, fingerless leather gloves. Personality: quiet and methodical; he whistles the last melody you made on the menu screen. Signature moves: the **pluck-catch** (one-hand catch that bends the cable and sounds the note) and the **tuck release** (knees-to-chest flip at release). | Quasimodo in Hunchback (1983): green outfit, hunched, swings on a rope and rings bells (Wikipedia "Hunchback (video game)"). Belle in Curse Crackers: For Whom the Belle Toils (ex-acrobat with a bell companion, TV Tropes). Circus Charlie (clown, trapeze stage 6, Wikipedia). Pitfall Harry (vine swing, explorer hat). Spider-Man (web swing). Bionic Commando (grapple arm). Stickman Hook (stick figure). | Upright posture and no hunch. No bells, bell companion or castle. Not a clown and not an acrobat: a working rigger. No vine, hat brim, web or grapple arm. He holds the cable with his hands. A full-colour stocky human, not a stick figure. Green in the jumper is a darker bottle green and is paired with lime and charcoal, not the 1983 sprite's bright green tunic. The harness reads as safety gear, not costume. |
| Maintenance cradles, gulls, fog (not characters) | Environmental hazards | Generic | No faces, no named animals. |

"Halvard Nye" was web-searched and no game or fictional character was found. A formal trademark and character search is still a legal-screen item.

## Monetization fit
Session length: 1–3 min per span, 6–10 min per sitting. Sessions/day: 2–3. Natural ad breaks: an interstitial after every second span's melody card (never in the first session, minimum 3 min apart). Banner on the bridge map and melody library only. Rewarded hook: "Safety Line" (one free re-catch after a fall in a span) and "unlock a scale" early (scales also unlock by play).

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 4/5 | 3/5 | 3/5 | 4/5 | 5/5 | **19/25** (≥ 17 to proceed) |

- **Demand 4:** swing (100M+) and tap-music (500M+) are both large. The hybrid is untested, so this is not a 5.
- **Build cost 3:** pendulum physics and catch detection are simple, but real-time pitched synthesis (a scale-quantised square/triangle voice with low latency on low-end phones), the score card and WAV export are new work. platform-core may need a small synth module, and latency is the main build risk.
- **Originality 5:** no game was found in which catching swing cables composes the soundtrack.

## Rejection-rule check
- [x] Not aimed at under-13s (16+ declared; adult worker protagonist, night bridge setting, music-making positioning, no mascots)  - [x] No sensitive permissions (share sheet only; no storage, no microphone)  - [x] No third-party IP (original scales are music theory; all melodies are generated; no real bridge named or depicted, and the bridge is fictional)
- [x] No paid API/backend (offline)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Uniqueness:** the real "Human Harp" art project (Di Mainstone, Clifton Suspension Bridge, 2013) played bridge cables as an instrument. It is not a game, but the listing must not say "Human Harp" or depict the Clifton bridge.
- **Legal:** check "Cable Harp" against harp and instrument app names (harpSampler, Harp Real) and musical-instrument class marks.
- **Palette:** night navy #101A2E, cable silver #C9D1D9, harness lime #A8D13B, deck lamp warm white #F3E6C4. Icon idea: three hanger cables drawn as a musical staff, with one cable plucked into a wave. No character on the icon.
