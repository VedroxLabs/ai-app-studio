# Handoff 02: product-spec → flutter-builder

- **App:** `yarn-runway` · **Stage:** spec → art + build · **Date:** 2026-12-02

## Delivered
- apps/yarn-runway/spec.md: one-page spec with screens, ads, data and acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS
- [x] Acceptance criteria are testable
- [x] Data collected by our code: none (no compliance pre-approval needed)

## Open issues / risks
- None. Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. asset-art: produce icon, palette and assets per "Visual direction", with ASSETS.md.
2. flutter-builder: scaffold with `python3 scripts/new_app.py yarn-runway --name "Yarn Runway" --kind app`, then build to the spec.
