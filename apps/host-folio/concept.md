# Concept brief: Host Folio

- **Slug:** `host-folio`  ·  **Kind:** app  ·  **Tier:** mid
- **Category (Play):** Food & Drink  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05
- **Portfolio line:** Premium (paid, no ads, edition codes)

## One-line pitch
For people who host dinners at home, Host Folio is a paid, ad-free private hosting book. It remembers who sat at your table, what you served them and what they like or avoid, warns you before you serve the same dish to the same guest twice, and prints elegant menu and place cards that carry your personal monogram and, for the invited Founding Table owners, a numbered edition seal.

## The gap
Serious home hosts want a record of "who came, what I served, what they like", and they keep it in spreadsheets because the apps for it died or never reached Android:
- A Food52 Hotline thread asks for exactly this: an app to record which guests attended and what was served. The poster's app, **Au Menu**, has disappeared, and the replies suggest a spreadsheet.
- **Menu Memory** (iOS only, $1.99) does guest-and-dish history but has no ratings, no cards and no Android version. **The Host** (iOS only) does guest history and seating but is free up to 20 guests and then needs a **yearly subscription**. **BigNight** (iOS, $3.99, last major update around 2018) has menus by course, but reviewers complain they can't edit recipes, have no notes field and see no table seating.
- On Android the hosting apps are **general event planners**: Party Planner & Guest List (Fiesta, ~300K, 4.3, ads + IAP) and Event Planner – Guests, Todo (100K+, 4.1). Reviewers complain of "heavy ad volume" and "ads still appeared after payment". Neither keeps a history across dinners or knows what a guest was served.

Nobody on Android sells a **calm, ad-free, buy-once** hosting book. Nobody anywhere turns the host's taste into artifacts their guests see at the table, which is where peer status and word of mouth come from.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Party Planner & Guest List – Fiesta (com.ssrc.appfiesta) | 100K+ (est. 314K) | 4.3 | Generic events, ads + IAP; no per-guest history |
| Event Planner – Guests, Todo (com.vlabs.eventplanner) | 100K+ | 4.1 | Ad-heavy, ads after payment; tasks/budget, no menu memory |
| Cookbash (com.cookbash) | 10K+ | 4.0 | Recipe/menu builder with guest surveys; not a host's private record |
| The Host – Seating plan & more (iOS) | n/a | too few | iOS only; guest cap then yearly subscription |
| Menu Memory (iOS, $1.99) | n/a | too few | iOS only; bare lists, no cards, no seating |

## Differentiator
1. **Guest memory.** Each guest has a card with dinners attended, dishes served, the host's private notes ("loves smoky flavours, no pork, prefers tea after dinner"), last seated next to, and who they've hosted you at. All of it is typed by the host and kept on the phone.
2. **"Served before" guard.** While building a menu for a guest list, the app flags any dish that one of those guests has already had at your table, and when. It also flags conflicts with their "avoids" notes. This is the core loop no Android app has.
3. **Table and seating.** A round or long table, drag guests to seats, with "seated together last time" hints so the table mixes differently.
4. **Cards your guests see.** Menu cards, place cards and a thank-you card are typeset from your menu and seating in a few curated layouts (bundled open-licence fonts). They are exported as print-ready PDF or image through the share sheet. Every card carries the host's **monogram**, generated from initials in a choice of crest styles. This is the shareability engine: the cards are on the table and in guests' photos.
5. **Founding Table edition (scarcity, no server).** The studio issues a fixed run of **300 numbered Founding Table codes**, each signed offline with the studio's Ed25519 private key. The app embeds only the public key and verifies a code on the device. A valid code adds a gold seal reading "Founding Table · No. 047 of 300" to the host's monogram on every card, plus two exclusive card layouts. Each Founding code comes with **two signed "Guest of No. 047" codes** that the owner can pass to friends. The lineage is part of the signed payload, so it is visible on the friends' seal. Without a code the app is fully usable. The code is status, not a paywall, which keeps Play review simple.
6. **Private by design.** No account, no ads, no analytics, no network permission at all. Data lives on the device, with an optional encrypted backup file the user saves wherever they like.

**What a server version would add (Founder item F-17, not needed for v1):** one-time redemption (an offline code can be copied, although the number printed on cards makes duplicates socially visible), revocation, a live "212 of 300 claimed" counter, owner-issued invites beyond the pre-signed pair, and a shared family table across two phones. The cost is that it would store who invited whom, which is new personal data and a privacy-policy change.

## Monetization fit
Paid app, one-time price, **no ads and no IAP**.
- **Price point: US$12.99 / ₹999 (Play local tier), with other countries on Play's suggested conversion.** Hosting-book competitors are $1.99–$3.99 one-time or a yearly subscription. $12.99 is high enough to signal premium and fund a no-ads promise, and low enough to stay a single decision for an affluent buyer (less than the cost of the flowers on the table). In India, ₹999 is a recognised premium price ending that is still an impulse purchase for the target segment. An introductory "founding price" is not proposed, because discounts undercut the status signal.
- Expected sessions: 5–15 min per dinner planned (2–6 dinners a month for active hosts), plus a guest look-up before each. Revenue is all up front, so retention matters for reviews and referrals, not for ads.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 2/5 | 4/5 | 3/5 | 4/5 | 5/5 | **18/25** (≥ 17 to proceed) |

- **Demand 2:** a niche of dedicated home hosts. Evidence is qualitative (the Food52 request, two small iOS apps, the general party planners at 100K–300K). Paid apps sell in small numbers. This is a brand and portfolio piece, not a volume play.
- **Competition weakness 4:** Android has no hosting book with guest history. The iOS ones are tiny, capped or dated.
- **Build cost 3 (mid):** local relational data (guests, dinners, dishes), a seating canvas, a PDF/card renderer, Ed25519 verification with a permissive Dart package, and a no-ads variant of the starter. Ad-free requires `platform-core` to let an app opt out of the ads module without forking studio_core.
- **Ad fit 4, read as price fit for a paid app:** clear willingness to pay for ad-free tools in this audience (Event Planner reviewers paid to remove ads), and a one-time price beats the iOS subscription.
- **Originality 5:** "served before" guard, guest-visible monogrammed cards and signed numbered edition lineage. None of the competitors has any of the three.

## Rejection-rule check
- [x] Not aimed at under-13s (adult hosts; declared target audience 18+; no alcohol features or imagery)  - [x] No sensitive permissions (no network, no contacts import; guests are typed in)  - [x] No third-party IP (original monogram generator, open-licence fonts, no brand or celebrity menus)
- [x] No paid API/backend (offline edition codes; no server in v1)    - [x] Not a restricted category (no alcohol sales, no health claims: "avoids" is free-text preference, with no allergy or medical field)

Notes for later gates:
- **Compliance:** guest names and notes are third-party personal data entered by the user and stored only on the device. Data safety: none collected or shared, and no INTERNET permission at all. Compliance should confirm the "avoids" note wording so it does not become a health-data field.
- **Founder items:** F-16 (merchant profile) is required before a paid listing. Code issuance needs a studio signing key, which the Founder generates and keeps off the repo like the upload key (F-14). Handing codes to real people is contact outside the repo (CLAUDE.md rule 7), so it needs a Founder decision. F-17 can be answered "offline codes for v1".
- **Play review:** give reviewers one Founding code in the App access notes so they can see the seal. The app is fully functional without it.
- **Palette idea:** linen #F5F1EA background, midnight navy #1B2340 primary, antique gold #B08D57 seal. Icon idea: a monogram plate seen from above with a small numbered seal.
