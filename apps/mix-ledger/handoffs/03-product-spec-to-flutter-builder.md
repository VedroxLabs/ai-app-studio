# Handoff 03: product-spec → flutter-builder

- **App:** `mix-ledger` · **Stage:** spec → build · **Date:** 2026-12-05

## Delivered
- apps/mix-ledger/spec.md: screens, canonical rule maths (roll equivalents, 4 reuse-rule shapes, status, clip test, calculator), ads, data, limits and 14 acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS; all 5 binding conditions appear as [B1–B5] requirements and in ACs 1, 2, 8, 13.
- [x] Acceptance criteria are testable with concrete numbers.
- [x] Data collected by our code: none. No compliance pre-approval needed.
- [x] Scope fits about 1 day: 7 screens, one rule engine, local notifications, no network.

## Open issues / risks
- **Permissions:** `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` are new compared with the craft apps (dump reminder). Inexact scheduling only; no exact-alarm permission. compliance-gate will check the manifest at the ship gate.
- **Binding condition 1:** the clip-test stopwatch is the only running clock. Do not add a development countdown, even as a convenience.
- **Binding condition 3:** new batch fields start empty. Do not seed example numbers from any kit.
- Legal (not uniqueness): "Ledger" is a registered mark of a crypto-wallet company in another class; legal-screen runs the trademark check. Keep the name in one constant so a rename is cheap.
- Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. Scaffold with `python3 scripts/new_app.py mix-ledger --name "Mix Ledger" --kind app`, then build to the spec.
2. Keep the rule engine pure Dart in `lib/engine/` with unit tests for every case in ACs 3–7.
3. Use `ContentBanner`, `InterstitialPacer`, `SessionTracker` and the settings tiles from `packages/studio_core`; do not copy or fork it.
4. In the handoff to QA, list any spec deviation with its reason.
