# Handoff 02: product-spec → flutter-builder

- **App:** `shaping-steps` · **Stage:** spec → art + build · **Date:** 2026-12-02

## Delivered
- apps/shaping-steps/spec.md: one-page spec with screens, ads, data and acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS
- [x] Acceptance criteria are testable
- [x] Data collected by our code: none (no compliance pre-approval needed)

## Open issues / risks
- None. Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. asset-art: produce icon, palette and assets per "Visual direction", with ASSETS.md.
2. flutter-builder: scaffold with `python3 scripts/new_app.py shaping-steps --name "Shaping Steps" --kind app`, then build to the spec.
