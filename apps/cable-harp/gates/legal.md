---
gate: legal
app: cable-harp
verdict: BLOCK on Founder items only
reviewer: legal-screen
date: 2026-12-11
attempt: 2
---

# Legal gate: Cable Harp (`cable-harp`) (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: HEAD cc0579c on `claude/project-thread-o8otn6`; app 419177d, store 992c157. The working
tree has uncommitted edits elsewhere (host-folio, `packages/`), none under `apps/cable-harp/app`
or `ASSETS.md`. `store/listing.md` shows as modified in the tree at screening time; it was read
as it stands on disk. Title "Cable Harp: Swing Melodies"; hero "Halvard Nye". QA is FAIL (D1,
audio-player leak, fix in 419177d, re-test pending); that is QA's gate, not this one.

## Verdict
**BLOCK.** One studio defect an agent can fix (**D1**, Material Icons credit) plus the Founder
items we hold for every app. When D1 is fixed and **H1-31, H1-32 and H2-16** (FOUNDER-INPUTS
F-45, F-46, F-47) are recorded, this becomes "BLOCK on Founder items only" until the Founder
answers.

| Area | Result |
|---|---|
| 1. Name and trademark ("Cable Harp", "Cable Harp: Swing Melodies", hero "Halvard Nye") | **Open [HUMAN] H1-31, H1-32.** No same-name game, app or mark found by web search. Agent view: low risk |
| 2. Assets, fonts, music provenance | **BLOCK D1** (Material Icons row missing in ASSETS.md); otherwise OK |
| 3. Dependencies | OK |
| 4. Notices and credits | **BLOCK D1** (Settings → Credits does not credit Material Icons) |
| 5. Privacy policy and data safety | OK, except **open [HUMAN] H2-16** (US-state section, identical to approved text) |
| 6. Store copy | OK |
| 7. Open matters | OK (none) |

## Studio defect D1 (for game-builder; studio standard since Ghar Register D1)
The app uses `Icons.*` (title screen: `play_arrow`, `map_outlined`, `library_music_outlined`) and
`pubspec.yaml` has `uses-material-design: true`, so the Flutter SDK's Material Icons font
(`MaterialIcons-Regular.otf`, Google, CC BY 4.0) is bundled. Two gaps:
1. **Settings → Credits** (`Strings.creditsBody` in `app/lib/app/strings.dart`) does not name
   Material Icons, Google or CC BY 4.0. It says only that open-source licences are under
   Licences. The licence page does carry the credit (`registerStudioLicenses()` is called in
   `main.dart`), but the studio standard is a credit in Credits too. Add one line, for example
   "Icons: Material Icons by Google (CC BY 4.0), plus original studio drawings." Do not claim
   all icons as original.
2. **ASSETS.md** has no row for the Material Icons font, and its closing line says "No CC-BY
   credit is needed", which is not true. Add the row used by Ghar Register (Flutter SDK
   `MaterialIcons-Regular.otf` via `uses-material-design`, Google, CC BY 4.0, credited in
   Credits and under Open-source licences) and fix the line.
Add a test like Ghar Register's "credits (legal D1)" group (Credits widget shows Material Icons,
Google, CC BY 4.0). Then re-run this screen as a delta check.

## 1. Name and trademark
### USPTO, WIPO, EUIPO/TMview: **not searched by the agent**
Official databases cannot be reached or give no results to an agent (JavaScript shells, captcha),
as for every earlier app. They move to **[HUMAN] H1-31**. Evidence from public mirrors
(trademark.justia.com, markinton.com) and web search, 2026-12-11:

| Search | Result |
|---|---|
| `"Cable Harp" game OR app OR trademark` | No app, game or mark named "Cable Harp". Hits were generic CABLE marks (CABLE, CABLE GUYS, CABLE UP), the iOS puzzle apps "Cable Jam" and "Cable Fever", and an unrelated H.A.R.P. mark. None is the same or confusingly similar to the two-word name |
| `"Cable Harp" OR "CableHarp" Android game OR instrument OR "Google Play"` | No such app. Many generic harp-instrument and harp-simulator apps (class 9 music apps), none named Cable Harp |
| `"Halvard Nye" character OR game` | No character or person of that name. Only the first name "Halvard"/"Hallvard" in unrelated games (Banner Saga, a VGG entry, a roleplay file). A first name alone is not protectable |

"Cable" and "harp" are ordinary words, and together they describe the game (suspension cables
played like harp strings). Rights in the phrase are narrow both ways. The risk is that a live
CABLE- or HARP-formative mark in class 9/28/41 reads as similar, which only the official
databases can settle. Not a famous brand, franchise or character in any language. The earlier
uniqueness review found no similar game (the 1983 rope-and-bell game is avoided by design, see
`research/characters.md`). **Agent view: low risk.** BLOCK on this item until H1-31 and H1-32
are recorded.

## 2. Assets, fonts, music provenance
- All 220 files under `app/assets/` (11 images and atlases, 2 icon sources, 175 WAVs, 31
  level files, `palette.json`) have a row in `ASSETS.md` (rows use ranges for `pluck_*`,
  `chord_*`, `whistle_*`, `span_01…30`). Every row is "Original (studio)". The mipmaps, palette
  Dart file, store icon and feature graphic are listed too. **OK**
- **Fonts:** "Harp 5x7" is an original pixel font drawn in `art/tools/px.py`; Settings and legal
  screens use the system font. No third-party font file is bundled. **OK**
- **Music and sample provenance:** ASSETS.md and the credits say the notes, chords, whistle,
  loops and SFX are rendered by `scripts/chiptune.py` from `audio/sounds.json`, written by
  `audio/compose.py` (the 8-bar bass-and-drum grooves are studio compositions in major
  pentatonic, Dorian and Mixolydian, with no melody). No samples, no recording, no AI audio or
  AI image tool. Scales are not copyrightable. **OK**
- Character, icon and graphics: an original stocky rigger in a jumper and beanie, no bell, no
  rope-and-castle motif, a fictional bridge with no real landmark. No third-party marks or
  text. **OK**
- **D1** (above): the Material Icons font is bundled but has no ASSETS.md row.

## 3. Dependencies
`pubspec.lock` (build be6d186 and later; unchanged since) lists **119 hosted packages**.
Licences were read from the LICENSE files in the pub cache on 2026-12-11: **100 BSD, 15 MIT and
4 Apache-2.0** (`clock`, `fake_async`, `google_mobile_ads`, `material_color_utilities`). No GPL,
AGPL, LGPL, MPL or unknown licence, and no `dbus`. Compared with Boiler Shift, the new packages
are `share_plus` 13.3.1 and `share_plus_platform_interface` (BSD-3-Clause), `cross_file`,
`ffi_leak_tracker` and `win32` (all BSD, the last for Windows only). `audioplayers_linux` links
GStreamer (LGPL) on Linux desktop only, not in an Android build, as for earlier games.
**OK**

## 4. Notices and credits
Settings → "Open-source licences" (`showLicensePage`, from the studio settings tiles) and
`registerStudioLicenses()` in `main.dart` list the Material Icons CC BY 4.0 text. Settings →
Credits (key `credits-tile`) says the art, font, music and notes are original studio work, "no
samples". That is accurate but **does not credit Material Icons: D1**.

## 5. Privacy policy and data safety
- `store/privacy-policy.md` exists, follows the template, names Google AdMob and the Google
  Mobile Ads SDK, links the partner-sites policy and Google's Privacy Policy, has the
  `{{SUPPORT_EMAIL}}` and `{{Developer name}}` placeholders, covers UMP consent, US states,
  Auto Backup and "not directed to children under 13" (16+), and says no permission is
  requested. **OK**
- It matches `store/data-safety.md`: the same SDK data types (Collected and Shared, recipient
  Google), local stars, bests, kept melodies and settings, the Share WAV user-initiated
  transfer, banners on Title/Bridge map/Melodies, the interstitial rule (every 2nd span, at
  least 180 s, never in the first session, never after sharing), two opt-in rewarded extras
  behind an offer sheet, and max ad rating PG. **OK**
- **US-state section is word for word identical** to the Float Rule text the Founder approved
  (checked with a script against float-rule and round-repeat). **[HUMAN] H2-16**
- The draft-status box at the top of the policy must be removed before publishing (it says so).

## 6. Store copy (`store/listing.md`, as on disk)
- No third-party brand, game, studio, band or bridge names; no comparisons. Hero named once as
  "Halvard Nye, the rigger you play".
- A search for `hand-made|handmade|by hand|#1|ultimate|addictive|classic|best` in the uploaded
  text blocks finds none. The spans are described as "made by our studio for this game", which
  is accurate: they were generated once by `tool/make_spans.dart` with fixed seeds. The only
  "hand" hits are internal copy notes that say so. "Best" occurs only in the game's own stats in
  the screenshot descriptions, not in claims.
- "Every note, chord and loop generated from our own note data, with no samples" is true (see
  section 2). No health, financial or legal claims. No "free" claim beyond "Free to play,
  supported by ads", which is accurate (no purchases). No claim about latency.
- Release notes: no claims beyond the above. **OK**

## 7. Open matters
No takedown, complaint or legal threat is recorded for this app or name. **OK**

## Founder items (added to the first-release checklist and FOUNDER-INPUTS)
- **H1-31 / F-45:** USPTO, WIPO and TMview searches for "cable harp" and "halvard nye", classes 9,
  28, 41 (and 15 for musical instruments), plus live CABLE- and HARP-formative marks.
- **H1-32 / F-46:** accept "Cable Harp: Swing Melodies" and the hero name "Halvard Nye", or
  order a rename.
- **H2-16 / F-47:** confirm the US-state section of the privacy policy (identical to approved).

## Re-screen
Attempt 2 needs: D1 fixed (Credits line, ASSETS.md row, test), a delta check if the store files,
`pubspec.lock`, assets or the name change after the QA re-test, and the recorded outcomes of
H1-31, H1-32 and H2-16.

---

# Attempt 2 (delta, 2026-12-11)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.

## Verdict
**BLOCK on Founder items only.** D1 is closed. Open: H1-31, H1-32, H2-16 (FOUNDER-INPUTS F-45..F-47); the
trademark databases and US-state privacy text can only be closed by the Founder or counsel.

## Checks
- **D1 fixed** (46effc5): `Strings.creditsBody` now says "Icons: Material Icons by Google (CC BY 4.0)", plus original studio drawings; ASSETS.md has the Material Icons font row (Google, CC BY 4.0, credited in Credits and under Open-source licences) and the closing line no longer says "No CC-BY credit is needed"; a credits widget test was added. Verified from the diff. I did not run flutter test here.
- **Nothing else shipped or uploaded changed:** `git diff 49e2b96..HEAD` for the app shows only ASSETS.md, `strings.dart`, `screens_test.dart` and the gate file. `app/assets/`, `pubspec.yaml`, `pubspec.lock` and `store/` have no commits after the attempt-1 screen (last store commit 83a3432 predates it). Name, hero, assets, dependencies, privacy policy, data safety and store copy findings from attempt 1 stand.
- **Commit 330f3af (studio_base/studio_core):** adds AdContentRating (default PG), Hindi settings labels (including the "Open-source licences" tile text, still shown), and a validate_repo filename check. No new package, dependency, asset or font; the licence tile and `registerStudioLicenses()` are kept; defaults keep behaviour (max ad rating PG matches data-safety). No new licence or credits issue.

## Founder items (unchanged)
H1-31, H1-32, H2-16 (FOUNDER-INPUTS F-45..F-47).
