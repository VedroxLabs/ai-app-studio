---
gate: legal
app: meterless
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-06
attempt: 2
---

# Legal gate: Meterless (`meterless`) (attempt 2)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit 5e66b2f (full screen). Inputs: `app/` (pubspec, `pubspec.lock`, `lib/`,
`assets/`, `test_store/`, `tool/`), `ASSETS.md`, `store/listing.md`, `store/privacy-policy.md`,
`store/data-safety.md`, `store/feature-graphic.png`, `store/icon-512.png`,
`gates/uniqueness-precheck.md`, `research/competitors.csv`.

## Attempt 2 (delta, 2026-12-06): rewarded-ad offer sheet
Screened: commit ede0315, delta against attempt 1 (5e66b2f). Changes: app code 9b6eb3e (new
`lib/features/ads/rewarded_offer.dart`, offer strings, Shoot and Contact-sheet wiring, tests),
and store copy e629b5f (`privacy-policy.md`, `data-safety.md`, `listing.md`).
- **Dependencies and assets: unchanged.** `git diff 5e66b2f ede0315` is empty for
  `pubspec.yaml`, `pubspec.lock`, `ASSETS.md`, `app/assets/` and `app/android/`. The new file
  imports only `material_ui` and the app's own strings. The attempt-1 licence result (113
  hosted packages, all BSD/MIT/Apache-2.0) still holds. **OK**
- **US-state section: still word-for-word identical** to the approved float-rule text (diffed
  again at ede0315). The policy edit is confined to the "Advertising" paragraph. **H2-8 still
  applies.**
- **Policy vs data safety: still match.** Both now say that each rewarded ad is preceded by an
  offer sheet (Watch ad / Not now) and that no ad is requested unless the player chooses Watch
  ad. No data type, recipient, permission, local-storage item or deletion route changed in
  either file. **OK**
- **Store copy:** the description now explains the offer sheet ("Not now costs nothing"). The
  quoted "Spot meter" label was removed from the description. Still no third-party brands, no
  superlatives, no health, financial or legal claims. The new in-app strings
  (`spotOffer`, `reshootOffer`) say "No setting is suggested" and make no claims. **OK**
- **Name and Founder items:** unchanged. H1-19, H1-20 and H2-8 (Founder list F-29, F-30, F-31)
  are not yet recorded in `studio/decisions/`, so the verdict stays **BLOCK (for human review
  only)**.

## Verdict (attempt 1, still valid)
**BLOCK (for human review). No agent-fixable defects were found.** The open items are the same
kind we hold for every app: the three trademark databases cannot be searched by the agent, the
name needs a written accept, and the US-state privacy section needs a one-line confirmation.
This BLOCK stays until a human records **H1-19, H1-20 and H2-8** (Founder list **F-29, F-30, F-31**). After the outcomes are
recorded, attempt 3 is expected to PASS unless the searches find a conflict.

| Area | Result |
|---|---|
| 1. Name and trademark ("Meterless" / "Meterless: Exposure by Eye") | **Open [HUMAN] H1-19, H1-20.** No "Meterless" app, mark or company found. Agent view: low risk. |
| 2. Assets and content (incl. generated SFX and store-only fonts) | OK |
| 3. Dependencies and in-app notices | OK (113 hosted packages, all BSD/MIT/Apache-2.0) |
| 4. Privacy policy and data safety | OK, except the US-state section: **open [HUMAN] H2-8** (identical to approved text) |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Meterless" / store title "Meterless: Exposure by Eye"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
Tried once each on 2026-12-06 for `meterless`, no workaround attempted: tmsearch.uspto.gov
returned only a JavaScript shell ("Trademark search", no results), branddb.wipo.int returned
binary data, and TMview refused the fetch tool (robots.txt unreachable). All three move to
**[HUMAN] H1-19**. Partial evidence from public mirrors of USPTO data (trademarks.justia.com,
markinton.com, trademarkelite.com, trademarkdir.com), found by web search on 2026-12-06:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| METERLESS | no record found | n/a | none |
| EXPOSURE BY EYE | no record found | n/a | none |
| METER (Meter, Inc., sn 99946624) | **pending**, filed 2026-07-17 | 9: networking hardware, downloadable network firmware | shares "meter" in class 9; different goods. Owner also has a 2021 METER registration and other pending METER filings (classes 9/35/37/38/40/42 across the portfolio) the agent could not open. Human to open |
| METER with design (METER Group, reg. 5956461, sn 87913880) | **live** (incontestable 2026-01-21) | 9: agricultural/lab sensors and data software | different goods. Human to note |
| METER.ME (Lamarr Inc., sn 97899191) | pending, suspended | 9/42: water telemetry | different goods and name |
| METER (sn 99218873) | dead (abandoned 2026-02-24) | 42: engineering/surveying | none |
| METER POCKET, METERPRO, METERSYS, METERDOG, UGLY METER and similar | various | measuring tools, utilities, novelty app | different names; none is METERLESS |

### Web and Google Play
Searched 2026-12-06: `"Meterless" app OR trademark OR game`, `"METERLESS" trademark USPTO`,
`"Meterless" Google Play OR App Store photography`, `"Exposure by Eye" app OR game OR book OR
trademark`, `"meterless" photography shooting without a light meter`, `"meterless" company OR
brand OR software -taxi`. The uniqueness pre-check (2026-12-05) also searched
`site:play.google.com "Meterless"`.
- **No app, tool, company or brand named "Meterless"** was found. Nearby store names are light
  meter tools ("Meterology", "Zone Meter", "FilmMeter", "myLightMeter", "Light Meter Classic")
  and taxi meters ("Meterly"). None is called "Meterless" and none is a game.
- "Meterless" is an ordinary film-photography term (forum threads on "shooting meterless",
  "why meterless cameras are important"). It describes the game, so it is weak as a mark both
  ways: low risk of conflict, and little protection for us.
- No "Exposure by Eye" app, book or mark was found. The subtitle is descriptive.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- "Meterless" is not a famous brand, celebrity, franchise or character, in any language known
  to the agent, and it is not a combination with a well-known mark.

### Agent assessment
The name is a hobby term. The only live or pending class 9 METER marks found cover networking
hardware, sensors and telemetry, not games or photography software. **Risk: low.** Under
"any doubt → don't ship", the name stays **BLOCK until H1-19 and H1-20 are recorded**, as for
every app.

## 2. Assets and content
- All 9 files under `app/assets/` have a row in `ASSETS.md` (3 icon SVGs, 3 WAV SFX,
  `scenes.json`, `rolls.json`, `notes.json`). The 15 launcher mipmaps, `ic_launcher.xml`,
  `mt_palette.dart`, `scene_style.dart`, `store/icon-512.png` and the 5 test goldens (not
  bundled) are also listed. All are "Original (studio)", with tool and author named. No
  AI-image tools and no third-party samples were used. **OK**
- SFX: generated by the studio's own script from the Python standard library (seed recorded).
  No samples. **OK**
- Content data: 26 scene archetypes using the public EV / sunny-16 table (facts), 50 rolls
  with generic titles (checked: no brand or franchise names), 19 field notes in original
  wording (read in full). Films ("Slide 100", "Colour Neg 400", "B&W 400", "Fast B&W 1600") and
  cameras ("box camera", "folder", "fast glass") are generic and labelled fictional. A grep of
  `lib/`, `assets/` and the listing for film, camera and photo-platform brands found none.
  **OK**
- Icon and feature graphic viewed: an aperture dial with sun glyph and a red index triangle
  (no lettering, no brand-like mark); the graphic shows the game's own contact-sheet frames
  and "Meterless". No third-party brands, no people. **OK**
- Material Icons font (SDK, CC BY 4.0): listed, and credited in-app (see 3). **OK**
- **Store-only fonts (`app/test_store/make_store_fonts.py`).** Same method as pinhole-bench:
  five glyphs (⅓ ⅔ ✓ ★ ☆) from system DejaVu Sans are copied into copies of the SDK's Roboto
  under `app/build/store_fonts/`. `git check-ignore` confirms `build/` is ignored
  (`app/.gitignore:33`); no `.ttf`/`.otf` is tracked in the app; the fonts are not in
  `pubspec.yaml` and never ship. Roboto is Apache-2.0 (modification allowed); DejaVu
  (Bitstream Vera licence + public-domain changes) allows adding glyphs to other fonts as long
  as the result is not named "Bitstream"/"Vera" (it keeps the name Roboto). Only the rendered
  PNG screenshots leave the repo. **OK**
- Housekeeping (not a gate item): the "Staging note" at the top of ASSETS.md still says
  `app/` does not exist yet. The note's own header says the staging was done on 2026-12-05;
  asset-art or game-builder may delete the stale paragraph and add one line for the
  build-time-only store-font tool.

## 3. Dependencies and notices
- `flutter pub deps --style=compact` run at 5e66b2f (Flutter 3.50.1, Dart 3.14.0). Each hosted
  package's LICENSE in the pub cache was classified (pub.dev shows the same files):
  **113 hosted packages: 95 BSD (2- or 3-clause), 14 MIT** (the audioplayers family, `flame`,
  `flame_test`, `ordered_set`, `synchronized`, `uuid`, `yaml`, `node_preamble`) and **4
  Apache-2.0** (`clock`, `fake_async`, `google_mobile_ads`, `material_color_utilities`). No
  MPL, GPL, AGPL, LGPL or unknown licence. Path packages `studio_core` and `studio_base` are
  our own; `flutter`, `flutter_localizations`, `flutter_web_plugins` and `sky_engine` are the
  SDK (BSD-3).
- Native side of the new dependency `audioplayers_android` 5.3.0: AndroidX core-ktx, Kotlin
  stdlib and kotlinx-coroutines (all Apache-2.0). `audioplayers_linux` links the system
  GStreamer (LGPL) on Linux desktop only; it is not part of an Android build. If a desktop
  build is ever made, that is a new screen.
- ASSETS.md lists the direct dependencies with licences and names the audioplayers
  sub-packages. **OK**
- In-app notices: Settings → `StudioSettingsTiles` → "Open-source licences"
  (`showLicensePage` in studio_base). `registerStudioLicenses()` is called in `main.dart` and
  adds the Material Icons CC BY 4.0 text. Settings → Credits says "Material Icons by Google,
  CC BY 4.0. Full licence texts are under Open-source licences." I ran
  `test/app/screens_test.dart` at 5e66b2f (it checks the "Open-source licences" tile):
  **6 passed**. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template. It names Google AdMob / Google
  Mobile Ads SDK and links the partner-sites policy and Google's Privacy Policy. Contact is the
  `{{SUPPORT_EMAIL}}` placeholder and the developer name is `{{Developer name}}`. It covers UMP
  consent (EEA/UK/CH), US-state "sale/sharing" (it does not claim "we do not sell"), and "not
  directed to children under 13" (target 16+). **OK**
- Matches `store/data-safety.md`: the same four SDK data groups (Collected and Shared), no
  developer collection, local-only data (stars, notes, daily results, sound/haptics, session
  count, UMP state; roll in progress in memory only), no app-declared permissions, Android
  backup, banner + interstitial + opt-in rewarded with nothing banner/interstitial in the
  first session, and the same deletion routes (Reset progress, clear storage, uninstall).
  **OK**
- US-state section: **word-for-word identical** to the float-rule text the Founder approved on
  2026-12-02 (diffed at 5e66b2f). **[HUMAN, H2-8]** applies, as for every app after the first.

## 5. Store copy
- Title "Meterless: Exposure by Eye" (26/30), short description, full description and release
  notes: no third-party brands, no film, camera, lens or competitor names, no comparative
  claims. "#1", "best", "first", "unique" do not occur; "only" and "most" appear only as
  factual limits; "Perfect" is the in-game grade name.
- "Sunny-16", "ISO" and "f/" are generic photographic terms, not marks.
- No health, financial or legal claims. "Meterless is a game. It gives no settings for a real
  camera and does not use your camera." is a proper disclaimer. The quoted "Spot meter" button
  label is a uniqueness-gate matter (wording rule B1), not a legal one. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-19:** USPTO, WIPO and TMview searches for `meterless`, `meter less` and
  `exposure by eye`, plus a scan of live `meter` marks in classes 9/28/41. Open the Meter, Inc.
  METER filings (sn 99946624 and the others) and METER reg. 5956461. Save screenshots to
  `apps/meterless/research/`.
- **H1-20:** accept "Meterless" in writing (agent view: low risk), or order a rename. If
  renamed, the uniqueness and legal gates re-run on the new name.
- **H2-8:** confirm the US-state section of this app's privacy policy (identical to the
  approved float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 3 will check the recorded outcomes of H1-19, H1-20 and H2-8. Everything else only needs
a delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name
change.
