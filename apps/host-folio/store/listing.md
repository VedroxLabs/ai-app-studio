# Store listing: Host Folio (`host-folio`)

Author: growth-publisher · Date: 2026-12-11 · Gates: QA attempt 1 FAIL (2026-12-07, at 3bf96e4; fixes D1–D4 in 8ea8068), attempt 2 PASS (58ed4d3); uniqueness PASS (2eb2ede); compliance **BLOCK** (icon badge, fix in progress); legal **BLOCK** (credits/ASSETS, fix in progress)

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py host-folio` to report all four gates PASS (today: QA and uniqueness PASS,
compliance and legal BLOCK pending fixes), a public privacy-policy URL, a support email, a Play
payments profile, and the open items at the end. The ship gates read this draft.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Host Folio: Dinner Party Notes | 30 / 30 chars |
| Short description | Recall who ate what, seat the table, and make monogrammed menus and place cards. | 80 / 80 chars |
| Category | App → Food & Drink (HF-10) | |
| Tags | Dinner party; Hosting; Menu planner; Seating plan; Notebook. Pick the closest matches from Play Console's tag list at upload | up to 5 |
| Price | **Paid: US$12.99 / ₹999**, other countries on Play's suggested conversion (spec header; `studio/decisions/log.md` 2026-12-05). Set in Play Console only, never in the title, icon, screenshots or descriptions (HF-9). Needs the Play payments profile (Founder item F-16) | |
| Contact email | `{{SUPPORT_EMAIL}}`: **not chosen yet** (F-12; docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (F-13; docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` | public |
| Target audience | 18+ (HF-10: adults who host dinners; no alcohol content; not in the Families programme) | |
| Contains ads | **No** (no ads SDK; `studio_base` only, HF-1) | |
| In-app purchases | **No** | |
| Website | none | |

Title choice: brand first, then what it is in plain words. "Dinner party" is the search phrase
competitors and users share (see Keywords); "Notes" is honest about the product (a private
notebook whose reminders are the host's own notes played back) and keeps away from "Planner",
which the event-planner competitors own and which would invite the RSVP/to-do/budget
expectations the precheck excludes (U3). No price, no "premium", no superlative (HF-9).

## Full description (≤ 4000 chars)

Character count: 2,928 of 4,000.

```
Host Folio is a private notebook for people who host dinners at home. It remembers your guests, your dinners and the dishes you served, and it reminds you of your own notes while you plan the next menu. Then it helps you seat the table and make menus, place cards and thank-you notes with your own monogram.

Reminders while you build the menu
Choose tonight's guests and add dishes course by course. Under each dish, Host Folio shows what your notes say about it: "From your notes: Priya had this on 20 Sep 2026", or "Your note says: Priya avoids mushrooms". Dishes already planned for another dinner are flagged too. The reminders update as you change guests, dishes or the date. They never stop you: tap Keep anyway and the note steps aside for that dinner. They are your own notes played back to you, not a check of ingredients.

Guests and a dish book
Each guest has a name or nickname, what they like, short phrases about what they avoid, and private notes only you see. Their history fills in by itself: the dinners they came to, the dishes they were served and their last neighbours at the table. The dish book lists every dish with your notes and who had it, and when.

Set the table
Pick a round table (2 to 14 seats) or a long one (4 to 20) and drag names onto seats. Guests who sat side by side last time, or across from each other on a long table, are marked "Sat together on 14 Nov". Tap Mix it up for a seating that keeps last time's neighbours apart wherever the table allows.

Cards with your mark
Your initials become a monogram in one of ten crest styles. Make a menu, place cards for every guest, or thank-you notes, each with two layouts to choose from. Export a PDF on A4, US Letter or A5 paper, or a PNG image, then share it or save it where you like. Fonts and designs are built into the app, so cards are made offline.

Founding Table seal
A numbered run of 300 Founding Table codes is issued by invitation; each comes with two Guest codes, so no more than 600 Guest codes exist. A code adds a decorative seal to your cards and two extra card layouts. Host Folio is complete without a code: every feature above works for everyone, and codes are never sold.

Private by design
No account and no sign-in. No ads, no analytics and no tracking. The app has no internet permission, so your guests and dinners stay in its private storage on your phone, and they are left out of Android's cloud backup. For your own copy, save an encrypted backup file protected by a passphrase you choose; the app never stores the passphrase. Files leave your phone only when you share or save them. Delete a guest, a dinner, or everything, at any time.

Made with care
A light Linen theme and a dark Candlelight theme that follow your phone's setting. Large text is supported. Try a sample table of fictional guests first and remove it with one tap, or start fresh.

Bought once. No subscription, no in-app purchases, no ads.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `lib/features/` (`guard/`, `seating/seating.dart`,
  `table/table_screen.dart`, `cards/card_layouts.dart`, `backup/backup_crypto.dart`,
  `settings/settings_screen.dart`), `lib/features/data/models.dart`, `assets/crests/`, the
  spec, both pre-gates and `gates/qa.md` (attempt 1) plus the fixes in 8ea8068. Every claim
  maps to shipped, tested behaviour:
  - guard copy is the app's own strings (`Strings.guardServed`, `guardPlanned`,
    `guardAvoids`), the example names and dates are the screenshot data; re-runs on guest,
    dish and date edits; never blocks; Keep anyway per dinner: spec Core loop, AC 3, guard
    tests; screenshots 01, 07. "Not a check of ingredients" keeps HF-4 (no "allergy",
    "allergen", "safe", "dietary safety" or "medical" anywhere in the copy; checked by grep);
  - guest fields (name/nickname, Likes, Avoids, private notes) and history (dinners, dishes
    served, last neighbours): HF-3, `Strings.historyLabel` …`lastNeighbours`, AC 8;
    screenshot 06. Dish book "who had it": `Strings.whoHadIt`, `qa_reach_test`;
  - round 2–14 and long 4–20 seats (`TableShape`), drag to seat, "Sat together on …" for side
    by side or across on a long table, Mix it up (`mixItUp`: fewest repeat neighbours,
    exhaustive search, so "wherever the table allows"): AC 4; screenshot 03;
  - ten crest styles (`assets/crests/crests.json`, 10 SVGs; spec minimum 8), three card types
    with two layouts each plus two Founding-only (`cardLayouts`, 8 total), PDF on A4/US
    Letter/A5 and PNG, share sheet or SAF save, bundled OFL fonts, no network: AC 5;
    screenshots 04, 05, 08;
  - Founding Table paragraph uses the precheck's allowed sentence ("a numbered run of 300
    Founding Table codes, issued by invitation", condition 5) and states the 600 Guest code cap
    next to the 300 figure (condition 4). It says the code is decorative, unlocks the seal and
    two layouts only, that the app is complete without one and that codes are never sold
    (HF-6, HF-8; `Strings.editionLine`). No "only N left", "members", "club", "exclusive",
    "claimed", buy, request or waitlist wording. **Depends on F-19/F-20** (open item 4);
  - "No internet permission": release manifest has no `INTERNET`, `ACCESS_NETWORK_STATE` or
    `AD_ID` (`tools:node="remove"`; QA attempt 1, CI run 47732054613); cloud-backup exclusion
    in `data_extraction_rules.xml` and `backup_rules.xml` (HF-5, AC 9). "Encrypted backup file
    protected by a passphrase" is all the copy says about the cipher: AES-256-GCM with a key
    from PBKDF2-HMAC-SHA256 at 600,000 iterations (`backupIterations`), named only in the
    privacy policy. No "military-grade", "bank-level", "unhackable" or Argon2 claim (HF-5);
    passphrase never stored (`Strings.lostPassphraseWarning`);
  - deletion routes: `Strings.deleteGuest`, `deleteDinner`, `deleteAll` (AC 10);
  - Linen and Candlelight themes following the system (`Strings.themeSystem`); large text:
    QA ran every screen at 200 % font on 360 × 640 dp without overflow. The copy says "large
    text is supported", not a percentage;
  - sample table of fictional guests, removable in one tap (`Strings.sampleBanner`,
    `removeSample`, AC 13);
  - "Bought once. No subscription, no in-app purchases, no ads": paid app, no
    `in_app_purchase`, no ads SDK (`no_ads_dependency_test`, `policy_test`).
- **Precheck condition 2:** no "only app that remembers what you served", no "first" or
  "only on Android" claim. The copy leads with the guard, the cards and buy-once with no ads.
- **No claims the app does not meet.** No "best", "#1", "ultimate", "perfect", "smart" or
  "AI". No event-planner or recipe wording (invitations, RSVP, to-dos, budget, vendors,
  recipes, shopping lists; U3). No alcohol, wine or pairing (HF-10). No "family" or "kids".
- **No third-party names** in title, descriptions, release notes, screenshots or feature
  graphic: no competitor, brand, real person or font vendor. Guest names in the copy and
  shots are the fictional sample guests.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description; other apps' listing.md, or concept.md where no listing exists;
full title for name ratios). Thresholds: 0.30 own portfolio, 0.40 store, name 0.85
(measured 2026-12-11):

| Compared with | Text cosine | Name ratio |
|---|---|---|
| Own listings (11 apps) | ≤ 0.145 (story-chair) | ≤ 0.41 (shaping-steps) |
| cable-harp / flyaway-ticket concept.md (batch siblings without a listing) | ≤ 0.101 | n/a |
| Registry rows of other apps (all fields) | ≤ 0.064 (cable-harp) | ≤ 0.32 |
| The Host - Seating plan & more (iOS) | 0.165 | 0.43 |
| Menu Memory / Cookbash / Fiesta / Event Planner / BigNight | ≤ 0.130 | ≤ 0.63 (BigNight: Dinner Party Planner, shared "Dinner Party") |

All below the lines. Competitor rows are the one-line summaries in
`research/competitors.csv`, so treat those scores as indicative.

## Keywords

Primary: **dinner party** ·
Secondary: **seating plan**, **menu cards**, **place cards**, **guest notes**,
**dinner party planner**

Research (2026-12-11, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (the suggest endpoints
  time out through the egress proxy; same as our other listings). Substitutes:
  `research/competitors.csv`, the precheck's store review and the registry keywords.
- Competitor keywords cluster on "party planner", "event planner", "guest list", "RSVP"
  (Fiesta, Event Planner) and "dinner party host seating plan guest history" (The Host, iOS).
  None of the Android rows covers menu or place cards. "Dinner party" is in the title;
  "seating", "menu", "place cards", "guests" and "notes" occur naturally in the description,
  never as a list. "Planner" is used only as a search phrase here, not in the copy.
- **Recheck before upload:** type the keywords into Play search on a device and adjust
  description wording (not the title) if a phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB). Unchanged.
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB), rendered by
  `app/test_store/store_screenshots_test.dart` from the app's own card painters: a linen
  ground, "Host Folio" centred at top in the app's Cormorant Garamond, the line
  "YOUR GUESTS · YOUR MENUS · YOUR CARDS" in Inter, and below it a real Margin-layout menu
  card for the sample "Winter solstice supper" flanked by four real Tent place cards (Priya
  N., Daniel O., Mei L., Kwame A.), all carrying the "CL" monogram. Light ground, centred
  title, no icon tile, no dark text column: not the dark / text-left / icon-right layout. No
  seal (no edition code entered), no price, no alcohol, no brand names.
- Phone screenshots, **1080×1920 portrait**, 24-bit PNG (no alpha), under
  `store/screenshots/`, in upload order:
  1. `01-menu-notes.png`: Dinner, "6 notes for this menu"; Starter "Wild mushroom tartlets"
     with "Your note says: Priya avoids mushrooms"; Main "Saffron fish stew" with two "From
     your notes" served-before reminders; Keep anyway on each.
  2. `02-dinners.png`: Dinners home, two upcoming and two past dinners with note badges.
  3. `03-table.png`: round table, six seats, dotted "sat together" lines and three "sat
     together on 14 Nov" hints, "Everyone has a seat."
  4. `04-menu-card.png`: Cards, Menu, Margin layout preview of the winter menu.
  5. `05-place-cards.png`: Cards, Place cards, Tent layout preview for Priya N., A4, PDF/PNG.
  6. `06-guest.png`: guest Daniel O.: likes, avoids "coriander", the HF-3 helper text,
     private notes, history.
  7. `07-candlelight.png`: the dinner in the Candlelight theme with a "also planned for Sofia
     on 10 Jan 2027" reminder and an avoids note.
  8. `08-welcome.png`: Welcome, "Set your mark", the CL monogram, ten crest styles,
     "Everything stays on this phone. No account, no ads.", Start fresh.
- Data in the shots: a fictional host "CL", eight fictional guests and four dinners typed in
  through the real `FolioController` into the real SQLite store (in memory); every screen
  reached through real taps and scrolls; guard notes, hints and card faces computed by the
  app. "Today" fixed at 7 Dec 2026. No edition code, no alcohol, no real people, no brands.
- How they are made: `app/test_store/store_screenshots_test.dart` (outside `test/`, so the QA
  suite is unchanged). It runs with `flutter run` on the headless flutter-tester device so the
  bundled fonts render (`flutter test` forces test fonts). Real elevation shadows are on
  (`debugDisableShadows = false`, restored in teardown). Regenerate from
  `apps/host-folio/app`:
  1. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 30 s);
  2. flatten to 24-bit PNG (renders are opaque, so lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  Re-run on 2026-12-11 against the app at 8ea8068 (QA fixes): all nine files came out
  byte-identical to the committed ones. No file under `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Play allows 2–8 phone screenshots: upload all 8.

## Content rating (IARC questionnaire answers)
Category: App (reference/utility, not a game). Violence: none · Fear: none · Sexuality: none ·
Language: none · Controlled substances: none (no alcohol features or imagery, HF-10) ·
Gambling: none · User interaction: none (no chat, no sharing inside the app, no online
content; files leave only through Android's share sheet or a save the user starts) · Shares
location: no · Digital purchases: no (the app price is paid on Play; no in-app purchases;
edition codes are free and never sold, HF-6) · Contains ads: no. Expected result: Everyone /
PEGI 3 / equivalent. The target audience is still declared 18+.

## Data safety
See `store/data-safety.md` ("collects or shares: No"). It must match
`store/privacy-policy.md`.

## App access (Play Console)
All features work without a login. The Founding Table seal and its two layouts need a code:
put one **Review code** ("Founding Table · Review copy", not numbered) in App access notes
(HF-8). That needs the real signing key (F-19) first.

## Release notes (v1.0.0)
```
First release.
• Reminders from your own notes while you plan a menu: who had a dish, and what they avoid.
• Seat round or long tables and see who sat together last time.
• Monogrammed menus, place cards and thank-you notes as PDF or PNG.
• Everything stays on your phone, with an encrypted backup file you control.
```
315 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder items: Play Console (#1), payments profile
(F-16), developer name and support email (F-12), privacy-policy hosting (F-13), the
code-signing key (F-19), plus all ship gates PASS. Release in a week with ≤ 3 releases.

## Open items before `ready-to-publish`
1. QA re-test of 8ea8068 (D1–D4), then compliance, uniqueness and legal gates all PASS.
   Compliance: the `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` ruling (QA AC 2), this listing
   and `data-safety.md`. Legal: trademark search of "Host Folio" and "Founding Table"
   (precheck note).
2. Public privacy-policy URL (F-13): in this table, in the release build's
   `PRIVACY_POLICY_URL`, and in Play Console.
3. Developer name and support email (F-12): in this table and in `privacy-policy.md`.
4. F-19 (signing key) and F-20 (who receives the 300 codes). If the Founder decides not to
   issue codes, delete the "Founding Table seal" paragraph and its release-notes mention (none
   today) before upload; the rest of the copy stays true.
5. F-16 payments profile before a paid listing can be created; price as above.
6. Data safety: the signed release AAB's merged manifest re-checked for zero network
   permissions (data-safety.md, "Must stay consistent with").
