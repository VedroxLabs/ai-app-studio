# Spec: Cable Harp (`cable-harp`)

Author: product-spec · Builder: game-builder (Flutter + Flame) · Date: 2026-12-06 · Tier: game
Concept: `concept.md` · Characters: `research/characters.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[C1–C6]**, all binding) · Founder rule: names, characters, art, music and levels fully original; nothing may resemble a real game.

## Goal
A one-touch pixel swing game for adults in which every hanger cable you catch plucks a note, so a clean run across a fictional suspension bridge composes a melody you can replay, keep and share. Hero: rigger **Halvard Nye**.

## Screens
Landscape lock. Play field 320 × 176 logical px, integer-scaled, letterboxed in night navy. One-touch: the whole play field is the touch area (hold = grab, release = let go); pause sits in the gutter. Nothing is drawn over the play field but the HUD staff strip at the top.
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Title | Start | Logo, "Play" (next span), Bridge map, Melodies, Long Span (after span 10), Settings. Halvard whistles your last melody (or a seeded generated phrase). | none in first session; banner afterwards |
| 2 | Bridge map | Pick a span | 30 spans in 3 sections (Pentatonic, Dorian, Mixolydian), ★, best combo, lock state | banner |
| 3 | Span (gameplay) | Play | Cables, deck, tower ahead, staff strip of notes caught, combo, falls left | **none** |
| 4 | Melody card | Payoff | 16-bar pixel score, replay, Keep (max 20), Share WAV, ★, Next / Retry / Menu. Input ignored for the first 600 ms. | none (interstitial allowed on leaving) |
| 5 | Melodies | Library | Up to 20 kept melodies: play, rename, delete, share | banner |
| 6 | Settings | Studio tiles | Music, SFX, **beat offset** (−100…+100 ms, tap-along calibration), haptics, reset progress, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Hold to grab → swing → release on the beat you want → catch the next cable → it plucks its note → reach the tower → keep the melody.
**Rules.**
- **Grab.** Holding grabs the nearest cable within reach (1.5 tiles of the hands). Halvard holds it with gloved hands; no grapple, line or web **[C6]**. Pendulum physics; release keeps momentum. A release within 0.2 s of the apex triggers the **tuck release** (+10 % speed, cosmetic flip).
- **Pitch.** Cable length maps to a scale degree of the span's mode: short cables near the towers are high, long mid-span cables are low. Every catch is in key, so no note is "wrong".
- **Rhythm.** A bass-and-drum loop plays at the span tempo. A catch within ±90 ms of a beat (after beat offset) is **clean**: it adds a chord tone and +1 combo. Off-beat catches still sound, with no harmony, and reset the combo. Nothing fails you for timing.
- **Obstacles.** Wind sway (gusts telegraphed 1 s early by fog wisps and a tower pennant), maintenance cradles sliding along the main cable, fog banks that hide far cables (their pitches still show as ticks on the staff strip). All faceless.
- **Falls.** Missing every cable drops Halvard to his safety lanyard; he is reeled to the last cable (2 s, combo reset, a rest in the melody). 2 falls allowed; the 3rd ends the span. No death animation.
- A span ends at the next tower or the anchorage, **never at a bell [C2]**. Span length 60–180 s.

## Content set
Type: hand-authored spans · Count: **30 spans (3 modes × 10) + 1 seeded endless Long Span** · Stored at: `assets/levels/span_01.json … span_30.json`, `long_span.json` (generator rules) · Source: original (studio-authored cable layouts; melodies are player-made from our scales).
The 50-level quota is for puzzle games. This is an Arcade/Music game with replay by composition, same call as Boiler Shift (30). Orchestrator logs it.
**Span rules [C3]:**
- Cable lengths and spacing vary within every span: spacing coefficient of variation ≥ 0.15, and no 3 consecutive cables with equal length (± 2 px) **and** equal spacing (± 2 px).
- No fixed-height bars in a row, no single rope over a pit between two walls, no circus props, nets or bounce.
- Hanger lengths follow the bridge's main-cable curve (short near towers, long mid-span) with authored gaps and fog.

## Games only
- **Difficulty curve.**

  | Spans | Mode / tempo | Cables | What's new |
  |---|---|---|---|
  | 1–3 | Pentatonic, 92 BPM | 8–12, close | No wind. Span 1 = first 60 s below. |
  | 4–10 | Pentatonic, 92 BPM | 12–18 | Wind sway (4), tuck release hint (5), first cradle (7). Long Span unlocks after 10. |
  | 11–20 | Dorian, 104 BPM | 16–22 | Fog banks, gaps that need a tuck release, two cradles |
  | 21–30 | Mixolydian, 116 BPM | 18–26 | Everything combined, gusts during long gaps |

- **Reward economy.** ★ = reach the tower (unlocks the next span); ★★ = ≤ 1 fall and ≥ 50 % clean catches; ★★★ = no falls and ≥ 75 % clean. Score = catches × 10 + clean × 15 + best combo × 20. Long Span: distance + score; it adds a gust every 30 s. Local bests only; no currency, IAP or gacha. Modes unlock by play.
  Rewarded ads are opt-in and never stored:
  - **Safety Line:** after the 3rd fall, continue once per attempt from the last cable.
  - **Mode preview:** play span 1 of the next locked mode once.
- **First 60 seconds.**
  1. Launch, then consent if UMP requires it, then Title with no ad.
  2. "Play" starts span 1 (8 close cables, no wind) with Halvard on the tower ladder.
  3. 0–10 s: hint "Hold to grab". First catch plucks a note and lights the staff strip.
  4. 10–25 s: hint "Let go at the top of the swing". Next catch.
  5. 25–45 s: the drum loop fades in; hint "Catch on the beat for harmony"; a clean catch adds a chord tone.
  6. 45–60 s: reach the tower. Span 1 cannot use up the 3rd fall before 60 s (generous reach).
  7. Melody card plays back the 8-note tune; "Keep" is highlighted.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Title (after first session), Bridge map, Melodies via `ContentBanner`. Never during play, over the play field or on the Melody card. | – |
| Interstitial | On leaving the Melody card after every 2nd completed span (`InterstitialPacer` + `SessionTracker`); never on return from the share sheet | ≥ 180 s, never in the first session, never mid-span |
| Rewarded | Safety Line and Mode preview, each behind an offer sheet ("Watch ad" / "No thanks", equal size, ≥ 32 dp apart) | user-initiated; `unavailable` → "No ad right now", no penalty |
No banner or interstitial at all in session 1. All ads go through `studio_core`, using Google test IDs only.

## Data
Collected by our code: **none**. No permissions (no storage, no microphone). Share WAV writes to the app cache and opens the Android share sheet via `share_plus` (already used by studio apps); nothing is uploaded by us. Stored locally (shared_preferences): stars, bests, unlocks, settings, beat offset, up to 20 melodies as note-event lists. Audience 16+. English only in v1.

## Visual and audio direction (for asset-art)
- **Palette:** night navy #101A2E, cable silver #C9D1D9, deck-lamp warm white #F3E6C4; harness lime #A8D13B only on straps and UI accents.
- **Halvard [C1, C6]:** 16 × 24 sprite, about 20 frames (idle, reach, hang, swing, release, tuck, catch, fall, lanyard reel). Stocky and upright, no hunch, no tunic or hood. **Oatmeal cable-knit jumper (#CDB98F, dominant)**, lime only on the harness straps, charcoal beanie, short dark beard, brown fingerless gloves. No hat brim, grapple, vine or web. Must not mirror Ebba (Boiler Shift): no slate coat, no copper, no tool on the shoulder.
- **Bridge [C4]:** fictional. Tapered steel towers with two unequal crossbeams, painted dusk grey. No red towers, gothic or stone arches, or any real-bridge silhouette. Gulls, cradles and fog faceless.
- **Icon [C5]:** three hanger cables as a musical staff, one plucked into a wave, on navy. No character; not composed like the Boiler Shift icon.
- **Font and look:** original 5 × 7 pixel font and tile set by asset-art.
- **Audio [C2, C4] (docs/retro-audio.md):** `audio/sounds.json` rendered by `scripts/chiptune.py`, played with `flame_audio`; notes preloaded and played through `AudioPool`. Pluck notes as `pitch_set`s: Pentatonic 15, Dorian 21, Mixolydian 21 (3 octaves each) plus matching chord tones. Three original bass-and-drum loops (one per mode). UI sounds are short plucks. **No bell, chime or ding sound**. No preset melody quotes any existing tune (nursery and public-domain included); the title whistle uses the player's melody or a seeded generated phrase. Share WAV = Dart mix of the same note WAVs into one ≤ 30 s file (no runtime synth).
- **Store copy [C4, C5]:** lead with making music by swinging, never with "night-shift worker" framing. Never "Human Harp", "bell", or the names Hunchback, Circus Charlie, Stickman Hook, Magic Tiles, Geometry Dash. Not templated from Boiler Shift or Flyaway Ticket.

## Acceptance criteria
1. **Hero colour [C1].** A test counts the hero sheet's opaque pixels: green/lime hues < 15 %, and the most common colour is not green. Silhouette upright, no hunch (QA visual check at 1×).
2. **No bells [C2].** String and asset-name scan of the app, `audio/` and `store/` finds no whole-word "bell(s)", "chime(s)", "ring to finish", castle, knight or rescue term. A span's end object is a tower or anchorage.
3. **Spans [C3].** A content test checks all 30 files and 20 Long Span seeds against the span rules and that every cable is reachable from the previous one.
4. **Bridge and melodies [C4].** No real-bridge silhouette (legal visual check). No hard-coded melody in code or data other than the generated seed phrases.
5. **Rules.** Unit tests cover pendulum release, reach, length-to-degree mapping (in scale for every cable), ±90 ms clean window with offset, combo, falls and star thresholds.
6. **Latency (QA item).** On the slowest emulator or device profile, tap-to-sound latency with pre-rendered notes and `AudioPool` is ≤ ~50 ms, with no dropped notes in 20 fast consecutive catches. QA records the method and number in `gates/qa.md`. If it fails, the builder raises a platform-core request (docs/retro-audio.md, "Revisit trigger") before audio is finalised.
7. **Melodies.** Keep caps at 20; replay matches the run's note events; Share WAV is ≤ 30 s, plays in a standard player, and needs no permission.
8. **First 60 s.** A scripted integration test runs cold start through span 1 with no span failure before 60 s and no ad of any kind in the first session.
9. **Ads.** No ad during a span, over the play field or on the Melody card. Interstitials only on leaving the Melody card, every 2nd span, ≥ 180 s apart, never after the share sheet. Banners keep ≥ 32 dp clearance (sweep test). Rewarded only from an offer sheet and never grants currency.
10. **Copy [C4, C5].** A string scan of the app and `store/` finds none of the banned names or phrases; the listing does not open with night-shift framing.
11. **Art [C5, C6].** ASSETS.md records palette, original sources, Halvard colour rules and the icon composition. Hazards and gulls are faceless.
12. **Audio.** WAVs re-render byte-identically from `audio/sounds.json`; Music/SFX toggles work; bgm pauses in the background.
13. **Performance.** 60 fps on the low-end profile with fog and 26 swaying cables; no per-frame allocations; a boot-and-tick Flame test.
14. The app passes `checklists/qa-release.md`.

## Open items
- **game-builder → platform-core:** run the latency check (AC 6) before committing the audio design.
- **legal-screen:** "Cable Harp" in musical-instrument and app class marks; formal search for "Halvard Nye".

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
