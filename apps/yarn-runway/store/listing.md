# Store listing: Yarn Runway (`yarn-runway`)

Author: growth-publisher · Date: 2026-12-02 · Gates: QA PASS (2026-12-02, attempt 2); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py yarn-runway` to report all four gates PASS, a public
privacy-policy URL, a support email, and human review of the US-state privacy section of
`store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Yarn Runway: Enough Yarn? | 25 / 30 chars |
| Short description | Weigh a ball before and after a row to see if your yarn will reach the finish. | 78 / 80 chars |
| Category | Lifestyle | |
| Tags | Knitting; Crochet; Crafts; Hobbies; Tools. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet.** Hosting is a Founder account item (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to `https://example.com/privacy`) | public |
| Target audience | 13–15, 16–17, 18+ (no under-13 in pilot; not in the Families programme). See open item 6 on 13–15 and US-state law | |
| Contains ads | Yes (Google AdMob banners; one capped interstitial when leaving the Verdict screen) | |
| In-app purchases | No | |
| Website | none | |

Title choice: the brand plus a plain question. It deliberately avoids the suffixes that many
listings in this niche share: "Knitting & Crochet" / "Knit & Crochet" (StashBot, Woolsy,
My Row Counter, Yarnify), "Calculator" (Knitting Calculator, Amidoria, Yarn Amount
Calculator) and our own "Knit Calculator" on `shaping-steps`.

## Full description (≤ 4000 chars)

Character count: 2,715 of 4,000.

```
Halfway through the last ball and worried you will run out of yarn? Yarn Runway answers a single question: is there enough yarn left to reach the end of this piece? All it needs is a kitchen scale and a few minutes of your knitting or crochet.

How a check goes
1. Weigh the ball you are using.
2. Knit or crochet a row (or a round) as usual. If the scale hardly moves, do several and enter the number.
3. Put the same ball back on the scale, then say how far you still have to go.

The weight difference is the yarn cost of a row. Yarn Runway divides what remains by that cost, keeps some aside for the bind-off, and compares the result with the distance to your finish line.

The verdict
You get a clear answer in large type: Makes it (with the number spare), Tight (little or nothing spare) or Short (and by how much). A runway bar shows how far the yarn reaches against the finish. Underneath are the figures behind it: yarn left, distance to go and grams used per row.

When it comes up short, the app suggests what to do. For example: start the bind-off by row 49, or find about 4 g more yarn to finish as planned. Tell it how far into the piece you are and it names the exact row.

Weigh again later
Keep going and return the ball to the scale whenever you like. Enter the new weight and the remaining distance, and the verdict updates using the cost you already measured. Every saved project shows how often it has been weighed.

For less predictable projects
• Shaping: if you add or remove stitches at regular intervals, enter the change and the verdict allows for rows that grow or shrink.
• Stripes: weigh every colour around a full stripe, for up to six colours. You see which colour runs out first and how much of each the rest of the piece needs.
• A safety margin from 0 to 15 % assumes slightly heavier use than measured, for anyone who would rather not cut it fine.
• The bind-off allowance is adjustable in Settings, from 1 to 3 rows' worth.

Before you buy yarn
Not sure how much yarn to buy? The Buy estimate turns a weighed swatch into a shopping list. Enter the swatch size and weight, the size and number of pieces, and the weight of a single ball. It gives an approximate total in grams and a ball count, with an adjustable extra for seams and surprises.

Details
• Grams or ounces, centimetres or inches. Switching units does not change the answer.
• Results are estimates and are marked with ~. Remaining yarn is always rounded down.
• Your checks and readings are saved only on your phone, and the calculations run offline. No sign-in is needed.
• Free, with ads from Google AdMob. Settings never shows ads, and your first session has no full-screen ads and no banner on the home screen.
```

Copy notes (for the uniqueness and compliance gates):
- Written from the app's own strings (`lib/app/strings.dart`), the spec and the QA gate.
  Every claim maps to a shipped, tested feature: verdict rule and bind-off advice (AC1),
  shaping (AC2), unit switching (AC3), re-weigh and persistence (AC5), stripes up to six
  colours (`check_screen.dart`), margin 0–15 % and bind-off 1/1.5/2/3 rows
  (`runway.dart`), ad placement (QA ad-placement table). The example numbers (row 49,
  ~4 g) are those in screenshot 04.
- No competitor names, no "best/#1/most/accurate" claims, no ratings, no keyword lists.
  "Estimates" and "~" are kept so the copy does not over-promise precision.
- Distinct from `shaping-steps` by design: no ALL-CAPS section headers, no "plan / Work mode
  / calculator" vocabulary, different structure (numbered weighing steps, verdict, re-weigh,
  buy). Screening score with `scripts/similarity_check.py`'s cosine (unigram + bigram, short
  + full description): **0.19** vs the shaping-steps listing text. Vs
  `research/competitors.csv`: highest 0.21 (Yarn Amount Calculator); name ratio highest 0.43
  (Yarn Yardage / Yarn Amount Calculator, from the shared word "Yarn").
- "Calculations run offline" is accurate: all maths and storage are local. Ads need a network
  connection.

## Keywords

Primary: **enough yarn** (as in "do I have enough yarn", "will I run out of yarn") ·
Secondary: **run out of yarn**, **how much yarn to buy**, **weigh yarn / kitchen scale**,
**yarn left / rows left**, **stripes**

Research (2026-12-02, free sources only, no logins):
- **Play search autocomplete** was not reachable from this environment (suggest endpoints
  time out through the egress proxy; `play.google.com/store/search` is robots-disallowed for
  the fetch tool), the same limitation recorded for `shaping-steps`. Substitute: web search
  over Play and App Store pages plus `research/competitors.csv`.
- Store listings in this space are written around "how much yarn do I need / to buy"
  (Yarn Amount Calculator, Yarn Yardage, StashBot) and "calculator". Nobody targets the
  mid-project question, so "enough yarn" in the title plus "run out of yarn" in the first line
  goes after the intent the concept is built on, without competing head-on for "yarn
  calculator", which `shaping-steps` already uses as its title term (avoids cannibalising our
  own listing).
- "How much yarn to buy" is the established buy-ahead phrasing. It appears once, naturally,
  for the Buy estimate.
- "Weigh yarn" / "kitchen scale" is the folk method blogs describe (for example a
  weighing-yarn post on elizabethsmithknits.com); low competition on stores.
- No web or store result for an app named "Yarn Runway" (search `"Yarn Runway" app`); hits
  were unrelated "Runway" products (RunwayML, Runway release tool, Rent the Runway). The
  legal gate still needs the trademark databases.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is clearly
  preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md)
- Feature graphic 1024×500: `store/feature-graphic.png`. Charcoal background, the original
  icon on the right, the title in sunflower yellow and the tagline "Weigh the ball, work a
  row, weigh again. Will it last?" in sky blue, Roboto (Apache-2.0, from the Flutter SDK).
  Deliberately not the shaping-steps layout (light oatmeal, icon left).
- Phone screenshots, 1080×1920, under `store/screenshots/`:
  1. `01-projects.png`: Projects home with three saved checks (Makes it, Short, Makes it).
  2. `02-runway-check.png`: Runway check, the three numbered weighing steps (50 g → 47.6 g).
  3. `03-verdict-makes-it.png`: Verdict "Makes it with ~4 rows spare", 18 left vs 14 to go.
  4. `04-verdict-short.png`: Verdict "Short by ~2 rows" with "Start the bind-off by row 49."
  5. `05-stripes.png`: Two-colour stripes verdict with the per-colour breakdown.
  6. `06-buy-estimate.png`: Buy estimate, ~330 g / 7 balls of 50 g from a weighed swatch.
- How they are made: `app/test_store/store_screenshots_test.dart` renders the real app
  widgets with fake (never-initialised) ad services, so no ad slot appears. Regenerate with
  `cd apps/yarn-runway/app && flutter test test_store/store_screenshots_test.dart
  --update-goldens`. It sits outside `test/`, so the QA suite is unchanged.
- Rendering caveat: shots come from the Flutter test renderer, not a device (no status bar).
  Optional before upload: recapture on an emulator for status-bar realism. Not required by Play.
- Cosmetic note for `flutter-builder` (not a gate item): on Buy estimate the "Piece 1" label
  sits tight against the Width field's floating label (visible in screenshot 06).

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (calculator tool).
Violence: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none (no simulated gambling, no loot boxes) · User interaction: none (no chat, no
user-generated content shared between users) · Shares location: no (the app does not access
device location; the ads SDK's IP-derived approximate location is declared in Data safety) ·
Digital purchases: no · Contains ads: yes (max ad content rating PG via
`RequestConfiguration` in studio_core). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First version.
• Weigh, work a row, weigh again: see whether the yarn left will reach your finish line.
• Verdicts: Makes it, Tight or Short, with bind-off advice.
• Handles shaping, stripes of up to six colours, and an optional safety margin.
• Buy estimate from a weighed swatch.
• Saved on your phone; grams or ounces, cm or inches.
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as `shaping-steps`** (same niche,
portfolio spam risk).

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
6. For the reviewer: some US-state laws (e.g. CCPA) require opt-in before "selling/sharing"
   data of users known to be under 16. The app does not ask for age, but the declared Play
   target audience includes 13–15. Options are to keep it (relying on no actual knowledge of
   age) or declare 16+ only. Flagged for compliance-gate / counsel; not decided here.
