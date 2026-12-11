---
gate: legal
app: flyaway-ticket
verdict: BLOCK on Founder items only
reviewer: legal-screen
date: 2026-12-11
attempt: 2
---

# Legal gate: Flyaway Ticket (`flyaway-ticket`) (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: HEAD cc0579c on `claude/project-thread-o8otn6`; app 5dab198, store 405544b/ab8dc0e.
The working tree has uncommitted edits elsewhere (host-folio, `packages/`) and a modified
`store/listing.md` for this app; it was read as it stands on disk. Title "Flyaway Ticket: Pixel
Chase"; hero "Tove Rundle"; fictional act "Quillfen". QA attempt 1 was FAIL (D1, D2; fixes in
8523df0, re-test pending); that is QA's gate, not this one.

## Verdict
**BLOCK.** One studio defect an agent can fix (**D1**, Material Icons credit) plus the Founder
items we hold for every app. When D1 is fixed and **H1-33, H1-34 and H2-17** (FOUNDER-INPUTS
F-48, F-49, F-50) are recorded, this becomes "BLOCK on Founder items only" until the Founder
answers.

| Area | Result |
|---|---|
| 1. Name and trademark ("Flyaway Ticket", "Flyaway Ticket: Pixel Chase", hero "Tove Rundle", act "Quillfen") | **Open [HUMAN] H1-33, H1-34.** No same-name game, app or live mark found by web search. Agent view: low to moderate (the single word FLYAWAY has had class 9/41 filings) |
| 2. Assets, fonts, music provenance | **BLOCK D1** (Material Icons row missing in ASSETS.md); otherwise OK |
| 3. Dependencies | OK |
| 4. Notices and credits | **BLOCK D1** (Settings → Credits does not credit Material Icons) |
| 5. Privacy policy and data safety | OK, except **open [HUMAN] H2-17** (US-state section, identical to approved text) |
| 6. Store copy | OK |
| 7. Open matters | OK (none) |

## Studio defect D1 (for game-builder; studio standard since Ghar Register D1)
The app uses `Icons.*` (Settings: `music_note`, `volume_up`, `vibration`) and `pubspec.yaml` has
`uses-material-design: true`, so the Flutter SDK's Material Icons font
(`MaterialIcons-Regular.otf`, Google, CC BY 4.0) is bundled. Two gaps:
1. **Settings → Credits** (`Strings.creditsBody` in `app/lib/app/strings.dart`) does not name
   Material Icons, Google or CC BY 4.0. The licence page does carry the credit
   (`registerStudioLicenses()` in `main.dart`), but the studio standard is a credit in Credits
   too. Add one line, for example "Icons: Material Icons by Google (CC BY 4.0), plus original
   studio drawings."
2. **ASSETS.md** has no row for the Material Icons font, and its closing line says "No CC-BY
   credit is needed", which is not true. Add the Ghar Register row (Flutter SDK
   `MaterialIcons-Regular.otf`, Google, CC BY 4.0) and fix the line.
Add a test like Ghar Register's "credits (legal D1)" group. Then re-run this screen as a delta
check.

## 1. Name and trademark
### USPTO, WIPO, EUIPO/TMview: **not searched by the agent**
Official databases cannot be reached or give no results to an agent. They move to **[HUMAN]
H1-33**. Evidence from public mirrors and web search, 2026-12-11:

| Mark / search | Status | Relevance |
|---|---|---|
| `"Flyaway Ticket" game OR app OR trademark` | no game, app or mark of that name | none. Hits were FLYING TICKETS, FLAPPY TICKETS, FLYCKET (an iOS app), FLYTIXX and similar, all different words |
| FLYAWAY (Decathlon, IR 79082818, classes 9/18/25/28/35/41) | **dead** (international registration cancelled 2020-03-19) | the closest mark in classes 9, 28 and 41, but not live. A human should confirm no renewal or newer filing |
| FLYAWAY (Vikua Inc., reg. 87923961, class 36) | **dead** (cancelled 2025-07-18) | financial help for plane tickets; different goods |
| FLY AWAY (Flyaway Licensing Inc., reg. 1355251, class 41 air-floatation rides) | **dead** (cancelled 1992) | different services |
| "Flyaway" / "Fly Away" apps on Play and the App Store | several, with different developers and different gameplay (for example "Fly Away – Puzzle Escape", "FLY&AWAY") | the single word is used by others; the two-word name "Flyaway Ticket" is not. Human to check Play search |
| `"Quillfen" band OR artist OR music OR trademark` | nothing named Quillfen found | agrees with the 2026-12-07 check in `research/characters.md`, which also found "Quillfen Hollow Inc." (a New York company filing) and a jacket product name at a retailer. Neither is a band or a game. The name appears only as printed text on the in-game ticket |
| `"Tove Rundle"` | no character or person of that name | "Tove" is the protagonist of the unrelated game Röki (2020). A shared common first name is not protectable, and the surname is different, but a human may want to note it |

"Flyaway" is an ordinary compound word and "ticket" is generic. Rights in the combination are
narrow both ways. The residual risk is a live FLYAWAY / FLY AWAY / FLYWAY mark in class 9, 28 or
41 that only the official databases (and the UK/EU registers) can show. Not a famous brand,
franchise or character in any language. **Agent view: low to moderate.** BLOCK on this item
until H1-33 and H1-34 are recorded.

## 2. Assets, fonts, music provenance
- All 72 files under `app/assets/` have a row in `ASSETS.md` (checked by script: every file
  matched by name or range; rows use ranges for `chase_01…30` and the `sfx_*` / `music_*`
  sets). Every row is "Original (studio)". Mipmaps, theme Dart files, store icon and feature
  graphic are listed too. **OK**
- **Fonts:** "Ticket 5x7" is an original pixel font drawn in `art/tools/px.py`. No third-party
  font file is bundled. **OK**
- **Music and sample provenance:** "Dusk Errand" (three tempo variants) and all SFX are rendered
  by `scripts/chiptune.py` from `audio/sounds.json`, written by `audio/compose.py`; melody,
  harmony, bass and drums were composed by asset-art. No samples, no recording, no AI audio or
  AI image tool. **OK**
- Character and graphics: an original record-shop clerk in a colour-block windbreaker;
  faceless pedestrians; fictional districts with no logo, venue, real landmark or tram number.
  The ticket carries only the fictional act "QUILLFEN · 9 PM". No third-party marks. **OK**
- **D1** (above): the Material Icons font is bundled but has no ASSETS.md row.

## 3. Dependencies
`pubspec.lock` lists **114 hosted packages**: **95 BSD, 15 MIT and 4 Apache-2.0**
(`clock`, `fake_async`, `google_mobile_ads`, `material_color_utilities`), read from the LICENSE
files in the pub cache on 2026-12-11. The set is identical to Boiler Shift's. No GPL, AGPL,
LGPL, MPL or unknown licence, and no `dbus`. `audioplayers_linux` (GStreamer, LGPL) is Linux
desktop only, not in an Android build. **OK**

## 4. Notices and credits
Settings → "Open-source licences" (`showLicensePage`, studio settings tiles) and
`registerStudioLicenses()` in `main.dart` list the Material Icons CC BY 4.0 text. Settings →
Credits says the sprites, tiles, font, music, SFX and chases are original studio work. That is
accurate but **does not credit Material Icons: D1**.

## 5. Privacy policy and data safety
- `store/privacy-policy.md` exists, follows the template, names Google AdMob and the Google
  Mobile Ads SDK, links the partner-sites policy and Google's Privacy Policy, has the
  `{{SUPPORT_EMAIL}}` and `{{Developer name}}` placeholders, covers UMP consent, US states,
  Auto Backup and "not directed to children under 13" (16+). It also states that Daily Wind
  uses the phone's date and keeps the day's best time locally. **OK**
- It matches `store/data-safety.md`: the same SDK data types (Collected and Shared, recipient
  Google), local stars, bests, Daily Wind time and settings, banners on Title/District
  map/Results, the interstitial rule (every 3rd chase, at least 180 s, never in the first
  session), two opt-in rewarded extras behind an offer sheet, and max ad rating PG. **OK**
- **US-state section is word for word identical** to the Float Rule text the Founder approved
  (checked with a script). **[HUMAN] H2-17**
- The draft-status box at the top of the policy must be removed before publishing.

## 6. Store copy (`store/listing.md`, as on disk)
- No third-party brand, game, studio, band, venue or ticketing brand is named. The fictional act
  is not named in the copy. No comparisons.
- No "hand-made", "#1", "best", "ultimate", "addictive" or "classic" claims in the uploaded
  text. The chases are "made by our studio for this game", which is accurate: they were
  generated once by `tool/gen_chases.dart` and ship as fixed files. "Fair chase" is backed by
  the AC 4 test. "Left alone, the ticket reaches the river in 45 to 90 seconds" is backed by the
  AC 7 content test. No health, financial or legal claims.
- "Pixel Chase" and "Daily Wind" are descriptive. The release notes make no claims beyond the
  above. **OK**
- Note for the Orchestrator: QA's retune (8523df0) changed difficulty. The listing's "Open
  items" say the district sentence and star thresholds were re-checked in 5dab198. If QA or
  hand play changes the numbers again, the copy needs a delta check here.

## 7. Open matters
No takedown, complaint or legal threat is recorded for this app or name. **OK**

## Founder items (added to the first-release checklist and FOUNDER-INPUTS)
- **H1-33 / F-48:** USPTO, WIPO, TMview (and UK IPO) searches for "flyaway ticket", "flyaway",
  "fly away" and "quillfen", classes 9, 28, 41, and open Decathlon's FLYAWAY (IR 79082818) to
  confirm it is dead.
- **H1-34 / F-49:** accept "Flyaway Ticket: Pixel Chase", the hero name "Tove Rundle" and the
  fictional act "Quillfen", or order a rename.
- **H2-17 / F-50:** confirm the US-state section of the privacy policy (identical to approved).

## Re-screen
Attempt 2 needs: D1 fixed (Credits line, ASSETS.md row, test), a delta check if the store files,
`pubspec.lock`, assets, difficulty numbers or the name change after the QA re-test, and the
recorded outcomes of H1-33, H1-34 and H2-17.

---

# Attempt 2 (delta, 2026-12-11)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.

## Verdict
**BLOCK on Founder items only.** D1 is closed. Open: H1-33, H1-34, H2-17 (FOUNDER-INPUTS F-48..F-50); the
trademark databases and US-state privacy text can only be closed by the Founder or counsel.

## Checks
- **D1 fixed** (9cb8ebd): `Strings.creditsBody` now says "Icons: Material Icons by Google (CC BY 4.0)"; ASSETS.md has the Material Icons font row (Google, CC BY 4.0, credited in Credits and under Open-source licences) and the closing line no longer says "No CC-BY credit is needed"; a credits widget test was added. Verified from the diff. I did not run flutter test here.
- **Nothing else shipped or uploaded changed:** `git diff 49e2b96..HEAD` for the app shows only ASSETS.md, `strings.dart`, `screens_test.dart` and the gate file. `app/assets/`, `pubspec.yaml`, `pubspec.lock` and `store/` have no commits after the attempt-1 screen (last store commit 83a3432 predates it). Name, hero, assets, dependencies, privacy policy, data safety and store copy findings from attempt 1 stand.
- **Commit 330f3af (studio_base/studio_core):** adds AdContentRating (default PG), Hindi settings labels (including the "Open-source licences" tile text, still shown), and a validate_repo filename check. No new package, dependency, asset or font; the licence tile and `registerStudioLicenses()` are kept; defaults keep behaviour (max ad rating PG matches data-safety). No new licence or credits issue.

## Founder items (unchanged)
H1-33, H1-34, H2-17 (FOUNDER-INPUTS F-48..F-50).
