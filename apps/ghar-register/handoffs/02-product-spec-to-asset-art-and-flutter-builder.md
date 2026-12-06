# Handoff 02: product-spec → asset-art + flutter-builder

- **App:** `ghar-register` · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/ghar-register/spec.md`: one-page build spec (13 acceptance criteria) binding U1–U6 and GR-1–GR-10.
- `apps/ghar-register/research/competitors.csv`: YesBill row added (precheck condition 6).
- `studio/registry/concepts.csv`: palette accent changed from turmeric #E8A317 to tick green #2E8B57 (precheck condition 5).

## Definition of done (met?)
- [x] Pre-check verdict PASS; compliance pre-build PASS; notification permissions logged (decision log, matrix row 13).
- [x] Zero-tap Aaj home and Hisaab check are the core loop; range marking in v1.
- [x] Ads: no ad in the first session, no interstitial in v1, banners only outside lists on Aaj/Vendors, test IDs only.
- [x] Data: nothing collected by our code; no new data category beyond the pre-approved set.

## Open issues / risks
- Tick green ΔE was calculated by hand (≈ 24.5 vs mint #6FC2A0, the nearest listed accent). asset-art must re-verify ≥ 20 vs all seven listed accents with a script before finalising.
- Hindi strings, privacy policy and permission text need a fluent review before listing (compliance note).
- Year PDF: generate pages as rasterised Flutter widgets, because PDF text shaping for Devanagari is unreliable.
- `flutter_local_notifications` must be configured for inexact scheduling only; check that the merged manifest has no exact-alarm permission.
- For growth-publisher later: store title needs a descriptive subtitle naming doorstep services (e.g. "Ghar Register: Doodh, Bai ka Hisaab"); copy leads with the bill check and range marking.

## Asks of the receiver
1. **asset-art:** icon (ruled register page, tick column, milk can; no ₹, no emblem or seal), Hisaab card and PDF page design (own register-page layout, not Story Chair or Host Folio templates), preset tile glyphs for the 12 services, feature graphic. Record palette, font (Noto Sans Devanagari, OFL) and sources in `apps/ghar-register/ASSETS.md`.
2. **flutter-builder:** create the app with `python3 scripts/new_app.py` (ads build). Implement `spec.md` screens 1–9 and acceptance criteria 1–13, starting through `StudioBootstrap` and showing ads only via `AdsService`/`ContentBanner`. Do not add an interstitial. Return a build to product-spec for acceptance.
