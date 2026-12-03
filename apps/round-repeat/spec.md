# Spec: Round Repeat (`round-repeat`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-03 · Tier: mid (~1 day, scope trimmed below)
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS, with 4 boundary conditions)

## Goal
Let a colourwork designer stack motif bands with different repeat widths, find the stitch counts every band divides into, and see the whole round, unrolled at true gauge, with any band that breaks at the start of the round outlined.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Designs (home) | Saved designs | Cards (name, band thumbnails, chosen count). Pinned "New design" bar. Library and Settings in the app bar. The empty state offers "Start from library". | none in first session; banner afterwards |
| 2 | Band stack | The design | Band rows, each with a thumbnail, repeat width, rows, reorder handle and menu (edit / duplicate / delete). Add band (blank or from library). Palette (2–4 colours). A count chip shows "Every band fits 144 sts" or "No fit near 100 → Fit". Buttons: Fit and Seam view. | banner |
| 3 | Band editor | Draw one band | Grid of width × rows, cells ≥ 24 dp. Draw / Move toggle: in Draw, tap and drag paint; in Move, drag pans. Tools: pencil, fill, mirror (L↔R), flip (top↔bottom), shift left/right (wraps), add/remove column and row. Undo (50 steps). Colour swatches ≥ 48 dp. | **none** (never over the grid) |
| 4 | Fit (solver) | Common count | Target: stitches, or circumference (cm or in) × stitches per 10 cm. Gauge rows per 10 cm (used by Seam view). Results and one-stitch fixes as defined in Rules. "Use this count" button. | banner |
| 5 | Seam view | True-gauge round | The unrolled round at the chosen count, using cell aspect from gauge. Start-of-round marker. Breaking bands get a dashed coral outline and a label ("Star band: 5 sts left over"). Pinch and pan. Export button that opens a sheet with "Full round" or "One repeat per band". | **none**; interstitial allowed on leaving after an export |
| 6 | Library | Original motifs | ≥ 30 motifs grouped by width (4–24 sts) with filter chips. Tap one to add it as a band. | banner |
| 7 | Settings | Studio tiles | Privacy policy, privacy options (UMP), units (cm/in), licences, credits | none |

## Core loop
Stack bands (draw them or add from the library) → enter a target or circumference and gauge → pick a count every band fits, or apply a one-stitch fix → check the seam view → export a PNG → adjust.
**Out of scope (pre-check boundaries 1, 2):** no float checker, float rule, float length warnings or puzzle/deduction mode. The word "float" does not appear anywhere in the UI or the listing. No row tracker, work mode, or increase/decrease plan; the solver outputs only the count to reach. No UGC, no photo-to-chart, no camera.

## Rules (canonical, for the solver)
- Repeat widths are r₁…rₙ and L = lcm(r). The target is T = round(circumference × sts per 10 cm ÷ 10), or entered directly.
- **Results:** the nearest multiple of L at or below T, and the nearest at or above T, plus up to 4 more multiples within ±10 % of T, sorted by |count − T| (ties go to the lower count). A count within ±10 % of T is **practical**.
- **Fixes:** if no practical count exists, list one-stitch fixes per band, ranked by |count − T|, best 5 shown.
  - **Widen r→r+1.** Adds a background column at the band's right edge. Shows the new L and its nearest counts.
  - **Seam filler.** Keeps r and uses the nearest multiple of the other bands' lcm. The band repeats ⌊C/r⌋ times, and C mod r background stitches sit just before the start of round. Shows the leftover.
  Applying a fix edits the band (undoable) or sets its filler flag.
- **Seam view cells:** width ÷ height = (rows per 10 cm) ÷ (sts per 10 cm).

## Content set
Type: tool + motif library · Count: ≥ 30 motifs (concept said ~40) · Source: original geometric dots, crosses, checks, zigzags, steps and diamonds drawn as filled cells, defined in `lib/data/motifs.dart` · No traditional named-designer patterns.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Designs (after first session), Band stack, Fit, Library | – |
| Interstitial | Leaving Seam view after an export in that visit | ≥ 90 s, never in the first session (studio_core pacer + `SessionTracker`) |
| Rewarded | none in v1 | – |
All ads go through `studio_core` with test IDs. Banners keep a ≥ 32 dp gap plus a divider to the nearest tappable element at every scroll position. Use the yarn-runway `ContentBanner` pattern.

## Data
Collected by our code: **none**. No new permissions. PNG export is written to the app temp directory and shared through the share sheet (`share_plus`). There is no MediaStore or storage permission; users can "Save to Files/Drive" from the sheet. Stored locally: designs (bands, palette, gauge, chosen count) and units.

## Limits & performance
- **Limits:**
  - Bands: 1–8 per design.
  - Band size: 2–24 sts wide, 1–20 rows.
  - Palette: 2–4 colours from a fixed set of 16 swatches (no free picker).
  - Target: 24–600 sts.
  - Circumference: 10–200 cm (4–80 in).
  - Gauge: 5–60 sts and 5–80 rows per 10 cm.
  - Saved designs: at most 50.
  - Out-of-range values show an inline error and disable the action.
- **Speed:**
  - The solver over 8 bands takes ≤ 20 ms (worst-case lcm with widths 17–24).
  - The Seam view image at max size (600 × 160 cells) is rasterised once per change in ≤ 300 ms on the CI runner. Pan and zoom only redraw that image.
  - A paint stroke in the editor keeps frames ≤ 16 ms.
  - PNG export takes ≤ 2 s, and its long side is ≤ 4096 px (cell px scales down to fit).
  - Cold start is under 3 s.

## Visual direction (for asset-art)
- **Mood:** fresh, precise design tool.
- **Palette:** sage mist #DCE6D9 background, bottle green #1F4A3A primary, coral #E36F7A for breaks and accents.
- **Cells:** flat squares/rectangles, never V-stitch glyphs.
- **Icon:** three stacked bands of dots, small squares and crosses inside a ring outline. No V-stitch diamond (float-rule's motif, boundary 4).
- **Must differ from:** float-rule (icon hash compared at the final gate), shaping-steps, yarn-runway, hook-across.

## Acceptance criteria
1. **Solver, fit case.** Bands 6, 8, 12 with T = 160 give L = 24 and the results 168, then 144, both practical (±10 % is inclusive). 192 (+20 %) and 120 are not listed.
2. **Solver, no-fit case.** Bands 7, 8 with T = 100 give L = 56, with 56 and 112 shown as not practical. Fixes are ranked with "Seam filler on 8-st band: 98 sts, 2 left over" first. The list also includes "Widen 7→8: 96 or 104 sts" and "Seam filler on 7-st band: 96 sts, 5 left over". Applying the widen fix adds one background column, and Undo restores the band.
3. **Gauge.** 56 cm at 22 sts/10 cm gives T = 123. The same design in inches (22.05 in) gives the same T. At 22 sts and 28 rows per 10 cm, the Seam view cell ratio is 28:22 (±1 %).
4. **Seam view.** At 96 sts with a 7-st band, that band is outlined and labelled "5 left over", with the start-of-round marker drawn. At a count every band divides, no outline is drawn.
5. **Editor.** Every tool works and is undoable (unit tests on the band model). Cells are ≥ 24 dp on a 320 dp screen, with horizontal pan in Move mode.
6. **Export.** Both PNG modes open the share sheet, the long side is ≤ 4096 px, and the app adds no `uses-permission`. The release manifest shows only SDK-merged permissions.
7. **Persistence and limits.** Designs survive a restart. Every limit in "Limits & performance" is enforced, with inline errors.
8. **Boundaries.** All user-facing text lives in `lib/strings.dart`. A test checks that neither it nor `assets/` contains "float", "tracker", "increase" or "decrease" (case-insensitive). The library has ≥ 30 motifs, all in code.
9. **Ads.** No ad on any screen in the first session. No banner on Band editor or Seam view. An interstitial appears only when leaving Seam view after an export, ≥ 90 s apart. Banner spacing is ≥ 32 dp plus a divider at every 10 dp of scroll (sweep test).
10. **Layout.** At 1.3× text on a 320 × 640 dp screen, no screen overflows. Controls are ≥ 48 dp and grid cells ≥ 24 dp. Edge-to-edge: lists and pinned bars end above the navigation bar, and the banner slot sees 0 dp system inset.
11. **Performance and tests.** The budgets in "Limits & performance" are met in `test/perf_test.dart`. The solver has ≥ 20 unit cases plus a 1000-case random check that every reported count is divisible by every band's width. The gauge maths has ≥ 10 cases.
12. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
