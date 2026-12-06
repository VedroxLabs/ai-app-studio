# Spec: Ghar Register (`ghar-register`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-06 · Tier: simple
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[U1–U6]**) ·
Compliance pre-build: `gates/compliance-prebuild.md` (PASS, conditions **[GR-1–GR-10]**) ·
Notifications: `studio/decisions/log.md` 2026-12-05, matrix row 13. All conditions are binding.

## Goal
For Indian households: mark every doorstep service (milk, paper, help, ironing, water) in seconds each morning, then check each vendor's month-end amount against the register and see which days explain the difference.

## Screens
Hindi-first with English. Language follows the device (Hindi if `hi`, else a picker on first run). Tap targets ≥ 56 dp, body text ≥ 18 sp, works at 1.3× font scale on 360 × 640 dp. Portrait only.
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Language (first run) | Choose language | Two big buttons "हिन्दी" / "English" | none |
| 2 | Add vendors (first run, then from list) | Set up | 12 preset tiles: Doodh, Akhbaar, Bai, Khana (cook), Press, Paani can, Dahi, Tiffin, Driver, Guard, Kachra, Other. Each preset maps to a **shape**: quantity/day, count/visit or presence/day. Fields **[GR-3]**: name/label, shape, usual qty or presence, unit, rate (₹/unit or monthly amount), free leave days/month, short note. Nothing else. | none |
| 3 | **Aaj (home) [U1]** | Zero-tap day | One large row per vendor, pre-filled with the usual entry. Controls: −/+ (qty or count), "नहीं आया / Didn't come", "छुट्टी / Leave". 7-day strip to fix recent days. "बाहर जा रहे हैं / Away" button. | banner after first session (anchored, outside the list) |
| 4 | Away (sheet) **[U2]** | Range marking | From–to dates, vendor checklist (all ticked), one "Mark" button, undo snackbar | none |
| 5 | Vendors | List and edit | Vendor rows, edit, "rate from date" (mid-month rate change), delete vendor | banner after first session |
| 6 | Month (secondary) | Calendar grid per vendor | Day grid with marks, tap a day to edit | none |
| 7 | **Hisaab check [U1]** | Month-end check | Register total; numeric field "Vendor asks ₹"; difference; list of days that explain it; "Settle" | none **[GR-4]** |
| 8 | Hisaab card | Settled month | Card preview, Share (system chooser), "Paid ✓" label toggle, "Done" | none |
| 9 | Settings | Studio tiles | Language, Hindi numerals, reminder on/off + time **[GR-9]**, household name (optional, card only), delete vendor / month / all, year PDF (rewarded), privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Morning: open Aaj → usual day already filled (0 taps) or one-tap exception → close. Month end: Hisaab check → type vendor's amount → see difference + days → Settle → share card → "months settled" streak +1.
**Rules.** Every day from the vendor's start date counts as the usual entry unless marked (opening the app is not required for a day to count). Free leave days are not deducted; each extra leave day deducts monthly amount ÷ days in month (per-vendor switch "no deduction"). A rate change applies from its date; the bill splits by period. **Hisaab check** shows: register total, vendor amount, difference, every non-usual day and rate-change date with its ₹ effect, plus hints: "Vendor counted every day as usual" when the amount equals the all-usual total, and "Vendor used ₹X for the whole month" when it equals a single-rate total.
**Out of scope [U3, U4, GR-2]:** no dues, advances, running balance or outstanding screen; no seller/milkman mode; no UPI, payment links, QR or bank linking; no payroll (shifts, overtime, salary slips, PF/ESI, EMI/SIP); no utility or subscription bills; no grocery lists or budgets; no AI chat; no login, no network calls of our own. UI never uses the words "salary", "khata", "wallet", "payment app".

## Content set
Type: tool. 12 bilingual service presets and all UI strings (Hindi + English) in ARB files · Source: original · Stored at `lib/l10n/` and `assets/presets.json`. Hindi strings, the privacy policy and permission text get a fluent review before listing.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Aaj and Vendors only, anchored adaptive, outside the scroll area, via `ContentBanner`. Every −/+/नहीं आया/छुट्टी control ≥ 24 dp from it **[GR-4]**. None in the first session. | – |
| Interstitial | **None in v1** (GR-5 allows dropping it; compliance prefers this) | – |
| Rewarded | "Watch an ad to make the year PDF" in Settings **[GR-6]**; always grants; failed load offers retry | user-initiated |
Max ad content rating G. Start-up through `StudioBootstrap`; ads only via `AdsService`; Google test IDs only.

## Data
Collected by our code: **none** (pre-approved, `compliance-prebuild.md`). Stored locally (SQLite): vendors, entries, rates, settlements, settings. Leaves the device only by user share **[GR-7]** (cache file + FileProvider + system chooser, then deleted) and Auto Backup **[GR-8]**. Permissions: AdMob/UMP set + `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` only **[GR-1]**. Reminder off by default; permission asked only when the user turns it on, after a bilingual explanation; daily inexact; text "आज का रजिस्टर / Aaj ka register" with no names or amounts **[GR-9]**. Audience 18+, not Families **[GR-10]**.

## Visual direction (for asset-art) [U5]
Palette: notebook cream #FAF3E0 background, ink blue #1F3A93 primary, **tick green #2E8B57** accent (replaces turmeric; CIE76 ΔE ≈ 24.5 vs mint #6FC2A0, larger vs every other registry accent; product-spec hand calculation, asset-art re-verifies ≥ 20 with a script). Accent is for ticks and "Settled", not body text. Icon: ruled register page, tick column, milk-can silhouette; no ₹ symbol, no government emblem or seal. Hisaab card: our own register-page design (ruled lines, margin rule, day grid, total, "Paid ✓" stamp); must not share a template with Story Chair or Host Folio cards. Devanagari font: Noto Sans Devanagari (OFL), listed in ASSETS.md.

## Acceptance criteria
1. **Zero-tap day [U1].** With 3 vendors set up, a fresh day needs 0 taps; the month total counts unopened days as usual. Aaj is the home route after first run.
2. **Exceptions.** −/+, Didn't come and Leave each take one tap and are undoable; the 7-day strip edits past days.
3. **Range marking [U2].** One "Mark" action pauses the ticked vendors for every date in the range (test: 12–20 Dec, 2 of 3 vendors → 18 entries).
4. **Bill maths.** Unit tests: quantity with a mid-month rate change (from the 10th); count/visit; presence with 2 free leave days and 3 taken (1 deduction); "no deduction" switch; February and 31-day months.
5. **Hisaab check.** Shows difference and lists exactly the non-usual and rate-change days with ₹ effect; both hints fire in tests.
6. **Card and PDF [GR-6, GR-7].** Card renders Hindi and English correctly, shares via the system chooser, cache file removed afterwards. Year PDF pages are rasterised from Flutter widgets (avoids PDF Devanagari shaping bugs); no ads or ad-like elements in card or PDF; rewarded failure offers retry.
7. **Scope guard [U3, U4, GR-2, GR-3].** No dues/advance/balance screen, no payment links, no forbidden vendor fields; a string scan finds none of: salary, khata, wallet, UPI, payment app, loan, EMI.
8. **Permissions [GR-1, GR-9].** Merged manifest = AdMob/UMP set + POST_NOTIFICATIONS + RECEIVE_BOOT_COMPLETED; no exact-alarm, storage, contacts, SMS, camera or location. Permission is requested only from the reminder toggle; notification text has no names or amounts.
9. **Ads.** No ad of any kind in the first session; banners only on Aaj and Vendors with ≥ 24 dp clearance (sweep test); none on Hisaab check, card, Away or Settings; no interstitial code path.
10. **Low-end.** Release AAB ≤ 15 MB download per ABI; Aaj scrolls at 60 fps on the low-end profile; cold start to Aaj ≤ 2 s on a 2 GB device profile.
11. **Language.** Every string in Hindi and English; Hindi numerals toggle works on Aaj, Hisaab check and card; no overflow at 1.3× on 360 × 640 dp.
12. **Copy [GR-8].** No "data never leaves your phone" claim; uses "No account, no login. We never receive your register."
13. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
