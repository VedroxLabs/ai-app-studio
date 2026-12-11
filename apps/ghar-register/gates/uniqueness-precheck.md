---
gate: uniqueness-precheck
app: ghar-register
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Ghar Register

## Verdict
**PASS with binding conditions.** Below every screening threshold (own 0.103, store 0.241). The household doorstep-service idea is not new: Doorbell (Play, 10+ installs) and YesBill (Android, found in this review, not in the CSV) both track daily services and produce a monthly bill. So the concept passes only on the features nobody has: a pre-filled "Aaj" screen where a normal day needs zero taps, date-range away marking across vendors, three service shapes with mid-month rate splits, and the **Hisaab check** (type the vendor's amount, see the difference and the days that explain it). If the spec drops the Hisaab check or the zero-tap default day, what is left is a calendar tick-and-bill tracker, which would be a reskin of Doorbell or YesBill, and the final gate will BLOCK.

## Checklist results
- [x] vs own portfolio < 0.30 (all 10 rows checked: story-chair 0.103; hook-across 0.059; shaping-steps 0.052; meterless 0.041; host-folio 0.033; round-repeat 0.031; mix-ledger 0.030; float-rule 0.020; yarn-runway 0.011; pinhole-bench/Needle Hour 0.004)
- [x] vs store competitors < 0.40 (highest 0.241 vs Milk Diary & Daily Grocery; YesBill 0.204 in a scratch CSV; AttendAssist 0.182; DudhHisaab 0.146; MilkBook 0.145; Milk Diary Pro 0.137; Doorbell below the top 5)
- [x] Name similarity < 0.85 vs every own and listed store app (own highest 0.46 vs Shaping Steps; store highest 0.35 vs Attendance Register & Payroll)
- [x] Manual review vs store:
  - Milk Diary & Daily Grocery: item and grocery lists with budgets. No domestic-help attendance, no date-range entry (its own reviews ask for it), no vendor-bill check.
  - AttendAssist: payroll for staff (shifts, overtime, EMI/SIP calculators). One service shape (presence) only.
  - MilkBook, Milk Diary Pro, DudhHisaab: seller-side dairy ledgers. Different user.
  - Doorbell: multi-service, but English and led by payments, advances and dues. No zero-tap default day, no range marking and no check of the vendor's figure.
  - YesBill (Android, web docs at ishan96dev.github.io/YesBill): calendar marking of milk, newspaper, tiffin and maid with automatic monthly bills, plus an AI chat about expenses. This is the closest functional match and it is not in research/competitors.csv. It has no Hisaab check, no range marking and no Hindi UI, and it adds utilities, subscriptions and AI that we exclude.
- [x] Manual review vs own apps and batch siblings: no shared function. Mix Ledger is also a running count per period, but for darkroom chemistry. Story Chair and Host Folio share only the "render a card image and share it through the share sheet" pattern. See condition 5.

## Evidence
- `python3 scripts/similarity_check.py apps/ghar-register/concept.md --registry studio/registry/concepts.csv --competitors apps/ghar-register/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-05)
- All registry rows were compared by calling `similarity_check.compare` directly, because the CLI prints only the top 5. The figures are above.
- Scratch run with YesBill added to a copy of the competitors CSV (scratchpad, not committed) → PASS, YesBill 0.204.
- Web search for `"Ghar Register" app android` (2026-12-05): no app with this name. Results were Ghar-prefixed property, rental and booking apps (MyGhar, GharSe, Apna Ghar, Ghar Tenant) and "ghar ki registry" (property registration) pages.
- Web search for Doorbell and related household trackers (2026-12-05): found YesBill (Android), HouseBook - Milk & Grocery (iOS) and Milk calendar (iOS). None does a vendor-bill check.
- Palette check (CIE76 ΔE): turmeric #E8A317 is ΔE 6.1 from Story Chair's marigold #F2A900 and ΔE 8.9 from Mix Ledger's amber #F2A93B. The cream background #FAF3E0 is ΔE 4.1 from Story Chair's ivory.

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **The Hisaab check and the zero-tap "Aaj" screen are the core loop.** Aaj is the home screen, pre-filled with each vendor's usual entry. Month end leads to the Hisaab check (enter the vendor's amount, see the difference and the days behind it). A calendar grid is allowed only as a secondary view. Store copy leads with the bill check and range marking, not with "track milk and maid", which Doorbell, YesBill and Milk Diary already claim.
  2. **Range marking ships in v1.** It must pause chosen vendors over a date range in one action.
  3. **No payments, dues or advances ledger, and no seller mode.** "Paid ✓" stays a label. There must be no running balance, advance or outstanding-dues screen (Doorbell's core, and a drift toward Finance). There is no milkman/customer mode (MilkBook, Milk Diary Pro, DudhHisaab).
  4. **No payroll, utility or AI features.** That means no shifts, overtime, salary slips or EMI/SIP calculators (AttendAssist), no utility or subscription bills such as internet, DTH or electricity (YesBill, bill trackers), no grocery lists or budgets (Milk Diary), and no AI chat.
  5. **Visual identity changes before art.** Replace the turmeric accent with one at least ΔE 20 (CIE76) from every accent in the registry: marigold #F2A900, amber #F2A93B, sun yellow #F4C430, signal red #D7263D, coral #E36F7A, mint #6FC2A0, antique gold #B08D57. Keep notebook cream and ink blue. Ink blue is the palette's anchor and no other app uses it. Update the registry `palette` column. The Hisaab card layout must be our own register-page design, and must not share a template with Story Chair's story card or Host Folio's menu and place cards. Shared rendering code in studio_core is fine. A shared visual template is not.
  6. **Add YesBill to research/competitors.csv** (market-analyst or product-spec) so that the final gate scores against it.
- **Name ruling: keep "Ghar Register".** It is not confusingly similar to any app found (highest ratio 0.46 vs our own Shaping Steps). The risk is not uniqueness but misreading: "ghar ki registry" means property registration, a government service. A Hindi/English descriptive subtitle in the store title is **required** for that reason, for example "Ghar Register: Doodh, Bai ka Hisaab". It must name doorstep services, not property. No government emblem, seal or "Sarkari" styling. The subtitle helps findability and makes the listing read as a household tool. It does not add uniqueness on its own.
- For the legal gate: run the trademark search on "Ghar Register" (two generic words, but checking is cheap).
- The final gate must be run independently, with the icon hash compared once art exists. The icon (ruled register page with a tick column and a milk can) must not use a rupee symbol, as the concept says.
