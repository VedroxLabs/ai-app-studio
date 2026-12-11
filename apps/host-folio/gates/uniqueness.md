---
gate: uniqueness
app: host-folio
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-11
attempt: 1
---

# Uniqueness gate (final, pre-ship): Host Folio (slug host-folio)

## Verdict
**PASS, 84/100** (80 needed). Every hard check passes, and all seven pre-check binding conditions hold in the built app and in the store package. The name search found no app called "Host Folio" or "HostFolio". Two things narrow the differentiation compared with the pre-check, and both are scored below:
- **flow pro** (Play, House & Home, 1K+) is an Android hosting-history app. It has guest notes, visit tracking, "last time you hosted" and seating. The pre-check's "on Android nothing comparable exists" no longer holds for guest history plus seating.
- **Hearth: Party Planner** (iOS) warns before duplicate bring-list dishes and exports place cards.

Neither app has a served-before / avoids guard per guest while the menu is being built, "sat together last time" hints, or monogrammed menu, place and thank-you cards. The listing makes no "only" or "first" claim, so the copy stays true.

**Scope:**
- app at 8ea8068: `lib/`, manifest, pubspec, `assets/crests/`, `tool/edition_tool.dart`. HEAD differs from 8ea8068 only in `test_store/store_screenshots_test.dart` (+4 lines), not in `lib/`.
- store package at 801c77b, unchanged at HEAD: `listing.md`, `icon-512.png`, `feature-graphic.png`, 8 screenshots.
- `concept.md`, `research/competitors.csv`, `gates/uniqueness-precheck.md`, `ASSETS.md`.
- Portfolio: every other app's `listing.md` (or `concept.md`), store icon, feature graphic, screenshots and registry palette.

Viewed: the icon, the feature graphic, and screenshots 01, 03, 05 and 08. All 10 images are 24-bit RGB at the right sizes (512², 1024×500, 1080×1920).

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| 1. Served-before guard is the core loop | **Holds.** `lib/features/guard/guard.dart`. Screenshot 01 (first in upload order) shows "Your note says: Priya avoids mushrooms" and "From your notes: Priya had this on 20 Sep 2026" with Keep anyway. The description opens with the reminders section. Seating shows hints only (screenshot 03) |
| 2. No "only app that remembers" / "first" / "only on Android" | **Holds.** No such wording in the title, short or full description, or release notes |
| 3. No event-planner or recipe features | **Holds.** A grep of `lib/` finds no RSVP, invitation, to-do, budget, vendor, shopping or recipe feature. The only matches are a doc comment that forbids them and a seating search "node budget" |
| 4. Edition run truly capped, 600 Guest cap stated | **Holds.** `tool/edition_tool.dart issue` refuses Founding numbers outside 1–300, reuse, a third Guest code and a sixth Review code. It keeps a numbers-only issuance log. The listing states the 600 cap next to the 300 figure |
| 5. Honest scarcity wording | **Holds.** The listing uses the allowed sentence. Codes are "decorative", "never sold", and the app is "complete without a code". There is no counter and no "only N left", club, members or exclusive wording |
| 6. Cards are our own design | **Holds.** 10 crests (ring … rule) are pure geometric SVG plus initials: no shields, arms or real crests. The card layouts (Margin, Tent, Corner …) are this app's own painters. The feature graphic is ≥ 24 pHash from every other feature graphic, including Ghar Register (36) and Roz Ek Sawal (26) |
| 7. No ads module, no IAP, no INTERNET | **Holds.** The pubspec has only `crypto` and `cryptography` (no studio_core ads, no `in_app_purchase`). The manifest removes INTERNET, ACCESS_NETWORK_STATE and AD_ID |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | **PASS.** `similarity_check.py` on concept.md gives max 0.036 (story-chair), 0.032 (hook-across), 0.031 (cable-harp). The store copy (short + full, 3,011 chars) vs every other listing gives 0.145 story-chair, 0.142 hook-across, 0.141 cable-harp, 0.134 mix-ledger, and ≤ 0.132 for the rest. Ghar Register, the other card-making app, scores 0.019. All are below the 0.30 review line |
| Text similarity vs store competitors | < 0.60 | **PASS.** Concept: 0.258 The Host, 0.197 Menu Memory. Store copy vs competitors.csv: 0.164 The Host, 0.132 Menu Memory, ≤ 0.088 for the rest. Copy vs competitors found today (summaries of their listings): 0.208 flow pro, 0.129 Hearth, 0.124 Lecida Host. All are below 0.40 |
| Icon pHash distance vs our icons | ≥ 12 | **PASS.** `8e493136c7c39c6d`. Nearest are 16 boiler-shift (pixel-art copper gauge on soot, not alike when viewed), 20 float-rule, 24 cable-harp, and ≥ 26 for the rest. `--icons` gives PASS |
| Feature graphic / screenshots (advisory) | – | The feature graphic `a47236b096db9cc9` has its nearest at 24 (pinhole-bench). Screenshots are nearest at 16–24, except 08-welcome vs pinhole-bench 02-coverage at **8**. Viewed side by side, that is a false positive from the shared layout: light ground with a dark full-width button at the bottom. One is a monogram and crest picker, the other a pinhole calculator form. No shared content or composition |
| Name not confusingly similar to a Play app in the same category | – | **PASS.** Searches on 2026-12-11: `"Host Folio" app`, `"HostFolio" OR "Host Folio" dinner party app Google Play`, `dinner party notes app Android guests dishes served seating place cards`, plus the pre-check's 12-05 search. No app is called Host Folio or HostFolio. Nearest names: HostMost (iOS, poker/expenses, 0.56), Host App (iOS, 0.56), Folio Reader (0.45), HostParty (iOS, 0.42), HostBook: Digital Guestbook (Play, Travel, vacation rentals, 0.38), The Host (iOS, 0.30), Lecida Host (iOS, 0.32 bare / 0.67 full title). On full titles, BigNight: Dinner Party Planner is 0.63 because of the shared generic descriptor "Dinner Party". All are below 0.85. None combines Host with Folio, and none is a Food & Drink Android app with this name |
| No third-party IP | – | **PASS.** The icon, crests, seals and card art are original studio SVG (ASSETS.md). Fonts are OFL. No brand or competitor names in upload copy or images. Sample guests are fictional. The trademark search for HOST FOLIO and FOUNDING TABLE belongs to legal-screen |
| Registered in `studio/registry/concepts.csv` | – | **PASS.** Row `host-folio`, status `approved`. This gate recorded the icon hash |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 20 | A per-guest served-before and avoids guard while building the menu, plus "sat together" seating hints, plus monogram cards. No app of ours does this, and no competitor found combines them. Loses 5 because guest history of what was served exists in The Host, Menu Memory and (on Android) flow pro, and Hearth warns about duplicate bring-list dishes and has keep-apart seating |
| Content set | 20 | 17 | 10 original geometric crests, 8 card layouts, seals and ornaments, all unique to this app, and a fictional sample table. Loses 3 because most content is the user's own data, and the fonts are stock OFL |
| Visual identity | 15 | 12 | Plate + cutlery + gold rosette icon is a unique silhouette (pHash ≥ 16). Linen/navy/gold is unique as a set, and the gold is ≥ 15.6 ΔE from everything. Loses 3: **navy #1B2340 is ΔE 6.8 from Flyaway Ticket's dusk violet and 7.8 from Cable Harp's night navy** (the asset-art flag; both registered after the pre-check). Accepted because there navy is a game playfield and here it is ink on linen, but it is close. Linen ground ≤ 3.7 from other pale grounds (generic) |
| Screen flow / UX | 15 | 13 | Welcome "Set your mark" → Dinners → Dinner menu with guard → Table → Cards → Guests/Dish book. No other app of ours has this sequence. Loses 2 because the settings/backup/list skeleton is shared with the portfolio |
| Name & store copy | 10 | 8 | The name is unused and the copy is original (≤ 0.145 vs own, no templated paragraphs). Loses 2 because "Host" is crowded in this niche (The Host, Lecida Host, HostParty) and "Dinner Party" is shared with BigNight's title |
| Audio / feel | 5 | 5 | No audio assets |
| Audience / positioning | 10 | 9 | Adults who host dinners at home. Buy once, no ads, no network permission, against subscriptions (The Host), account/cloud (flow pro) and ad-funded planners. Loses 1 because flow pro also markets "private, no ads" on Android |
| **Total** | **100** | **84** | |

## Evidence
- `python3 scripts/similarity_check.py apps/host-folio/concept.md --registry studio/registry/concepts.csv --competitors apps/host-folio/research/competitors.csv` gives `Verdict: PASS`, exit 0.
- `python3 scripts/similarity_check.py --icons apps/host-folio/store/icon-512.png` gives `Verdict: PASS`, exit 0. Pairwise icon, feature-graphic and screenshot distances come from `imagehash.phash` against every other app's `store/` images.
- Store copy: `features` and `cosine` on short + full description vs each other listing (all 13 other apps have one), competitors.csv summary + keywords, and listing summaries of newly found apps. `name_ratio` on the bare name and the full title.
- Web (no logins, 2026-12-11): play.google.com `com.finder.flow` (flow pro), `com.hostbook` (HostBook); apps.apple.com id6772007044 (Lecida Host), id6790876777 (Hearth), id6754164744 (HostMost).
- Palette ΔE: ASSETS.md check from 2026-12-06, re-read against the current registry rows.

## Registry data
- palette: `linen #F5F1EA / midnight navy #1B2340 / antique gold #B08D57` (already in row)
- icon_hash: `8e493136c7c39c6d` (recorded by this gate)
- differentiator: already in row; still accurate

The status stays `approved`, as for the other gate-passed apps. The orchestrator moves it to `shipped-ready` once compliance and legal also PASS. Today `gate_status.py` shows QA PASS and compliance and legal MISSING.

## Notes
- **Re-run triggers:** any change to the title, icon, feature graphic, screenshots or description paragraphs, or an "only", "first" or "only on Android" claim. Also re-run if an app named Host Folio or HostFolio appears on Play. If the Founder drops the codes (F-20), deleting the Founding Table paragraph needs no re-run.
- **legal-screen:** trademark search for HOST FOLIO and FOUNDING TABLE (classes 9, 42). "Guest folio" is a hotel billing term (search noise, not confusion).
- **market-analyst (advisory):** add flow pro (`com.finder.flow`), Hearth and Lecida Host to `research/competitors.csv`. flow pro is the closest Android app.
- **asset-art (advisory):** the navy is close to two batch-sibling game palettes. A future refresh could shift Host Folio's ink slightly warmer, but that is not required.
