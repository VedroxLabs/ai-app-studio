# Store listing: Flyaway Ticket (`flyaway-ticket`)

Author: growth-publisher · Date: 2026-12-11 · Gates: QA attempt 1 FAIL (2026-12-11, at 9d76a21: D1 core loop bypassed / flat difficulty, D2 back on escape panel), fixes in 8523df0, re-test pending; compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py flyaway-ticket` to report all four gates PASS (today: QA
attempt 1 FAIL with fixes in 8523df0 awaiting re-test, the others MISSING), a public privacy-policy URL, a support email, and the open items at the end. The ship
gates read this draft.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Flyaway Ticket: Pixel Chase | 27 / 30 chars |
| Short description | Your concert ticket blew away. Read the wind, chase it across town and catch it. | 80 / 80 chars |
| Category | Game → Arcade | |
| Tags | Arcade; Pixelated; Retro; Single player; Offline. Pick the closest matches from Play Console's fixed game tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (F-12; docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (F-13; docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (app-ci release-guard lists it as missing, by design) | public |
| Target audience | 16–17, 18+ (spec "Data": audience 16+; adult hero with a job, no mascots or cute animals, no "for kids" framing; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Title after the first session, District map and Results, never during a chase; one interstitial when leaving Results after every 3rd finished chase, ≥ 180 s apart, never in the first session; two opt-in rewarded extras behind an offer sheet, Second Wind and Slow-mo ghost) | |
| In-app purchases | No | |
| Website | none | |

Title choice: brand first, then the genre in two plain words. "Pixel chase" names the art style
and the loop, and keeps clear of the movement words the precheck bans from the title (C4) and
of "Retro Arcade", which sibling Boiler Shift uses (C7: not templated from the siblings). No
superlative, no "free", no "game"/"app" filler.

## Full description (≤ 4000 chars)

Character count: 3,458 of 4,000.

```
Flyaway Ticket is a side-on pixel chase game. You are Tove Rundle, a record-shop clerk with a ticket to tonight's show, and the wind has just pulled it out of her hand. It is dusk, the ticket is drifting over the streets toward the river, and you have until it reaches the water to catch it.

Read the wind
The ticket goes wherever the wind takes it, and no gust arrives unannounced: laundry snaps on a line, chimney smoke bends, an awning flaps or leaves lift, one to two seconds before the gust arrives. Tove's tote bag and jacket hem move with the wind around her too. Learn the signs and you will know where the ticket is about to dip, and which way it will turn next.

A fair chase
The ticket's flight depends only on the wind, never on where you are. It does not slow down to let you catch up or speed off when you get close, and the distance meter at the top shows the true gap.

Run, vault, lunge
Sprint or ease off on the left side of the screen. On the right, jump up a lane, drop down a lane, and lunge. The town has three heights: the street, the awnings and the rooftops. Vault up from bollards and crate stacks, hop over carts and crates, and leap short alleys between roofs. Pedestrians, carts, pigeons and trams make you stumble for a moment. When the ticket is inside the ring in front of Tove, lunge: a full-body reach that catches it, or misses and leaves you a beat to recover.

30 chases across five districts
Market Row, Tram Depot, Old Arcade Street, Dockside and Ferry Steps, six chases each. Later districts bring the rooftops, chimney updrafts, eddies behind buildings, still air under a covered gallery, crosswinds off the water, double gusts and shorter warnings. Left alone, the ticket reaches the river in 45 to 90 seconds. Catch it for one star and the next chase; catch it with 40 % of the way to the river still left for two stars, 60 % for three.

Daily Wind
After chase 6, the Daily Wind opens: one district with a new wind every day, set by your phone's date. Try as often as you like and beat your best time for the day.

When it gets away
If the ticket lands in the river, the gust ghost replays the last 20 seconds for free and rings the warnings that played out of sight, so you know what to look for next time.

Second chances, if you want them
After a splash, a short optional video buys a Second Wind: the chase rewinds 3 seconds, once per attempt. On the results card, another optional video unlocks the Slow-mo ghost, the replay at half speed with all warnings labelled. An offer with Watch ad and Not now comes first, and nothing loads until you pick Watch ad; when nothing is available you are told "No ad right now" and lose nothing. No coins, no shop.

Dusk in 16 colours
A 16-colour palette and an original chiptune that speeds up as you close the gap. Sprites, streets, pixel font, music, sound effects and all 30 chases were made by our studio for Flyaway Ticket.

Free, with ads
Your opening session has no banners and no full-screen ads; the only video then is one you pick yourself. Later on, banners can appear on the title screen, the district map and the results card, never during a chase, and a full-screen ad can follow the results card once per three chases, at most once in 3 minutes. Nothing to buy and no sign-in. Stars and best times are kept on your phone, and the chases play offline (ads need a connection). Switches in Settings cover music, sound effects, vibration and reduced particles.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `lib/game/engine/` (`wind.dart`, `chase_sim.dart`,
  `rules.dart`, `tuning.dart`, `daily.dart`), `lib/game/audio/game_audio.dart`,
  `lib/features/ads/` (`ad_breaks.dart`, `rewarded_offer.dart`), `lib/features/results/`,
  `assets/levels/*.json`, the spec, handoff 03 and the 2026-12-07 decision-log line on build
  deviations. Every claim maps to built, tested behaviour (QA has not run yet; the gate checks
  these against the app):
  - wind tells (laundry, smoke, awning, leaves) 1.0–2.0 s before every gust: AC 5 test over all
    30 chases and 10 Daily Wind seeds (`TellKind`); tote and hem follow the local wind
    (`windRow`, handoff); screenshots 02, 05;
  - "flight depends only on the wind", no catch-up or speed-off, true gap meter: AC 4 test
    (same seed, two input scripts, identical trajectory; gap meter = true distance);
  - controls (◀ ease off, ▶ sprint, ▲ jump / vault up, ▼ drop, Lunge) in the side gutters,
    never over the field: `controls_pad.dart`, spec Screens; screenshots 01–03, 05;
  - three heights, vault only at bollards and crate stacks, short hop over street obstacles,
    alley leap between roofs (accepted deviations, decision log 2026-12-07); stumble 0.4 s on
    pedestrians, carts, crates, pigeons, trams (trams cannot be hopped, so the copy does not
    say they can); lunge 0.35 s + 0.5 s recovery, reach ring 12 px: AC 6 tests; screenshot 03
    shows the ring and the in-game hint. The vault is described in text only, never shown as a
    hero pose (C2);
  - 30 chases, 5 districts × 6, district names and features per the difficulty table
    (`assets/levels/chase_01…30.json`, `districts.json`, AC 7 content test). **Chases were
    generated once by `tool/gen_chases.dart` and ship as fixed files** (chase 1 adds authored
    gusts for the tutorial). The copy therefore says "made by our studio for this game"
    (`Strings.creditsBody`: "original studio work made for this game") and never describes
    them as made by hand;
  - "Left alone, the ticket reaches the river in 45 to 90 seconds": AC 7 content test
    (45–90 s escape time per chase file). The copy does not claim how long a catch takes;
  - stars: catch = ★ and unlocks the next chase; ★★ ≥ 40 % of the river distance left; ★★★
    ≥ 60 % (`rules.dart`, AC 6); screenshots 04, 07;
  - Daily Wind after chase 6, seeded by the local date, district rotating daily, unlimited
    tries, local best time (`daily.dart`, `Strings.dailyLocked`, screens test); screenshot 08;
  - gust-ghost replay of the last 20 s, missed tells marked, free (`GhostReplay.window`,
    `Strings.ghostMissed`); screenshot 06;
  - Second Wind (back 3 s, once per attempt) and Slow-mo ghost (0.5×, tells labelled), both
    behind the offer sheet with Watch ad / Not now; "No ad right now" on no-fill:
    `Strings.secondWindOfferBody`, `slowGhostOfferBody`, `noAdNow`, AC 9 rewarded test;
  - ad rules: banners via `ContentBanner` with `hideInFirstSession` on Title, District map and
    Results; interstitial only on leaving Results after every 3rd finished chase (caught or
    escaped, accepted deviation), ≥ 180 s, never in the first session (`AdBreaks`, AC 8/9
    tests). The copy does not claim "no ads at all" in the first session: rewarded extras are
    user-initiated (same wording rule the compliance gate set for Boiler Shift);
  - 16-colour palette (`assets/palette.json`, copy test), one original tune at 120/135/150
    BPM chosen by the true gap (`Tempo.forGap`), 17 WAVs rendered from `audio/sounds.json`
    (ASSETS.md); "sprites, streets, pixel font, music, sound effects and all 30 chases" matches
    the credits string;
  - offline play, local-only progress (`progress_store.dart`), four Settings switches
    (`settings_screen.dart`).
- **Binding copy rules (precheck C1–C7, spec AC 10):** the app's copy test
  (`test/app/copy_and_assets_test.dart`) scans every `store/*.md`, so the banned title
  words, banned names, venue and ticketing brands, arcade-hardware terms, landmarks and the old
  district word are deliberately **not** repeated in this file. Checked 2026-12-11 with
  `flutter test test/app/copy_and_assets_test.dart` (pass, after these files were written).
  No real game, character, studio, band, venue or brand is named or compared. The fictional
  act on the ticket is not named in the copy (its web check is still open, C1); it appears
  only on the ticket art (title screen, screenshot 08, and the in-game ticket sprite).
- **No claims the app does not meet.** No "best", "#1", "first", "unique", "ultimate",
  "addictive", "classic" or "hand-made" claims. No "kids" or "family" framing. "Fair chase"
  is backed by the AC 4 test, not by opinion.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description; other apps' listing.md, or concept.md where no listing exists;
full title for name ratios). Thresholds: 0.30 own portfolio, 0.40 store, name 0.85 (measured
2026-12-11):

| Compared with | Text cosine | Name ratio |
|---|---|---|
| boiler-shift listing (batch sibling) | 0.263 | 0.34 |
| meterless / float-rule listings | ≤ 0.196 | ≤ 0.25 |
| Other own listings (9 apps, incl. host-folio) | ≤ 0.130 | ≤ 0.38 |
| cable-harp concept.md (batch sibling, no listing yet) | 0.142 | n/a |
| Registry rows of other apps (all fields) | ≤ 0.058 | ≤ 0.28 |
| `research/competitors.csv` (8 rows; names not repeated here, the copy test bans some of them) | ≤ 0.118 | ≤ 0.35 |

All below the lines. The first draft scored 0.333 against Boiler Shift (REVIEW band) because
the rewarded-offer and ad-rules paragraphs followed the sibling's wording; both were rewritten
(0.263), which also keeps C7 (not templated from the siblings). Competitor rows are one-line
summaries, so treat those scores as indicative.

## Keywords

Primary: **pixel chase game** ·
Secondary: **retro pixel game**, **wind game**, **chase game offline**, **daily challenge
game**, **90s pixel game**

Research (2026-12-11, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (the suggest endpoints
  time out through the egress proxy; same as our other listings). Substitutes:
  `research/competitors.csv`, the precheck's store review and the registry keywords.
- The competitor rows in `research/competitors.csv` own the movement-genre phrases the
  precheck keeps us away from (C4). "Pixel chase" is open in that set; "pixel", "chase",
  "wind", "daily" and "offline" occur naturally in the description, never as a list.
- **Recheck before upload:** type the keywords into Play search on a device and adjust
  description wording (not the title) if a phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, ASSETS.md; 24-bit RGB): a pink-and-cream
  ticket mid-flip on dusk violet with three motion lines. No character, no vault (C2, C7).
  Checked and kept.
- Feature graphic 1024×500: `store/feature-graphic.png` (asset-art, ASSETS.md; 24-bit RGB).
  Checked and kept: a full-bleed Market Row street scene at dusk, the title printed on a big
  pink-and-cream ticket blowing across the top centre, laundry snapping between buildings,
  Tove small at lower left sprinting (not vaulting), faceless pedestrians. The scene is the
  whole ground and the title sits in it: not the dark-ground / text-left / icon-right layout.
  No ticket face, no band name in large type, no brand names.
- Phone screenshots, **1920×1080 landscape** (the game is landscape-locked; Play accepts
  landscape phone screenshots, 16:9, each side ≥ 1080 px), 24-bit PNG (no alpha), under
  `store/screenshots/`, in upload order:
  1. `01-tram-depot.png`: Chase 11 (Tram Depot), Tove on the rooftop lane, the ticket ahead
     over the street, gap meter 3.5 m, reach ring shown, controls in the gutters.
  2. `02-laundry-tell.png`: Chase 1, hint "Snapping laundry = gust coming", the ticket over
     the awnings.
  3. `03-lunge.png`: Chase 1, hint "Lunge!", the reach ring in front of Tove under the ticket.
  4. `04-caught.png`: the real Results card of that run: "Chase 1: caught!", ★★☆, time
     32.7 s, river left 219 m, score 2190, New best!, Menu / Retry / Next.
  5. `05-ferry-steps.png`: Chase 29 (Ferry Steps), Tove on the awning lane, the ticket
     fluttering ahead and above her, gap meter 7.4 m.
  6. `06-gust-ghost.png`: "Chase 14: it got away", the gust-ghost replay with 7 tells marked,
     Replay, Slow-mo ghost offer button, Menu, Retry.
  7. `07-district-map.png`: Market Row and Tram Depot with stars and best times on chases
     1–9, chase 10 open, 11–18 locked.
  8. `08-title.png`: Title with the ticket art, tagline, "Chase · Chase 10", District map,
     Daily Wind, Settings.
- Data in the shots: shipped chase files run by the real `ChaseSim` on the real `PlayScreen`
  and `FlyawayGame`, driven only by the game's own `ChaseBot` (the scripted player of the AC
  7/8 tests; chase 1 as a first-time player who lunges only on the hint), or, for 06, by
  holding Ease off until the ticket reaches the river and choosing Let it go. No sim state is
  set by hand. District map and Title use progress computed by the bot's own catches with the
  game's score formula. "Now" is fixed at 11 Dec 2026 19:00. No ad slot appears (ads never
  initialised). No brand names, no people other than Tove and faceless passers-by.
- How they are made: `app/test_store/store_screenshots_test.dart` (outside `test/`, so the QA
  suite is unchanged). It runs with `flutter run` on the headless flutter-tester device so real
  Roboto glyphs render; `test_store/make_store_fonts.py` (needs fontTools) first writes
  Roboto copies with "★" and "☆" from DejaVu Sans to `build/store_fonts/` (git-ignored, never
  shipped), for the District map tiles. All shots run inside one test, because the app's
  atlas futures are cached in statics and would not resolve in a second test's zone (sprites
  would fall back to letters). Regenerate from `apps/flyaway-ticket/app`:
  1. `python3 test_store/make_store_fonts.py` (once);
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 15 s);
  3. flatten to 24-bit PNG (renders are opaque, so lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in glob.glob('../store/screenshots/*.png')]"`.
  `flutter analyze test_store` is clean and `dart format` reports no change. No file under
  `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Play allows 2–8 phone screenshots: upload all 8.
- **Finding for QA (not a listing item):** on the Title screen at 731 × 411 dp the ticket art
  overlaps the end of the tagline line ("…before the river", screenshot 08), and the ticket's
  stub lines cross the last letter of the printed act name. Cosmetic; worth a look in the QA
  pass at small landscape sizes.

## Content rating (IARC questionnaire answers)
Category: Game (arcade). Violence: none (no fighting, no enemies, no pursuer; bumping into
passers-by, carts, pigeons or trams makes Tove stumble for 0.4 s, with no injury, no fall and
no death shown; the chase ends when the ticket lands in the river) · Fear: none · Sexuality:
none · Language: none · Controlled substances: none · Gambling: none (no simulated gambling,
no loot boxes, no random paid rewards; stars are earned by play; rewarded extras are opt-in
and cannot be stored) · Crude humour: none · User interaction: none (no chat, no
user-generated content, no multiplayer, no online leaderboards) · Shares location: no (the app
does not access device location; the ads SDK's IP-derived approximate location is declared in
Data safety) · Digital purchases: no · Contains ads: yes (max ad content rating PG via
`RequestConfiguration` in studio_core). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First release.
• Catch a runaway concert ticket before it reaches the river.
• Read laundry, smoke, awnings and leaves to see each gust coming.
• 30 chases in five districts, plus a new Daily Wind every day.
• A free gust-ghost replay shows the warnings you missed.
• 16-colour pixel art and an original chiptune. Plays offline.
```
328 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder items: Play Console (#1), privacy-policy
hosting (F-13 / #5), AdMob (#2, including the rewarded ad unit and the US-states message in
Privacy & messaging, see privacy policy) and support email (F-12 / #7), plus all ship gates
PASS. Release in a week with ≤ 3 releases and **not on the same day as Boiler Shift or Cable
Harp** (the other retro/pixel games of this batch), per the release spacing rule.

## Open items before `ready-to-publish`
0. **Done (8523df0 retune; screenshots regenerated in 5dab198).** Original note: the QA D1 rework changed this package. Before the retune the bot caught every chase in
   about 6–16 s, before or at the first gust, so the "Read the wind" and district paragraphs
   describe the designed loop more than the current tuning. After the retune: re-run the
   harness (screenshots 01–07 show bot runs, the caught card's time/stars/score and the map's
   stars and times are computed from them), re-check the description's district sentence and
   the star thresholds, and re-measure the counts. The wording itself stays true of the
   mechanics (tells precede every gust, AC 5; no rubber-banding, AC 4).
1. QA gate (handoff 03 asks: hand play of chases 1, 7, 13, 19, 25 and a Daily Wind; 60 fps
   profile; escaped Results on a small landscape phone; the Title overlap above), then
   compliance, uniqueness and legal all PASS. Uniqueness/legal: the web check of the
   fictional act's name (C1, spec open item) and a trademark search of "Flyaway Ticket" and
   "Flyaway Ticket: Pixel Chase". If the act is renamed, recapture screenshot 08 with the
   harness and have asset-art update the feature graphic.
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email and developer name: in this table and in `privacy-policy.md`.
4. Founder confirmation that the US-state section of `privacy-policy.md` is the approved
   Float Rule text (word for word; checked with a diff). It still depends on the AdMob
   US-states message (H2-3).
5. Real AdMob app, banner, interstitial and rewarded unit IDs injected in release CI.
6. Release manifest: QA records the merged permission list of the release build (app-ci
   run 47764919690, job release-manifest, succeeded) in `gates/qa.md`; `data-safety.md`
   assumes the same Google SDK set as Boiler Shift and must be re-checked against it.
7. If hand play changes difficulty wording (late districts, tram stumbles), revise only the
   description sentence about later districts.
