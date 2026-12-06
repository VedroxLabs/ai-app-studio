# Store listing: Meterless (`meterless`)

Author: growth-publisher · Date: 2026-12-06 · Gates: QA PASS (2026-12-05, attempt 2, at 266f5f2); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py meterless` to report all four gates PASS (today: QA PASS,
compliance/uniqueness/legal MISSING), a public privacy-policy URL, a support email, and human
review of the US-state privacy section of `store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Meterless: Exposure by Eye | 26 / 30 chars |
| Short description | Read the light, set aperture and shutter by eye, then watch your roll develop. | 78 / 80 chars |
| Category | Game → Casual | |
| Tags | Casual; Single player; Offline; Stylized; Simulation. Pick the closest matches from Play Console's fixed game tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to a placeholder; QA release-guard lists it) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; adult photography hobby, muted art, no characters or mascots, no "for kids" or student framing; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Home, Rolls and Field notes; one capped interstitial when leaving the Contact sheet, never during a roll; two opt-in rewarded hints, Spot meter and Re-shoot; no banner or interstitial in the opening session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: brand first, then the core skill in plain words. "Exposure by Eye" says what is
practised (judging exposure without an instrument) and keeps away from "Calculator", "Meter"
(as a separate word), "Exposure tool", "Lightmeter", "Simulator" and "Camera" that the
competitor titles use (pre-check B1). "Meterless" is the hobby term for shooting without a
light meter; it is the registered app name and the only place the letters "meter" occur in the
title and descriptions. No superlatives, no "free", no "game"/"app" filler.

Spelling: the in-app film is called "Colour Neg 400" (fictional product name, shown as is). The
description uses no other British/US variant words, so one text serves en-GB and en-US.

## Full description (≤ 4000 chars)

Character count: 3,449 of 4,000.

```
Meterless is a casual game about reading light by eye. Each run is a roll of film. You look at a drawn scene, judge how bright it is, set the aperture and shutter yourself, and press the shutter. Apart from one tip on the opening frame of the test strip, nothing on screen tells you the answer. When the roll is finished, it develops into a contact sheet and shows you how close you were.

Read the light
Scenes cover clear sun, haze, bright and heavy overcast, open shade, snow and sand, golden hour, dusk, a lit window and a night street, with the sun in front, to the side or behind. They are flat drawings built in code, with no photos and no people.

Watch the roll develop
Every frame comes back at the exposure you chose. Too much light and the highlights wash out to white; too little and the shadows sink to black. Under each frame is a tag such as "+1⅓" or "−⅔" and a grade: Perfect within a third of a stop, Keeper when the film can still hold it, Miss when it cannot. Tap any frame to see why, for example "backlit: open up 2 stops".

Four films, four cameras
The films are made up for the game, and each forgives a different amount:
• Slide 100: half a stop either way
• Colour Neg 400: 1 stop under, 2 over
• B&W 400: 1 under, 1½ over
• Fast B&W 1600: 1 stop either way
The same guess can be a Keeper on negative film and a Miss on slide. Later rolls hand you a box camera with its shutter fixed at 1/125, an old folder that tops out at 1/250, or fast glass that only opens from f/1.4 to f/4.

50 rolls in five chapters
The rolls start with a four-frame test strip and full-stop dials. Then come side and back light, shade and black-and-white film, then slide film, snow and dials in thirds of a stop. Later chapters bring odd cameras, a hidden third-stop twist and dusk and night scenes, and end with full 36-frame rolls. Keep at least half the frames on a roll to open the next one. Earn up to three stars on each roll.

Field notes
Rolls unlock 19 short field notes, among them the sunny-16 rule of thumb, equivalent settings, side and back light, shade, snow, film speed and latitude. You read them after you play, never as a lesson before it.

Daily roll and free play
After roll 5, a daily roll of 12 frames opens. It is built from the date, so everyone who plays on the same day gets the same frames, even offline. After roll 10, free play deals 12 mixed frames with any film and any camera.

Optional hints
On any frame you can ask for a spot reading: watch an optional video ad to see the scene's base light value at ISO 100, before light direction. Up to 2 per roll. On the contact sheet you can watch one optional video to re-shoot a single frame (not on the daily roll). Before any ad loads, a sheet says what you get, with Watch ad or Not now; Not now costs nothing. If no ad is available, nothing is used. There are no coins and nothing to buy.

Good to know
• Meterless is a game. It gives no settings for a real camera and does not use your camera.
• Plays offline; ads need a connection. Progress is saved on your phone only. No sign-in.
• Sound and haptics can be switched off in Settings.
• Free, with ads. No banners or full-screen ads in your opening session. After that, banners can appear on Home, the roll list and Field notes, and a full-screen ad can appear when you leave a contact sheet, at most once every 90 seconds and never during a roll. Video ads play only when you choose a hint. No in-app purchases.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `lib/game/engine/exposure.dart` (films, cameras,
  grades), `assets/levels/rolls.json`, `assets/notes.json`, `lib/features/ads/ad_breaks.dart`,
  the spec and `gates/qa.md` (attempt 2). Every claim maps to shipped, tested behaviour:
  - no EV, needle or suggested setting on Shoot; the one exception, the R1 frame 1 coach line
    "Try f/16 at 1/500", is named in the copy ("one tip on the opening frame of the test
    strip"): AC1, spec "First 60 seconds", `stays_a_game_test`;
  - scene list (clear, hazy, bright/heavy overcast, open shade, snow/sand, golden hour, dusk,
    lit window, night street; front/side/back): 26 archetypes in `scenes.json`, spec Rules;
    "drawn in code, no photos, no people": AC10, ASSETS.md (no bitmap in `assets/` except the
    icon), spec visual direction; screenshots 01, 05, 06;
  - develop render (clip to white over, block to black under), tags "+1⅓"/"−⅔", grades
    Perfect |e| ≤ ⅓ / Keeper within latitude / Miss, tap for reason, "backlit: open up 2
    stops" (real `shortReason` output, screenshot 03): AC2, AC3, `qa_render_rule_test`;
    screenshots 02, 03;
  - four fictional films and latitudes, three constrained cameras with the exact limits:
    `Film`/`Camera` enums; screenshots 04 (Box camera card), 05, 06, 07;
  - 50 rolls, five chapters, R1 four-frame test strip, full-stop dials R1–15, thirds from R16,
    hidden ±⅓ from R26, 24-frame rolls R36–45, 36-frame rolls R46–50, ≥ 50 % keepers opens the
    next roll, up to 3 stars: `rolls.json`, AC4, AC5; screenshots 02, 07, 09;
  - 19 field notes (count in `notes.json`), unlocked by stars, read after play: spec screen 5,
    AC4; screenshot 08. "sunny-16 rule of thumb" is a public rule name (no brand);
  - daily roll after R5, 12 frames, seeded by local date, offline: AC6, QA (731 dates);
    free play after R10, "12 mixed frames, any film, any camera" (`Strings.freeHelp`);
    screenshot 09;
  - Spot meter ≤ 2 per roll, base EV100 at ISO 100 before light direction
    (`Strings.spotReading`), Re-shoot ≤ 1 per roll, not on daily rolls, unavailable → nothing
    used (`Strings.noAd`), no currency: AC7, `rewarded_test`, `qa_defects_test`,
    `qa_ad_overlay_test`; screenshot 06. Since 9b6eb3e (compliance fix) every rewarded ad is
    preceded by an offer sheet ("Watch a short ad to …", Watch ad / Not now; Not now or back
    spends nothing and requests no ad): `rewarded_offer.dart`, `rewarded_offer_test`;
  - "gives no settings for a real camera and does not use your camera": B1, AC1, release
    manifest has no CAMERA (QA);
  - sound and haptics toggles: settings screen; offline play and local progress:
    `progress_store.dart` (shared_preferences), QA offline;
  - ad rules: spec "Ads", AC8, AC9, `ad_breaks.dart` (first-session guard, ≥ 90 s pacer,
    only on leaving the Contact sheet), QA sweep. The copy says "No banners or full-screen ads
    in your opening session" and does **not** claim "no ads at all": the rewarded hints are
    user-initiated and the code does not block them in the first session.
- **Wording rule B1 (no "calculator", "meter" or "exposure tool" wording):** "calculator",
  "exposure tool" and "light meter" do not occur. "meter" occurs only inside the brand name
  "Meterless"; the hint is called "spot reading" in the copy. The quoted label "Spot meter" was
  removed from the description on the uniqueness gate's ruling (2026-12-06); it stays only as
  the in-app button label (the spec's one allowed UI exception), visible in screenshot 06.
- **B2–B6:** latitude scoring and the contact-sheet reveal lead the description; scenes are
  procedural (B3); films and cameras are generic and labelled "made up for the game" (B4); no
  pinhole, reciprocity, grid or deduction words (B5, B6).
- **No claims the app does not meet.** No "learn photography", "teaches", "train", "master",
  "realistic", "accurate" or "for beginners/students/kids" claims; field notes are described
  as short notes read after play. "Perfect" occurs only as the in-game grade name.
  "best", "only" (except "only opens from f/1.4 to f/4", "only when you choose" and "saved on
  your phone only", which are factual limits), "#1", "first", "unique", "most" (except "at most
  once every 90 seconds") do not occur in the title, short or full description or release
  notes (checked with grep).
- **No third-party trademarks** in title, descriptions, release notes, screenshots or feature
  graphic: no film, camera, lens, platform or competitor names. "ISO" and "f/" are generic
  photographic units. The ads SDK vendor is named only in the privacy policy and Data safety.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description of each listing.md; concept.md for apps without a listing; full title
"Meterless: Exposure by Eye" for name ratios). Thresholds: 0.30 own portfolio, 0.40 store,
name 0.85 (measured 2026-12-06, title 26, short 78, full 3,449 chars).

| Compared with | Text cosine | Name ratio |
|---|---|---|
| mix-ledger listing (Soup Count: Film Bath Life) | 0.242 | 0.27 |
| pinhole-bench listing (Needle Hour: Pinhole Designer) | 0.226 | 0.11 |
| float-rule listing (our other game) | 0.172 | 0.37 |
| hook-across / round-repeat / shaping-steps / yarn-runway listings | ≤ 0.130 | ≤ 0.29 |
| boiler-shift / story-chair / host-folio / ghar-register concept.md | ≤ 0.146 | ≤ 0.21 |
| Registry rows of other apps (all fields) | ≤ 0.107 (mix-ledger) | ≤ 0.43 (pinhole-bench) |
| Lightmeter: Film & Logbook (Play) | 0.148 | 0.35 |
| CameraSim (iOS) | 0.111 | 0.39 |
| Pro Camera Simulator Game (Play) | 0.091 | 0.16 |
| Exposure Equivalence (iOS) | 0.078 | 0.35 |
| ShutterTools / Exposure Calculator (Play) | ≤ 0.068 | ≤ 0.40 |

All below the lines. The listing vs our own `meterless` registry row is 0.302 (same app,
expected). Competitor rows are the one-line summaries in `research/competitors.csv`, so treat
those scores as indicative. `python3 scripts/similarity_check.py apps/meterless/store/listing.md …`
scores 0.000 because it parses concept-brief fields a listing does not have; the table applies
the same functions to the listing text directly (as for mix-ledger and pinhole-bench).

## Keywords

Primary: **exposure game** ·
Secondary: **sunny 16**, **film photography game**, **aperture and shutter practice**
(description wording: "set the aperture and shutter"), **contact sheet**, **film latitude**

Research (2026-12-06, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings: the suggest endpoint returns nothing through the egress proxy, and the store
  search page is robots-disallowed for the fetch tool). Substitutes: `research/competitors.csv`
  and the pre-check's web searches (2026-12-05).
- The competitor titles carry "exposure calculator", "light meter" and "camera simulator";
  those phrasings belong to tools and we deliberately do not target them (B1). The registry
  keywords (`exposure guessing game`, `sunny sixteen`, `light reading`, `aperture shutter`)
  and the pre-check search ("sunny 16 exposure guessing game") found no game in the space, so
  "exposure" + "game" and "sunny 16" are the open phrases. "Exposure" is in the title; "sunny-16",
  "aperture", "shutter", "contact sheet", "latitude", "film" and "stop" occur naturally in the
  description without repetition lists.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is clearly
  preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB; pHash
  distance ≥ 14 to every own icon).
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB), per the ASSETS.md brief.
  Warm grey #ECEAE6 ground. Across the upper 60 % a full-width contact-sheet strip (#1E1D1B
  rebate) of five shipped R18 frames (Slide 100) rendered by the game's own `ScenePainter` +
  `developedColors` at −2, −⅔, ✓, +1⅓ and +2 stops, so blocked shadows and clipped highlights
  are visible; frame numbers above, exposure tag and grade under each (Miss on a signal-red
  pill, Perfect in warm grey). Lower band: "Meterless" centred in ink #151515, Roboto bold
  96 px. No icon tile, no tagline, no dark full ground, no text-left / icon-right layout, no
  icon-left, card-stack-left or centred-motif layout (the other batch and portfolio graphics),
  no "calculator/meter/exposure tool" wording, no people, no brand names.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-shoot.png`: Roll 11 "Long shadows", frame 5 / 12, Colour Neg 400 · Field camera ·
     full-stop dials, side-lit street, dials f/8 · 1/1000, Spot meter "2 left this roll",
     red shutter button.
  2. `02-contact-sheet.png`: Roll 16 "Slide day" developed: "9 of 12 keepers ★★☆", "Roll 17
     unlocked", new field note "Slide film", 12 frames with tags (✓, ±⅓ Perfect; −⅔, +1⅓,
     −1⅔ Miss with blocked or clipped renders).
  3. `03-reason.png`: the reason sheet for frame 4: "−⅔ · Miss", backlit street, "backlit:
     open up 2 stops", the three reason lines, "Slide 100 holds ½ under / ½ over".
  4. `04-film-card.png`: Roll 26 "The box" film card: "Colour Neg 400: forgiving, 1 under / 2
     over", "Box camera: shutter fixed at 1/125", 12 frames, "Tap to start".
  5. `05-night.png`: Roll 42 "Night grain", frame 6 / 24, Fast B&W 1600, night street with lit
     windows and a lamp, dials f/1.4 · 1/640.
  6. `06-spot-meter.png`: Roll 19 "Gold hour", frame 3 / 12, B&W 400, golden-hour street,
     reading "Spot meter: EV 12 at ISO 100, before light direction", "1 left this roll"
     (button disabled: one per frame). Reached through the offer sheet (Watch ad), which
     has closed before the capture.
  7. `07-rolls.png`: Rolls list at Chapter 2 "Hard light" (rolls 11–20 with film, camera,
     frames and stars) and the Chapter 3 header.
  8. `08-field-notes.png`: Field notes: Film latitude, Hazy sun, Bright overcast, Equivalent
     settings, Side light (shipped note text).
  9. `09-home.png`: Home: Chapter 3 progress strip, "58 of 150 stars", Load film → Roll 22
     "Sand and sky", All rolls, Daily roll "Shot today · ★★☆", Free play, Field notes 13 / 19.
- Data in the shots: shipped rolls, frames and notes only; dial values and grades come from the
  game's engine (`RollSession`, `gradeThirds`); "today" fixed at 5 Dec 2026 10:00. No brand,
  manufacturer, real film or camera names, no people.
- How they are made: `app/test_store/store_screenshots_test.dart` seeds progress in mock
  `SharedPreferences` (as if from earlier sessions), builds sessions with the engine (dials
  chosen per frame for a given error) and pushes the real screens over Home with fake,
  never-initialised ad services (no ad slot appears). Shot 06 alone initialises the fake ads
  service, taps Spot meter and then Watch ad on the offer sheet, so the opt-in rewarded request
  grants at once; the shot shows only the game's own
  result line. It runs with `flutter run` on the headless flutter-tester device so real Roboto
  glyphs render. The SDK's Roboto lacks "⅓", "⅔", "✓", "★" and "☆" (a phone draws them from
  its fallback fonts), so `test_store/make_store_fonts.py` (needs fontTools) writes Roboto
  copies with those glyphs from DejaVu Sans to `build/store_fonts/` (git-ignored, never
  shipped); the harness refuses to run without them. Regenerate from `apps/meterless/app`:
  1. `python3 test_store/make_store_fonts.py` (once);
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 20 s);
  3. flatten to 24-bit PNG (the renders are fully opaque, so this is lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The harness sits outside `test/`, so the QA suite is unchanged; `flutter analyze test_store`
  is clean and `dart format` reports 0 changed. No file under `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Not required by Play. Play allows 2–8 phone screenshots: upload
  01–08, or swap 09 in for 07.
- Cosmetic notes for `game-builder` (not gate items): on a 1080×1920 phone the scene leaves
  large empty bands above and below it on Shoot (01, 05, 06); in 02 the two "+⅓"/"−⅓" Perfect
  tags look like errors at a glance (expected: Perfect allows ±⅓).

## Content rating (IARC questionnaire answers)
Category: Game (casual).
Violence: none · Fear: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none (no simulated gambling, no loot boxes, no random paid rewards; stars are earned
by play; rewarded hints are opt-in and cannot be stored) · Crude humour: none · User
interaction: none (no chat, no user-generated content, no multiplayer, no leaderboards) ·
Shares location: no (the app does not access device location; the ads SDK's IP-derived
approximate location is declared in Data safety) · Digital purchases: no · Contains ads: yes
(max ad content rating PG via `RequestConfiguration` in studio_core). Expected result:
Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
Initial release.
• 50 rolls in five chapters, from a four-frame test strip to full 36-frame rolls.
• Judge drawn scenes by eye and set aperture and shutter yourself.
• Contact sheets develop every frame at your exposure, with tags and reasons.
• Four made-up films and four cameras, each with its own limits.
• Daily roll, free play and 19 field notes. Plays offline.
```
367 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the rewarded ad unit and the US-states
message in Privacy & messaging, see privacy policy) and support email (#7), plus all ship gates
PASS. Release in a week with ≤ 3 releases and **not on the same day as mix-ledger or
pinhole-bench** (the other film-photography apps of this batch), per the release spacing rule
(portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Uniqueness: icon hash and
   this listing's text vs pinhole-bench and the competitors; decide on the quoted "Spot meter"
   label (see copy notes). Legal: trademark name check of "Meterless" / "Meterless: Exposure
   by Eye" (QA note 1's golden-failure PNGs are no longer tracked at a01d1e2). Compliance: rewarded hints vs the ads policy and this Data
   safety draft.
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email: in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md` (same text as our other apps; depends on the AdMob US-states message).
6. Real AdMob app, banner, interstitial and rewarded unit IDs injected in release CI (QA
   release-guard lists all four as missing, by design).
7. On a device (QA note 2, non-blocking for the listing): low-end frame rate, cold start,
   audio and a real rewarded load on a test unit. If the rewarded flow misbehaves on a real
   device, revise the "Optional hints" paragraph before upload.
8. Release manifest: re-confirm the 9 SDK-merged permissions (QA, CI run 47575395654) on the
   signed AAB.
