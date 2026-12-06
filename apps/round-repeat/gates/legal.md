---
gate: legal
app: round-repeat
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-03
attempt: 1
---

# Legal gate: Round Repeat (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit d519e93 (working tree clean at start). Inputs: `app/`, `ASSETS.md`,
`store/listing.md`, `store/privacy-policy.md`, `store/data-safety.md`.

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** This BLOCK stays until a
human records the outcomes of H1-9, H1-10 and H2-4 (see "Human items" below and
`studio/decisions/2026-12-02-founder-checklist-first-release.md`). No agent rework can clear it.
After the human outcomes are recorded, a delta re-screen (attempt 2) is expected to PASS, unless
the human searches find a conflict or the name is changed.

The Founder's 2026-12-02 answers ("good to go": names accepted, US-state sections approved)
covered the three apps named in the checklist at the time. They do not cover this app's name or
policy file, so this screen does not treat them as covering it.

| Area | Result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-9, H1-10.** No "Round Repeat" app or mark found; database searches not completed by the agent. |
| 2. Assets (icon, 37 code-generated motifs, store graphics) | OK |
| 3. Dependencies and in-app notices (incl. share_plus) | OK |
| 4. Privacy policy and data safety | OK, except the US-state section, which is **open [HUMAN] H2-4** (identical to approved text) |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Round Repeat" / store title "Round Repeat: Hat & Yoke Bands"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
As for float-rule: the USPTO search API was refused by the agent's tool permissions on
2026-12-02, and WIPO and TMview block automated clients. I did not retry or work around either
block. All three move to **[HUMAN] H1-9**. Partial evidence from public mirrors of USPTO data
(markinton.com, trademarks.justia.com), found by web search on 2026-12-03:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| ROUND REPEAT | no record found | n/a | none |
| REPEAT (Sony Interactive Entertainment LLC; sn 98155659, reg. 7757557, 2025) | live | class 41: video game tournaments | different services; our app is a design tool. Human to note (H1-9) |
| REPEAT (XY Gaming, Inc.; sn 88705852) | **dead**, never registered | classes 9/28/41/42: esports software, games | none |
| REPEAT (REPEAT S.A.; reg. 4995321) | live | classes 14/25/35: jewellery, clothing (incl. sweaters, headwear) | outside 9/28/41 |
| REPEAT (TWE Group GmbH; reg. 7646370) | live | class 24: non-woven fabrics | outside 9/28/41 |
| REPEAT CRAFTER ME (sn 86326270) | **status and classes not retrievable** | a crochet pattern blog brand (repeatcrafterme.com) in our craft niche | **human to check (H1-9)** |
| ROUND, THE ROUND, ROUND SQUARE and others | various | unrelated goods in the hits | none found in 9/28/41 for craft or design software |

UK IPO journal hits for "repeat" in class 9 (for example REPMATE, fitness apps) are unrelated.

### Web and Google Play
Searched 2026-12-03: `"Round Repeat" app OR game`, `"Round Repeat" knitting`,
`"Round Repeat" Google Play android`, `"ROUND REPEAT" trademark`,
`"Hat & Yoke" OR "Hat and Yoke" knitting app chart`,
`"REPEAT" trademark software app class 9 knitting OR craft OR pattern`.
- **No app, tool or brand named "Round Repeat"** was found. Nearby results: "Timer for Workouts -
  Repeat" (Applorium, iOS sports timer), "Round Timer" apps, "Repeat.gg" (esports), "Beat
  Repeat". All are different products with different names.
- In knitting, "round" and "repeat" are everyday technical words (knitting in the round, a
  pattern repeat). Hits included tutorials and Ravelry patterns such as "Knit, Repeat" (Claire
  Slade). None of these is an app, and none uses "Round Repeat".
- "Hat & Yoke Bands": no app or brand. Results were generic chart apps ("Knitting Chart",
  "KnitsThatFit Hats", "Tin Can Knits") and patterns. "Hat" and "yoke" are generic project words.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- The name is not a famous brand, celebrity, franchise or character.

**Agent assessment:** I found no identical or confusingly similar live mark in classes 9/28/41,
and I rate the risk as low. The words are descriptive of the craft. However, the three databases
have not been searched, and one craft-niche "REPEAT …" mark has an unknown status. Under
"any doubt → don't ship": **Name verdict: BLOCK until H1-9 and H1-10 are recorded.** A rename is a
two-way door owned by the Orchestrator, and it is cheap before launch.

## 2. Assets
- **Coverage:** `app/assets/` holds only the 3 icon SVGs. All 3 have rows in ASSETS.md, as do
  the 15 launcher PNGs, `mipmap-anydpi-v26/ic_launcher.xml` (its monochrome layer reuses the
  foreground PNG), `store/icon-512.png`, `store/feature-graphic.png`, all 8 screenshots, and
  the Material Icons font (CC BY 4.0). Apart from these, `android/.../res` holds only Flutter's
  template `launch_background.xml` and `styles.xml`. `pubspec.yaml` bundles no asset folder, so
  nothing else ships. **OK**
- **Icon:** the SVGs contain no `<text>`, `<image>`, font or external reference. I re-rendered
  foreground and background with cairosvg at all 5 densities, and they match the shipped PNGs
  pixel for pixel (mean difference 0.0). A ring with three bands is a generic shape. **OK**
- **Motif library (37 motifs):** `app/lib/data/motifs.dart` builds every motif from a formula:
  offset dots, plus signs, checkerboards, a V-line zigzag, staircases, a diamond outline
  (`|x−c|+|y−c| = c`), filled diamonds and filled triangles, in widths 4 to 24. The count is
  4+3+4+7+5+8+3+3 = 37, which matches the 37 ASSETS.md rows. Names are plain shape words plus
  the width ("Diamond 9"). I found no reference to a book, designer or chart collection in
  `lib/`, `spec.md`, `concept.md` or the handoffs. The spec and concept explicitly exclude
  "traditional named-designer patterns". These are basic geometric shapes, not a reproduced
  chart set, and are very unlikely to be protectable expression. The claims "all made for this
  app", "Simple original motifs" (in-app) and "the library motifs are our own" (Credits) are
  accurate. User-drawn bands are the user's own content and stay on the device. **OK**
- **Screenshots and feature graphic:** rendered from the app's own screens and library motifs. I
  viewed the feature graphic, 01 and 07: they show only the app UI, invented design names ("Sage
  hat", "Coral cowl") and the original icon. There are no third-party brands or ad creatives.
  Text is set in **Roboto** from the Flutter SDK (`Roboto_LICENSE.txt`, Apache License 2.0;
  verified for float-rule against the same SDK). It is used in store graphics only and not
  bundled in the app. Apache-2.0 allows commercial use, and rendered text needs no attribution.
  **OK**
- No AI-generated assets, no audio and no bundled fonts.

## 3. Dependencies
`flutter pub deps --style=compact` (Flutter 3.50.1, Dart 3.14.0) was run in
`apps/round-repeat/app`. All packages shared with yarn-runway (screened package by package on
2026-12-02) are at **identical versions**. The 12 new packages all ship at runtime, and all come
from `share_plus`. I checked each one's LICENSE file in the pub cache:

| Package | Version | Licence |
|---|---|---|
| share_plus | 13.3.1 | **BSD-3-Clause** (pub.dev licence page: BSD-3-Clause, verified publisher fluttercommunity.dev) |
| share_plus_platform_interface | 7.2.0 | BSD-3-Clause |
| cross_file | 0.3.5+5 | BSD-3-Clause |
| mime | 2.1.0 | BSD-3-Clause |
| path_provider, path_provider_android, path_provider_foundation | 2.1.6, 2.3.1, 2.6.0 | BSD-3-Clause |
| win32 | 6.4.0 | BSD-3-Clause |
| fixnum | 1.1.1 | BSD-3-Clause |
| jni_flutter | 1.1.0 | BSD-3-Clause |
| ffi_leak_tracker | 0.1.2 | BSD-3-Clause |
| uuid | 4.6.0 | **MIT** (pub.dev licence page: MIT, verified publisher yuli.dev) |

There is no GPL, AGPL, LGPL or unknown licence. **OK**
*Non-blocking suggestion (flutter-builder):* the ASSETS.md "transitive via share_plus" row lists
5 of these 12 packages. Add win32, fixnum, jni_flutter, ffi_leak_tracker and the
path_provider platform packages for completeness.

- **Notices:** `main.dart` calls `registerStudioLicenses()` before `runApp`, and
  `StudioBootstrap` calls it again (idempotent). Settings shows `StudioSettingsTiles` (Privacy
  policy, Open-source licences via `showLicensePage`, which lists every package LICENSE,
  including share_plus and uuid, plus the Material Icons entry) and a Credits dialog
  (`Strings.creditsBody`: "Material Icons by Google, licensed under CC BY 4.0
  (https://creativecommons.org/licenses/by/4.0/)"). I re-ran `test/app_test.dart` "settings:
  privacy policy, licences, units and credits", which checks both: **passed**. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template structure. It names Google AdMob /
  Google Mobile Ads SDK and links https://policies.google.com/technologies/partner-sites. The
  contact is the `{{SUPPORT_EMAIL}}` placeholder and the developer name is a placeholder. It covers
  UMP consent in the EEA, UK and Switzerland, and says "intended for people aged 16 and over; not
  directed to children under 13" (matches the 16+ decision and the listing's "16–17, 18+"). **OK**
- **PNG export** is disclosed: the chart is rendered locally, put in the app cache and handed to
  the system share sheet. It goes only where the user sends it, needs no storage permission, and
  its file name is derived from the design name. This matches `data-safety.md`, which leaves
  "Files and docs" undeclared as a user-initiated transfer and flags that reading for the
  compliance-gate. That is a Play-declaration question for compliance, not a legal defect: the
  policy discloses the behaviour either way.
- It matches `store/data-safety.md`: the same four SDK data groups (approximate location, app
  interactions, crash logs and diagnostics, device IDs), "shared: yes", no developer collection,
  the same local-only data (designs up to 50, units, session count, UMP state, temporary export
  cache), Android backup disclosed, two ad formats with no rewarded ads, and no ads in the first
  session. **OK**
- The "US state privacy rights (including California)" section is marked HUMAN REVIEW REQUIRED.
  I extracted it and diffed it against `apps/float-rule/store/privacy-policy.md`: it is
  **word-for-word identical** to the section the Founder approved on 2026-12-02 (H2-2). That
  approval named specific files, though, and under "any doubt" I do not extend it to a new file.
  **[HUMAN, H2-4]** asks for a one-line confirmation.

## 5. Store copy
- Title "Round Repeat: Hat & Yoke Bands" (30/30), short and full descriptions, release notes and
  the feature graphic contain no third-party brands, no ad-network names, no competitor names
  (these appear only in internal notes) and no regional colourwork style names. **OK**
- There are no "#1", "best", "only", "first", "easy" or "perfect" claims and no ratings. The
  arithmetic claims (common multiples, "within 10 %", one-stitch fixes, true-gauge Seam view)
  each map to tested behaviour (see the listing's copy notes and `gates/qa.md`). There are no
  health, financial or legal claims. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-9:** USPTO, WIPO and TMview searches for `round repeat`, `roundrepeat`,
  `hat & yoke bands` / `hat and yoke`, plus a scan of live `repeat` marks in classes 9/28/41.
  Includes checking REPEAT CRAFTER ME (sn 86326270) and noting REPEAT (Sony, reg. 7757557,
  class 41). Save screenshots to `apps/round-repeat/research/`.
- **H1-10:** accept "Round Repeat" in writing, or order a rename. If renamed, the uniqueness and
  legal gates re-run on the new name.
- **H2-4:** confirm the US-state section of this app's privacy policy (identical to the approved
  float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 2 will check the recorded outcomes of H1-9, H1-10 and H2-4. Everything else only needs a
delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name change.
