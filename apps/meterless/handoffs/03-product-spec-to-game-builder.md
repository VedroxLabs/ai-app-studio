# Handoff 03: product-spec → game-builder

- **App:** `meterless` · **Stage:** spec → build · **Date:** 2026-12-05

## Delivered
- apps/meterless/spec.md: screens, canonical exposure and scoring rules, fictional films and cameras, 50-roll difficulty curve, reward economy, first 60 seconds, ads, data and 14 acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS; all 6 binding conditions appear as [B1–B6] requirements and in ACs 1, 3, 10, 11.
- [x] Content quota met by design: 50 campaign rolls (`assets/levels/rolls.json`), 26 scene archetypes, ≥ 500 distinct frames.
- [x] Difficulty curve, reward economy and first 60 s defined.
- [x] Data collected by our code: none. No permissions added. No compliance pre-approval needed.

## Open issues / risks
- **Rewarded ads are not a currency.** Spot meter and Re-shoot are per-roll, opt-in, and cannot be banked. Compliance will check this.
- **Spot meter wording** is the only allowed use of "meter" in the UI. It shows the base EV100 only, never a recommended setting.
- **Reachability:** the generator must reject any frame whose target cannot be set with that roll's camera and dial step (AC 4). Night scenes on Slide 100 with the Box camera are the likely failures.
- If tuning shows the star thresholds or curve are wrong, propose changes in a handoff to product-spec; do not change them silently.
- Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. Scaffold with `python3 scripts/new_app.py meterless --name "Meterless" --kind game`, then build to the spec.
2. Keep exposure, scoring and the seeded generator pure Dart in `lib/game/engine/`, with unit tests for AC 2 and the latitude edges, and a content test for AC 4.
3. Interstitials only on leaving the Contact sheet, via `InterstitialPacer` + `SessionTracker`; rewarded via `AdsService.showRewarded`.
4. Include the boot-and-tick game test and the scripted first-60-seconds test (AC 8).
5. In the handoff to QA, list any spec deviation with its reason.
