# Concept brief: Ghar Register

- **Slug:** `ghar-register`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** House & Home  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05
- **Portfolio line:** Mass market (lower and middle class, India first)

## One-line pitch
For Indian households that pay doodhwala, akhbaarwala, kaamwali bai, press-wala and water-can supplier every month, Ghar Register is a Hindi/English offline register where one morning screen marks every doorstep service in seconds, and at month end it produces each vendor's bill, checks it against the amount the vendor asks for and shows exactly which days differ.

## The gap
Indian households keep these records in a notebook or on the kitchen calendar. The apps on Play each cover one slice, or are built for the seller rather than the family:
- **Milk Diary & Daily Grocery** (100K+, 4.6, the household leader) tracks milk and grocery items only. It has no attendance for domestic help. Its visible reviews ask for exactly what we put first: "there is no option of bulk or date range entry option" (Oct 2025) and "Datewise sorting isn't available". It carries ads and IAP and declares location and device IDs shared with third parties.
- **AttendAssist / Attendance Register & Payroll** (10K+, 4.7) handles maid attendance and salary well, but it is an employer/payroll tool (shifts, overtime, EMI/SIP calculators). It has no quantity-based deliveries (litres of milk, cans of water, clothes ironed). The one complaint asked for monthly rather than per-day salary, a sign that household users find payroll logic awkward.
- **MilkBook, Milk Diary Pro, DudhHisaab** are dairy-seller ledgers ("for doodh walas, milkmen, dairy farmers"). They give households a read-only customer app at best, and only if the seller uses it.
- **Doorbell: Daily Tracker** (10+ installs, updated Aug 2026) is the only all-services tracker. It is English, tiny and payments/dues-led, which proves the idea and shows nobody has made it simple or Hindi-first.

The real household pain is the monthly argument: "Bhaiya, 3 din to doodh aaya hi nahi tha" (the milk didn't even come on 3 days). Nobody resolves it with evidence in one tap.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Milk Diary & Daily Grocery (com.ProDataDoctor.MilkDiary) | 100K+ | 4.6 | Items only; no help attendance; no date-range entry; ads + location/ID sharing |
| Attendance Register & Payroll / AttendAssist (com.devravik.attendassist) | 10K+ | 4.7 | Payroll tool, one service type, English; no quantity deliveries |
| MilkBook: Milk Diary & Billing (com.ifusion.milkbook) | 5K+ (AppGoblin est. 6.3K) | n/a | Built for the milkman; household side needs the seller to opt in |
| Milk Diary Pro: Dairy Khata (com.milkdiarypro) | 100+ | n/a | Seller ledger with customer PIN login |
| Doorbell: Daily Tracker (com.utkallabs.doorbell) | 10+ | 4.9 (7) | Closest idea, but English, dues/advances-led, no vendor-bill check |

## Differentiator
A **household doorstep register**: many vendors, one screen, settled monthly with evidence. It is not a dairy ledger, an expense tracker or a payroll app.
1. **"Aaj" screen (today).** One big row per vendor, already filled with the usual entry (1.5 L milk, 1 newspaper, bai present). Exceptions need one tap: −/+ quantity, "nahi aaya" (did not come), "chhutti" (leave). A normal day needs zero taps, and opening the app confirms it.
2. **Range marking.** "We are away 12–20 Dec" pauses chosen vendors over a date range in one action. This is the top request on the market leader.
3. **Three service shapes, not item lists.** Quantity per day (milk, water cans, curd), count per visit (ironing clothes, tiffin), presence per day (bai, cook, driver, guard) with free leave days per month. Rates can change mid-month ("from 10th, milk ₹58/L"), and the bill splits correctly.
4. **Hisaab check (bill check).** At month end, type the amount the vendor asks for. The app shows the difference and lists the days that explain it ("4 Dec: nahi aaya, 9 Dec: 0.5 L extra"). No other household app does this.
5. **Hisaab card (proud, shareable).** A clean, bilingual monthly bill card per vendor (household name, month, day grid, total, "Paid ✓"). It is rendered as an image and shared through the system share sheet to the vendor or family. It looks like a proper register page, so households feel organised and vendors take it seriously. A "months settled" streak builds pride over time.
6. **Built for low-end phones.** Fully offline, no login, no OTP, no permissions beyond optional local notifications. Target under 15 MB download per ABI and smooth on 2 GB RAM. Large tap targets, Hindi and English at launch with Hindi numerals optional. Marathi, Bengali, Tamil, Telugu and Gujarati follow in v1.1 once the strings have had a native review.

## Monetization fit
Session length: 10–30 s daily (morning check), 2–5 min at month end per household. Sessions/day: 1–2, every day. Natural ad breaks: banner on the Aaj screen and the vendor list. Interstitial only after a month-end Hisaab card is shared (capped, never in the first session or first week). Rewarded hook: optional "PDF of the whole year" export. Ads never appear on the card image itself.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 4/5 | 4/5 | 4/5 | 4/5 | 3/5 | **19/25** (≥ 17 to proceed) |

- **Demand 4:** the household leader has 100K+ installs and 7K+ ratings; maid attendance alone reaches 10K+. Doorstep milk, newspaper and domestic help are near-universal in urban and semi-urban Indian homes. This is a daily habit, not a trend.
- **Competition weakness 4:** no app combines quantity deliveries and help attendance for the household side. The only one that tries has 10+ installs and is English-only.
- **Build cost 4:** local database, a calendar grid, a bill calculator with rate periods and a widget-to-image card on the starter. Two languages at launch. The cost is mostly UX polish for low-end devices.
- **Ad fit 4:** a daily open is rare for a utility. Sessions are short, so banners carry most of the revenue, and Indian eCPMs are low. That is why this is not a 5.
- **Originality 3:** Doorbell proves the multi-service idea exists. Our angles are the bill check, range marking, Hindi-first UI and the Hisaab card.

## Rejection-rule check
- [x] Not aimed at under-13s (adult heads of household who pay vendors)  - [x] No sensitive permissions (local notifications only; no contacts, SMS, location or storage; sharing uses the share sheet)  - [x] No third-party IP (no dairy or newspaper brands; vendors are named by the user)
- [x] No paid API/backend (fully offline)    - [x] Not a restricted category (no lending, credit, UPI or payments, no financial advice; it records what the household already owes)

Notes for later gates:
- **Compliance:** vendor names are entered by the user and stay on the device. No new data category is transmitted. The app never handles money: "Paid ✓" is a label, not a payment. Do not add UPI deep links in v1, because that drifts toward the Finance category.
- **Legal/naming:** "Ghar Register" is two generic words. The legal gate should still run the usual trademark search.
- **Palette idea:** notebook cream #FAF3E0 background, ink blue #1F3A93 primary, turmeric #E8A317 accent. Icon idea: a ruled register page with a tick column and a milk-can silhouette. Do not use a rupee symbol, because it reads as a finance app.
- **Siblings:** distinct from every craft and film app in the registry. Not a ledger of chemistry batches (mix-ledger) and has no shared vocabulary beyond "ledger".
