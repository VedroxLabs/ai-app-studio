# Spec: Meterless (`meterless`)

Author: product-spec · Builder: game-builder · Date: 2026-12-05 · Tier: game (mid, ~2 days)
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, 6 binding conditions → **[B1–B6]**)

## Goal
A casual game for adult photo hobbyists: judge a drawn scene's light by eye, set aperture and shutter with no meter, and see the roll develop into a contact sheet scored against the film's latitude.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Home | Start | "Load film" (campaign), Daily roll (from roll 5), Free play (from roll 10), Field notes, Settings. Roll progress strip with stars. | none in first session; `ContentBanner` afterwards |
| 2 | Roll select | Campaign map | 50 rolls in 5 chapters, stars, lock state, film + camera chips per roll | banner |
| 3 | Shoot (gameplay) | Read and dial | Procedural scene, aperture dial, shutter dial, film/camera chips, frame counter "4 / 12", shutter button, opt-in "Spot meter" (rewarded). **No EV readout, no meter needle.** | **none** |
| 4 | Contact sheet **[B2]** | The reveal | Every frame re-rendered at the player's exposure, tag "+1⅓" / "−⅔" / "✓" under each, tap → reason ("backlit: open up 2 stops"), keepers count, stars, newly unlocked field note, opt-in "Re-shoot one frame" (rewarded), Next roll. | **none**; interstitial allowed when leaving |
| 5 | Field notes | Rules, after play | Unlocked notes (equivalent exposure, Sunny 16, side/back light, snow, shade, film latitude…), ≥ 12, original text | banner |
| 6 | Settings | Studio tiles | Privacy policy, privacy options (UMP), licences, credits, haptics, reset progress | none |

## Core loop
Read the scene → set aperture + shutter → press shutter → next frame … → contact sheet develops: see each frame at your exposure, its error in stops and the reason → stars unlock the next roll and field notes.
**Out of scope [B1, B5, B6]:** no real-camera mode, no live metering, no camera permission, no exposure output for real shooting, no pinhole runs, no reciprocity, no grid or deduction mode, no leaderboard, no network.

## Rules (canonical)
- **Dials** are indexed in ⅓ stops (full stops only in rolls 1–15). Aperture f/1.4–f/22 (Av 1–9), shutter 1 s–1/1000 (Tv 0–10). Set EV = Av + Tv from the index, never from the printed numbers.
- **Scene EV100** (public table): snow/sand sun 16, clear sun 15, hazy 14, bright overcast 13, heavy overcast 12, open shade 12, golden hour 12, dusk 9, lit window 7, night street 6. Sunny/hazy light: side −1, back −2. From roll 26 a hidden ±⅓ modifier, explained on the contact sheet.
- **Target** = EV100 + log2(ISO/100) + modifiers. **Error** e = target − set EV (positive = overexposed).
- **Fictional films [B4]** and latitude (inclusive): Slide 100 −½/+½ · Colour Neg 400 −1/+2 · B&W 400 −1/+1½ · Fast B&W 1600 −1/+1. **Cameras:** Field camera (full dials), Box camera (fixed 1/125), Old folder (top 1/250), Fast glass (f/1.4–f/4).
- **Grade:** Perfect |e| ≤ ⅓ · Keeper within latitude · Miss. Stars: ★ ≥ 50 % keepers (unlocks next roll), ★★ ≥ 75 %, ★★★ ≥ 90 %.
- **Contact sheet render** **[B2]**: each layer's luminance × 2^e through one shared S-shaped tone curve. Past the film's over-latitude edge, highlights clip to white; past the under edge, shadows block to black; the clipped area grows with each further stop.
- **Daily roll:** 12 frames seeded by local date (yyyymmdd); same date → same frames, offline.

## Content set
Type: campaign rolls + procedural scenes · Count: **50 rolls** (min quota 50) in `assets/levels/rolls.json`; **26 scene archetypes** in `assets/levels/scenes.json` (sky × light × surface + golden hour, dusk, lit window, night street); campaign yields 816 frames with ≥ 500 distinct (archetype, seed) pairs; ≥ 12 field notes in `assets/notes.json` · Source: original; scenes are procedural vector layers drawn in code **[B3]**, no photos, stock images, landmarks or people.

## Games only
- **Difficulty curve:** R1 test strip (4 frames, Colour Neg 400, clear front-lit only). R2–5: 8 frames; hazy, overcast. R6–15: 12 frames; side/back light, shade, heavy overcast; B&W 400 from R10. R16–25: Slide 100, snow/sand, golden hour, ⅓-stop dials. R26–35: camera constraints, hidden ±⅓. R36–45: 24 frames; dusk, lit window, night street, Fast B&W 1600. R46–50: 36 frames, everything mixed.
- **Reward economy:** stars (progress only, never spent), unlocks (next roll, daily roll at R5, free play at R10, field notes). Rewarded ads, opt-in only: **Spot meter** (≤ 2 per roll; shows the scene's base EV100 before light-direction and hidden modifiers) and **Re-shoot one frame** (≤ 1 per roll, campaign/free play only, frame tagged "re-shot"). Neither can be stored or carried to another roll. No coins, no currency, no gacha.
- **First 60 seconds:** launch → consent if UMP requires → Home (no ad) → "Load film" → film card "Colour Neg 400: forgiving, 1 under / 2 over" (≈ 3 s) → frame 1: bright front-lit street, one coach line "Bright sun. Fast film. Try f/16 at 1/500." with dials parked at f/8 1/60 → frames 2–4 without coaching → contact sheet develops (2 s) with tags and reasons → stars → "Next roll". Contact sheet on screen by ≤ 60 s for a scripted average player.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Home (after first session), Roll select, Field notes, via `ContentBanner`. Never on Shoot or Contact sheet. | – |
| Interstitial | Leaving the Contact sheet (to Home or next roll). Never during a roll. | ≥ 90 s, never in the first session (`InterstitialPacer` + `SessionTracker`) |
| Rewarded | Spot meter button (Shoot), Re-shoot button (Contact sheet) | user-initiated only; `unavailable` → "No ad right now", no penalty |
All via `studio_core` with Google test IDs.

## Data
Collected by our code: **none**. No compliance pre-approval needed. No permissions added by the app. Stored locally (shared_preferences): progress, stars, unlocked notes, daily-roll results, settings. Audience 16+: muted realistic style, no characters or mascots, no "for kids" or student framing. Portrait lock.

## Visual direction (for asset-art) **[B4, B6]**
- **Palette:** warm grey #ECEAE6 background, ink #151515 primary, signal red #D7263D accent (only for misses and the shutter button).
- **Icon:** aperture dial with a small sun glyph in place of the f/16 mark. No "f/16" text-only icon, no camera-body silhouette, no brand-like dial markings.
- **Scenes:** flat vector layers (sky, ground, buildings, trees, window light, street lamps), no people.
- **Feature graphic:** light warm-grey ground; a contact-sheet strip of five frames, edge to edge across the upper two-thirds, with exposure tags under each; title in ink on the warm-grey band below; no icon tile. Not dark-ground / text-left / icon-right, not icon-left, not this batch's other layouts.
- **Store copy [B1]:** no "calculator", "meter" or "exposure tool" wording.

## Acceptance criteria
1. **Stays a game [B1].** Shoot shows no EV, meter or suggested setting (coach line only on R1 frame 1). No route outputs an exposure for real use. The merged manifest adds no permission; no CAMERA. UI strings contain no "calculator", "meter" (except the opt-in "Spot meter") or "exposure tool".
2. **Scoring.** Clear front-lit street, Colour Neg 400: f/16 1/500 → Perfect; f/16 1/125 → +2, Keeper. Same frame on B&W 400 → Miss. Slide 100, EV 15: f/16 1/125 → Perfect; f/16 1/250 → −1, Miss. Unit tests for every latitude edge (inclusive).
3. **Contact sheet [B2].** Every frame of the roll appears re-rendered at the player's exposure with a signed tag and a reason; tags carry text, not colour alone. Golden tests at e = −2, 0, +2 show blocked shadows / normal / clipped highlights.
4. **Content.** `rolls.json` has exactly 50 rolls following the difficulty table; a test proves every frame's target is reachable with that roll's camera and dial step, no frame repeats within a roll, and ≥ 500 distinct (archetype, seed) pairs exist. `scenes.json` has 26 archetypes; `notes.json` ≥ 12.
5. **Progression.** Next roll unlocks at ≥ 50 % keepers; star thresholds exact; daily roll unlocks after R5 and free play after R10; progress survives restart.
6. **Daily roll.** Same local date → identical frames; next date → different; works in airplane mode.
7. **Rewarded.** Only from the two buttons; Spot meter ≤ 2 and Re-shoot ≤ 1 per roll, Re-shoot absent on daily rolls; unused uses do not carry over; `unavailable` shows a message and changes nothing. No currency exists.
8. **First 60 seconds.** A scripted integration test from cold start reaches the R1 contact sheet in ≤ 60 s of simulated play; no ad appears anywhere in the first session.
9. **Ads.** Interstitial only on leaving the Contact sheet, ≥ 90 s apart, never mid-roll; no banner on Shoot or Contact sheet; banners keep ≥ 32 dp plus divider (sweep test).
10. **Art and IP [B3, B4].** All scenes drawn in code (no bitmap in `assets/` except the launcher icon); film and camera names exactly as in Rules; a string scan finds no real film or camera brand names.
11. **Separation [B5, B6].** No pinhole, reciprocity, grid or deduction content; palette and icon as above recorded in `ASSETS.md`; feature graphic uses the contact-strip composition.
12. **Performance.** 60 fps on the low-end profile while dialling; scene render ≤ 8 ms per frame; a 36-frame contact sheet shows its first frame ≤ 500 ms; no per-frame allocations in the render loop.
13. **Layout.** Portrait lock; 1.3× text on 320 × 640 dp has no overflow; dials and buttons ≥ 48 dp; a boot-and-tick game test exists.
14. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
