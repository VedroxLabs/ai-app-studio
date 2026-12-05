# Store listing: Hook Across (`hook-across`)

Author: growth-publisher · Date: 2026-12-03 · Gates: QA PASS (2026-12-03, attempt 3, at 2c905a0; recorded in b0678c6); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py hook-across` to report all four gates PASS, a public
privacy-policy URL, a support email, and human review of the US-state privacy section of
`store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Hook Across: US or UK Crochet? | 30 / 30 chars |
| Short description | See which terms make a crochet pattern read US or UK, then check every swap. | 76 / 80 chars |
| Category | App → Lifestyle | |
| Tags | Crafts; Hobbies; Reference; Tools; Lifestyle. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet.** Hosting is a Founder account item (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to a placeholder) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Your patterns and Glossary; one capped interstitial when leaving Result after the session's 2nd or later conversion; no rewarded ads; nothing in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: the brand plus the question the app answers first. "US or UK Crochet?" puts
detection, the lead feature, in the title, echoes the app's own empty-state line ("US or UK?
Check before you hook.") and carries the three words people search with ("US", "UK",
"crochet"). It avoids the generic "Converter" / "Translator" / "Terms" / "Companion" wording of
the store and web tools in `research/competitors.csv`, and the "Knit …" / "Yarn …" /
"Colourwork" / "Bands" wording of our own titles ("Shaping Steps: Knit Row Plans", "Yarn
Runway: Enough Yarn?", "Float Rule: Colourwork Logic", "Round Repeat: Hat & Yoke Bands"). No
superlatives, no "free", no "app" filler. Name ratio (`similarity_check.name_ratio`) vs our
titles: highest 0.31 (Shaping Steps); vs store and web competitors: highest 0.48 (FiberTools
UK to US Crochet Converter, from the shared "UK", "US" and "Crochet"), all far below 0.85.

Spelling: British ("millimetres"), matching the app's strings and our other listings. If the default listing language is set to **en-US**, change "millimetres" to
"millimeters" (2 places, both in the "What it converts" hook line). The title and short description have no variant
spelling. Crochet terms themselves are quoted exactly as the app shows them in both dialects.

## Full description (≤ 4000 chars)

Character count: 2,954 of 4,000.

```
The same letters mean different stitches on each side of the Atlantic: a UK "dc" is a US "sc", and a UK "tr" is a US "dc". Hook Across first works out which set of terms a crochet pattern uses and shows you the words that decided it. Then it converts the pattern and marks every word it changed, so you can check the result line by line before you pick up your hook.

It shows its evidence
Paste a pattern, or select its text in your browser or another app and share it to Hook Across. The verdict card names the terms that only one side uses and how often each appears, for example "Looks UK: htr ×6, miss ×3". When both sides appear, the conflicting terms are listed too.

It asks instead of guessing
Many short patterns use only terms both sides share, like ch, dc and ss. Then the card says "Can't tell" and lists what it found. With mixed terms it says "Mixed". In both cases nothing is preselected and Convert stays off until you choose US or UK yourself. If you pick against a clear verdict, Hook Across asks you to confirm first.

It shows every change
The converted text has each changed term tinted and underlined, with a count at the top ("22 terms changed, 0 ambiguous"). Tap a term to see what was there before and the rule used, such as "UK htr → US hdc". The Changes list shows every swap in order, and Show original flips back to the text you started with.
Some words have no safe match. UK 4-ply and US worsted can mean more than one yarn weight, and a bare hook number can be an old UK size or a US size. Those are left as written, marked in amber with a dotted underline, with a note on what to compare.

What it converts
• Stitches, including decreases, post stitches and plurals (UK tr2tog to US dc2tog).
• Hook sizes: US letters and old UK numbers become millimetres, and millimetres gain their US letter, only where the text is about a hook.
• Yarn weights such as DK and light worsted, plus tension and gauge, miss and skip, yarn round hook and yarn over.
• Numbers, repeats, brackets and stitch counts stay exactly as written, and a term keeps its capitals (Tr becomes Dc).

Also included
• A glossary of 60 terms with a short note for each, and a table of 21 hook sizes. Search it or filter by stitches, hooks, yarn or other.
• Save up to 100 converted patterns, each up to 50,000 characters, and reopen them later. Copy the result, or send it as text through your phone's share sheet.
• A bundled example pattern to try first.

Hook Across is for converting patterns you own, for your own use. Pattern text stays on your phone unless you copy or share it. No account, no sign-in, and it works offline; ads need a connection.

Free, with ads. No ads in your first session. After that, a banner can appear on the pattern list and the glossary, never on the Detect or Result screens. A full-screen ad can appear when you leave a result after your second conversion in a session, at most once every 90 seconds. No in-app purchases.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from the app's own strings (`lib/app/strings.dart`), the spec, the builder
  handoffs and the QA gate (attempt 3). Every claim maps to shipped, tested behaviour:
  - "dc" vs "sc", "tr" vs "dc": `assets/terms.json` rows `dc_sc`, `tr_dc`; AC2
    (`stitch_test`, `round_trip_test`);
  - evidence chips and counts ("Looks UK: htr ×6, miss ×3" for the bundled example),
    conflicts listed when both sides appear, "Can't tell" with the shared terms found,
    "Mixed", nothing preselected and Convert disabled until US or UK is chosen, the confirm
    dialog when picking against a US or UK verdict: spec "Rules", AC1 (`detector_test`,
    `app_test` "AC1" group); screenshots 01, 05, 06;
  - tinted **and** underlined changed terms, the summary count, tap for original and rule
    ("UK htr → US hdc" is `Strings.rule`), the Changes list in text order, Show original:
    AC5 (`app_test` core loop at three phone sizes); screenshots 02–04. "22 terms changed,
    0 ambiguous" is the real summary for the bundled example (screenshot 02);
  - terms left as written, amber with a dotted underline, with a note: UK 4-ply, US worsted,
    bare hook numbers (`terms.json` `ambiguous` flags and `notes.hookNumber`): AC4
    (`hook_test`, `yarn_test`, `qa_fixes_test`); screenshot 04 shows "worsted (unchanged)"
    with its note;
  - decreases, post stitches, plurals (tr2tog → dc2tog), hook sizes only in hook context,
    DK ↔ light worsted, tension ↔ gauge, miss ↔ skip, yrh ↔ yo, structure and numbers kept,
    case kept: spec "Rules", AC2–AC4, QA D1/D3/D8 tests. "Tr becomes Dc" is the spec's own
    example; QA observation 3 notes Title Case keeps only the first capital, so the copy
    claims no more than a single-capital example;
  - "US letters and old UK numbers become millimetres, and millimetres gain their US
    letter": spec hook rules (to UK "H-8" → "5 mm", "size 8 hook" → mm; to US "5 mm" →
    "5 mm (H-8)"); `hook_test`. The copy does not claim mm → old UK numbers;
  - 60 glossary terms with a note each and 21 hook sizes, search, four filters:
    `assets/terms.json` (60 `terms`, 21 `hooks`), `terms_data_test`, `app_test`;
  - up to 100 saved patterns, 50,000 characters each, Copy to the clipboard, Share as text
    through the system sheet: spec "Limits", AC7, `storage_test`, `app_test`;
  - share intake ("select its text in your browser or another app and share it"):
    `ACTION_SEND` `text/plain` intent filter, AC6 (`app_test`, `qa_share_intake_test`). QA
    note 1 still lists the on-device share from a browser and a PDF reader as a pending
    device check, so the copy names only "your browser or another app", not a PDF reader;
  - offline, no account: no network code of our own; QA offline launch on the emulator;
  - ad rules: AC8, `ad_breaks.dart`, `ad_policy_test`, QA "Ads" checklist.
- **Single-pass conversion is not presented as unique** (uniqueness pre-check note 1). The
  word "single" and the scan method are not mentioned at all. The lead is the three distinct
  features the pre-check names: detection with evidence ("It shows its evidence"), the
  refusal to guess ("It asks instead of guessing") and the diff view ("It shows every
  change"). "What it converts" is a plain feature list with no comparative wording.
- **No "only" or "first" claims** about the app. The word "only" appears once, describing
  terms ("terms that only one side uses", the app's own `Strings.evidenceIntro`), and once in
  "only where the text is about a hook"; neither is a market claim. "First" appears only as
  "first works out" (order of steps) and "your first session" (ad rule).
- **"For patterns you own":** the spec's legal note (concept.md "Legal", handoff 02) asks
  legal-screen to confirm listing wording of this kind, and the in-app Credits text already
  says "Convert patterns you own, for your own use." The listing carries the same sentence
  ("Hook Across is for converting patterns you own, for your own use."), so store and app
  agree. **legal-screen: confirm or adjust this sentence;** if it changes, change
  `Strings.creditsBody` to match.
- **No third-party trademarks** in the title, short or full description, release notes or
  feature graphic: no competitor names, no platform, browser or PDF-reader brand names, no
  ad-network name, no publisher or pattern-site names. "Atlantic" is geography. The ads SDK
  vendor is named only in the privacy policy, Data safety and this internal table, where
  disclosure is required.
- **Boundary (pre-check note 2):** the copy describes saving and reopening conversions only.
  No row counter, tracker, "mark row done", work mode or keep-screen-on wording; none exists.
- No "best/#1/most/easy/perfect/accurate" claims, no ratings, no keyword lists.
- Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` (unigram +
  bigram, short + full description of each listing.md), all below the 0.30 own-portfolio
  line:

  | Compared with | Score |
  |---|---|
  | float-rule listing | 0.182 |
  | yarn-runway listing | 0.178 |
  | round-repeat listing | 0.174 |
  | shaping-steps listing | 0.169 |
  | Highest store/web competitor (Crochet Translator, web) | 0.253 (store line 0.40) |

  Re-measured the other way for round-repeat: round-repeat's listing vs this listing is
  0.174 (cosine is symmetric; round-repeat's own table listed 0.112 against hook-across's
  concept.md, which this replaces).

## Keywords

Primary: **UK to US crochet terms** ·
Secondary: **US UK crochet conversion**, **crochet pattern converter**, **crochet
abbreviations**, **crochet hook sizes**, **crochet terms glossary**

Research (2026-12-03, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as
  our other four listings). Substitute: a web search for crochet US/UK term converter apps
  and `apps/hook-across/research/competitors.csv`.
- Web results for the topic are dominated by conversion charts and articles titled "UK vs US
  crochet terms", "UK to US crochet terms" and "crochet abbreviations and UK to US
  conversions". Store apps bury the conversion inside larger suites (row counters, pattern
  libraries, PDF translation). "UK", "US" and "crochet" are in our title; "convert",
  "pattern", "abbreviations" in the sense of term names, "hook sizes" and "glossary" occur
  naturally in the description.
- No store or web result for an app named "Hook Across" (uniqueness pre-check, 2026-12-02).
  The legal gate still needs the trademark databases.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is
  clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md).
- Feature graphic 1024×500: `store/feature-graphic.png`. Deep plum background, the brand
  name in pale lilac, the tagline "US or UK? See the terms that decide it, then check every
  highlighted swap." in light mint, three term-swap chips ("htr → hdc", "tr → dc",
  "miss → skip") tinted mint like the Result screen, and the original icon on its lilac tile
  on the right. Roboto (Apache-2.0, from the Flutter SDK). Unlike our colourwork puzzle game
  (indigo, icon left, knitted band), round-repeat (bottle green, motif strip), yarn-runway
  (charcoal) and shaping-steps.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-detect-uk.png`: Detect with the bundled example: "Looks UK", "Found terms only one
     side uses:", chips "htr ×6", "miss ×3"; "Written in" set to UK; "Convert to US".
  2. `02-result-diff.png`: Result "UK → US": "22 terms changed, 0 ambiguous", changed terms
     tinted mint and underlined (4 mm (G-6), light worsted, dc, hdc, sc, skip).
  3. `03-term-rule.png`: a tapped "hdc": sheet with "htr → hdc", Original "htr", Rule
     "UK htr → US hdc".
  4. `04-changes.png`: a US pattern converted to UK ("13 terms changed, 1 ambiguous"),
     Changes sheet: "H-8 (5 mm) → 5 mm", "worsted (unchanged)" with its note, "sc → dc",
     "skip → miss", "dc → tr"; "worsted" amber with a dotted underline behind the sheet.
  5. `05-cant-tell.png`: "Make a ring: ch 4, 12 dc in ring, ss to join.": "Can't tell",
     "Only shared terms found (dc ×1, ch ×1, ss ×1)", neither US nor UK selected, "Choose
     what it is written in. Hook Across will not guess.", Convert disabled.
  6. `06-mixed.png`: three rounds mixing US "sc" and UK "htr": "Mixed", "US: sc ×2 · UK:
     htr ×2", nothing selected, Convert disabled.
  7. `07-glossary.png`: Glossary with search, the four filter chips and the first stitch rows.
  8. `08-your-patterns.png`: Your patterns with two conversions saved through the real Save
     flow ("Mint Shell Edging" US → UK, "Lilac Ripple Coaster" UK → US).
- Pattern text in the shots: the bundled original example ("Lilac Ripple Coaster") and two
  short snippets written for the harness ("Mint Shell Edging", a three-round mixed sample).
  No third-party pattern text.
- How they are made: `app/test_store/store_screenshots_test.dart` drives the real app
  (example, paste, convert, tap, save) with fake, never-initialised ad services, so no ad
  slot appears, a temporary folder for pattern files and a share channel that does nothing.
  Like round-repeat it runs with `flutter run` on the headless flutter-tester device (real
  Roboto glyphs). Regenerate from `apps/hook-across/app`:
  1. `python3 test_store/make_store_fonts.py` (needs fontTools; see below);
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself);
  3. flatten to 24-bit PNG (the renders are fully opaque, so this is lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The harness files sit outside `test/`, so the QA suite is unchanged; `flutter analyze` is
  clean.
- Rendering notes:
  - **Arrow glyphs.** This app shows "→" and "↔" in many places (title bar "UK → US", rules,
    change rows, saved-pattern chips). The SDK's Roboto lacks both and the flutter-tester has
    no font fallback, so round-repeat's trick (keep arrows off screen) cannot work here.
    `test_store/make_store_fonts.py` copies the two glyphs from the system's DejaVu Sans
    (same 2048 units per em; Bold for Medium/Bold) into Roboto copies written to the
    git-ignored `app/build/store_fonts/`. The harness loads those and refuses to run without
    them. The fonts are never bundled in the app; on a phone Android's fallback fonts draw
    the arrows. The DejaVu arrow is a little heavier than Android's; a recapture on an
    emulator would show the device glyph.
  - Real file and asset I/O and the engine's `Isolate.run` do not advance under the test
    binding's fake clock, so the harness lets real time pass (`runAsync`) after each step.
  - Shots come from the Flutter renderer, not a device (no status bar). Optional before
    upload: recapture on an emulator. Not required by Play.
- Cosmetic notes for `flutter-builder` (not gate items): the tap-a-term sheet (03) is only as
  wide as its content on a phone, which looks narrow; the summary on the bundled example
  reads "0 ambiguous", so the amber style shows only with the US sample (04).

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (text conversion tool with a
glossary). Violence: none · Sexuality: none · Language: none · Controlled
substances: none · Gambling: none · User interaction: none (no chat, no accounts, no sharing
between users inside the app; Share hands text to the system share sheet, which the user
directs) · Shares location: no (the app does not access device location; the ads SDK's
IP-derived approximate location is declared in Data safety) · Digital purchases: no ·
Contains ads: yes (max ad content rating PG via `RequestConfiguration` in studio_core).
Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First version.
• Paste or share a crochet pattern and see whether it reads US or UK, with the terms that decided it.
• When the terms don't tell, you choose: no guessing.
• Convert with every changed term highlighted; tap one for the rule, or open the Changes list.
• Glossary of 60 terms and 21 hook sizes.
• Save up to 100 conversions. Pattern text stays on your phone.
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as the other craft apps** (shaping-steps,
yarn-runway, round-repeat, our colourwork puzzle game), per the release spacing rule
(portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`).
2. **legal-screen: confirm the "patterns you own, for your own use" sentence** (full
   description and in-app Credits must stay identical in meaning).
3. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`,
   and in Play Console.
4. Support email: in this table and in `privacy-policy.md`.
5. Developer name in `privacy-policy.md`.
6. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md`. Its opt-out description is only true if the AdMob account has a
   US-states regulations message published in Privacy & messaging, so the UMP
   "Privacy options" entry appears for US users. Set that up when AdMob is created (#2).
7. Choose the default listing language (en-GB text above, or the en-US variant).
8. QA note 1 device checks (share from a browser and a PDF reader, cold and warm; Share
   button opens the sheet). If the browser share fails on a device, the "share it to Hook
   Across" sentence must change before upload.
9. Release manifest: the artifact zip (15771983823) of app-ci run 47200290668 cannot be
   downloaded here (blob host blocked by the egress proxy). The permission list in
   `data-safety.md` was read from the release-manifest job log (job 144589897689).
   Re-confirm on the signed AAB.
