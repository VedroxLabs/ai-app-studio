---
gate: legal
app: boiler-shift
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-06
attempt: 2
---

# Legal gate: Boiler Shift (`boiler-shift`) (attempt 2)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

## Attempt 2 (2026-12-06, delta re-check)

Screened: HEAD 16eb952 (branch `claude/project-thread-o8otn6`). Delta since attempt 1
(7ccea06): only `store/listing.md` (commit 16eb952) and `gates/qa.md`. `app/`, `ASSETS.md`,
`store/privacy-policy.md`, `store/data-safety.md` and the graphics are unchanged, and the
working tree is clean for `apps/boiler-shift`.

### Verdict
**BLOCK on Founder items only.** D1 is fixed. No new studio defect. The only open items are
**H1-25, H1-26 and H2-13** (FOUNDER-INPUTS F-34, F-35, F-36), and none of them is recorded yet in
`studio/decisions/`.

| Area | Attempt 2 result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-25, H1-26** (unchanged; not re-searched, name unchanged) |
| 2. Assets | OK (unchanged) |
| 3. Dependencies | OK (`pubspec.lock` unchanged) |
| 4. Notices and credits | OK (unchanged) |
| 5. Privacy policy and data safety | OK, except **open [HUMAN] H2-13** (unchanged) |
| 6. Store copy | **OK: D1 closed** |
| 7. Open matters | OK (none) |

### D1 check (store copy)
- Full description now reads: "Thirty rooms, each a fixed layout built for this game from flat
  catwalks, ladders, drop-chutes and conveyor belts." Release notes: "30 fixed boiler-room
  shifts and an endless Overtime room." Both are true: the rooms are set layouts shipped as JSON
  (shift 1 laid out by hand, 2-30 and Overtime generated once by the seeded
  `tool/gen_rooms.py`), and neither line claims they were made by hand.
- A grep of `store/`, `app/lib` and `app/test` for `hand-made|handmade|hand-crafted|by hand`
  finds only the internal copy notes (which state the generation accurately) and one QA note.
  None of these is uploaded text.
- Lengths re-measured: full description 3,186/4,000, release notes 344/500, which match the
  counts in listing.md.
- `flutter test test/app/copy_and_assets_test.dart` passes (5/5; banned words, name, ASSETS.md
  coverage, test ad IDs only).
- No new brand names, superlatives or health, financial or legal claims were added.

### Notes (not defects)
- `studio/decisions/log.md` (2026-12-06 entry) still says "30 hand-made rooms". It is an
  internal log, not store copy, so it is not a gate item. The Orchestrator may want to correct
  it so the copy does not drift back.
- The working tree has uncommitted `platform-core` edits in `packages/studio_base` and
  `packages/studio_core` (localisable settings-tile labels; a configurable ad content rating
  that defaults to PG). They are not in HEAD, so they were not screened. The defaults keep the
  current behaviour. Once committed, a delta check of the "Open-source licences" tile and the max
  ad rating (PG in both policy files) is needed.

### Re-screen
Attempt 3 needs only the recorded outcomes of H1-25, H1-26 and H2-13, plus a delta check if
store, assets, `pubspec.lock`, the name or the shared packages change. If the Founder orders a
rename (fallback hero "Wenna"), the name search runs again.

---

# Attempt 1 (2026-12-06, kept for the record)

Screened: HEAD 7ccea06 (branch `claude/project-thread-o8otn6`; the store package is committed,
and compliance, uniqueness and QA are PASS). The working tree was clean for `apps/boiler-shift`
at the time of the screen. Inputs: `app/` (pubspec, `pubspec.lock`, `lib/`, `assets/`, `tool/`),
`ASSETS.md`, `research/characters.md`, `store/listing.md`, `store/privacy-policy.md`,
`store/data-safety.md`, store graphics, `gates/uniqueness-precheck.md`, `gates/uniqueness.md`.

## Verdict
**BLOCK.** There is one store-copy defect an agent can fix (D1, "hand-made" rooms). The rest are
the human items we hold for every app: the trademark databases the agent cannot search, a
written accept of the title and hero name, and confirmation of the US-state section. The BLOCK
stays until D1 is fixed and **H1-25, H1-26 and H2-13** are recorded.

| Area | Result |
|---|---|
| 1. Name and trademark ("Boiler Shift" / "Boiler Shift: Retro Arcade"; hero "Ebba Fenwick") | **Open [HUMAN] H1-25, H1-26.** No same-name game, app or mark found. Agent view: low risk. |
| 2. Assets: art, pixel font, SFX, music, rooms | OK (all original; the generators use only the Python standard library and Pillow) |
| 3. Dependencies | OK (114 hosted packages are BSD, MIT or Apache-2.0; no `dbus`, no copyleft) |
| 4. Notices and credits | OK |
| 5. Privacy policy and data safety | OK, except **open [HUMAN] H2-13** (US-state section, identical to approved text) |
| 6. Store copy | **BLOCK D1** ("hand-made" rooms) |
| 7. Open matters | OK (none) |

## 1. Name and trademark
### USPTO, WIPO, EUIPO/TMview: **not searched by the agent**
The databases cannot be reached by the agent: USPTO and TMview serve JavaScript shells and WIPO
serves a captcha, the same as for ghar-register and story-chair the same day. They move to
**[HUMAN] H1-25**. Evidence from public mirrors (trademark.justia.com, markinton.com,
trademarkelite.com, trademarkdir.com), found by web search on 2026-12-06:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| BOILER SHIFT | no record found | n/a | none |
| EBBA FENWICK | no record found | n/a | none |
| BOILER ROOM (Boiler Room (UK) Ltd, sn 99260597) | **pending**, filed 2025-06-30 | 9/25/38/41: downloadable recordings and software, streaming, entertainment events | A well-known DJ-streaming brand. It shares "Boiler" in classes 9/41, but the second word, the goods and the overall impression differ. Human to note |
| BOILING POINT, BOILING OVER, BOILER UP and similar | various | various | different words |
| FENWICK (Pure Fishing, reg. 0851374) | live | fishing rods | the surname only, different goods |
| FENWICK (Find A Way Media, reg. 6197346, Supplemental Register) | live | 35: tech marketing | different goods |
| FENWICK (individual owner, Westminster CA): 13 filings, mostly class 28 | 1 live (the HMG mark), the rest dead | toys and sporting goods | the agent could not tell which filing is live. Human to open |
| Fenwick Ltd (UK department store; precheck C1) | UK/EU marks not opened | retail | the reason "Fenwick" is kept out of the title and icon. Human to check UK IPO/EUIPO |

### Web and store
Searched 2026-12-06: `"Boiler Shift" game OR app OR trademark`, `"Ebba Fenwick"`,
`"BOILER" trademark video game class 9 OR class 41`, `FENWICK trademark USPTO class 9 OR class
28 OR class 41`. The uniqueness gates (2026-12-05/06) also searched `"Boiler Shift" game`,
`"Ebba Fenwick"` and `Ebba video game character protagonist`.
- **No game or app called "Boiler Shift".** The nearest are Blue Prince's in-game "Boiler
  Room", the A MAZE festival entry "Boiler Klub" (not a Play app) and the 1984 Novotrade boiler
  game (no name match).
- **"Ebba Fenwick":** only real historical people named Ebba and the Fenwick surname. There is
  no game, film or book character, and no celebrity of that full name. The uniqueness gate
  noted a minor non-player character named "Ebba" in an unrelated game wiki. A first name
  alone is not protectable.
- "Retro Arcade" is a generic genre phrase. "Steam" in the copy means water vapour, not Valve's
  STEAM brand.
- The name and character are not a famous brand, franchise or character, and there is no
  look-alike of Mario, Donkey Kong, the TF2 Engineer, Rosie or Bob the Builder (the
  characters.md rules were checked by the uniqueness gate in the built art).

### Agent assessment
"Boiler Shift" pairs two ordinary words and describes the game. The only nearby live/pending
mark in classes 9/41 is BOILER ROOM, which uses a different second word for different services.
"Fenwick" appears only as the hero's surname in the description and credits. It is not used as
a brand (not in the title, icon or graphics), so a retailer's or fishing-rod maker's marks are
a low risk. **Risk: low.** BLOCK until H1-25 and H1-26 are recorded, as for every app.

## 2. Assets
- Every file under `app/assets/` (74 files) has a row in `ASSETS.md`: 6 sprite sheets + 6 atlases
  (including the original "Shift 5x7" pixel font), `palette.json`, 2 icon pixel sources, 12 SFX
  and 10 whistle WAVs, the music WAV + its note-event JSON, and 31 room files (rows use ranges
  for whistle_01…10 and shift_01…30). The mipmaps, `bs_palette.dart`, the store icon and the
  regenerated feature graphic are listed too. All are "Original (studio)". **OK**
- **Provenance checked in the generators:** `art/tools/make_audio.py` imports only `json`,
  `math`, `random`, `struct`, `wave` and `pathlib`. The SFX and the "Night Shift Loop" chiptune
  are synthesised from square, pulse, triangle and LFSR-noise oscillators (seed 20261206). There
  are no samples, and the melody was composed by asset-art. `sprites.py`/`make_art.py` use
  `math` and Pillow (hand-placed pixels). `tool/gen_rooms.py` uses `json`, `random` and
  `pathlib`. No third-party fonts are bundled (Settings uses the system font). No AI-image or
  AI-audio tools were used. **OK**
- Character, icon and graphics: an original older-woman engineer with no hat, round glasses,
  orange gauntlets and a copper wrench. The icon is a gauge with no face or text. The feature
  graphic renders a shipped room with a "BOILER SHIFT" nameplate. No third-party marks.
  Housekeeping: the ASSETS.md staging note still says `app/` does not exist yet.

## 3. Dependencies
- `flutter pub deps --style=compact` was run on 2026-12-06 (Flutter 3.50.1, Dart 3.14.0), with
  LICENSEs classified from the pub cache. **114 hosted packages: 95 BSD, 15 MIT** (`flame`,
  `flame_audio`, `flame_test`, the audioplayers family, `node_preamble`, `ordered_set`,
  `synchronized`, `uuid`, `yaml`) **and 4 Apache-2.0** (`clock`, `fake_async`,
  `google_mobile_ads`, `material_color_utilities`). There is no MPL, GPL, AGPL, LGPL or
  unknown licence, and no `dbus`.
- `audioplayers_linux` links the system GStreamer (LGPL) on Linux desktop only. It is not part
  of an Android build, as recorded for meterless. Android native: AndroidX/Kotlin (Apache-2.0)
  and Play services ads. **OK**

## 4. Notices and credits
Settings → `StudioSettingsTiles` → "Open-source licences" (`showLicensePage`).
`registerStudioLicenses()` in `main.dart` adds the Material Icons CC BY 4.0 credit and licence
text, which matters because the app uses `Icons.*`. Settings → Credits names Ebba Fenwick and
says the sprites, font, music, SFX and rooms are original. It does not claim the icons, so it is
accurate. Optional: add "Material Icons by Google (CC BY 4.0)" to the Credits text. **OK**

## 5. Privacy policy and data safety
- `store/privacy-policy.md` follows the template. It names Google AdMob / the Google Mobile Ads
  SDK, links the partner-sites policy and Google's Privacy Policy, and uses the
  `{{SUPPORT_EMAIL}}` / `{{Developer name}}` placeholders. It covers UMP, US states and "not
  directed to children under 13" (16+), and it requests no permissions. **OK**
- It matches `store/data-safety.md`: the same five SDK data types (Collected and Shared); local
  stars, bests, settings and session count; Auto Backup; Reset progress; banners on
  Title/Shift select/Results, the interstitial rule (every 2nd shift, ≥ 180 s), two opt-in
  rewarded extras behind an offer sheet, no banner or interstitial in the first session (the
  wording compliance attempt 2 accepted). The max ad rating is PG in both files. **OK**
- **US-state section: word-for-word identical** to the float-rule text the Founder approved
  (diffed at 7ccea06). **[HUMAN] H2-13.** The app is English-only, so there is no translation.

## 6. Store copy
- No real game, studio, console or character names (a grep of the uploaded text blocks for
  classic game, platform and studio names found none). There are no "like [game]" comparisons
  and none of the precheck C5 banned words (the app's copy test enforces this). "best" occurs
  only in "best scores", the game's own stat. There are no "#1", "ultimate", "addictive" or
  "classic" claims, and no health, financial or legal claims. "Fenwick" appears once, as the
  hero's name in the description.
- **D1 (BLOCK, agent-fixable: growth-publisher).** The full description says "**Thirty
  hand-made rooms**", and the release notes say "**30 hand-made boiler-room shifts**". But
  ASSETS.md and the listing's own copy notes say that only shift 1 was laid out by hand. Shifts
  2–30 and Overtime are generated by `tool/gen_rooms.py` (seeded, deterministic). "Hand-made"
  therefore misstates how the content was made, which is a misleading-metadata risk. Fix both
  places, for example "Thirty rooms, each a fixed layout built for this game" / "30 fixed
  boiler-room shifts", and re-run the copy test.

## 7. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-25:** search USPTO, WIPO and TMview for `boiler shift`, `boilershift` and `ebba
  fenwick`. Scan live `BOILER` marks in classes 9/28/41: open BOILER ROOM sn 99260597. Scan live
  `FENWICK` marks in classes 9/28/41, including the Westminster CA class 28 portfolio and Fenwick
  Ltd's UK/EU marks (UK IPO, EUIPO). Save screenshots to `apps/boiler-shift/research/`.
- **H1-26:** accept "Boiler Shift" and the hero name "Ebba Fenwick" in writing (agent view: low
  risk), or order a rename (the fallback hero name "Wenna" would need the same check).
- **H2-13:** confirm the US-state section (identical to the approved float-rule text).

None of these is a §6.4 one-way door; no `/escalate`.

## Re-screen
Attempt 2 checks the D1 fix and the recorded outcomes of H1-25, H1-26 and H2-13. Otherwise a
delta check is enough (store, assets, `pubspec.lock`, name, hero name).
