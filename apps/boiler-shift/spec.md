# Spec: Boiler Shift (`boiler-shift`)

Author: product-spec · Builder: game-builder (Flutter + Flame) · Date: 2026-12-06 · Tier: game
Concept: `concept.md` · Characters: `research/characters.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[C1–C7]**, all binding) · Founder rule: names, characters, art, music and levels fully original.

## Goal
A single-screen 90s-style pixel arcade game for adults: as night engineer **Ebba Fenwick** **[C1]**, run catwalks and ladders to bleed rising gauges before they burst, while the steam you release reshapes the route.

## Screens
Landscape lock. Play field 320 × 176 logical px (40 × 22 tiles of 8 px), integer-scaled, letterboxed in soot. Touch controls sit in the side gutters: left = ◀ ▶ and ▲ ▼ (ladders); right = Jump and Crank. All controls ≥ 56 dp and never drawn over the play field.
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Title | Start | Logo, "Clock in" (goes straight to the next shift), Shifts, Overtime (after shift 10), Settings | none in first session; banner afterwards |
| 2 | Shift select | Pick a room | 30 shifts with ★ and best score, lock state, opt-in "Shift preview" | banner |
| 3 | Shift (gameplay) | Play | Room, 3–7 gauges, whistle timer bar, pause | **none** |
| 4 | Results card | Grade | Bleeds, peak pressure, ★, best, Next / Retry / Menu. Input ignored for the first 600 ms. | banner (buttons ≥ 32 dp from it); interstitial allowed on leaving |
| 5 | Settings | Studio tiles | Music, SFX, CRT scanlines (on, 15 %), haptics, reset progress, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Read the gauges → plan a route → run, climb and jump to a valve → **crank** (hold Crank 0.6 s while at the valve) → the gauge drops to 0 % and its steam jet fires for 2 s → re-route → survive to the whistle → stars.
**Rules.**
- Gauges rise at per-room rates. Any gauge at 100 % bursts and the shift fails. Whistles climb a semitone per 10 % and blend into the music.
- **Jets:** wall vents and valve heads fire *horizontally* along their catwalk and block it. Floor vents fire *upward*, and jumping into one gives a **steam hop** (+3 tiles). Touching a jet any other way causes a scald: 1-tile knockback and a 1.2 s stagger. There are no lives and no death by fall.
- **Other hazards:** soot clouds drift *horizontally* on fixed lanes. A fuse box sparks with a 0.5 s telegraph, at no more than 3 flashes/s. Conveyor belts are moving floor; coal is belt texture and nothing leaves a belt.
- **Exclusions [C2, C3].**
  - **Tool:** the wrench is seated on the valve nut and turns the valve wheel. It never swings, strikes or leaves the valve. There is no hammer, no striking animation and no tap-to-fix on windows or panels.
  - **Hazards:** nothing falls, drops, rolls or is thrown onto the player. No oil drips, nothing spawns from tubes, no POW-style block. Every hazard is faceless.
  - **Rest of the game:** no enemies, no sloped catwalks, no warp tubes, no rescue plot.

## Content set
Type: hand-authored rooms · Count: **30 shifts + 1 endless Overtime room** · Stored at: `assets/levels/shift_01.json … shift_30.json`, `overtime.json` · Source: original (studio-authored, own 8 × 8 tile set).
The 50-level quota applies to puzzle games; this is an Arcade action game with grading and endless replay. 30 is the precheck-approved count. Orchestrator logs this call.
**Room rules [C4]:**
- Catwalks are flat and asymmetric. Left-right mirror tile match must be < 60 %.
- At least 3 gauges, none within 1 tile of the vertical centre line.
- No top-centre goal. No four-tier symmetric floors with exits in both bottom corners.
- Any two rooms (mirror included) match < 80 %.

## Games only
- **Difficulty curve.**

  | Shifts | Gauges | Length | What's new |
  |---|---|---|---|
  | 1–3 | 3 | 90 s | Slow rates, one ladder, on-screen hints. Shift 1 = first 60 s below. |
  | 4–10 | 3–4 | 100–120 s | Steam hop (4), conveyor (6), drop-chutes (8). Overtime unlocks after 10. |
  | 11–20 | 4–6 | 120–140 s | Soot lanes, fuse box, mixed rates, jets that cut the shortest route. |
  | 21–30 | 5–7 | 140–150 s | Everything combined. Two fast gauges far apart. |

- **Reward economy.** Stars per shift: ★ = reach the whistle (unlocks the next shift), ★★ = peak ≤ 85 %, ★★★ = peak ≤ 70 %. Score = bleeds × 100 + (100 − peak) × 10. Overtime adds a gauge every 30 s up to 7, and its score is seconds survived + bleeds × 10. Local bests only. There is no currency, no IAP and no gacha.
  Rewarded ads are opt-in and never stored:
  - **Spare Gauge:** after a burst, continue once per attempt with that gauge at 50 %.
  - **Shift preview:** before playing, see the gauge order and rates for that shift.
- **First 60 seconds.**
  1. Launch, then consent if UMP requires it, then Title with no ad.
  2. "Clock in" starts shift 1, a 3-gauge room with Ebba on the lower catwalk.
  3. 0–10 s: the left gauge glows; the hint is "Walk ▶ to the valve".
  4. 10–20 s: "Hold Crank" bleeds it. The jet fires along the catwalk and the hint is "Steam blocks the way for 2 s".
  5. 20–40 s: "▲ climb" to gauge 2.
  6. 40–60 s: gauge 3 behind a gap, with "Jump into the floor vent". Shift 1 is tuned so a new player cannot burst a gauge before 60 s.
  7. Whistle at 90 s, then the Results card.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Title (after first session), Shift select, Results card via `ContentBanner`. Never during play or over the play field. | – |
| Interstitial | On leaving the Results card after every 2nd completed shift (`InterstitialPacer` + `SessionTracker`) | ≥ 180 s, never in the first session, never mid-shift |
| Rewarded | Spare Gauge prompt, Shift preview button | user-initiated; `unavailable` → "No ad right now", no penalty |
All ads go through `studio_core`, using Google test IDs only.

## Data
Collected by our code: **none**. No permissions added. Stored locally (shared_preferences): stars, bests, unlocks, settings. Audience 16+; no mascots or cute animals. English only in v1.

## Visual and audio direction (for asset-art)
- **Palette:** 16 colours led by soot #16161D and copper #C26A2E, steam white #E8E4DA, gauge teal #3FA7A0 (gauge faces only) **[C6]**.
- **Ebba [C7]:** 16 × 24 sprite, about 24 frames (idle, run, climb, jump, crank, stagger, hop). Long slate-grey coat, grey bob, round spectacles, orange gauntlets, copper wrench over the shoulder, tea flask. She has no hat, and her art has no red-with-blue pairing.
  - **Crank frames:** the wrench stays on the nut; only the valve wheel visibly turns.
- **Icon [C6]:** a copper-bezelled cracked gauge on soot with the needle in the red and the wrench lying across it. No face, no teal-led field, and no "Fenwick" **[C1]**.
- **Font and look:** an original 5 × 7 pixel font made by asset-art, and an original tile set.
- **Audio:** an original 4-channel procedural chiptune (square, pulse, triangle, noise) generated by our own code. No samples.
- **Store copy [C5]:**
  - Never use "plumber", "pipe(s)", "Mario", "Kong", "barrel", "girder", any classic game name or "like [game]". Say "valves", "gauges" and "catwalks".
  - Do not use the batch siblings' shared "90s retro" template.
  - In-game strings follow the same bans.

## Acceptance criteria
1. **Name [C1].** The hero is "Ebba Fenwick" in UI and credits. No "Ida" appears anywhere, and "Fenwick" is not in the title or icon. The web name check in characters.md is complete before listing.
2. **No swing [C2].** No animation frame shows the wrench off the valve nut mid-action, and there is no hammer asset. Crank only works at a valve.
3. **No falling hazards [C3].** Every hazard velocity in room data and code is horizontal or upward. A test asserts that no entity other than the player has downward velocity.
4. **Rooms [C4].** A content test checks all 31 files against the room rules: size, flat catwalks, ≥ 3 off-axis gauges, mirror < 60 %, pairwise < 80 %, and every valve reachable from spawn when jets are off.
5. **Rules.** Unit tests cover gauge burst at 100 %, crank 0.6 s, 2 s jets, the steam hop of +3 tiles, scald knockback and the star thresholds.
6. **First 60 s.** A scripted integration test runs from cold start through shift 1 with no burst before 60 s, and no ad appears anywhere in the first session.
7. **Ads.** No ad renders during gameplay or over the play field. Interstitials appear only on leaving Results, every 2nd shift, ≥ 180 s apart. A sweep test confirms banners keep ≥ 32 dp clearance. Rewarded never grants currency.
8. **Copy [C5].** A string scan of the app and of `store/` finds none of the banned words.
9. **Art [C6, C7].** ASSETS.md records the palette, original sources and the icon composition. Hazards have no faces.
10. **Performance.** 60 fps on the low-end profile with 7 gauges and all jets active. There are no per-frame allocations, and a boot-and-tick Flame test exists.
11. **Safety.** No full-screen flash. Sparks flash at no more than 3 per second.
12. The app passes `checklists/qa-release.md`.

## Open items
- **platform-core:** how is audio played? There are two options: `flame_audio` (MIT, audioplayers-based) with WAVs pre-rendered by our generator script, or a shared platform-core synth module that renders PCM at runtime. The whistle pitch steps (10 per gauge) work with either. Decide before the build starts on audio; do not fork per app.
- **uniqueness-auditor / legal-screen:** run the live web check on "Ebba" (see characters.md) and the formal character and trademark search.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
