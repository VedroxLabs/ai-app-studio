# Spec: Mix Ledger (`mix-ledger`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-05 · Tier: simple (~1 day)
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, 5 binding conditions → marked **[B1–B5]** below)

## Goal
Keep an offline ledger of each mixed darkroom bath: count what has gone through it, give the next development time from the user's own reuse rule, and say when to dump it, including fixer exhaustion from clip tests.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Batches (home) **[B2]** | The ledger | Batch cards: user label, type chip (Developer / Stop / Fixer / Blix / Other), mixed date, age in days, "9.0 / 16 rolls" bar, next time (developer only), status chip (Fresh / In use / Near limit / Dump). Sections Active and Dumped (collapsed). FAB "Mix a batch". Calculator and Settings in the app bar overflow only. Empty state: "Mix your first batch". | none in first session; `ContentBanner` at list end afterwards |
| 2 | Batch editor | Create/edit (work in progress) | Type, label, mixed date, volume (ml), One-shot / Reusable, capacity in rolls (optional), shelf life in days (optional), base time (developer), reuse rule (shape + numbers, see Rules), temperature note (free text), dump reminder toggle. Numeric fields start **empty** **[B3]**. | **none** |
| 3 | Batch detail | One batch | Header card (as on Batches), big "Next run: 6:38" with the rule spelled out ("+2 % per roll after roll 8, linear"), run log, buttons Log a run, Clip test (fixer/blix only), Mark dumped. Static line: "Follow your chemistry's own instructions and local disposal rules." | **none**; interstitial allowed when leaving, see Ads |
| 4 | Log a run (sheet) | Record a developing session | Stepper per format (135-36, 135-24, 120, 4×5 sheet, 8×10 sheet, custom formats from Settings), live total "= 3.0 rolls", the time this run uses, optional note, Save. Warns before saving if the run passes capacity ("takes the batch to 17 / 16"). | **none** |
| 5 | Clip test | Fixer exhaustion | Stopwatch (Start / Clear, ±0.1 s) or typed seconds, fixing-time multiplier (2×–3×, default 2×), result "Fix for 1:00", history list with "× fresh" ratio. | **none** (never on the stopwatch) |
| 6 | Mix calculator | Secondary helper **[B2]** | Dilution 1 + n (n decimal), tank volume (ml) → stock ml and water ml. Works for any bath. Not reachable from the home body. | banner |
| 7 | Settings | Studio tiles + app options | Format equivalence table editor, default clip multiplier, privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Mix a batch → each developing day open its card, read the next time, develop, log the run (formats → roll equivalents) → for fixer, run a clip test → the card moves Fresh → In use → Near limit → Dump.
**Out of scope [B1, B4]:** no development/agitation/step/process timer, no film or developer time database, no exposure, metering, reciprocity or pinhole features, no chemical safety, health or disposal guidance, no sync, no account.

## Rules (canonical)
- **Roll equivalents.** Default table: 135-36 = 1, 135-24 = 0.67, 120 = 1, 4×5 sheet = 0.25, 8×10 sheet = 1. Editable (0.05–5). Each logged run stores its equivalents at save time, so table edits change future runs only. `u` = equivalents already in the batch.
- **Reuse rule shapes** (numbers always typed by the user **[B3]**). A run uses the time for its first roll: `r = floor(u) + 1`, `extra = max(0, r − n)`.
  - A "+x % per roll after roll n" (linear): `base × (1 + x/100 × extra)`.
  - B "+y s per roll after roll n": `base + y × extra`.
  - C "Fixed time until capacity": `base`.
  - D "Replenish z ml per roll": `base`; after saving, the log row shows "replenish z × rolls ml" and the card shows total replenished.
  Times round to the nearest second. Ranges: base 0:10–60:00, x 0–50, y 0–600, n 0–100, z 1–500.
- **Status** (worst wins): Fresh (u = 0, no clip test yet), In use, Near limit (u ≥ 80 % of capacity, or age ≥ 80 % of shelf life), Dump (u ≥ capacity, age ≥ shelf life, fixer exhausted, or marked dumped). Without capacity/shelf life, those triggers are off.
- **Clip test.** First test = fresh clearing time. Fixing time = multiplier × latest clearing time. **Exhausted** when a clearing time ≥ 2 × fresh.
- **Calculator.** stock = V / (1 + n), water = V − stock, shown to 0.1 ml. 1 + 0 = all stock.
- **Dump reminder** (optional, off by default): one local notification at mixed date + shelf life, 09:00 local, inexact; cancelled on dump/delete.

## Content set
Type: tool · Count: 5 default formats + rule engine · Source: original · Stored at: `assets/formats.json` (defaults only). No brand names, kit presets or rule numbers ship **[B3]**. Brand names appear only if the user types them.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Batches (after first session) and Calculator only, via `ContentBanner`. Never on Editor, Log a run, Clip test, Detail, Settings. | – |
| Interstitial | When leaving Batch detail, only if a run or clip test was saved in that visit | ≥ 90 s, never in the first session (`InterstitialPacer` + `SessionTracker`) |
| Rewarded | none | – |
All ads come from `studio_core` with Google test IDs. Banners keep `ContentBanner.gap` (32 dp) plus a divider from every tappable element; pinned bars use `actionBarTopPadding`.

## Data
Collected by our code: **none**. No compliance pre-approval needed. Permissions added by the app: `POST_NOTIFICATIONS` (asked only when the user turns a reminder on) and `RECEIVE_BOOT_COMPLETED` (re-schedule after reboot). No exact-alarm, camera, microphone, location or storage permission. Stored locally: batches, runs, clip tests and settings as a JSON file in app-private storage; shared_preferences holds only settings. Audience 16+. Portrait lock (one-hand use at the sink).

## Limits & performance
≤ 200 batches (incl. dumped), ≤ 500 runs per batch, label ≤ 40 chars, note ≤ 200 chars; inline errors at each limit and range. Cold start < 3 s; Batches list with 200 batches scrolls at 60 fps.

## Visual direction (for asset-art) **[B5]**
- **Palette:** pale steel #E6ECEF background, deep teal #1D4E5F primary, amber #F2A93B accent (Near limit), a muted red-brown only for Dump. **No safelight red** anywhere.
- **Icon:** a measuring graduate with tally marks on its side. No bottles with brand-like labels.
- **Feature graphic:** light pale-steel ground; a fanned stack of three rendered batch cards (Fresh / In use / Near limit) on the left half; title and tagline right-aligned on the right half; no icon tile. Not the dark-ground / text-left / icon-right layout (round-repeat, hook-across), not icon-left (shaping-steps, float-rule), and not the centred (Needle Hour) or full-bleed strip (Meterless) layouts of this batch.
- **Must differ from:** all registry apps; within this batch, needle hour (pinhole-bench) and meterless.

## Acceptance criteria
1. **Ledger is home [B2].** Cold start opens Batches; the first-run empty state offers "Mix your first batch". The calculator is reachable only from the app-bar overflow.
2. **No timer, no database [B1].** No screen has a countdown, agitation, step or process timer; the clip-test stopwatch is the only running clock. No film/developer time list is bundled.
3. **Rule A.** base 6:30, +2 % after roll 8: u = 0 → 6:30; u = 8 → 6:38; u = 8.5 → 6:38; u = 11 → 7:01. **Rule B.** base 5:00, +15 s after roll 4: u = 6 → 5:45. **Rule C** stays at base. **Rule D**, z = 10, a run of 3 rolls → log row "replenish 30 ml". Each case is a unit test.
4. **Format counting.** 2 × 120 + 4 × 4×5 logs 3.0 rolls. Changing 4×5 to 0.2 leaves that logged run at 3.0 and makes the next identical run 2.8.
5. **Status.** Capacity 16: u = 12 In use, 13 Near limit, 16 Dump; a run passing 16 shows the capacity warning before saving. Shelf life 60 d: age 48 Near limit, 60 Dump.
6. **Clip test.** Fresh 30 s → "Fix for 1:00"; multiplier 3× → 1:30; 55 s → not exhausted, "1.8× fresh"; 60 s → Exhausted and status Dump. Stopwatch is within ±0.1 s of a fake clock over 120 s.
7. **Calculator.** 1 + 9, 500 ml → 50.0 + 450.0; 1 + 4, 300 ml → 60.0 + 240.0; 1 + 0, 250 ml → 250.0 + 0.0.
8. **No presets [B3, B4].** A new batch has every numeric field empty except volume units. Shipped assets and strings contain no developer/fixer brand names and no exposure, metering, reciprocity or pinhole wording (string scan test).
9. **Reminders & permissions.** Turning a reminder on asks for notifications once and schedules mixed date + shelf life at 09:00; Dump or Delete cancels it. The merged release manifest adds only `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` beyond SDK-merged entries; no exact-alarm, camera, mic, location or storage permission.
10. **Persistence & limits.** Batches, runs and clip tests survive a restart; delete works; every limit and range in this spec gives an inline error.
11. **Ads.** No ad in the first session. Banners only on Batches and Calculator, with ≥ 32 dp plus a divider to any tappable element at every 10 dp of scroll (sweep test). Interstitial only on leaving Detail after a save, ≥ 90 s apart.
12. **Layout.** Portrait lock. At 1.3× text on 320 × 640 dp no screen overflows; tap targets ≥ 48 dp; edge-to-edge insets respected. The disposal line shows on Detail; no other safety or health text exists.
13. **Visual [B5].** Palette hexes as above in `ASSETS.md`; no safelight red; the feature graphic follows the composition above.
14. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
