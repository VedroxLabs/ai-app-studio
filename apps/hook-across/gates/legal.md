---
gate: legal
app: hook-across
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-04
attempt: 1
---

# Legal gate: Hook Across (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit 754438a. Inputs: `app/`, `ASSETS.md`, `store/listing.md`,
`store/privacy-policy.md`, `store/data-safety.md`. (The working tree also had an untracked
`gates/compliance.md` from another gate; I did not use or change it.)

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** This BLOCK stays until a
human records the outcomes of H1-11, H1-12 and H2-5 (see "Human items" below and
`studio/decisions/2026-12-02-founder-checklist-first-release.md`). No agent rework can clear it.
After the human outcomes are recorded, a delta re-screen (attempt 2) is expected to PASS, unless
the human searches find a conflict or the name is changed.

The Founder's 2026-12-02 answers covered the three apps named in the checklist at the time. They
do not cover this app's name or policy file.

| Area | Result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-11, H1-12.** No "Hook Across" app or mark found; database searches not completed by the agent. |
| 2. Assets and content (icon, `terms.json`, `example_pattern.txt`, store graphics and store-only fonts) | OK |
| 3. Dependencies and in-app notices (incl. path_provider) | OK |
| 4. Privacy policy and data safety | OK, except the US-state section, which is **open [HUMAN] H2-5** (identical to approved text) |
| 5. Store copy, incl. the "patterns you own" sentence | OK (sentence confirmed as written) |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Hook Across" / store title "Hook Across: US or UK Crochet?"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
As for float-rule and round-repeat: the USPTO search API was refused by the agent's tool
permissions, and WIPO and TMview block automated clients. I did not retry or work around either
block. All three move to **[HUMAN] H1-11**. Partial evidence from public mirrors of USPTO and UK
IPO data (trademarks.justia.com, ipo.gov.uk journal), found by web search on 2026-12-04:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| HOOK ACROSS | no record found | n/a | none |
| HAPPILY HOOKED (sn 90365834) | live, registered 2021 | class 41: online crochet magazine; online crochet community (also class 42) | **same niche**; shares only the generic word root "hook". Human to note (H1-11) |
| HOOK (Hook Media, Inc.; UK00004197447, US priority from sn 98837843 and 4 others) | pending | classes 9/38/41/42/45: music and video software and content | different goods; human to note |
| HOOK (Navico; reg. 5250295) | live | class 9: fishfinders, sonar and their display software | different goods |
| HOOK (sn 88367863, reg. 6005474) | live | class 42: SaaS for guest tracking | outside 9/28/41 |
| I'M HOOKED (sn 98939221) | pending | class 26: crochet hooks, knitting kits | outside 9/28/41 |
| HOOKS & NEEDLES (sn 98312618) | pending | class 23: yarn | outside 9/28/41 |
| HOOK (sn 85506898) | **cancelled** 2020 | class 20 | none |
| HOOKED ON CROCHET! (sn 74352303), HOOK WITH A TWIST (sn 87390003) | details not retrievable | likely crochet publications | human scan in H1-11 covers these |

### Web and Google Play
Searched 2026-12-04: `"Hook Across" app crochet`, `"Hook Across" app OR game OR brand`,
`"HOOK ACROSS" trademark`, `US UK crochet terms converter app Google Play`,
`"HOOKED" trademark crochet OR yarn class 9 OR 41`.
- **No app, tool or brand named "Hook Across"** was found.
- "Hook" is crowded in both crochet apps and games. Crochet: "Hooked - Crochet & Knitting" (iOS,
  individual developer; a row counter and pattern suite that also has a US/UK term switch),
  "Hooklings", "HookPlan". Games: "Hook Through" (iOS puzzle, Wuhan Zhongmeng), "Hook Ready",
  "Hook Rush", "Hook Jam", "Hook and Smash". The closest in market and function is "Hooked"
  (shared root, same niche). I found no registered mark for it, and "hook" names the crochet tool
  itself, so it is weak as a mark in this niche.
- The subtitle "US or UK Crochet?" is purely descriptive. "US" and "UK" are country names used
  descriptively, not as brands.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- The name is not a famous brand, celebrity, franchise or character.

**Agent assessment:** I found no identical or confusingly similar live mark in classes 9/28/41,
and I rate the risk as low. However, the three databases have not been searched, and there is a
live class-41 crochet mark built on "hooked". Under "any doubt → don't ship": **Name verdict:
BLOCK until H1-11 and H1-12 are recorded.** A rename is a two-way door owned by the
Orchestrator, and it is cheap before launch.

## 2. Assets and content
- **Coverage:** all 5 files under `app/assets/` have rows in ASSETS.md (`terms.json`,
  `example_pattern.txt` and the 3 icon SVGs). So do the 15 launcher PNGs,
  `mipmap-anydpi-v26/ic_launcher.xml` (its monochrome layer reuses the foreground),
  `store/icon-512.png`, the feature graphic, all 8 screenshots and the Material Icons font
  (CC BY 4.0). Apart from these, `android/.../res` holds only Flutter's template
  `launch_background.xml` and `styles.xml`. `pubspec.yaml` bundles only `terms.json` and
  `example_pattern.txt`, and no fonts. **OK**
- **Icon:** the SVGs contain no `<text>`, `<image>`, font or external reference. The "sc"/"dc"
  lettering is drawn as paths; the only "font" match is an SVG comment saying so. I re-rendered
  foreground and background with cairosvg at all 5 densities, and they match the shipped PNGs
  pixel for pixel (mean difference 0.0). There are no flags. **OK**
- **`assets/terms.json` (glossary and conversion data):** 60 term rows, 21 hook sizes and
  detection lists. I read every note. The content is:
  - US/UK term pairs, hook-size equivalents (mm, US letter and number, old UK number) and
    yarn-weight names. These are public facts. A factual table like this is not protected
    expression, and its selection is the obvious, complete one for the subject.
  - One- or two-sentence notes in plain studio wording (for example "Two wraps before inserting
    the hook.", "A Christmas stocking is left alone."). None reads like a quotation, and the file
    names no book, chart, publisher or designer as its source. The `about` field states "Original
    studio wording based on public facts". The spec ("Source: original (no pattern text from third
    parties)") and concept ("glossary is our own wording") agree.
  - Yarn notes cite "CYC 3/5/6/7", the Craft Yarn Council's standard weight numbers. That is a
    factual, nominative reference inside the app, not a claim of affiliation, and it is not in
    the store copy. No CYC weight symbols or artwork are used. **OK**
- **`assets/example_pattern.txt` ("Lilac Ripple Coaster"):** a 6-round coaster of 13 lines using
  basic stitch sequences (ring, rounds of tr and htr increases, miss-and-shell round, finishing
  line). It is labelled original in ASSETS.md and the Credits text. It names no designer,
  publisher or source, and its structure is the generic construction of a round coaster. I see no
  sign it is copied from a published book or chart. **OK**
- **Screenshot-only pattern text:** the harness snippets in `test_store/store_screenshots_test.dart`
  ("Mint Shell Edging", 3 rows of a basic 5-dc shell edging, and a 3-round mixed-terms sample)
  are short, generic and marked as written for the screenshots. **OK**
- **Screenshots and feature graphic:** rendered from the app's own screens. I viewed the feature
  graphic, 02 and 08: they show only the app UI, the bundled example and the original icon, with
  no third-party brands or ad creatives. **OK**
- **Store-only fonts (Roboto plus DejaVu arrow glyphs):**
  - Roboto comes from the Flutter SDK and is Apache-2.0. Modification is allowed.
  - `test_store/make_store_fonts.py` copies only the glyphs for U+2192 and U+2194 from the
    system's DejaVu Sans into Roboto copies under `app/build/store_fonts/`. The DejaVu licence
    (`/usr/share/doc/fonts-dejavu-core/copyright`) is the Bitstream Vera licence, and DejaVu's own
    changes are public domain. Vera allows modification and merging, provided the modified font
    is not named "Bitstream" or "Vera". I checked all 4 built fonts: their name tables are
    Roboto's, with no "Bitstream" or "Vera" string.
  - The merged fonts are **not distributed**. `build/` is git-ignored (checked with
    `git check-ignore`), no `.ttf` or `.otf` is tracked in git, and `pubspec.yaml` declares no
    fonts, so nothing goes into the APK. Only rendered PNG images are published. Neither licence
    restricts or requires credit for images rendered with the fonts.
  - The DejaVu arrow is a factual symbol shape, two glyphs out of thousands.
  - *Condition for the future:* if the merged fonts are ever committed, shipped or shared, they
    must carry both the Vera notice and the Apache-2.0 notice with a modification statement, and
    should get a new name. As built today, nothing more is needed. **OK**
- No AI-generated assets and no audio.

## 3. Dependencies
`flutter pub deps --style=compact` (Flutter 3.50.1, Dart 3.14.0) was run in
`apps/hook-across/app`. The 78 packages are all at **identical versions** to those already
screened for yarn-runway and round-repeat. Compared with yarn-runway, the only new packages are
`path_provider` 2.1.6, `path_provider_android` 2.3.1, `path_provider_foundation` 2.6.0 and
`jni_flutter` 1.1.0. All 4 are **BSD-3-Clause**: I checked their LICENSE files in the pub cache,
and they were screened at the same versions for round-repeat. There is no GPL, AGPL, LGPL or
unknown licence. **OK**
*Non-blocking suggestion (flutter-builder):* the ASSETS.md dependency table lists
`path_provider` but not its pulled-in packages (`path_provider_android`,
`path_provider_foundation`, `jni_flutter`, all BSD-3). Adding them would make it complete.

- **Notices:** `main.dart` calls `registerStudioLicenses()` before `runApp`, and
  `StudioBootstrap` calls it again (idempotent). Settings shows `StudioSettingsTiles`
  (Open-source licences via `showLicensePage`, which lists every package LICENSE plus the
  Material Icons entry) and a Credits dialog. The Credits text says "Material Icons by Google,
  licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)". I re-ran
  `test/ad_policy_test.dart` "Material Icons (CC BY 4.0) is credited and on the licences page":
  **passed**. `test/app_test.dart` "Settings: policy, privacy options, licences, credits" covers
  the dialog (it passed in QA attempt 3). **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template structure. It names Google AdMob /
  Google Mobile Ads SDK and links https://policies.google.com/technologies/partner-sites. The
  contact is the `{{SUPPORT_EMAIL}}` placeholder and the developer name is a placeholder. It covers
  UMP consent in the EEA, UK and Switzerland, and says "intended for people aged 16 and over; not
  directed to children under 13" (matches the 16+ decision and the listing). **OK**
- It discloses the text-specific behaviour clearly:
  - share intake is plain text only, with no files or images;
  - the clipboard is read only on an explicit Paste tap;
  - unsaved text is discarded;
  - saved patterns are kept in private files plus an index;
  - Copy and Share go out only by user action;
  - pattern text is not passed to the ads SDK;
  - Android backup includes saved pattern text.
- It matches `store/data-safety.md`: the same four SDK data groups, "shared: yes", no developer
  collection, user-generated text processed and stored only on the device, the same local keys and
  files, two ad formats with no rewarded ads, and no ads in the first session. The "Other
  user-generated content" reading is flagged in `data-safety.md` for the compliance-gate. That is
  a Play-declaration question, not a legal defect, because the policy discloses the behaviour
  either way. **OK**
- The "US state privacy rights (including California)" section is marked HUMAN REVIEW REQUIRED.
  I diffed it against `apps/float-rule/store/privacy-policy.md`, and it is **word-for-word
  identical** to the section the Founder approved on 2026-12-02 (H2-2). I do not extend that
  approval to a new file. **[HUMAN, H2-5]**

## 5. Store copy
### Ruling: "Convert patterns you own, for your own use."
**Confirmed as written. No change is needed.** The sentence appears in three forms with the same
meaning, and they may stay as they are:
- Credits (`Strings.creditsBody`): "Convert patterns you own, for your own use."
- Listing: "Hook Across is for converting patterns you own, for your own use."
- Policy: "Please use the App with patterns you own, for your own use."

Reasons:
- It is a usage guideline that points users to lawful personal use. It does not promise that any
  use is lawful, and it does not claim rights for us.
- It matches how the app works. Text comes in only by the user's own paste, typing or share.
  Conversion and storage happen only on the device. Output leaves only by the user's own Copy or
  Share. The app has no feed, upload, hosting, public library or user-to-user exchange. So the app
  does not publish or distribute anyone's pattern, which is the main copyright and Play IP-policy
  risk for a tool like this.
- "Own" is meant in the everyday sense: a pattern the user bought, was given or wrote. In a
  consumer listing it should not be read as owning the copyright. A narrower or more legalistic
  wording would add no protection and would read worse.
- If the wording is ever changed, change the Credits, listing and policy together, as the
  listing's copy notes already require.

### Rest of the copy
- Title, short and full descriptions, release notes and the feature graphic contain no
  third-party brands, no competitor, platform, browser, PDF-reader or ad-network names, and no
  publisher or pattern-site names. "Atlantic" is geography. "US"/"UK" are used descriptively.
  **OK**
- There are no "#1", "best", "only", "first", "easy", "perfect" or "accurate" claims and no
  ratings. The two uses of "only" describe terms, not the market. The conversion claims are
  factual and each maps to tested behaviour (listing copy notes, `gates/qa.md`). The copy is
  candid about limits ("Some words have no safe match … left as written"). There are no health,
  financial or legal claims. **OK**
- Open listing item 8 (the device check of browser share intake) is a QA/accuracy matter, not a
  legal one. If the device check fails, the sentence must change before upload, as the listing
  already notes.

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-11:** USPTO, WIPO and TMview searches for `hook across`, `hookacross`, `us or uk crochet`,
  plus a scan of live `hook` / `hooked` marks in classes 9/28/41. Includes checking HAPPILY HOOKED
  (sn 90365834, class 41, crochet) and HOOK (Hook Media, classes 9/41). Save screenshots to
  `apps/hook-across/research/`.
- **H1-12:** accept "Hook Across" in writing (the "hook" root is common in crochet apps, the
  nearest being the iOS app "Hooked - Crochet & Knitting"; no registered conflicting mark found),
  or order a rename. If renamed, the uniqueness and legal gates re-run on the new name.
- **H2-5:** confirm the US-state section of this app's privacy policy (identical to the approved
  float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 2 will check the recorded outcomes of H1-11, H1-12 and H2-5. Everything else only needs a
delta check (store, assets including `terms.json` and the example, `pubspec.lock`, name), unless
dependencies, assets or the name change.
