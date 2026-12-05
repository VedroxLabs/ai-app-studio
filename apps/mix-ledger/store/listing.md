# Store listing: Soup Count (`mix-ledger`)

Author: growth-publisher · Date: 2026-12-05 · Gates: QA PASS (2026-12-05, attempt 1, at d6bfafc); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py mix-ledger` to report all four gates PASS, a public
privacy-policy URL, a support email, and human review of the US-state privacy section of
`store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Soup Count: Film Bath Life | 26 / 30 chars |
| Short description | Log each darkroom bath: rolls through it, next time by your rule, when to dump. | 79 / 80 chars |
| Category | App → Photography | |
| Tags | Photography; Tools; Productivity; Hobbies; Reference. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to a placeholder) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; adult hobby with photo chemistry; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners at the end of Batches and in Mix calculator; one capped interstitial when leaving Batch detail after a run or clip test was saved there; no rewarded ads; nothing in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice (renamed 2026-12-05, see the Rename section of `gates/uniqueness.md`): the
legal gate found live class 9 LEDGER marks with an enforcing owner, so the name and title drop
"Ledger" and "Log". "Soup" is darkroom slang for developing chemistry; "Count" is the core loop
(rolls counted per bath). The subtitle "Film Bath Life" says what it is and removes any food-app
reading. It avoids the "Timer" / "Dev Chart" / "Developer" / "Toolkit" / "Lab" wording of the
Android apps in `research/competitors.csv` and does not use "Chem Log" (a web/iOS competitor).
No superlatives, no "free", no "app" filler. Name ratio (`similarity_check.name_ratio`) is in
the table below: all below the 0.50 rename line and the 0.85 store line.

Spelling: the description has no British/US variant words (units are "ml"; "colour" appears
only in a screenshot label typed as user data), so one text serves en-GB and en-US.

## Full description (≤ 4000 chars)

Character count: 2,718 of 4,000.

```
Many home developers reuse their developer and fixer, and then lose count of what has already gone through each bath. Soup Count keeps a card for every bath you mix and does that bookkeeping for you, offline and with no account.

A card for every bath
Add a developer, stop, fixer, blix or any other bath with a label, the date you mixed it and its volume. Mark it one-shot or reusable, with an optional capacity in rolls and an optional shelf life in days. Each card shows the rolls so far ("8.5 / 16 rolls"), the age in days and a status: Fresh, In use, Near limit (80 % of capacity or shelf life) or Dump.

Your rule, your numbers
Pick the shape of your reuse rule and type the numbers from your own chemistry's instructions:
• +x % per roll after roll n
• +y seconds per roll after roll n
• fixed time until capacity
• replenish z ml per roll
Soup Count ships no presets and no rule numbers. A developer card then shows the time for the next run, and the batch screen spells out how it got there, for example "Next run: 6:38" over "+2 % per roll after roll 8, linear".

Count rolls and sheets together
Log a session by format: 135-36, 135-24, 120, 4×5 and 8×10 sheets, plus formats you add yourself. With the default table, two 120 rolls and four 4×5 sheets count as 3.0 rolls, and you can change how much each format counts. Each logged run keeps the count it was saved with, so editing the table changes future runs only. If a run would take a batch past its capacity, you see a warning before you save.

Clip tests for fixer and blix
Measure how long a film clip takes to clear with the built-in stopwatch, or type the seconds. Soup Count shows the fixing time at 2×, 2.5× or 3× the clearing time and compares the result with the first, fresh test, such as "1.7× fresh". When the clearing time reaches twice the fresh value, the batch is marked Exhausted and its status turns to Dump.

Also included
• A mix calculator: enter a dilution of 1 + n and your tank volume to get the stock and water in ml.
• Active and Dumped sections, so finished batches stay out of the way but remain readable.
• Up to 200 batches and 500 runs per batch, stored on your phone.

Soup Count keeps records. It does not give chemistry, safety or disposal advice: follow your chemistry's own instructions and local disposal rules.

No account and no sign-in. Your records work offline; ads need a connection.

Free, with ads. No ads in your first session. After that, a banner can appear at the end of the batch list and in the mix calculator, never while you log a run or measure a clip test. A full-screen ad can appear when you leave a batch after saving a run or clip test there, at most once every 90 seconds. No in-app purchases.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, the spec, handoff 05 and `gates/qa.md` (attempt 1).
  Every claim maps to shipped, tested behaviour:
  - bath types, label, mixed date, volume, one-shot/reusable, optional capacity and shelf
    life, card with "8.5 / 16 rolls", age, status chips: spec screens 1–2, AC5
    (`status_test`), screenshots 01, 02, 05, 06. "Near limit (80 % of capacity or shelf
    life)" is the spec's status rule;
  - the four rule shapes are the app's `Strings.ruleShape` texts (y spelled "seconds" for
    readers); numbers start empty and nothing is preset: AC3, AC8 (`rules_test`,
    `scope_guard_test`); screenshot 06. "Next run: 6:38" and "+2 % per roll after roll 8,
    linear" are the real Detail strings for base 6:30 at 8.5 rolls (AC3 case); screenshot 02;
  - formats, default table, 2 × 120 + 4 × 4×5 = 3.0 rolls, editable table that changes
    future runs only, custom formats, capacity warning before saving: AC4, AC5
    (`formats_test`, `ledger_flow_test`); screenshots 03, 08;
  - clip test: stopwatch or typed seconds, 2× / 2.5× / 3×, "× fresh" ratio, Exhausted at
    2 × fresh and status Dump: AC6 (`clip_test`); screenshot 04 ("Fix for 1:44",
    "1.7× fresh" for 52 s against a 30 s fresh test);
  - calculator 1 + n and tank volume → stock and water in ml: AC7; screenshot 07;
  - 200 batches, 500 runs per batch: spec "Limits", `qa_storage_scale_test`;
  - offline, no account: no network code of our own;
  - ad rules: spec "Ads", AC11, `ad_breaks.dart`, `ad_policy_test`, QA "Ad placement
    behaviour".
- **Pre-check binding conditions:**
  - **B1 (no timer, no database):** the words "timer", "database", "development timer",
    "agitation" and "process" do not appear. The only timing element named is the clip-test
    stopwatch, which measures clearing time (spec screen 5). No film/developer time list is
    claimed; "ships no presets and no rule numbers" says the opposite.
  - **B2 (ledger first, calculator secondary):** the lead, the first three sections and the
    title are about the batch card, the rule and the counting. The calculator is one bullet
    under "Also included" with no comparative wording.
  - **B3 (no brands, no presets):** no developer, fixer, kit, film, process or manufacturer
    names. "135", "120", "4×5", "8×10" are generic film format names; "blix" and "stop" are
    generic bath names.
  - **B4:** no exposure, metering, reciprocity or pinhole wording.
- **Reminders are off in v1** (`AppConfig.dumpRemindersEnabled = false`; QA accepted
  deviation). The listing, release notes and screenshots do not mention reminders or
  notifications; the editor in screenshot 06 shows no reminder switch.
- **No safety or health guidance.** The only related sentence repeats the app's own static
  line (`Strings.disposalLine`) and says the app gives no such advice.
- **No "best/only/first/#1/most/easy/perfect/accurate" claims.** "Only" appears once, in
  "changes future runs only" (a behaviour). "First" appears only as "the first, fresh test"
  and "your first session" and "First version." (release notes). No ratings, no keyword lists,
  no "no other app" claim (the concept's "No other Android app does this" is deliberately
  not used).
- **No third-party trademarks** in the title, short or full description, release notes,
  screenshots or feature graphic. The ads SDK vendor is named only in the privacy policy,
  Data safety and this internal table, where disclosure is required.
- **Rename (2026-12-05):** "Mix Ledger" became "Soup Count" after the legal gate's LEDGER
  finding. Changed: `AppConfig.appName`, the Android label, the title, the brand mentions in
  the description, the feature graphic text and the app bar in screenshots 01 and 05. The
  word "ledger" no longer appears in any user-facing text (the description's "The ledger works
  offline" now reads "Your records work offline"; the in-app load-error line says "your
  batches"). Internal identifiers (`mix_ledger` package, `ledger.json`, preference keys) are
  not shown to users and stay. Legal-screen must re-run its name check for SOUP COUNT.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description of each listing.md; concept.md for our two apps without a listing),
all below the 0.30 own-portfolio line and the 0.40 store line:

| Compared with | Text cosine | Name ratio (listing title vs title / registry name) |
|---|---|---|
| float-rule listing | 0.172 | 0.33 |
| round-repeat listing | 0.169 | 0.32 |
| hook-across listing | 0.167 | 0.25 |
| shaping-steps listing | 0.152 | 0.33 |
| yarn-runway listing | 0.118 | 0.16 |
| meterless concept.md (no listing yet) | 0.153 | 0.06 |
| pinhole-bench concept.md (no listing yet; "Needle Hour") | 0.086 | 0.11 |
| Registry rows (name + pitch + keywords + differentiator), other apps incl. ghar-register, story-chair, host-folio | ≤ 0.078 | ≤ 0.33 (Host Folio, Float Rule) |
| Highest competitor text: Chem Log (Analog.Cafe), web/iOS | 0.181 (store line 0.40) | 0.29 |
| Highest competitor name: Latent: Film Developing Timer | 0.072 | 0.44 (line 0.85) |

Re-measured 2026-12-05 after the rename (title 26, short 79, full 2,718 chars).
The listing vs our own `mix-ledger` registry row is 0.336 (same app, expected).
`python3 scripts/similarity_check.py apps/mix-ledger/store/listing.md --registry … --competitors …`
exits 0 (PASS) but scores 0.000 everywhere, because it parses concept-brief fields that a
listing does not have; the table above uses the same `features()` / `cosine()` /
`name_ratio()` functions on the listing text directly (as for hook-across).

## Keywords

Primary: **darkroom chemistry log** ·
Secondary: **film developer reuse**, **fixer clip test**, **film developing rolls per
batch**, **home film developing**, **developer replenishment**

Research (2026-12-05, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings). Substitutes: `apps/mix-ledger/research/competitors.csv` and a web search
  for reuse/clip-test tools.
- Store apps in the niche are described as timers, charts and calculators; their titles carry
  "timer", "dev chart", "developer", "lab" and "toolkit". Forum and blog results use
  "reusing a developer", "how many rolls", "fixer clip test", "fixer longevity" and "home
  lab". "Darkroom", "bath" and "log" are in our title; "developer", "fixer", "reuse", "rolls",
  "clip test", "replenish" and "dilution" occur naturally in the description without
  repetition lists.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is clearly
  preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB).
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB). Pale steel #E6ECEF
  ground. Left half: a fanned stack of three batch cards rendered with the app's own
  `BatchCard` widget: "Stop bath" Fresh (−6°), "Dev A" In use with "Next 6:38" (0°),
  "Fixer 1" Near limit with the amber bar (+6°). Right half: "Soup Count" in deep teal
  #1D4E5F, Roboto bold, right-aligned, and the tagline "Rolls counted, next time worked out,
  and a clear sign when a bath is done." in #1B2328, right-aligned. No icon tile, no dark
  ground, no safelight red. This follows the ASSETS.md brief and differs from the
  dark-ground / text-left / icon-right layout (round-repeat, hook-across), icon-left
  (shaping-steps, float-rule) and the centred / full-bleed layouts reserved for pinhole-bench
  and meterless.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-batches.png`: Batches with four active cards: "Dev B (colour)" In use, 6.0 / 12,
     Next 5:45; "Stop bath" Fresh; "Fixer 1" Near limit, 17.0 / 20 with the amber bar;
     "Dev A" In use, 8.5 / 16, Next 6:38; pinned "Mix a batch".
  2. `02-detail-next-run.png`: Dev A detail: "Next run: 6:38", "Roll 9 of this batch",
     "+2 % per roll after roll 8, linear", temperature note "20 °C", Log a run, Mark dumped,
     the disposal line and the run log.
  3. `03-log-run.png`: Log a run sheet on Dev A: 2 × 120 and 4 × 4×5 sheet, "= 3.0 rolls",
     "This run: 6:38".
  4. `04-clip-test.png`: Clip test on Fixer 1: 52 s typed, 2×, "Fix for 1:44",
     "1.7× fresh", history 41.0 s (1.4× fresh) and 30.0 s (fresh).
  5. `05-dumped.png`: Batches scrolled down with Dumped expanded: Fixer 1 Near limit,
     Dev A In use, "Fixer 0" Dump (red-brown chip and bar), "Dumped 10 Nov 2026".
  6. `06-editor-rule.png`: New batch (developer): shelf life 45 days, base time 7:00, rule
     "+x % per roll after roll n" with x = 2, n = 6 typed in. No reminder switch (off in v1).
  7. `07-calculator.png`: Mix calculator, 1 + 9 and 500 ml → Stock 50.0 ml, Water 450.0 ml.
  8. `08-formats.png`: Settings → Format equivalents (the five defaults), Add a format,
     Reset to defaults, default clip multiplier, privacy policy, licences, credits.
- Data in the shots: generic labels only ("Dev A", "Dev B (colour)", "Fixer 0/1", "Stop
  bath"), dates in Nov–Dec 2026 with "today" fixed at 5 Dec 2026, and rule numbers typed as
  a user would. No brand, kit or process names. All values come from the app's own engine.
- How they are made: `app/test_store/store_screenshots_test.dart` seeds a ledger JSON file
  (as if from earlier sessions) in a temporary folder, then drives the real app (open batch,
  Log a run steppers, typed clip time, editor fields, overflow menu) with fake,
  never-initialised ad services (no ad slot appears) and no reminder scheduler (as in the
  production `main.dart` for v1). It runs with `flutter run` on the headless flutter-tester
  device so real Roboto glyphs render (`flutter test` forces box fonts). Every glyph the app
  shows (×, –, ·, °) is in the SDK's Roboto, so no font patching is needed (unlike
  hook-across). Regenerate from `apps/mix-ledger/app`:
  1. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 25 s);
  2. flatten to 24-bit PNG (the renders are fully opaque, so this is lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The harness sits outside `test/`, so the QA suite is unchanged; `flutter analyze` is clean.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Not required by Play.
- Cosmetic notes for `flutter-builder` (not gate items): the calculator screen is mostly
  empty below the result (07). (Settings' "1 rolls" was fixed to "1 roll" on 2026-12-05;
  screenshot 08 regenerated.)

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (record-keeping tool for a hobby).
Violence: none · Sexuality: none · Language: none · Controlled substances: none (photographic
chemistry is named only as bath types; no drugs, alcohol or tobacco) · Gambling: none · User
interaction: none (no chat, no accounts, no sharing between users) · Shares location: no (the
app does not access device location; the ads SDK's IP-derived approximate location is declared
in Data safety) · Digital purchases: no · Contains ads: yes (max ad content rating PG via
`RequestConfiguration` in studio_core). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First version.
• A card for every bath you mix: rolls so far, age and status (Fresh, In use, Near limit, Dump).
• Next development time from the reuse rule you set, with your own numbers.
• Log rolls and sheets by format; they are counted as roll equivalents.
• Fixer and blix clip tests with fixing time and exhaustion check.
• Mix calculator. Everything stays on your phone.
```
376 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as pinhole-bench or meterless** (the other
film-photography apps of this batch), per the release spacing rule (portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Legal-screen: trademark
   name check of "Soup Count" / "Soup Count: Film Bath Life" (renamed from Mix Ledger), and the
   uniqueness gate's re-check of the title row.
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email: in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md` (same text as our other apps; depends on the AdMob US-states message).
6. If dump reminders are enabled in a later version (needs a compliance pre-approval for
   `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`), update the description, the privacy
   policy ("What the App keeps", permissions) and `data-safety.md`.
7. Release manifest: re-confirm the 9 SDK-merged permissions (QA, release-manifest job
   145711895492) on the signed AAB.
