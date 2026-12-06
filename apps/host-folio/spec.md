# Spec: Host Folio (`host-folio`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-06 · Tier: mid · Line: Premium (paid, no ads, no IAP)
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[U1–U7]** = its numbered conditions 1–7) ·
Compliance pre-build: `gates/compliance-prebuild.md` (PASS, conditions **[HF-1–HF-12]**) · Decision log 2026-12-05 (premium model). All conditions are binding.
Price (set in Play Console, never in the app, title or icon **[HF-9]**): US$12.99 / ₹999, other countries on Play's suggested conversion. Scaffold: `python3 scripts/new_app.py host-folio --name "Host Folio" --kind app --no-ads` (`packages/studio_base` only).

## Goal
For adults who host dinners at home: plan each dinner and be reminded, while you build the menu, which of tonight's guests already had a dish at your table and what they avoid. Then set the table and print monogrammed cards. Private, offline, bought once.

## Screens
Premium craft throughout: serif display + clean sans, generous spacing, 200–300 ms eased transitions, light haptics on drag/drop and confirm, no spinners over 300 ms without a message, purposeful empty states. Light "Linen" theme plus dark "Candlelight" theme (follows system). Portrait; layouts survive 200% font on 360 × 640 dp; TalkBack labels on every control; text contrast ≥ 4.5:1. English only in v1.
| # | Screen | Purpose | Key elements |
|---|---|---|---|
| 1 | Welcome (first run) | Set the host's mark | Initials (1–3 letters) → live monogram in crest styles; line "Everything stays on this phone. No account, no ads."; "Try a sample table" (fictional guests/dinners, one-tap remove) or "Start fresh" |
| 2 | **Dinners (home)** | Plan and look back | Upcoming and past dinners (date, occasion, guest count, guard badge); "New dinner" |
| 3 | **Dinner** | Core screen | Date, occasion (free text), guests (pick or quick-add a name), menu by course (defaults: Starter, Main, Sides, Dessert, Coffee & tea; renamable), **guard notes inline on each dish [U1]**, summary strip "2 notes for this menu", buttons Table and Cards |
| 4 | Add dish | Menu entry | Autocomplete from the dish book (case/space-normalised, no duplicates); name + host's notes only **[U3]**; guard result shown before confirming |
| 5 | Table | Seating | Round (2–14 seats) or long (4–20); drag guests to seats; dotted line + "Sat together on 12 Oct" for neighbours who sat side by side (or directly across on a long table) last time both attended; optional "Mix it up" suggestion minimising repeat neighbours |
| 6 | Cards | Guest-visible artifacts | Type: Menu, Place cards, Thank-you; layout picker; live preview with monogram (+ seal if any); export PDF (A4, US Letter, A5; place cards as tent folds) or PNG; share sheet or save via SAF |
| 7 | Guests | Guest memory | Search; guest card: name/nickname, Likes (free text), **Avoids (short free phrases)**, private notes (incl. "hosted us on …" lines), history: dinners, dishes served with dates, last neighbours; Delete guest (confirm) |
| 8 | Dish book | Lookup | Each dish: notes, who had it and when |
| 9 | Monogram & edition | Status, optional | Monogram editor; "Enter a code" (paste field); seal preview; for a Founding owner: "Pass on Guest code 1 / 2" (share sheet). Line "Host Folio is complete without a code. Codes add a decorative seal to your cards." **[HF-8]** |
| 10 | Settings | Studio tiles (`studio_base`) | Theme; paper size; encrypted backup / restore; delete all data (confirm); privacy policy (external browser); licences; credits. No privacy-options/UMP tile |

## Core loop
New dinner → add guests → add dishes. **The guard [U1, HF-4]:** for every dish × guest pair it checks other dinners where that guest attended and that dish was served → "From your notes: Priya had this on 12 Oct 2026" (planned ones: "also planned for 3 Jan"). It also matches each Avoids phrase (case-insensitive, simple plural s/es) against the dish name and notes → "Your note says: avoids mushrooms". It re-runs when guests, dishes or the date change. It is a reminder only: never blocks; "Keep anyway" dismisses per dinner. → Table → Cards → export/share → after the dinner, the history feeds the next guard. **Out of scope [U3]:** invitations, RSVP, to-dos, budget, vendors, recipes, ingredient database, shopping lists, video steps, wine/cocktail pairing **[HF-10]**, any allergy/medical/religion/diet-for-health field **[HF-3]**.

## Edition codes [U4, U5, HF-6–HF-8]
- Format `HF1.` + base64url of: version, type (1 Founding, 2 Guest, 3 Review), number (1–300), guest index (0/1/2), Ed25519 signature (64 B). **No personal data in the payload [HF-7].** A Founding bundle string = the Founding code plus its two Guest codes; the app verifies all three offline and stores them locally.
- Seals: "Founding Table · No. 047 of 300"; "Guest of No. 047 · Founding Table"; Review: "Founding Table · Review copy" (not numbered, not part of the 300). Unlocks: seal + 2 exclusive layouts only. All functional features ship to everyone.
- Key: the app embeds only the public key, passed by `--dart-define=EDITION_PUBLIC_KEY=` (public keys are not secret). Dev/QA use a throwaway test key pair generated outside the repo. **No private key is ever in the repo, CI logs or the app.** The real key is Founder item **F-19**. A release build whose key fingerprint matches a listed test-key fingerprint, or which has no key, must fail the build script. Distribution is **F-20**. Without a key, the app works fully; only code entry says "Codes are not active in this build" (debug only).
- Signing tool (`app/tool/edition_tool.dart`, pure Dart, no key inside): `keygen --out <path outside repo>`; `issue` refuses numbers outside 1–300, any reuse, and more than 2 Guest codes per Founding number; Review codes capped at 5. It writes a numbers-and-dates-only issuance log next to the key (never recipient data). The numbers-only copy goes to `studio/decisions/` on issuance.
- Invalid code: "This code isn't valid for Host Folio." No counters, "left", "claimed", "members" or "club" wording, and no buy/request/waitlist copy anywhere.

## Content set
Type: tool + bundled design content. Card layouts: **≥ 2 per card type (6) + 2 Founding-only = 8**. Monogram crest styles: **≥ 8**, built from geometric primitives + initials, no real arms/royal/hotel/club crests **[U6]**. Sample table: 6 fictional guests, 3 dinners, ~15 dishes, no alcohol, no real people. Fonts: bundled OFL files (no runtime `google_fonts` fetch). Source: original. Stored at `assets/cards/`, `assets/crests/`, `assets/fonts/`, `assets/sample/sample_table.json`. Layouts share no template with Ghar Register's Hisaab card or Baithak Voice's story card **[U6]**.

## Ads
None. No ads SDK, interstitial, rewarded, app-open or IAP **[U7, HF-1]**. Play Console: Contains ads = No; Advertising ID = No.

## Data
Collected by our code: **none**. Nothing leaves the device; no network permission **[HF-2, HF-12]**. No analytics backend or crash reporting; any `studio_base` analytics facade must stay a local no-op. Stored locally (SQLite): guests, dinners, dishes, seating, notes, monogram, edition codes, settings. **All app data excluded from cloud backup** (`dataExtractionRules` + `fullBackupContent`); device-to-device transfer allowed **[HF-5]**. Backup file: AES-256-GCM, key from passphrase via Argon2id (or PBKDF2-HMAC-SHA256 ≥ 600k) run in an isolate with progress; passphrase never stored; lost-passphrase warning; SAF/share sheet, no storage permission; no plain export. Restore replaces all data after a confirm. Avoids helper text exactly: "e.g. not fond of coriander, prefers tea after dinner" **[HF-3]**. Deletion: guest, all data, uninstall **[HF-11]**. Crypto/DB/PDF packages must be permissive and maintained (for example `cryptography`, `sqflite`/`drift`, `pdf`); vet every plugin's merged manifest. New data categories need compliance first.

## Visual direction (for asset-art)
Mood: candlelit private dining room, engraved stationery, quiet confidence; not party, not cartoon. Palette: linen #F5F1EA, midnight navy #1B2340 (primary/text), antique gold #B08D57 (seal only, sparingly); Candlelight dark theme navy-black with linen text. Fonts: an OFL serif display (e.g. Cormorant Garamond or EB Garamond) + an OFL sans (e.g. Inter). Icon: a rimmed dinner plate from above with an engraved monogram and a small gold numbered seal off-centre. Its silhouette must not read as Ghar Register's round register or Baithak Voice's record button **[U7 note]**. No glasses, bottles or alcohol in icon, screenshots or sample data **[HF-10]**.

## Acceptance criteria
1. **Scaffold [HF-1].** Built with `new_app.py --no-ads`; `pubspec.lock` has no `google_mobile_ads`, `user_messaging_platform`, Firebase or `in_app_purchase`; no fork of `studio_core`.
2. **Zero permissions [HF-2, HF-12].** Merged *release* manifest has no `uses-permission` and no `com.google.android.gms.ads` components. Report the list in the handback.
3. **Guard [U1, HF-4].** Widget/unit tests: served-before flag shows guest name + date; Avoids match flags; re-runs on guest/dish/date edits; never blocks save; "Keep anyway" works. Copy matches the HF-4 forms. Strings contain none of: allergy, allergen, safe, dietary safety, medical.
4. **Seating.** Drag/drop on both table shapes; "sat together" hint correct in a test fixture; "Mix it up" never adds a repeat when one can be avoided.
5. **Cards [U6].** All 3 types export to PDF (A4/Letter/A5) and PNG with monogram, chosen layout and bundled fonts, offline; menu PDF exports in < 3 s on a mid-range device; ≥ 8 layouts, ≥ 8 crest styles.
6. **Edition [U4, U5, HF-6–HF-8].** Tests with an ephemeral key pair: valid Founding/Guest/Review codes show the correct seal text; tampered, wrong-key or out-of-range codes are rejected; the bundle stores 2 shareable Guest codes; the tool refuses 0, 301, duplicates and a 3rd Guest code. No private key or key file in the repo. The release build fails without a real (non-test) key.
7. **Usable without code [HF-8].** Every feature except the seal and the 2 exclusive layouts works with no code; the line on screen 9 is present; no buy/request/waitlist/counter/members/club wording.
8. **Fields [HF-3].** Guest model has only the allowed fields; no contacts, camera, photo picker, phone, email, address or birthday.
9. **Backup [HF-5].** Cloud-backup exclusion in both manifest files; encrypted round-trip test; wrong passphrase fails cleanly; lost-passphrase warning shown; no plaintext export path.
10. **Deletion.** Delete guest and Delete all remove the rows (test); a deleted guest disappears from guard results and cards.
11. **Scope [U3].** No invitation/RSVP/to-do/budget/vendor/recipe/shopping/pairing feature or string.
12. **Craft.** Cold start < 2 s to Dinners on a mid-range device; seating drag at 60 fps; no clipped text at 200% font on 360 × 640 dp; both themes complete; first-run Welcome ≤ 3 taps to the first dinner.
13. **Sample table.** Creates and removes cleanly; fictional names; no alcohol.
14. App passes `checklists/qa-release.md`; `flutter analyze` clean; `flutter test` passes.

## Acceptance (filled by product-spec after build)
Rework cycles so far: 0.
| Criterion | Result | Note |
|---|---|---|
