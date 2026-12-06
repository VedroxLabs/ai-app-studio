---
gate: uniqueness
app: ghar-register
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-06
attempt: 1
---

# Uniqueness gate (final, pre-ship): Ghar Register

## Verdict
**PASS**: every hard check passes, all six pre-check binding conditions and the name ruling hold in the built app and in store/, and the score is **82/100** (80 needed). The Hisaab check (vendor's amount vs own register, with the days that explain the difference), the zero-tap Aaj day and one-action range marking are things neither Doorbell nor YesBill does. Store copy is at most 0.251 against our listings (batch sibling Baithak Voice) and 0.106 against competitors.

**Scope (at commit ed7eb2c plus working tree):**
- concept.md, research/competitors.csv (YesBill present), gates/uniqueness-precheck.md, gates/qa.md (attempt 2 PASS)
- app/lib tree; theme/gr_palette.dart; features/home/home_shell.dart (Aaj = tab 0); aaj/away_sheet.dart; register/register_controller.dart (`markRange`); register/models.dart; hisaab/*; app/assets/presets.json
- store/listing.md, store/icon-512.png, store/feature-graphic.png, screenshots/en/03-hisaab-card.png (viewed); other shots checked against the listing's description
- Portfolio: every other app's listing.md (or concept.md where no listing), every store icon, every registry palette
- Working tree has an uncommitted `hisaab_card.dart` change (moves the "Paid ✓" stamp off the totals). It is layout only and does not change this verdict; screenshot 03 should be regenerated after it lands.

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| 1. Hisaab check and zero-tap Aaj are the core loop; copy leads with bill check | **Holds**. Aaj is home (`home_shell.dart` index 0, "uniqueness U1"); usual entries pre-filled, unopened days count as usual. Hisaab check screen shows register, vendor amount, difference and differing days (screenshot 02). Month grid is a secondary tab. Description opens with the bill check, then range marking, then the zero-tap day |
| 2. Range marking in v1, one action across chosen vendors | **Holds**. `AwaySheet` + `RegisterController.markRange(vendorIds, from, to)` with Undo; screenshot 04 |
| 3. No payments/dues/advances ledger, no seller mode | **Holds**. Word-boundary grep of app/lib, assets and listing for balance/advance/dues/outstanding/udhaar/customer/seller/khata/UPI/wallet: only the `models.dart` comment "no running totals, no dues" and the listing's internal scan notes. "Paid ✓" is a label toggle only |
| 4. No payroll, utility or AI features | **Holds**. No salary/overtime/payroll/EMI/SIP/loan, internet/DTH/electricity/subscription, grocery/budget or AI/chat hits. The 12 presets are doorstep services only |
| 5. Accent ≥ ΔE 20 from every registry accent; own Hisaab card design | **Holds**. Tick green #2E8B57: nearest mint 24.5, gauge teal 28.9 (CIE76). Ink blue ≥ 37.6 from every registry colour. Registry palette updated. Hisaab card is a ruled register page with margin rule, dog-ear, tick day grid and stamp; Baithak Voice's card is a maroon arch with voice bars (both viewed). No shared template |
| 6. YesBill in research/competitors.csv | **Holds** (row present, scored below) |
| Name ruling: descriptive subtitle naming doorstep services; no government/property styling; no ₹ in icon | **Holds**. Titles "Ghar Register: Doodh, Bai Bill" / "घर रजिस्टर: दूध, बाई का हिसाब". No emblem, seal or Sarkari wording. Icon is milk can + tick column on a ruled page, no ₹ |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | **PASS**. Concept vs registry: 0.101 story-chair, 0.059 hook-across, 0.052 shaping-steps. Store copy (en short + full) vs other listings: 0.251 story-chair, 0.184 hook-across, 0.172 float-rule, 0.155 mix-ledger, ≤ 0.150 the rest; vs concept.md of apps without a listing ≤ 0.146 (boiler-shift). All below the 0.30 review line |
| Text similarity vs store competitors | < 0.60 | **PASS**. Concept: 0.241 Milk Diary & Daily Grocery, 0.182 AttendAssist. Store copy: 0.106 Milk Diary, 0.099 AttendAssist, 0.092 YesBill, 0.081 Doorbell. All below 0.40 |
| Icon pHash distance vs our icons | ≥ 12 | **PASS**. `b1cfce3031c331ce`; 14 meterless, 20 hook-across, 24 round-repeat/yarn-runway, 26–28 others, 40 story-chair. Meterless (round dial) shares only the pale ground and centred motif |
| Name not confusingly similar to a Play app in the same category | – | **PASS**. Web/Play search 2026-12-06 `"Ghar Register" app Google Play`: only Ghar-prefixed property, rental, diagnostics and booking apps (GharSe, MyGhar, 360Ghar, GharPar, Ghar Pe Diagnostics, Apna Ghar). No app with this name. English title vs competitors max 0.38 (AttendAssist, shared word "Register", different category); vs registry names max 0.46 (Shaping Steps) |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. Own icon/art; no competitor, messenger, bank or brand names in copy or screenshots; no audio. Trademark clearance is legal-screen's |
| Registered in `studio/registry/concepts.csv` | – | **PASS**. Row `ghar-register` (status `approved`), palette updated, icon hash now recorded |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Hisaab check, zero-tap default day, range marking, three service shapes with rate splits: none of our apps, and no listed competitor, does the bill check. Loses 4: daily-service tick-and-bill is Doorbell's and YesBill's ground |
| Content set | 20 | 15 | 12 own presets with bilingual labels and glyphs, bilingual strings, own card and PDF layouts; not shared. Loses 5: small content by nature |
| Visual identity | 15 | 12 | Ink blue unique in portfolio, tick green ΔE 24.5 from mint, register-page icon silhouette unique. Loses 3: cream ground ≈ΔE 4 from Baithak Voice's ivory; feature graphic art-left/text-right layout is shared with mix-ledger, shaping-steps, float-rule, host-folio; Roboto |
| Screen flow / UX | 15 | 12 | Own Aaj, Away sheet, Hisaab check, Hisaab card, month grid. Loses 3: bottom-tab utility skeleton |
| Name & store copy | 10 | 8 | Distinct name and subtitle. Loses 2: the "Good to know" block repeats Baithak Voice's sentences word for word ("Works offline. Ads need a connection.", "No ads in your first session.") |
| Audio / feel | 5 | 5 | No audio |
| Audience / positioning | 10 | 9 | Indian heads of household checking doorstep-vendor bills, Hindi first. Loses 1: Doorbell/YesBill address the same household |
| **Total** | **100** | **82** | |

## Evidence
- `python3 scripts/similarity_check.py apps/ghar-register/concept.md --registry studio/registry/concepts.csv --competitors apps/ghar-register/research/competitors.csv` → `Verdict: PASS`, exit 0.
- `python3 scripts/similarity_check.py --icons apps/ghar-register/store/icon-512.png --json` → PASS, hash `b1cfce3031c331ce`; full distances via `imagehash.phash` against all 11 other store icons.
- Store copy: `similarity_check.features`/`cosine` on short + full English description vs each other listing / concept.md and each competitors.csv summary + keywords; titles with `name_ratio`.
- Palette: CIE76 ΔE against every registry colour.
- Greps listed in the conditions table. Web searches 2026-12-06, no logins.

## Registry data
- palette: `#FAF3E0;#1F3A93;#2E8B57` (already in row)
- icon_hash: `b1cfce3031c331ce` (recorded in the row by this gate)
- differentiator: "Vendor bill check against your own register with the days that differ; zero-tap Aaj day; one-action date-range away marking; quantity/count/presence shapes with mid-month rate splits; Hindi-first, offline"

Status left at `approved`: as with earlier gates, the orchestrator moves it to `shipped-ready` once compliance and legal also PASS.

## Notes
- Advisory (not a gate item): vary the "Good to know" closing lines from Baithak Voice's before upload; two same-week Hindi/English listings by one developer with identical boilerplate invite a repetitive-content look.
- Keep the release on a different day from Baithak Voice.
- Any later payments/dues, seller, utility or AI feature breaks conditions 3–4 and needs this gate again. Re-run if title, icon, description or core screens change.
