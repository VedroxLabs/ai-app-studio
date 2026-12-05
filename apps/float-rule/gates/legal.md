---
gate: legal
app: float-rule
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-02
attempt: 1
---

# Legal gate: Float Rule (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit cf907b2 (working tree clean at start). Inputs: `app/`, `ASSETS.md`,
`store/listing.md`, `store/privacy-policy.md`, `store/data-safety.md`.

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** This BLOCK stays until a human
records the outcomes of H1-7, H1-8 and H2 (see "Human items" below and
`studio/decisions/2026-12-02-founder-checklist-first-release.md`). No agent rework can clear it.
After the human outcomes are recorded, a delta re-screen (attempt 2) is expected to PASS, unless
the human searches find a conflict or the name is changed.

| Area | Result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-7, H1-8.** No "Float Rule" app or mark found on the web; database searches not completed by the agent. |
| 2. Assets (icon, 60 level files, motifs, store graphics) | OK |
| 3. Dependencies and in-app notices | OK |
| 4. Privacy policy and data safety | OK, except the US-state section, which is **open [HUMAN] H2** |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Float Rule" / store title "Float Rule: Colourwork Logic"
### USPTO (tmsearch.uspto.gov): **not searched by the agent this time**
For shaping-steps and yarn-runway the agent queried the JSON API behind the public UI. This
session, the agent's tool permissions refused that request. I did not try to get around the refusal.
The search moves to the human item **H1-7**. Partial evidence from public mirrors of USPTO data
(trademarks.justia.com, markinton.com, trademarkelite.com), found by web search on 2026-12-02:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| FLOAT RULE | no record found | n/a | none |
| FLOAT (ALPHA CO., LTD., Numazu JP; sn 79331517, reg. 7077531, 2023) | live | class 9; **goods not visible to the agent** | **unknown; human to check (H1-7)** |
| FLOAT (Mobile Pixels Inc.; sn 90287333, reg. 7870507, 2025) | live | class 9: auxiliary laptop monitors | different goods |
| FLOAT (T-12 Three LLC; reg. 3800686) | live | class 43: restaurants | outside 9/28/41 |
| FLOAT (sn 99395313; 98365070; 90557854) | pending / suspended | classes 32 and 34: drinks, e-cigarettes | outside 9/28/41 |
| FLOATGAME (sn 97304623) | pending | class 35: online marketplace | outside 9/28/41 |
| FLOAT (Float Hybrid Entertainment; sn 85312114) | **dead** (abandoned 2012) | class 9: game software | none |
| FLOAT THE BEAT (sn 86390417) | **dead** (abandoned 2015) | classes 9/41: game software | none |
| FLOAT (sn 86023953) | **dead** (abandoned 2015) | class 9: phones | none |
| COLORWORKS (several owners), COLORWORK KEEPER (sn 99796946) | mixed; COLORWORK KEEPER details not retrievable | various | "Colourwork" is a generic craft term in our subtitle; human to include it in H1-7 |

UK IPO journal (web search): FLOAT / float (The Float Yard Ltd, UK00004213354, classes 9/36/42:
financial software) and FIND YOUR FLOAT (Black Swimming Association, UK00004212680, classes
9/28/41: swimming education and sports games). Neither covers puzzle game software. Neither is
identical or confusingly similar to "Float Rule" for a knitting logic game.

### WIPO Global Brand Database and EUIPO/TMview: **not searchable by an agent**
Both block automated clients (WIPO serves a bot challenge and TMview's firewall rejects API
requests; recorded in the shaping-steps and yarn-runway screens the same day). I did not try again
and I do not bypass bot protection. **[HUMAN, H1-7]**

### Web and Google Play
Searched 2026-12-02: `"Float Rule" app OR game`, `"Float Rule" knitting puzzle Google Play`,
`"float rule" knitting stranded colorwork floats`, `"Colourwork Logic" OR "Colorwork Logic" app`,
`"FLOAT RULE" trademark`.
- **No app, game or brand named "Float Rule"** was found. "Float rule" hits are knitting
  tutorials about keeping floats short, which is the descriptive sense our name uses.
- **No app named "Colourwork/Colorwork Logic".** There are many "Color Logic", "Logic Color" and
  "Colorgic" puzzle apps (descriptive, crowded).
- **"Float" is crowded in game titles:** "Float: Puzzle" (iOS, Chengdu Yimiao, tile-filling
  puzzle, v3.3.7 2024), "Float Sort" (Android, Onetap Global, 3D sorting puzzle), "Float - Space
  Physics Puzzle", "Float Hero", "Float Ball Game", and "Float" (iOS arcade, 2017). None of these
  appears as a registered mark in the sources above. "Float: Puzzle" is the closest, because it
  is in the same puzzle genre. Our name adds "Rule" and the knitting subtitle.
- Play search itself is robots-blocked for the fetch tool (same as the other two apps).
- The name is not a famous brand, celebrity, franchise or character.

**Agent assessment:** I found no identical or confusingly similar live mark in classes 9/28/41,
and I rate the risk as low. However, the three databases have not been fully searched, and the
goods of one live class-9 FLOAT mark are unknown. Under "any doubt → don't ship":
**Name verdict: BLOCK until H1-7 and H1-8 are recorded.** A rename is a two-way door owned by
the Orchestrator, and it is cheap before launch.

## 2. Assets
- **Coverage:** all 64 files under `app/assets/` (3 icon SVGs, `levels/index.json` and
  `level_001.json` to `level_060.json`) have rows in `ASSETS.md`, as do the 15 launcher PNGs,
  `mipmap-anydpi-v26/ic_launcher.xml`, `store/icon-512.png`, `store/feature-graphic.png` and all 7
  screenshots. There are no other files under `android/.../res` besides Flutter's template
  `launch_background.xml` and `styles.xml`. **OK**
- **Icon:** the SVGs are hand-written ellipses (25 V-stitches), with no `<text>`, `<image>`, font
  or external reference. I re-rendered foreground and background with cairosvg at all 5
  densities: they match the shipped PNGs pixel for pixel (mean difference 0.0). `icon-512.png` is
  the same artwork (checked visually). A knit V-stitch diamond is a generic motif. **OK**
- **Levels:** the JSON files hold only `id, pack, name, rows, stitches, floatLimit, round, clues,
  anchors, solution, tutorial`. There are no URLs, author or source fields, and no third-party
  text. They are generated by `app/tool/gen_levels.dart` (seeded, deterministic) from
  `app/tool/motifs.dart`. **OK**
- **Motif originality:** `motifs.dart` defines 26 tiles. Each is 1 to 5 rows by 2 to 6 stitches
  (for example Moss `#.`/`.#`, Checks, Seed, Rain diagonal, and 1-row borders), with generic
  names (Fir, Rain, Twig, Snowflake, Fern …). I found no reference anywhere in `app/`, `spec.md`,
  `concept.md`, the handoffs or the research to any book, designer or published chart collection.
  The only mention of tradition is a code comment that bands are stacked "the way Fair Isle
  yokes are built", which describes a technique, not a source. Tiles this small are basic
  geometric building blocks common to all stranded knitting, and the levels combine them by
  algorithm. They are not a reproduced chart set from a specific copyrighted book, and are
  very unlikely to be protectable expression. The store claim "Every motif and chart was made for
  this game" and the Credits line "Puzzles, motifs and stitch drawings are original to this game"
  are accurate in that sense. The copy avoids regional style names ("Fair Isle", "Selbu" etc.).
  **OK**
- **Screenshots and feature graphic:** rendered from the app's own widgets and level files. They
  show only the app UI, invented level names and the original icon (I viewed the feature graphic,
  02 and 07). There are no third-party brands or ad creatives. Text is set in **Roboto**, taken from
  the Flutter SDK (`bin/cache/artifacts/material_fonts/Roboto_LICENSE.txt`, confirmed to be
  Apache License 2.0). It is used in store graphics only and not bundled in the app. Apache-2.0
  allows commercial use, and displaying rendered text in an image needs no attribution. **OK**
- **Material Icons font** (bundled via `uses-material-design: true`, CC BY 4.0): credited in the
  Credits dialog (`Strings.creditsBody`: "Material Icons font by Google, licensed under CC BY 4.0
  (creativecommons.org/licenses/by/4.0)") and on the licences page through
  `registerStudioLicenses()` in `main.dart`, also called by `StudioBootstrap`. The font is not
  under `app/assets/`, so the ASSETS.md row rule does not apply. *Non-blocking suggestion (asset-art):*
  add a Material Icons row to ASSETS.md as yarn-runway has, for consistency.
- No AI-generated assets and no audio files (the optional click uses the system sound).

## 3. Dependencies
`flutter pub deps --style=compact` (Flutter 3.50.1, Dart 3.14.0) was run in `apps/float-rule/app`.
Compared with yarn-runway (which was screened package by package today), there are **no version
differences** in shared packages. The 30 new packages were each checked against the `LICENSE` file
in the pub cache:
- **Shipped (runtime):** `flame` 1.38.2 is **MIT** (pub.dev licence page shows MIT for 1.38.2,
  publisher flame-engine.org verified). `ordered_set` 8.0.1 is **MIT** (pub.dev, publisher
  blue-fire.xyz verified). Neither has any other new runtime dependency.
- **Dev only, not shipped:** `flame_test` (MIT), `node_preamble` (MIT), and `test`, `test_core`,
  `analyzer`, `_fe_analyzer_shared`, `coverage`, `shelf*`, `web_socket*`, `http_*`, `glob`, `io`,
  `mime`, `pool`, `source_map*`, `watcher`, `typed_data`, `convert`, `cli_*`,
  `frontend_server_client`, `webkit_inspection_protocol` (all BSD-3-Clause).
- There is no GPL, AGPL, LGPL or unknown licence. (A side note: the pub.dev page for flame
  **1.38.0** showed "unknown" when fetched, but we resolve 1.38.2, whose page and LICENSE file are
  plain MIT.) **OK**
- **Notices:** Settings → "Open-source licences" (`StudioSettingsTiles` → `showLicensePage`)
  lists every package LICENSE, including flame and ordered_set, plus the Material Icons entry.
  The Credits dialog also names Flutter (BSD-3-Clause) and Flame (MIT). I re-ran
  `test/app_test.dart` "pack screen lists levels; settings has the studio tiles", which checks the
  licences tile and the "Material Icons … CC BY 4.0" credit: **passed**. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template structure. It names Google AdMob /
  Google Mobile Ads SDK and links https://policies.google.com/technologies/partner-sites. The
  contact is the `{{SUPPORT_EMAIL}}` placeholder and the developer name is a placeholder. It covers
  UMP consent in the EEA, UK and Switzerland, and says "intended for people aged 16 and over; not
  directed to children under 13", which matches the 16+ decision in `studio/decisions/log.md`. **OK**
- It matches `store/data-safety.md`: the same four SDK data groups (approximate location, app
  interactions, crash logs and diagnostics, device IDs), "shared: yes", no developer collection,
  the same local-only keys (stars, hints, work in progress, settings, session count, UMP state),
  Android backup disclosed, and the same three ad formats and "nothing before level 3" rule.
  Listing target audience "16–17, 18+" is consistent. **OK**
- The "US state privacy rights (including California)" section is marked HUMAN REVIEW REQUIRED.
  Its wording is nearly identical to yarn-runway. **[HUMAN, H2]**. H2 now names this file too.

## 5. Store copy
- Title "Float Rule: Colourwork Logic" (28/30), short and full descriptions, release notes and the
  feature graphic: there are no third-party brands, no ad-network names, no competitor names
  (these appear only in internal notes) and no regional craft brand names. **OK**
- There are no "#1", "best" or "most" claims and no ratings. "Calm" describes pace (no timer or
  lives). "Exactly one answer … by deduction alone" is backed by `gen_levels.dart --verify` and
  `levels_test` (QA re-ran both). There are no health, brain-training, financial or legal claims. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-7:** USPTO, WIPO and TMview searches for `float rule`, `floatrule`, `colourwork logic` /
  `colorwork logic`, plus a scan of live `float` marks in classes 9/28/41. Includes checking the
  goods of FLOAT reg. 7077531 (Alpha Co., Ltd., class 9). Save screenshots to
  `apps/float-rule/research/`.
- **H1-8:** accept "Float Rule" in writing (crowded "Float" game titles such as "Float: Puzzle" and
  "Float Sort", with no registered conflicting mark found), or order a rename. If renamed, the
  uniqueness and legal gates re-run on the new name.
- **H2:** the first-release sign-off. It now also covers this app's US-state section.
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 2 will check the recorded outcomes of H1-7, H1-8 and H2. Everything else only needs a
delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name change.
