# Handoff 02: product-spec → flutter-builder

- **App:** `hook-across` · **Stage:** spec → art + build · **Date:** 2026-12-03

## Delivered
- apps/hook-across/spec.md: one-page spec with screens, canonical detection and conversion rules, ads, data, limits, performance budgets and 12 acceptance criteria

## Definition of done (met?)
- [x] Pre-check PASS. Its conditions are kept: dialect detection with evidence, refusal to guess (Convert stays disabled on Mixed / Can't tell), the diff view, and no row tracker or work mode.
- [x] Acceptance criteria are testable, with concrete input/output cases.
- [x] Data collected by our code: none. No new permissions; share intake is an intent filter. No compliance pre-approval needed.
- [x] Scope fits about 1 day: 5 screens, one rules engine, no network.

## Open issues / risks
- **Detector correction.** The concept listed "tr" and "dtr" as UK-only, but US patterns use them too. The spec treats them as shared, so they are never counted as evidence. Follow the spec's term lists, not the concept's.
- **Moss stitch cut.** "Moss stitch ↔ seed stitch" is excluded because in crochet both dialects use "moss stitch" for the same stitch.
- **Store copy (for growth-publisher).** Must not present single-pass conversion as unique (pre-check note). Lead with detection + evidence, the refusal to guess, and the diff view. Legal-screen should confirm the wording "for patterns you own".
- **Shared banner widget.** `ContentBanner` currently lives in yarn-runway's app code. Copy the pattern, or ask platform-core to promote it into studio_core. Do not edit studio_core inside the app.
- Ads use Google's public test IDs until AdMob exists.

## Asks of the receiver
1. asset-art: produce the icon and palette per "Visual direction" (lilac/plum/mint, hook-as-bridge, no flags or frogs), and write ASSETS.md.
2. flutter-builder: scaffold with `python3 scripts/new_app.py hook-across --name "Hook Across" --kind app`, then build to the spec.
3. flutter-builder: put all term data in `assets/terms.json`, keep the engine pure Dart (`lib/engine/`), and include `test/perf_test.dart` with the median and scaling checks.
4. flutter-builder: in the handoff to QA, list any spec deviations with reasons.
