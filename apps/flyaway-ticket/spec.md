# Spec: Flyaway Ticket (`flyaway-ticket`)

Author: product-spec · Builder: game-builder (Flutter + Flame) · Date: 2026-12-06 · Tier: game
Concept: `concept.md` · Characters: `research/characters.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[C1–C7]**, all binding) · Founder rule: names, characters, art, music and levels fully original; nothing may resemble a real game.

## Goal
A 90s-style pixel chase game for adults: as record-shop clerk **Tove Rundle**, read the wind from laundry, smoke and awnings to be under your blown-away concert ticket when it dips, before it reaches the river.

## Screens
Landscape lock. Play field 320 × 176 logical px (40 × 22 tiles of 8 px), integer-scaled, letterboxed in dusk violet. Three height lanes: street, awning, roof. Touch controls sit in the side gutters, never over the play field: left = ◀ (ease off) and ▶ (sprint); right = ▲ (jump / vault up a lane), ▼ (drop a lane), Lunge. All controls ≥ 56 dp.
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Title | Start | Logo, "Chase" (goes straight to the next chase), District map, Daily Wind (after chase 6), Settings | none in first session; banner afterwards |
| 2 | District map | Pick a chase | 5 districts × 6 chases, ★ and best time, lock state | banner |
| 3 | Chase (gameplay) | Play | Scrolling district, ticket, gap meter (true distance), river-distance bar, pause | **none** |
| 4 | Results card | Catch or escape | Caught: time, ★, best. Escaped: free **gust-ghost replay** marking the tells you missed. Next / Retry / Menu. Input ignored for the first 600 ms. | banner (buttons ≥ 32 dp from it); interstitial allowed on leaving |
| 5 | Settings | Studio tiles | Music, SFX, haptics, reduce particles, reset progress, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Read the tells → pick a lane → close the gap → **lunge** when the ticket is inside the reach ring → catch (★) or the ticket hits the river (retry, watch the gust ghost).
**Rules.**
- **Wind field.** A coarse vector grid plus seeded gusts, chimney updrafts and eddies behind buildings. The ticket moves only by the field. Its path depends on the seed and time only, never on Tove's position: **no rubber-banding**. The gap meter shows the real distance.
- **Tells [lead 1.0–2.0 s].** Every gust is telegraphed by laundry snapping, smoke bending, awnings flapping or leaves lifting. Tove's tote bag and windbreaker hem also show the local wind.
- **Lunge.** 0.35 s full-body reach, then 0.5 s recovery. It catches if the ticket is inside the reach ring (1.5 tiles) at any active frame.
- **Lanes.** ▲ jumps to the lane above where a ledge is reachable. **Post vault [C2]:** at a bollard or crate stack, ▲ is a *two-hand* vault onto the awning or roof lane. Lamp posts are scenery and never interactive. No one-arm swing, no spin around a post, no dance pose.
- **Obstacles.** Faceless 2-tone pedestrians, market carts, crates, scattering pigeons, trams (Tram Depot). Contact = 0.4 s stumble. No falls to death, no enemies, no thief, no pursuer.
- **Weather [C2].** Always a dry dusk. No rain, puddles, umbrellas or rain sounds anywhere.
- A chase lasts 45–90 s. The ticket crossing the river line ends it.

## Content set
Type: hand-authored chase layouts with seeded wind · Count: **30 chases (5 districts × 6) + Daily Wind** · Stored at: `assets/levels/chase_01.json … chase_30.json` · Source: original (studio-authored, own 8 × 8 tile set).
Districts [C6]: Market Row, Tram Depot, Old Arcade Street (a covered shopping gallery; no arcade cabinets, marquees or game logos), Dockside, Ferry Steps (renamed from "Bridge" to stay clear of sibling Cable Harp). All fictional; no real skyline or landmark.
The 50-level quota is for puzzle games. This is an Arcade action game with seeded replay, same call as Boiler Shift (30). Orchestrator logs it.
Daily Wind: one district, seed = local date (offline), unlimited attempts, local best time.

## Games only
- **Difficulty curve.**

  | Chases | Lanes | Tell lead | What's new |
  |---|---|---|---|
  | 1–6 Market Row | street + awning | 2.0 s | Laundry tells, post vault (2), pedestrians. Chase 1 = first 60 s below. |
  | 7–12 Tram Depot | + roof | 1.8 s | Smoke tells, chimney updrafts, trams |
  | 13–18 Old Arcade St. | 3 | 1.6 s | Eddies behind buildings, awning tells, still air under the gallery |
  | 19–24 Dockside | 3 | 1.4 s | Crosswinds off the water, leaf tells, shorter river distance |
  | 25–30 Ferry Steps | 3 | 1.0–1.4 s | All tells mixed, double gusts, longest chases |

- **Reward economy.** ★ = catch (unlocks the next chase); ★★ = catch with ≥ 40 % of the river distance left; ★★★ = ≥ 60 % left. Score = river distance left (m) × 10. Local bests only. No currency, IAP or gacha.
  Rewarded ads are opt-in and never stored:
  - **Second Wind:** after an escape, resume once per attempt 3 s before the escape, on the last lane.
  - **Slow-mo ghost:** the gust-ghost replay at 0.5× with tell labels (normal speed is always free).
- **First 60 seconds.**
  1. Launch, then consent if UMP requires it, then Title with no ad.
  2. "Chase" starts chase 1 (fixed seed). 0–3 s: the ticket flips out of Tove's hand (skippable).
  3. 3–15 s: hint "Hold ▶ to sprint". The ticket drifts low over the street.
  4. 15–30 s: a laundry line snaps; hint "Snapping laundry = gust coming". The ticket lifts to the awning lane; hint "▲ at the crates to vault up".
  5. 30–45 s: the ticket dips; the reach ring glows; hint "Lunge!".
  6. 45–60 s: if missed, an authored eddy brings it back once. Chase 1 is tuned so the ticket cannot reach the river before 60 s.
  7. Catch, then the Results card.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Title (after first session), District map, Results card via `ContentBanner`. Never during a chase or over the play field. | – |
| Interstitial | On leaving the Results card after every 3rd completed chase (`InterstitialPacer` + `SessionTracker`) | ≥ 180 s, never in the first session, never mid-chase |
| Rewarded | Second Wind and Slow-mo ghost, each behind an offer sheet ("Watch ad" / "No thanks", equal size, ≥ 32 dp apart) | user-initiated; `unavailable` → "No ad right now", no penalty |
No banner or interstitial at all in session 1. All ads go through `studio_core`, using Google test IDs only.

## Data
Collected by our code: **none**. No permissions added. Stored locally (shared_preferences): stars, bests, unlocks, Daily Wind best, settings. Audience 16+; adult hero, no mascots or cute animals. English only in v1.

## Visual and audio direction (for asset-art)
- **Palette [C7]:** 16 colours led by dusk violet #2B2140 and ticket pink #F25C8A, lamp cream #F4E9D0; sky teal #5EC4C9 secondary.
- **Tove [C5]:** 16 × 24 sprite, about 30 frames (idle, run, sprint, jump, post vault, drop, lunge, recovery, stumble, catch). Teal/plum/mustard colour-block windbreaker, rolled cargos, canvas flats, pencil in hair, tote bag; bag and hem animate with the wind. No cap, hoodie, headphones, skates, red accents or blue-with-red.
- **Ticket [C3]:** pink and cream with a perforated stub, printed "QUILLFEN · 9 PM" (fictional act, see characters.md; no venue, promoter or ticket brand). Never gold, never "golden ticket", no face, no chocolate-factory or train-ticket wording or imagery.
- **Icon [C2, C7]:** a pink ticket mid-flip on violet with three motion lines. No character, no post vault.
- **Font and look:** original 5 × 7 pixel font and tile set by asset-art. Fail screen: the ticket floating off on the river. No animal, bird mascot or predator-and-prey gag.
- **Audio (docs/retro-audio.md):** `audio/sounds.json` rendered by `scripts/chiptune.py`, played with `flame_audio`. Music: three 8–16-bar loops of the same original tune at 120 / 135 / 150 BPM, switched on loop boundaries as the gap closes. SFX: flutter, gust whoosh (noise sweep), vault, lunge, catch, splash. No samples.
- **Store copy [C4, C7]:** no "runner", "surf", "dash", "rush" or "gust" in the title; no name comparisons with Subway Surfers, Vector, Jetpack Joyride, Road Runner or Gust Buster; no "endless runner" stuffing; not templated from Boiler Shift or Cable Harp.

## Acceptance criteria
1. **Band [C1].** Ticket art and strings say "Quillfen". No "Tide"/"Tides" in the app, assets or `store/` (string scan). The web check in characters.md is complete before listing.
2. **Post vault [C2].** The vault uses two hands and starts only at bollards or crate stacks; lamp posts have no interaction. No rain, umbrella or dance-pose asset exists. The vault is not on the icon, feature graphic or any screenshot as a hero pose.
3. **Ticket [C3].** No gold or yellow-dominant ticket frame; no face. String scan finds no "golden", "chocolate" or real venue/ticketing brand.
4. **No rubber-banding.** A test runs the same seed with two different input scripts and asserts identical ticket trajectories. The gap meter equals the true distance.
5. **Tells.** A test asserts every gust in all 30 chases plus 10 Daily Wind seeds has a tell starting 1.0–2.0 s before it.
6. **Rules.** Unit tests cover lunge timing and reach ring, stumble, river-line fail, and the star thresholds.
7. **Content.** A content test checks all 30 files: size, three lanes, a vault point within reach of each awning section, and every chase catchable by a scripted bot on its fixed test seed.
8. **First 60 s.** A scripted integration test runs cold start through chase 1: no escape before 60 s, and no ad of any kind in the first session.
9. **Ads.** No ad during a chase or over the play field. Interstitials only on leaving Results, every 3rd chase, ≥ 180 s apart. Banners keep ≥ 32 dp clearance (sweep test). Rewarded only from an offer sheet and never grants currency.
10. **Copy [C4, C6].** A string scan of the app and `store/` finds no banned title words, competitor names, real landmarks or arcade-cabinet terms.
11. **Art [C5, C7].** ASSETS.md records palette, original sources, icon composition and the Tove colour rules. Pedestrians and pigeons are faceless.
12. **Audio.** WAVs re-render byte-identically from `audio/sounds.json`; Music/SFX toggles work; bgm pauses in the background.
13. **Performance and safety.** 60 fps on the low-end profile with full tells and particles; no per-frame allocations; a boot-and-tick Flame test. No full-screen flash.
14. The app passes `checklists/qa-release.md`.

## Open items
- **uniqueness-auditor / legal-screen:** live web search of "Quillfen" with "band" and with "music" (not run in this session, no web tool; see characters.md). Fallback: "Marrowlark", same check. Name appears only on ticket art and strings.
- **platform-core:** none; audio follows docs/retro-audio.md.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
