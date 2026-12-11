# Concept brief: Meterless

- **Slug:** `meterless`  ·  **Kind:** game  ·  **Tier:** game
- **Category (Play):** Casual  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05

## One-line pitch
A casual exposure-judging game for adult photography hobbyists. Each run is a roll of film: you read a procedurally drawn scene's light by eye and dial aperture and shutter with no meter, and the roll "develops" into a contact sheet where film latitude decides how forgiving you were allowed to be.

## The gap
Plenty of people want to shoot "meterless" (by the Sunny 16 rule) with old cameras, but on Android you can only *calculate* it, not *practise* it.
- **Calculators, not practice.** ShutterTools (10+) and Exposure Calculator (500K+) give Sunny 16 / EV starting points but do no scoring, offer no feedback loop and have no reason to come back. Lightmeter (100K+) meters the scene *for* you, which is the opposite of training your judgement.
- **The only Android "camera game" trains something else.** Pro Camera Simulator Game (1K+) has 30 puzzle levels about focal length, focus distance and depth of field, not reading light.
- **Learning simulators are iOS-only or web.** CameraSim and Exposure Equivalence are Apple-only. The only Sunny-16 "trainer mode" found is a documented feature of a separate light-meter project (zonelightmeter docs). It is a meter add-on, not a game, and no Play listing was found. No mobile game makes exposure judgement the core loop.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Pro Camera Simulator Game (com.MainAppsTrust.ProCameraSimulator) | 1K+ | n/a | Focus/DoF framing levels; no light reading, fixed 30 levels |
| ShutterTools (app.shuttertools) | 10+ | n/a | Sunny-16 table only; no game; collects location |
| Exposure Calculator (com.quicosoft.exposurecalculator.app) | 500K+ | 4.5 | Tool, no practice or scoring |
| Lightmeter: Film & Logbook (com.vodemn.lightmeter) | 100K+ | 4.0 | Does the judging for you |
| CameraSim (iOS, id490143473) | iOS only | n/a | Not on Android; sandbox, no scoring or progression |

## Differentiator
The core loop is **read the light → set the camera → see the roll develop**. That loop does not exist on Android.
1. **Procedural scenes.** Each scene is built from parameters: sky (clear, hazy, overcast, heavy), sun position (front, side, back), surface (snow/sand, grass, street), shade, golden hour, dusk, lit window and night street. It is drawn with simple vector layers, so there are no photo assets and no licensing. Each scene has a true EV taken from the public EV/Sunny-16 table plus a hidden modifier.
2. **Latitude as the difficulty system.** The player loads a fictional film per run. Slide 100 allows ±½ stop. Colour Neg 400 allows −1/+2 stops. B&W 400 allows −1/+1½ stops. The score is the stops of error weighed against that film's latitude, so the same guess can pass on negative film and fail on slide.
3. **Contact-sheet reveal.** At the end of a 12, 24 or 36 frame roll, every frame is re-rendered at the player's exposure, with blown highlights and blocked shadows drawn by a tone curve. Each frame carries a "+1⅓" or "−⅔" tag and the reason behind it ("backlit: open up 1 stop").
4. **Camera constraints as modifiers.** Some runs use a fixed-shutter camera, an old shutter whose top speed is 1/250, or a fast-glass-only run. These come from a seeded daily roll that everyone plays the same, which works offline because it is seeded by date.
5. **Teaches the real rule set.** Equivalent-exposure dial pairs and the open-up/stop-down rules for backlight, snow and shade are explained on the contact sheet after play, never as a lecture before it.

No third-party IP: there are no real film or camera brands, and all stocks and cameras are fictional or generic.

## Monetization fit
Session length: 4–8 min per 12-frame roll and 10–15 min per 36-frame roll. Sessions/day: 1–3 (the daily roll plus free play). Natural ad breaks: interstitial after the contact sheet of each roll (never in a first session). Banner on menus. Rewarded hook: "spot meter" hint, which shows one zone reading for the current frame, at most 2 per roll. A rewarded "re-shoot one frame" option on the contact sheet.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 3/5 | 5/5 | 4/5 | **19/25** (≥ 17 to proceed) |

- **Demand:** "Sunny 16" and "learn exposure" are evergreen beginner topics. The 500K+ and 100K+ exposure tools show the size of the audience. Film revival content is steady.
- **Build cost 3 (mid for a game):** the procedural vector scene renderer and the tone curve are the main work. The rest is dials, a scorer and a seeded generator on the game starter.

## Rejection-rule check
- [x] Not aimed at under-13s (photography-hobbyist audience, declared 16+; muted realistic style, no characters or mascots, f-stop/EV vocabulary)  - [x] No sensitive permissions (none; daily roll seeded by local date)  - [x] No third-party IP (fictional film/camera names; no brand silhouettes)
- [x] No paid API/backend (offline; no leaderboards in v1)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Compliance:** the rewarded ads give hints and re-shoots only. There is no currency and no gacha. The listing avoids "for kids" and "learning for students" framing.
- **Uniqueness:** shares the public EV table with `pinhole-bench`, but this is a game with scoring and a contact sheet, not a calculator. Keep store copy free of "calculator" and "meter" tool language.
- **Palette:** warm grey #ECEAE6 background, ink #151515 primary, signal red #D7263D accent. Icon idea: an aperture dial with a small sun glyph in place of the f/16 mark. Do not use an "f/16" text-only icon.
