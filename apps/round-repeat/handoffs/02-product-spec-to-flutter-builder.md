# Handoff 02: product-spec → flutter-builder

- **App:** `round-repeat` · **Stage:** spec → art + build · **Date:** 2026-12-03

## Delivered
- apps/round-repeat/spec.md: one-page spec with screens, canonical solver rules, ads, data, limits, performance budgets and 12 acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS. All 4 boundary conditions are written into the spec:
  1. No float wording or checking. AC 8 has a string test.
  2. No tracker, work mode or increase/decrease plan.
  3. The multi-band solver and the seam view are kept.
  4. The icon does not use the V-stitch diamond.
- [x] Acceptance criteria are testable, with worked solver and gauge cases.
- [x] Data collected by our code: none. No new permissions; PNG export goes through the share sheet only. No compliance pre-approval needed.
- [x] Scope is trimmed to about 1 day for a mid-tier app (see cuts below).

## Open issues / risks
- **Cuts from the concept, to keep the build to about a day:**
  - The wrap/tube preview is removed. The seam view stays.
  - MediaStore save is removed; export uses the share sheet only.
  - Rewarded ads are removed (motif pack and hi-res export unlocks).
  - The library minimum is 30 motifs instead of ~40.
  - "Centre with filler" is simplified to "seam filler": leftover background stitches sit before the start of round.
  None of these touch the differentiator.
- **Build risk.** This is the heaviest of the two specs. If time runs short, defer undo depth or the library size down to the minimum, never the solver or the seam view (the concept score is at its 17/25 threshold).
- **For market-analyst (pre-check note).** Add the web repeat calculators (knitcalcs Fair Isle Calculator, Tapestry Crochet Repeat Calculator) to `research/competitors.csv` before the final gate. Store copy must not claim to be the "only" stitch-count calculator.
- **Shared banner widget.** `ContentBanner` currently lives in yarn-runway's app code. Copy the pattern, or ask platform-core to promote it. Do not edit studio_core inside the app.
- Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. asset-art: produce the icon and palette per "Visual direction" (sage/bottle green/coral, stacked bands in a ring, no V-stitch diamond), and write ASSETS.md.
2. flutter-builder: scaffold with `python3 scripts/new_app.py round-repeat --name "Round Repeat" --kind app`, then build to the spec.
3. flutter-builder: keep the solver and gauge maths pure Dart (`lib/engine/`). Rasterise the Seam view to a `ui.Image` per change. Keep all UI strings in `lib/strings.dart` (AC 8). Include `test/perf_test.dart`.
4. flutter-builder: in the handoff to QA, list any spec deviations with reasons.
