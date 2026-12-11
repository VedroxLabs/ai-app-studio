# Store listing: Round Repeat (`round-repeat`)

Author: growth-publisher · Date: 2026-12-03 · Gates: QA PASS (2026-12-03, attempt 1, at c8c4924; recorded in e611cdc); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py round-repeat` to report all four gates PASS, a public
privacy-policy URL, a support email, and human review of the US-state privacy section of
`store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Round Repeat: Hat & Yoke Bands | 30 / 30 chars |
| Short description | Stack colourwork bands and find a stitch count that every repeat fits evenly. | 77 / 80 chars |
| Category | App → Art & Design | |
| Tags | Knitting; Crafts; Design; Hobbies; Tools. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet.** Hosting is a Founder account item (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy`) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Designs, Band stack, Fit and Library; one capped interstitial when leaving the Seam view after an export; no rewarded ads; nothing in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: the brand plus the two projects the tool is built around and the thing the
user stacks. "Hat & Yoke Bands" is specific to round colourwork and avoids the generic
"Chart Maker" / "Pattern Builder" / "Colorwork Charts" / "Knitting Chart" wording of the
store chart editors (Knithub: Colorwork Charts, Patternum - Pattern Builder, Knitting Chart,
StitchSketch), the "Calculator" wording of the web repeat calculators, and the wording of our
own titles ("Shaping Steps: Knit Row Plans", "Yarn Runway: Enough Yarn?", and the
"…: Colourwork Logic" title of our colourwork puzzle game). It deliberately does not reuse "Colourwork",
which that title already carries. No superlatives, no "free", no "app" filler. Name ratio vs our titles:
highest 0.29 (Yarn Runway); vs store and web competitors: highest 0.41 (Tapestry Crochet
Repeat Calculator, from the shared word "Repeat").

British spelling ("colour") matches the app's own strings and our other listings. If the
default listing language is set to **en-US**, replace "colour" with "color" in 3 places:
"colourwork" in the short description, "Colourwork" and "colours" in the full description.
The title has no variant spelling.

## Full description (≤ 4000 chars)

Character count: 2,511 of 4,000.

```
Colourwork hats, cowls and yokes are built from stacked bands: a small border, a wider motif, another border. A band lines up all the way round when the stitch count is a multiple of its repeat, and breaks at the start of the round when it is not. Round Repeat does that arithmetic for you and shows the result before you cast on.

Build a design
• Stack up to 8 bands. Each band is a small chart, 2 to 24 stitches wide and up to 20 rows tall.
• Draw with pencil and fill, mirror left and right, flip top and bottom, shift the motif sideways, and add or remove columns and rows. Undo goes back 50 steps.
• Or start from the library: 37 simple geometric motifs (dots, crosses, checks, zigzags, steps, diamonds and peaks), 4 to 24 stitches wide, all made for this app.
• Choose 2 to 4 colours from 16 swatches.

Find a count that fits
Enter a target stitch count, or your circumference in cm or inches with your stitches per 10 cm. Round Repeat lists the nearest counts that every band divides into evenly and marks those within 10 % of your target as practical.
When nothing practical exists, for example a 7-stitch band next to an 8-stitch band, it suggests one-stitch fixes: widen one band by a background column, or let one band end with a few background stitches just before the start of the round. Each fix shows the count it gives and what is left over. Apply one with a tap, and undo it just as easily.

Check the seam
The Seam view unrolls the whole round at your chosen count, drawn at true gauge proportions from your stitches and rows per 10 cm, so the proportions follow your gauge instead of square cells. The start of the round is marked, and any band that does not repeat evenly is outlined and labelled with the stitches left over. Pinch to zoom and drag to pan.

Share your chart
Export a PNG of the full round or of one repeat per band, and send it through your phone's share sheet to a message, your notes or your files. No storage permission is needed.

Details
• Keeps up to 50 designs on your phone. No account, no sign-in, works offline; ads need a connection.
• Circumference in cm or inches; gauge is always per 10 cm.
• Follows your phone's light or dark theme.
• Free, with ads. No ads in your first session. After that, banners appear on the design list, band list, Fit and Library screens, never in the band editor or the Seam view. A full-screen ad can appear when you leave the Seam view after an export, at most once every 90 seconds, and at no other point.
• No in-app purchases.
```

Copy notes (for the uniqueness and compliance gates):
- Written from the app's own strings (`lib/strings.dart`), the spec, the builder handoff and
  the QA gate (attempt 1). Every claim maps to shipped, tested behaviour:
  - up to 8 bands, 2–24 sts × 1–20 rows, 2–4 colours of 16 swatches, 50 designs, target
    24–600 sts: spec "Limits", `lib/engine/limits.dart`; AC7 (`app_test` "AC7" ×4,
    `qa_solver_test` limits);
  - editor tools (pencil, fill, mirror left/right, flip top/bottom, shift left/right with
    wrap, add/remove column and row) and 50-step undo: `Strings` tool labels,
    `band_test`, `app_test` editor group (AC5);
  - library: 37 motifs in 8 families (dots, crosses, checks, zigzags, steps, diamonds,
    solid diamonds, peaks), widths 4–24, generated in code, original:
    `lib/data/motifs.dart`, `motifs_test`, ASSETS.md (one row per motif);
  - Fit: stitches or circumference (cm/in) × sts per 10 cm, nearest multiples below and
    above plus up to 4 more within ±10 %, "practical" within 10 %: spec "Rules",
    `solver_test` (27 cases, 1000-case divisibility check), `qa_solver_test` (5000-case
    brute-force comparison), `gauge_test` (AC1, AC3);
  - one-stitch fixes, the 7-st and 8-st example, "widen by a background column", "background
    stitches just before the start of the round", apply and undo: AC2 (`solver_test`,
    `app_test` "AC2" ×2, `qa_solver_test` exact labels); `Strings.fixDetail`;
  - Seam view at true gauge proportions, start-of-round marker, breaking band outlined and
    labelled with stitches left over, pinch and pan: AC3/AC4 (`app_test` seam group,
    `seam_test`). Bands set as seam fillers are not outlined but are labelled in the legend
    (builder deviation 7, accepted by QA), so the copy says "any band that does not repeat
    evenly is outlined and labelled", which is true of breaking bands;
  - PNG export of the full round or one repeat per band through the share sheet, no storage
    permission: AC6 (`app_test` "AC6", `manifest_test`, release manifest of run
    47168843235);
  - offline, no sign-in: QA offline launch; no network code of our own;
  - light or dark theme: `StudioApp` sets both themes and no `themeMode` (system), and
    `app_test` builds the core screens in dark mode;
  - ad rules (no ad in the first session; banners on Designs, Band stack, Fit, Library;
    none in the editor or Seam view; the interstitial only when leaving the Seam view after
    an export, ≥ 90 s apart; no rewarded ads): AC9, `ad_breaks.dart`, `ads_test`,
    `qa_ads_export_persistence_test`.
- **Boundary words (spec AC8, uniqueness pre-check boundaries 1 and 2):** the title, short
  description, full description, release notes and feature graphic contain none of the
  four words AC8 bans (checked case-insensitively with the same list as `strings_test`).
  This store/ folder avoids them too, so a grep of store/ stays clean; the puzzle game is
  named by description here, not by slug. The copy also describes
  no row-by-row working mode and no shaping plan; the solver output is described only as
  stitch counts (and what is left over), which is all it produces (spec "Out of scope").
- **No "only" claim.** Web calculators fit stitch counts to a repeat (knitcalcs, a tapestry
  crochet repeat calculator; both now in `research/competitors.csv`). The copy never says
  the app is the only or first tool to do this; it describes what the app does.
- No third-party trademarks in the title, short or full description, release notes or
  feature graphic: no ad-network or platform names, no competitor names, no regional
  colourwork style names. The ads SDK vendor is named only in the privacy policy, Data
  safety and this internal table, where disclosure is required.
- No "best/#1/most/easy/perfect" claims, no ratings, no keyword lists.
- Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` (unigram +
  bigram, short + full description), all below the 0.30 own-portfolio line:

  | Compared with | Score |
  |---|---|
  | our colourwork puzzle game (listing) | 0.254 |
  | shaping-steps listing | 0.232 |
  | yarn-runway listing | 0.115 |
  | hook-across listing (re-measured 2026-12-03; was 0.112 vs its concept.md) | 0.174 |
  | Highest store/web competitor (knitcalcs) | 0.249 (store line 0.40) |

  hook-across was re-measured against its store listing once that existed (0.174, below
  0.30). The concept-level screen
  (`similarity_check.py apps/round-repeat/concept.md …`) still passes with the two new
  competitor rows (highest store 0.262, knitcalcs).

## Keywords

Primary: **colourwork / colorwork chart** ·
Secondary: **stitch pattern repeat**, **hat chart**, **yoke chart**, **stitch count
calculator**, **knitting chart design**, **tapestry crochet chart**

Research (2026-12-03, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (the suggest endpoint
  returns nothing through the egress proxy; `play.google.com/store/search` is
  robots-disallowed for the fetch tool), the same limitation recorded for the other three
  listings. Substitute: web search over store and web-tool pages plus
  `apps/round-repeat/research/competitors.csv`.
- Store chart tools are titled around "chart" / "pattern builder" / "colorwork charts". Web
  tools use "stitch pattern repeat calculator" and "repeat calculator". "Repeat" is in our
  brand, and "stitch count", "repeat" and "chart" appear naturally in the copy.
- "Hat" and "yoke" are the project words knitters use for round colourwork; they put the
  title on intent the generic chart editors do not target.
- "Tapestry crochet" is not named in the copy: the app's strings speak in knitting terms
  (sts, rows, gauge), and claiming crochet support would need its own check. Keep it as a
  later keyword test only.
- No store or web result for an app named "Round Repeat" (uniqueness pre-check,
  2026-12-02). The legal gate still needs the trademark databases.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device (both spellings) and adjust description wording (not the title) if a
  phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md)
- Feature graphic 1024×500: `store/feature-graphic.png`. Bottle-green background, the title
  in sage, the tagline "Stack your bands. Find the stitch count every band fits. Check the
  round." in light coral, the original icon on a rounded sage tile on the right, and a strip
  of two library motifs (checks 4, zigzag 12) in the app's default palette along the bottom.
  Roboto (Apache-2.0, from the Flutter SDK). Unlike our colourwork puzzle game (indigo, icon left, knitted
  V-stitch band) and yarn-runway (charcoal, no motif strip).
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-band-stack.png`: "Sage hat", 4 library bands (checks 4, zigzag 12, dots 6,
     steps 8), palette, count chip "Every band fits 120 sts".
  2. `02-fit-results.png`: Fit in circumference mode: 56 cm at 22 sts and 28 rows per
     10 cm → target 123 sts; repeat every 24; 120 sts (−2 %, practical), 144 sts (+17 %, not
     practical).
  3. `03-fit-fixes.png`: "Coral cowl" (6, 13 and 8 sts, target 120): repeat every 312, not
     practical; one-stitch fixes "Seam filler on 13-st band: 120 sts, 3 left over", on 6-st
     (104) and on 8-st (156).
  4. `04-seam-break.png`: Seam view of the cowl at 120 sts, 20 × 26 gauge: the 13-st
     Diamond band outlined, legend "Diamond: 3 sts left over", start-of-round line.
  5. `05-seam-fits.png`: Seam view of the hat at 120 sts: "Every band repeats evenly."
  6. `06-band-editor.png`: Band editor on Diamond 9 (navy and mustard on cream), tools and
     swatches.
  7. `07-library.png`: Library with width filter chips.
  8. `08-designs.png`: Designs home with three saved designs.
- How they are made: `app/test_store/store_screenshots_test.dart` renders the real app
  screens with fake, never-initialised ad services, so no ad slot appears. Designs are
  built from the app's own library motifs and opened through the real screens. Like
  our colourwork puzzle game it runs with `flutter run` on the headless flutter-tester device (real Roboto
  glyphs). Regenerate from `apps/round-repeat/app`:
  `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
  (exits by itself), then flatten to 24-bit PNG (the renders are fully opaque, so this is
  lossless):
  `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The file sits outside `test/`, so the QA suite is unchanged; `flutter analyze` is clean.
- Rendering caveats:
  - Shots come from the Flutter renderer, not a device (no status bar). Optional before
    upload: recapture on an emulator for status-bar realism. Not required by Play.
  - The SDK's Roboto has no "→" glyph and the flutter-tester has no system font fallback,
    so the widen-fix label ("Widen 7→8") would show a box. Screenshot 3 uses a band stack
    whose best three fixes are seam fillers and scrolls so the first widen fix stays below
    the screen (the harness asserts this). On a phone, Android's fallback fonts draw the
    arrow; no app change is needed. The count-chip string "No fit near N → Fit" has the
    same arrow and is not shown in any shot.
- Cosmetic notes for `flutter-builder` (not gate items): the Seam view leaves a large empty
  area below a short round on tall phones (04, 05); on Fit, a scrolled field outline peeks
  under the app bar (03).

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (design tool).
Violence: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none · User interaction: none (no chat, no accounts, no in-app sharing between
users; the PNG export hands a file to the system share sheet, which the user directs) ·
Shares location: no (the app does not access device location; the ads SDK's IP-derived
approximate location is declared in Data safety) · Digital purchases: no · Contains ads:
yes (max ad content rating PG via `RequestConfiguration` in studio_core). Expected result:
Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First version.
• Stack up to 8 motif bands and draw them, or start from 37 library motifs.
• Fit finds the stitch counts every band divides into, from a stitch target or your circumference and gauge.
• One-stitch fixes when nothing comes close.
• Seam view: the whole round at true gauge, with breaks at the start of the round marked.
• Export PNG charts through the share sheet. Designs stay on your phone.
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as our colourwork puzzle game** (shared colourwork theme)
or the other craft apps (portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`).
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`,
   and in Play Console.
3. Support email: in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md`. Its opt-out description is only true if the AdMob account has a
   US-states regulations message published in Privacy & messaging, so the UMP
   "Privacy options" entry appears for US users. Set that up when AdMob is created (#2).
6. Choose the default listing language (en-GB text above, or the en-US variants).
7. Release manifest: as for our colourwork puzzle game, the artifact zip (15756967880) of app-ci run
   47168843235 cannot be downloaded here (blob host blocked by the egress proxy). The
   permission list in `data-safety.md` was read from the release-manifest job log
   (job 144476487018). Re-confirm on the signed AAB.
