# Handoff 03: product-spec → flutter-builder

- **App:** `pinhole-bench` (title **Needle Hour**) · **Stage:** spec → build · **Date:** 2026-12-05

## Delivered
- apps/pinhole-bench/spec.md: screens, canonical formulas (diameter, f-number, angle of view, falloff, cut-off, meter transfer, reciprocity), ads, data, limits and 14 acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS; all 6 binding conditions appear as [B1–B6] requirements and in ACs 1, 7, 10, 13.
- [x] Acceptance criteria are testable with concrete numbers.
- [x] Data collected by our code: none. No compliance pre-approval needed.
- [x] Scope fits about 1 day: 7 screens, pure formulas, local notifications, no network.

## Open issues / risks
- **Binding condition 2 is the one most likely to be broken by accident.** First run must land on Designer, and Exposure must only be reachable from a saved camera. No "quick exposure" shortcut on home.
- **Permissions:** `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` (solargraphy reminder) and `VIBRATE`. No CAMERA, no location, no exact alarm. Keep screen on with the window flag, not a wake lock.
- **Interstitial timing:** never at the moment a frame ends; the user is closing a shutter. Only on leaving Countdown.
- The Petzval constant is fixed at 1.56 in this spec. If you find a better-sourced value, propose it in your QA handoff; do not change it silently.
- Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. Scaffold with `python3 scripts/new_app.py pinhole-bench --name "Needle Hour" --kind app`, then build to the spec.
2. Keep the maths pure Dart in `lib/engine/`, with unit tests for every number in ACs 2–6.
3. Use `ContentBanner`, `InterstitialPacer`, `SessionTracker` and the settings tiles from `packages/studio_core`.
4. In the handoff to QA, list any spec deviation with its reason.
