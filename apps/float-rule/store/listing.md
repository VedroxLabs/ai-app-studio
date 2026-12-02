# Store listing: Float Rule (`float-rule`)

Author: growth-publisher · Date: 2026-12-02 · Gates: QA PASS (2026-12-02, attempt 2, at b4e880e; recorded in 39cbbe7); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py float-rule` to report all four gates PASS, a public
privacy-policy URL, a support email, and human review of the US-state privacy section of
`store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Float Rule: Colourwork Logic | 28 / 30 chars |
| Short description | Fill stitch charts by logic: count the dark stitches, keep every float short. | 77 / 80 chars |
| Category | Game → Puzzle | |
| Tags | Logic; Puzzle; Single player; Offline; Stylized. Pick the closest matches from Play Console's fixed game tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet.** Hosting is a Founder account item (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy`) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banner on the level list only, a capped interstitial between levels, an opt-in rewarded hint; none before level 3 is finished) | |
| In-app purchases | No | |
| Website | none | |

Title choice: the brand plus the craft and the genre in two plain words. It deliberately
avoids the "Knit Puzzle" / "Yarn Puzzle" / "Color … Sort" / "Knit … Flow" suffixes that the
yarn-sort wave shares (Yarn Loop: Knit Puzzle, Knit Away: Yarn Puzzle, Knitzle Sort: Yarn
Puzzle, Wool Knit: Sort Colors, Knit Color Flow, Color Knit Loop), the "Color" wording of
colour nonograms, and the wording of our own titles ("Shaping Steps: Knit Row Plans", "Yarn
Runway: Enough Yarn?"). No superlatives, no "free", no "game" filler.

British spelling ("colour") matches the app's own strings and our other two listings. If the
default listing language is set to **en-US**, use the US variants (same meaning):
- Title: `Float Rule: Colorwork Logic` (27 / 30)
- Full description: replace "colour" with "color" (4 places: "two-colour", "No colour",
  "colourwork", "colour-blind"). Release notes: "colourwork" → "colorwork". Nothing else changes. "Colour-blind palette" is the in-app label, so the
  en-US copy may also keep that one as written.
Adding en-GB as a second listing language with the text below is optional.

## Full description (≤ 4000 chars)

Character count: 2,536 of 4,000.

```
A calm logic puzzle built on a real rule from two-colour knitting: a strand of yarn carried behind the work, called a float, must stay short. In Float Rule you fill a chart of stitches using two clues and that rule. When the last row is right, the chart turns into knitted stitches.

How to solve a chart
• The number at the end of each line says how many dark stitches it needs.
• No colour may run longer than the limit on the badge, for example "max 3".
• Stitches with a corner mark are pinned and cannot change.
• Tap a stitch to cycle light, dark, empty. A line turns green with a tick when it is right.

There are no clues along the columns. Each line is worked out on its own, from its count, the float limit and the pinned stitches, so it plays differently from puzzles with number clues on both rows and columns. Every chart has exactly one answer and can be solved by deduction alone, without guessing.

60 charts in three packs
• Flat, max 3: twenty charts. The first five introduce one rule at a time.
• Flat, max 2: twenty wider charts with tighter floats. Opens at 40 stars.
• In the round: twenty charts where each row is a circle, so a run can wrap from the last stitch to the first. Opens at 90 stars.

Finished charts are small repeating bands of colourwork motifs, with names such as Fir, Rain & Moss, Pine & Leaf or Fir & Snowflake. Every motif and chart was made for this game.

Stars and hints
Finish a chart for one star, add one for using no hints and one for making no mistakes (leaving a row red). Stars open the next pack. Stuck? A hint places one correct stitch, and fixes a wrong one first. You start with 3 hints. After level 3, if you run out, you can choose to watch an optional ad for another hint when one is available, holding up to 5.

Settings and controls
• A colour-blind palette in Settings: black and cream, with a dot on every dark stitch.
• Undo, restart and a "How to play" card on every chart.
• An optional soft click when you place a stitch.
• Portrait layout, with stitches kept large enough to tap on small phones.

Details
• Free, with ads. No ads at all until you finish level 3, and never during a chart except the optional hint video. Banners appear only on the level list. A full-screen ad can appear between charts, at most once every 90 seconds and two charts apart, and never in your first session.
• No sign-in and no in-app purchases.
• Your stars, hints, settings and the chart you are working on are saved on your phone only. The puzzles play offline; ads need a connection.
```

Copy notes (for the uniqueness and compliance gates):
- Written from the app's own strings (`lib/app/strings.dart`, including the tutorial
  texts), the spec, `assets/levels/` and the QA gate. Every claim maps to a shipped,
  tested feature:
  - row rules, corner-marked pinned stitches, tap cycle and green row with tick: tutorial
    strings, `row_rules_test`, screenshots 01–06;
  - "exactly one answer … by deduction alone, without guessing": acceptance criterion 1
    (`gen_levels.dart --verify` and `levels_test`, re-run by QA: OK for 60 levels);
  - 60 charts, pack names, 40/90-star unlocks, L1–5 one rule each, L21–40 12 stitches
    (pack 1 is 6–10) and max 2, L41–60 in the round: `assets/levels/index.json` and level
    files, `app_test`;
  - motif names quoted are real level names at 17ace93 (Fir L2, Rain & Moss L7, Pine & Leaf
    L20, Fir & Snowflake L13; re-checked at 4fae284 against handoffs 05 and 06);
    "made for this game" matches ASSETS.md (original, generated) and the in-app Credits;
  - stars rule, hint = one correct stitch and fixes a wrong one first, 3 free hints,
    rewarded hint only after L3 and only when out of hints, cap 5, "when one is available"
    (no-fill SnackBar); "optional ad for another hint" mirrors the in-app offer text
    (`Strings.hintAdOffer` at 17ace93): spec, `progress_store.dart`, `rewarded_hint_test`, QA;
  - colour-blind palette, undo, restart, "How to play" button, optional click sound:
    `settings_screen.dart`, `play_screen.dart`;
  - portrait and tap size: QA (portrait lock; stitches ≥ 24 dp from 320 dp phones up);
  - ad placement and caps (no ad before L3, banner only on the Pack screen, interstitial
    only at Complete → Next, ≥ 90 s and ≥ 2 levels apart, never in the first session; Menu,
    Play and Settings never show a banner): `ad_breaks.dart`, `ads_policy_test`, QA ad table;
  - offline play: all content bundled; QA offline launch.
- **No "pictures".** The motifs are small banded patterns under max 2–3 floats (spec,
  content set), so the copy says "small repeating bands of colourwork motifs" and never
  "picture", "image" or "reveal a picture". Screenshot 02 shows a real finished band.
- No third-party trademarks or regional craft brand names in the description, short
  description, title, feature graphic or release notes (no ad-network or platform names, no
  regional colourwork style names, no competitor names). The ads SDK vendor is named only
  in the privacy policy and Data safety, where disclosure is required.
- No "best/#1/most/relaxing for everyone/brain training" claims, no ratings, no keyword lists.
  "Calm" describes pace (no timer, no lives), which is true of the build.
- Screening with `scripts/similarity_check.py`'s cosine (`features()` + `cosine()`, unigram +
  bigram, short + full description), after the uniqueness auditor's wording tune ("How to
  solve a chart", "each line", "A line turns green", no "row by row"): **0.218** vs
  shaping-steps (was 0.283; target < 0.25), **0.153** vs yarn-runway. Vs
  `research/competitors.csv`: highest 0.117 (Nonogram.com Color). Name ratio vs competitors:
  highest 0.44 (Yarn Loop: Knit Puzzle, from shared letters, not words).

## Keywords

Primary: **colourwork / colorwork logic puzzle** ·
Secondary: **knitting puzzle**, **stitch chart**, **logic puzzle offline**, **colour-blind
friendly puzzle**, **two-colour knitting**

Research (2026-12-02, free sources only, no logins):
- **Play search autocomplete** was not reachable from this environment (the suggest endpoint
  returns nothing through the egress proxy; `play.google.com/store/search` is
  robots-disallowed for the fetch tool), the same limitation recorded for `shaping-steps`
  and `yarn-runway`. Substitute: web search over store pages plus
  `apps/float-rule/research/competitors.csv`.
- Store titles in this space are almost all "Knit/Yarn/Wool + Sort/Puzzle/Flow/Loop"
  (Yarn Loop, Knit Away, Knitzle Sort, Wool Knit, Knit Color Flow, Color Knit Loop, Color
  Weave Puzzle, Bobbin Sort). Competing head-on for "knit puzzle" in the title would place
  a deduction game among hypercasual sorters. "Colourwork" is the knitter's own word for
  two-colour knitting and is not used by any of those titles; "logic" sets the genre.
  "Knitting", "stitch chart" and "logic puzzle" appear naturally in the copy.
- No store or web result for an app named "Float Rule" (search `"Float Rule" game app
  knitting`); hits were knitting-machine help pages about floats and the yarn-sort apps
  above. The legal gate still needs the trademark databases.
- Possible own-portfolio overlap later: the decisions log lists a future "colourwork chart
  maker". Its title should avoid "Colourwork Logic".
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device (both spellings) and adjust description wording (not the title) if a
  phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md)
- Feature graphic 1024×500: `store/feature-graphic.png`. Deep indigo background, the
  original icon on the left, the title in cream and the tagline "Count the stitches. Mind the
  floats. Knit the chart by logic." in a light rust tint, Roboto (Apache-2.0, from the Flutter
  SDK), with a strip of the game's own knitted band (menu motif) along the bottom.
  Deliberately unlike yarn-runway (charcoal, icon right) and shaping-steps (light oatmeal,
  icon left).
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-chart-in-progress.png`: Level 12 "Lattice & Bird", max 3, five rows solved (green,
     ticks), the sixth partly filled, row counts visible.
  2. `02-motif-complete.png`: Level 20 "Pine & Leaf" finished: the chart as knitted
     stitches, 3 stars, "No hints used", "No mistakes".
  3. `03-how-to-play.png`: Level 2 overlay "Max 3 in a row" explaining the float limit.
  4. `04-max-2.png`: Level 25 "Twig & Moss", max 2, 12 stitches (compact clue column).
  5. `05-in-the-round.png`: Level 45 "Ripple & Cross II", max 3 + round badges.
  6. `06-colour-blind.png`: Level 8 "Ladder & Chain" in the colour-blind palette (black +
     cream, dots, black clue numbers).
  7. `07-packs.png`: Menu: Continue · Level 29, pack progress, In the round locked at 90 stars.
- How they are made: `app/test_store/store_screenshots_test.dart` renders the real app
  widgets (real level files, progress restored through the game's own saved-work format)
  with fake, never-initialised ad services, so no ad slot appears. Unlike yarn-runway it is
  run with `flutter run` on the headless flutter-tester device, not `flutter test`, because
  `flutter test` forces test fonts and the board's clue numbers (drawn with a TextPainter that
  names no font family) would render as blank boxes. Regenerate from `apps/float-rule/app`:
  `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
  (exits by itself), then flatten to 24-bit PNG for Play (the renders are fully opaque, so
  this is lossless):
  `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The file sits outside `test/`, so the QA suite is unchanged; `flutter analyze` is clean.
- Rendering caveat: shots come from the Flutter renderer, not a device (no status bar).
  Optional before upload: recapture on an emulator for status-bar realism. Not required by Play.
- Cosmetic notes for `game-builder` (not gate items): on tall phones the chart sits in the
  middle of a large empty area (visible in 01, 04–06). (The colour-blind clue colour noted in
  the first draft is fixed at 17ace93 and visible in 06.) The yarn-runway and shaping-steps store PNGs were
  flattened to RGB the same way on 2026-12-02 (lossless; all were fully opaque).

## Content rating (IARC questionnaire answers)
Category: Game (puzzle).
Violence: none · Fear: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none (no simulated gambling, no loot boxes, no random rewards; stars and hints are
earned by play or by an opt-in ad) · Crude humour: none · User interaction: none (no chat, no
user-generated content, no multiplayer) · Shares location: no (the app does not access device
location; the ads SDK's IP-derived approximate location is declared in Data safety) ·
Digital purchases: no · Contains ads: yes (max ad content rating PG via
`RequestConfiguration` in studio_core). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First version.
• 60 original stitch charts in three packs: Flat max 3, Flat max 2 and In the round.
• Solve each row from its dark-stitch count, the float limit and pinned stitches.
• Finished charts turn into knitted colourwork bands.
• Stars, hints, undo, and a colour-blind palette.
• Progress saved on your phone; plays offline.
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as `shaping-steps` or `yarn-runway`**
(same craft niche, portfolio spam risk).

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
7. Release manifest: the `float-rule-release-manifest` artifact zip of app-ci run
   46820436214 could not be downloaded here (its storage host is blocked by the egress
   proxy). The permission list in `data-safety.md` was read from the same step's job log
   (job 143252580561), which prints the artifact's `manifest-permissions.txt`. Re-confirm
   on the signed AAB.
