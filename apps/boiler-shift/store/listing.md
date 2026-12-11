# Store listing: Boiler Shift (`boiler-shift`)

Author: growth-publisher · Date: 2026-12-06 · Gates: QA PASS (2026-12-06, attempt 3, at 292535d); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py boiler-shift` to report all four gates PASS (today: QA PASS,
compliance/uniqueness/legal MISSING), a public privacy-policy URL, a support email, and the
open items at the end. The ship gates read this draft (stage table in `docs/`, row "ship gates").

| Field | Value | Limit |
|---|---|---|
| App name (title) | Boiler Shift: Retro Arcade | 26 / 30 chars |
| Short description | Run, climb, crank: bleed the gauges before they burst in a retro pixel arcade. | 78 / 80 chars |
| Category | Game → Arcade | |
| Tags | Arcade; Retro; Pixelated; Single player; Offline. Pick the closest matches from Play Console's fixed game tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (still a placeholder; QA release-guard lists it, RP-1) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; 90s-arcade nostalgia for adults, an adult protagonist with a night job, industrial setting, muted soot-and-copper art, no mascots or cute animals, no "for kids" framing; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Title, Shift select and Results only, never on the Shift screen; one interstitial when leaving Results after every 2nd completed shift, ≥ 180 s apart; two opt-in rewarded extras behind an offer sheet, Spare gauge and Shift preview; no banner or interstitial in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: brand first, then the genre in plain words. "Retro Arcade" is the open search
phrase for the 16+ nostalgia audience (see Keywords) and names no game, studio or character.
"Fenwick" stays out of the title and graphics (precheck C1: a UK retailer's brand); the
protagonist's full name appears once, in the description. No superlatives, no "free", no
"game"/"app" filler in the title.

## Full description (≤ 4000 chars)

Character count: 3,186 of 4,000.

```
Boiler Shift is a single-screen pixel arcade game set in an old boiler house at night. You are Ebba Fenwick, the night engineer. Three to seven pressure gauges climb at once. Run along the catwalks, climb the ladders and crank each valve before its needle reaches the red, and keep every gauge in one piece until the whistle ends your shift.

Every bleed changes the room
Cranking a valve drops its gauge to zero, and a jet of steam fires along the catwalk for 2 seconds. That jet blocks the way, and walking into it knocks you back. Floor vents puff steam upward on a timer: jump into one for a steam hop that lifts you three tiles higher than a normal jump. Each valve you open changes the route to the next one, so every shift is a quick route-planning puzzle under pressure.

30 shifts and Overtime
Thirty rooms, each a fixed layout built for this game from flat catwalks, ladders, drop-chutes and conveyor belts. Later shifts add drifting soot clouds and a sparking fuse box, and fast gauges set far apart. A shift lasts 90 to 150 seconds. Reach the whistle for one star and the next shift; keep the peak pressure at 85 % or lower for two stars, 70 % or lower for three. If a gauge reaches 100 %, it bursts and the shift is over. After shift 10, Overtime opens: one endless room that adds a gauge every 30 seconds, up to seven, scored on how long you last and how many valves you bleed.

No enemies, just pressure
Ebba never fights anything. Her copper wrench only turns valves. The danger in the room comes from the steam, the soot and the sparks, and from the valves you choose to open.

A 90s cabinet feel
A 16-colour palette, an optional CRT scanline effect and a four-channel chiptune soundtrack made by our own code. The gauges whistle higher as their pressure climbs. The sprites, rooms, pixel font, music and sound effects were all made for this game.

Controls
Landscape, with on-screen buttons in the side margins, never over the play field: left and right, climb up and down, Jump and Crank (hold to turn a valve). The first shift walks you through each move with short hints.

Optional ads for a second chance
After a burst you can watch an optional ad for a Spare gauge: the shift continues with that gauge back at 50 %, once per attempt. Before a shift you can watch an optional ad for a Shift preview of its gauge order and rates. Each of these ads is offered first on a sheet with Watch ad and Not now, and nothing loads unless you pick Watch ad. If no ad is available, the game says "No ad right now" and nothing is used. No coins, no shop.

Ads, data and settings
Boiler Shift is free and shows ads. Your opening session shows no banners and no interstitial ads; the only ad you can see then is an optional one you choose. Later, a banner may sit on the title screen, the shift list or the results card (never on a shift), and a full-screen ad may follow the results card after every second completed shift, no more than once in 3 minutes. There are no in-app purchases. Stars and best scores stay on your phone; there is no sign-in, and the game plays offline (ads need a connection). Music, sound effects, scanlines and vibration each have a switch in Settings.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `lib/game/engine/` (`shift_sim.dart`, `scoring.dart`,
  `tuning.dart`), `assets/levels/*.json`, `lib/features/ads/` (`ad_breaks.dart`,
  `rewarded_offer.dart`), the three `ContentBanner` placements, the spec, ASSETS.md and
  `gates/qa.md` (attempt 3). Every claim maps to shipped, tested behaviour:
  - single screen, landscape, 3–7 gauges per shift (measured over the 30 shift files: 3 to 7;
    Overtime up to 7), burst at 100 % ends the shift: spec Rules, AC 5, `sim_test`;
    screenshots 01, 02, 05;
  - crank = hold, gauge to 0 %, horizontal jet for 2 s that blocks the catwalk, touching a jet
    knocks Ebba back (1-tile knockback, 1.2 s stagger); floor vents on a timer, steam hop
    +3 tiles above a normal jump: AC 5, `Tuning`; screenshots 02, 03, 05;
  - 30 fixed rooms, each a set layout (shift 1 laid out by hand, 2–30 and Overtime generated
    once by our seeded `tool/gen_rooms.py` and shipped as JSON, ASSETS.md; legal D1: not
    described as made by hand) with flat
    catwalks, ladders, drop-chutes (from shift 8) and conveyor belts (from shift 6); soot and
    fuse boxes from shift 11; shift length 90–150 s (measured: 90 to 150): AC 4, rooms_test;
  - stars: whistle = ★ and unlocks the next shift, ★★ peak ≤ 85 %, ★★★ peak ≤ 70 %;
    Overtime after shift 10 (`Strings.overtimeLocked`), +1 gauge every 30 s up to 7, score =
    seconds + bleeds × 10: spec "Reward economy", `scoring.dart`; screenshots 04, 06, 07;
  - "No enemies", "her copper wrench only turns valves": spec Exclusions, AC 2/3, QA attempts
    2–3 (no swing frame, no downward hazard);
  - 16-colour palette, CRT scanline toggle (on by default at 15 %), four-channel chiptune
    synthesised by `art/tools/make_audio.py`, whistle steps rising with pressure
    (`whistle_01…10.wav`): ASSETS.md; "sprites, rooms, pixel font, music and sound effects
    were all made for this game" matches `Strings.creditsBody` and ASSETS.md (Settings and
    some menus use the system font, so the copy does not claim *everything* is original);
  - controls in the side gutters, never over the field, ≥ 56 dp; hints on shift 1: spec
    "Screens", "First 60 seconds", AC 6; screenshots 01–03, 05;
  - Spare gauge (after a burst, gauge back to 50 %, once per attempt) and Shift preview (gauge
    order and rates), both behind the offer sheet (Watch ad / Not now; "No ad right now" when
    unavailable), nothing stored: `Strings.spareOfferBody`, `previewOfferBody`, AC 7,
    `rewarded_test`, QA attempt 1;
  - ad rules: banners only on Title, Shift select and Results (`ContentBanner`,
    `hideInFirstSession: true` on all three), interstitial only on leaving Results, every 2nd
    completed shift, ≥ 180 s, never in the first session (`AdBreaks`), QA sweep. The copy says
    the opening session "shows no banners and no interstitial ads; the only ad you can see then
    is an optional one you choose" and does **not** claim "no ads at all": the rewarded extras
    are user-initiated and not blocked in the first session (compliance attempt 1, Defect 1,
    wording adopted as given). On no-fill the sheet has already closed and the game shows a
    "No ad right now" snackbar; the copy says exactly that;
  - offline play and local-only progress: `progress_store.dart` (shared_preferences), QA
    offline check; four Settings switches: `settings_screen.dart`.
- **Binding copy bans (precheck C5, characters.md, Orchestrator brief 2026-12-06):** the title,
  short and full description, release notes, screenshots and feature graphic contain none of
  the banned words listed in `gates/uniqueness-precheck.md` condition 5 and the
  Orchestrator's extra list (four movement/genre words used by well-known endless and
  scrolling titles), no real game, studio or character name, and no "like [game]"
  comparison. The banned words are deliberately **not** repeated in this file: the app's copy
  test (`test/app/copy_and_assets_test.dart`) scans every `store/*.md`. Checked 2026-12-06
  with a case-insensitive substring grep over `store/*.md` (so compound words containing a
  banned word would also have been caught: none found) and with the copy test (pass).
  The copy says "valves", "gauges" and "catwalks" (C5) and "drop-chutes" for the chute tiles.
- **No 90s comparison by name.** "90s cabinet feel" and "retro" describe a style; no classic
  game, platform, console or company is named or implied by layout.
- **No claims the app does not meet.** No "best", "#1", "first", "unique", "most", "ultimate",
  "addictive" or "classic" claims ("best scores" names the game's own stat; "at once",
  "only turns valves" and "no more than once in 3 minutes" are factual limits). No "kids",
  "family" or "learn" framing.
- **No third-party trademarks** in title, descriptions, release notes, screenshots or feature
  graphic. The ads SDK vendor is named only in the privacy policy and Data safety.
- **Name:** "Ebba Fenwick" per characters.md (rename from the precheck). The Orchestrator's
  web check (characters.md, 2026-12-06) found only a minor non-player character named Ebba in
  an unrelated game wiki; the uniqueness and legal gates re-check it at listing (open item 1).

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description of each listing.md; concept.md for apps without a listing; full title
"Boiler Shift: Retro Arcade" for name ratios). Thresholds: 0.30 own portfolio, 0.40 store,
name 0.85 (measured 2026-12-06, title 26, short 78, full 3,186 chars).

| Compared with | Text cosine | Name ratio |
|---|---|---|
| meterless listing (Meterless: Exposure by Eye) | 0.223 | 0.35 |
| float-rule listing | 0.212 | 0.33 |
| round-repeat / story-chair / mix-ledger / hook-across / pinhole-bench / shaping-steps / yarn-runway listings | ≤ 0.157 | ≤ 0.40 |
| cable-harp / flyaway-ticket / host-folio concept.md (batch siblings and others without a listing) | ≤ 0.158 | ≤ 0.39 |
| ghar-register listing (hi-IN/en-IN, not parsed by the helper) | registry row 0.045 | 0.30 |
| Registry rows of other apps (all fields) | ≤ 0.088 (cable-harp) | ≤ 0.39 |
| Leap Day (Play) | 0.097 | 0.24 |
| 1984 boiler-house game (ZX Spectrum) / Plug It! / Under Pressure | ≤ 0.072 | ≤ 0.44 |
| Cooking Fever / Dan the Man / Animal Bar Stockroom Scramble (Play) | ≤ 0.034 | ≤ 0.46 |

All below the lines. The listing vs our own `boiler-shift` registry row is 0.303 (same app,
expected). The first draft scored 0.265 against Meterless because of the shared studio ad
paragraph; the ad and settings paragraphs were rewritten (0.223) so the copy does not read as
a portfolio template. Competitor rows are the one-line summaries in
`research/competitors.csv`, so treat those scores as indicative.

## Keywords

Primary: **retro arcade game** ·
Secondary: **pixel arcade**, **single screen arcade**, **pressure gauge game**, **90s arcade**,
**offline arcade game**

Research (2026-12-06, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings: the suggest endpoints time out through the egress proxy). Substitutes:
  `research/competitors.csv`, the registry keywords and the concept's search notes.
- Competitor titles carry "Restaurant Game", "Action Platformer" and brand names; none of the
  listed apps uses "retro arcade" with a single-screen upkeep loop. Leap Day and Dan the Man
  own "pixel platformer"; we do not target "platformer" because Boiler Shift is closer to an
  upkeep arcade game and the word invites comparison with the classics the precheck keeps us
  away from. "Retro arcade" is in the title; "pixel arcade", "single-screen", "pressure
  gauges", "90s" and "plays offline" occur naturally in the description without repetition
  lists.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is clearly
  preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB; pHash
  `cecb3834c39196ce`, distance ≥ 16 to every own icon). Unchanged.
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB), **regenerated by
  growth-publisher** from `app/test_store/store_screenshots_test.dart`. The asset-art version
  (title column on plain soot at left, room cut-away at right) used the dark-ground /
  text-left / picture-right layout the Orchestrator ruled out, and its subline ran into the
  scene. New layout: the **whole graphic is the game room**, full bleed: shipped shift 18 drawn
  by the game's own `RoomPainter` at 4× (field columns 4–36, rows 6.4–22, no HUD), played by
  `ShiftSim` with scripted input (walk past valve 3, turn back, crank) and frozen while its
  steam jet fires along the catwalk away from Ebba. All five gauges, ladders, an upward floor-vent
  jet and a soot cloud are visible. "BOILER SHIFT" sits on a riveted copper nameplate
  (#C26A2E, copper-dark #7A3B1A frame, copper-light rivets) bolted to the empty upper wall,
  set in the game's own Shift 5x7 font at 6×, soot letters with a copper-light shadow. Copper
  and soot lead; teal is only on the gauge faces (precheck C6). No dark text column, no icon
  tile, no tagline, no character face close-up, no banned word, no "Fenwick", no brand names.
- Phone screenshots, **1920×1080 landscape** (the game is landscape-locked; Play accepts
  landscape phone screenshots, 16:9, each side ≥ 1080 px), 24-bit PNG (no alpha), under
  `store/screenshots/`:
  1. `01-shift-23.png`: Shift 23, six gauges climbing (1:54 left), Ebba mid-crank at the
     far-left valve (wrench on the nut, wheel turning), a wall-vent jet across the middle
     catwalk, a fuse box sparking top left, soot clouds drifting, controls in the gutters.
  2. `02-first-bleed.png`: Shift 1, hint "Steam blocks the way for 2 s", the first valve just
     bled and its jet firing right along the lower catwalk.
  3. `03-steam-hop.png`: Shift 1, hint "Jump into the floor vent", Ebba riding the vent jet up
     to the top catwalk.
  4. `04-results.png`: the real Results card of that shift 1 run: "Shift 1 complete", ★☆☆,
     Bleeds 3, Peak pressure 86 %, Score 440, New best!, Menu / Retry / Next. (One star,
     because the scripted run lets the peak reach 86 %; shown as played, not staged.)
  5. `05-shift-18.png`: Shift 18, five gauges, Ebba beside the valve she just bled, its jet
     firing left along the floor catwalk, a floor-vent jet rising mid-right, a fuse box
     sparking.
  6. `06-shifts.png`: Shift select with stars and best scores on shifts 1–17, shift 18 open,
     19–24 locked.
  7. `07-title.png`: Title: "BOILER SHIFT", "Bleed the gauges before the whistle", "Clock in ·
     Shift 18", Shifts, Overtime, Settings.
- Data in the shots: shipped rooms only, played by the real `ShiftSim` on the real
  `PlayScreen` with scripted input (the shift 1 autopilot from `test/app/autopilot.dart`, and
  walk/crank inputs for shifts 18 and 23); no sim state is set by hand. Shift select and
  Title use seeded progress (stars and bests computed with the game's own score formula);
  "now" is fixed at 6 Dec 2026 21:00. No ad slot appears (ads never initialised; the first
  session rules would hide banners anyway). No brand names, no people other than Ebba.
- How they are made: `app/test_store/store_screenshots_test.dart` (outside `test/`, so the QA
  suite is unchanged). It runs with `flutter run` on the headless flutter-tester device so
  real Roboto glyphs render; the SDK's Roboto lacks "★" and "☆" (Shift select tiles; a phone
  draws them from its fallback fonts), so `test_store/make_store_fonts.py` (needs fontTools)
  writes Roboto copies with those glyphs from DejaVu Sans to `build/store_fonts/`
  (git-ignored, never shipped). Regenerate from `apps/boiler-shift/app`:
  1. `python3 test_store/make_store_fonts.py` (once);
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 15 s);
  3. flatten to 24-bit PNG (the renders are fully opaque, so this is lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  `flutter analyze test_store` is clean and `dart format` reports no change. No file under
  `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Play allows 2–8 phone screenshots: upload all 7, in this order.
- **Finding for QA / game-builder (not a listing item, but it shaped two shots):** since the
  crank-stance change (292535d), Ebba takes the stance on the side *behind her facing*. When
  she reaches a valve from the side its jet fires toward, she stands inside her own jet and is
  scalded the moment the bleed completes. Reproduced in shift 18, gauge 3 (valve x 23, jet
  left 6), approaching from spawn: stance x 173, `Pose.stagger`, scald count +1 at bleed. The
  harness therefore approaches shift 18's valve from the far side (01 is captured mid-crank).
  Worth a QA look: either the stance should prefer the side away from the jet, or the jet
  should spare the cranking player for its first frame.

## Content rating (IARC questionnaire answers)
Category: Game (arcade).
Violence: none (no fighting, no enemies, no weapons; the wrench only turns valves. Steam,
soot and sparks knock the character back for a moment, with no injury, blood or death shown;
a shift fails only when a gauge bursts, shown on the gauge sprite and a thin red HUD bar,
with no full-screen flash (QA AC 11)) · Fear:
none · Sexuality: none · Language: none · Controlled substances: none (the tea flask on her
belt is tea) · Gambling: none (no simulated gambling, no loot boxes, no random paid rewards;
stars are earned by play; rewarded extras are opt-in and cannot be stored) · Crude humour:
none · User interaction: none (no chat, no user-generated content, no multiplayer, no online
leaderboards) · Shares location: no (the app does not access device location; the ads SDK's
IP-derived approximate location is declared in Data safety) · Digital purchases: no · Contains
ads: yes (max ad content rating PG via `RequestConfiguration` in studio_core). Expected
result: Everyone / PEGI 3 / equivalent. The compliance-gate may prefer "mild fantasy peril"
for the knock-back if IARC asks about it; that would not change the expected rating band.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
Initial release.
• 30 fixed boiler-room shifts and an endless Overtime room.
• Run, climb and jump to crank valves before the gauges burst.
• Every bleed fires steam that blocks a catwalk or lifts you higher.
• Up to three stars a shift for keeping the pressure low.
• 16-colour pixel art, CRT scanlines and an original chiptune. Plays offline.
```
344 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the rewarded ad unit and the US-states
message in Privacy & messaging, see privacy policy) and support email (#7), plus all ship gates
PASS. Release in a week with ≤ 3 releases and **not on the same day as Cable Harp or Flyaway
Ticket** (the other retro/pixel games of this batch), per the release spacing rule (portfolio
spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Uniqueness: this copy,
   the new feature graphic and the screenshots vs precheck C1–C7 and the siblings; the live
   web check on "Ebba" (characters.md open item); the copper vs Shaping Steps terracotta
   ΔE 9.3 note in ASSETS.md. Legal: trademark/character search of "Boiler Shift", "Boiler
   Shift: Retro Arcade" and "Ebba Fenwick". Compliance: FOREGROUND_SERVICE (QA note), the
   rewarded offer sheet and this Data safety draft.
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email: in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
5. Founder confirmation that the US-state section of `privacy-policy.md` is the approved
   float-rule text (it is word for word, checked with a diff; same one-line "approved" as for
   Round Repeat, Hook Across, Soup Count, Needle Hour and Meterless in the first-release
   checklist). It still depends on the AdMob US-states message (H2-3).
6. Real AdMob app, banner, interstitial and rewarded unit IDs injected in release CI (QA
   release-guard lists them as missing, by design).
7. QA's open device items: low-end cold-start/jank profile run and hand play of shifts 23,
   27 and 30. If hand play shows the late shifts are not fair, revise nothing here but the
   difficulty wording ("fast gauges set far apart").
8. The crank-stance scald finding under Graphics (QA / game-builder to triage). If the fix
   changes how cranking looks, recapture 01 and 05 and the feature graphic with the harness.
9. Release manifest: re-confirm the 9 SDK-merged permissions (QA attempt 3, CI run
   47641237318) on the signed AAB.
