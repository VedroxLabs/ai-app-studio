# Store listing: Shaping Steps (`shaping-steps`)

Author: growth-publisher · Date: 2026-12-02 · Gates: QA PASS; compliance, uniqueness, legal attempt 1 returned defects; store-doc rework done 2026-12-02, awaiting re-runs

**Status: `draft (pre-gates)`.** This is not `ready-to-publish`. It becomes that only after
`python3 scripts/gate_status.py shaping-steps` reports all four gates PASS, the privacy policy
has a public URL, and the contact email exists.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Shaping Steps: Knit Row Plans | 29 / 30 chars |
| Short description | Turn knit and crochet increases or decreases into a plan you follow row by row. | 79 / 80 chars |
| Category | Lifestyle | |
| Tags | Knitting; Crochet; Crafts; Calculator; Hobbies. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet.** Hosting is a Founder account item (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The app's `AppConfig.privacyPolicyUrl` must be set to the same URL at release build time (`--dart-define=PRIVACY_POLICY_URL=...`) | public |
| Target audience | 16–17, 18+ (Orchestrator decision for all pilot apps: declared audience 16+; not in the Families programme) | |
| Contains ads | Yes (Google AdMob banners and capped interstitials) | |
| In-app purchases | No | |
| Website | none | |

## Full description (≤ 4000 chars)

Character count: 2,116 of 4,000.

```
Patterns love lines like "decrease 12 stitches evenly over the next 40 rows". Shaping Steps is a knitting and crochet calculator that works out where each of those changes goes, writes it as a numbered plan, and then walks you through it one row at a time while you knit or crochet.

THREE KINDS OF SHAPING
• Over rows: spread increases or decreases across many rows, such as sleeve tapers, side seams or necklines. You get a summary like "Dec 1 at each end every 7th row ×4, then every 6th row ×2", plus the full row list.
• Across a row: place increases or decreases evenly in one row or round, with a balanced repeat such as "*K8, M1; rep from * 8 times".
• Buttonholes: space buttonholes along a band, with matching margins at both edges.

Choose knit or crochet, flat or in the round, and where to shape: at each end, evenly, or at one edge. Crochet wording follows your US or UK terminology setting.

A STITCH CHECK ON EVERY PLAN
Each plan shows its start and end stitch counts and confirms that they add up. If the numbers can't work, for example too many decreases for the rows you have, you get a plain explanation and a suggestion instead of a broken plan.

WORK MODE: FOLLOW IT ON THE NEEDLES
• A large card shows the current row and what to do on it.
• Tap anywhere on the card to move to the next row. Undo goes back one.
• See how many rows are left until the next shaping row, and your stitch count after each row.
• Keep the screen on while you work, if you like.
• No ads are shown in Work mode.

YOUR PLANS, KEPT ON YOUR PHONE
Save as many plans as you need, one per project. Your place in each plan is remembered, so you can put the work down and carry on later. Plans stay on your device. There is no account or sign-up, and the calculators work offline.

GOOD TO KNOW
• Stitch and row inputs go up to 2,000. Buttonholes go up to 100 per band.
• The app is free and supported by ads. Ads appear on the planning screens, never in Work mode.
• Light and dark themes follow your phone's setting.

Shaping Steps does the counting for you, so you can follow the plan without keeping a tally on paper.
```

Copy notes (for the uniqueness and compliance gates):
- Written from the app's own strings (`lib/app/strings.dart`) and the spec. Every claim maps to
  a shipped feature tested by QA (AC1–AC8). No competitor names, no "best/#1/most" claims, no
  ratings or award claims, and no keyword lists.
- It does not reuse phrasing from `research/competitors.csv`. For example, it avoids
  "lays out how", "two methods easier or balanced", "step by step or compact pattern" and
  "2-1-10" notation.
- "Calculators work offline" is accurate: all maths and storage are local. Ads need a network
  connection, and the app shows no ads without one.

## Keywords

Primary: **knitting calculator** · Secondary: **increase evenly / decrease evenly**, **crochet
increase decrease**, **row counter**, **sleeve shaping**, **buttonhole spacing**

Research (2026-12-02, free sources only, no logins):
- **Play search autocomplete** could not be queried directly from this environment. The
  suggest endpoint was refused by the egress proxy (HTTP 403), and `play.google.com/store/search`
  is robots-disallowed for the fetch tool. As a free substitute, I used web search over Play and
  App Store listings, plus the competitor set in `research/competitors.csv`.
- "Knitting Calculator" is the literal title of three tracked competitors (Android and iOS) and
  the top phrase in web results for shaping-maths queries. That makes it the head term. It
  sits in the first sentence of the full description ("a knitting and crochet calculator")
  and, as "knit and crochet", in the short description. It is no longer in the title (see
  "Title change" below).
- "Increase/decrease evenly" is the dominant phrasing on tutorial and calculator pages (DROPS,
  Lion Brand, KC Guild and several web calculators). It is used naturally in the description.
- "Row counter" is the 1M+ adjacent category (My Row Counter). It is covered by the Work mode
  section, which describes tapping through rows. It is not stuffed.
- "Sleeve shaping" / "sleeve decreases" is the most common use of over-rows shaping on
  pattern-help pages. Only Amidoria (100+ installs) targets it, so it is the low-competition
  long tail.
- "Buttonhole spacing" is a long tail. StitchEven alone covers it.
- **Recheck before upload:** once a Play Console account exists, type the primary and
  secondary keywords into Play search on a device to confirm the autocomplete suggestions, and
  adjust the description wording (not the title) if a phrasing is clearly preferred.

## Title change (2026-12-02, after uniqueness gate attempt 1)
- **Was:** "Shaping Steps: Knit Calculator". **Now:** "Shaping Steps: Knit Row Plans" (29 chars).
- **Why:** the uniqueness gate took 2 points off because "Knit Calculator" is a generic
  suffix next to the competitor titles "Knitting Calculator". The new subtitle describes what
  the app makes, a row-by-row plan, which no tracked competitor title says. It keeps "knit"
  in the title, and "knitting calculator" moves into the description's first sentence.
- **Effects:** the uniqueness gate notes a re-run if the title changes, so uniqueness needs a
  delta re-check. The compliance gate's F51/F52 character counts need a delta check, and the
  legal gate's store-copy check should look at the new subtitle. The feature graphic shows
  only "Shaping Steps" and is unchanged.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md)
- Feature graphic 1024×500: `store/feature-graphic.png`. It uses the original icon, the
  title, and the tagline "Increases and decreases, planned row by row." in Roboto
  (Apache-2.0, from the Flutter SDK) on the ASSETS.md palette.
- Phone screenshots, 1080×1920, under `store/screenshots/`:
  1. `01-plans.png`: Plans home with three saved plans and progress.
  2. `02-new-plan.png`: New plan form, over-rows mode, 60 → 48 sts over 40 rows.
  3. `03-plan-result.png`: Plan result with summary, stitch check and row list.
  4. `04-work-mode.png`: Work mode on row 7 of 40, a shaping row.
  5. `05-across-a-row.png`: Even increases across one round (64 → 72).
  6. `06-buttonholes.png`: 7 buttonholes on a 100-st band.
- How the screenshots are made: `app/test_store/store_screenshots_test.dart` renders the real
  app widgets with fake (never-initialised) ad services, so no ad slot appears. Regenerate
  with `cd apps/shaping-steps/app && flutter test test_store/store_screenshots_test.dart
  --update-goldens`. The file sits outside `test/`, so the QA suite is unchanged.
- Rendering caveat: the shots come from the Flutter test renderer, not a device. Plans in the
  shots are given custom names because the SDK's bundled Roboto lacks the "→" glyph used in
  default plan names. On a phone, Android's system fonts render it. Optional: before upload,
  recapture on an emulator (`integration_test` on the CI emulator runner) for status-bar
  realism. This is not required by Play.

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (reference/calculator tool).
Violence: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none (no simulated gambling, no loot boxes) · User interaction: none (no chat, no
user-generated content, no sharing between users) · Shares location: no (the app does not
access device location; the ads SDK's IP-derived approximate location is declared in Data
safety, not here) · Digital purchases: no · Contains ads: yes (max ad content rating set to
PG in `RequestConfiguration`). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First release.
• Plan increases and decreases over many rows, across a single row, or for buttonholes.
• Knit or crochet, flat or in the round, US or UK terms.
• Work mode: tap through your plan row by row, with undo and keep-screen-on.
• Plans and progress are saved on your device.
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on the Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2) and support email (#7). It also needs all ship gates to
PASS. It will be released in a week with ≤ 3 releases, and not on the same day as
`yarn-runway` (same niche, portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`).
2. Public privacy-policy URL. Put it in this table, in the release build's
   `PRIVACY_POLICY_URL`, and in Play Console.
3. Support email. Put it in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
