# Handoff 02: product-spec → asset-art

- **App:** `mix-ledger` · **Stage:** spec → art · **Date:** 2026-12-05

## Delivered
- apps/mix-ledger/spec.md: one-page spec; see "Visual direction" and AC 13

## Definition of done (met?)
- [x] Pre-check PASS; binding condition 5 (palette, icon, no safelight red) is carried into the spec as [B5].
- [x] Palette, icon idea and feature-graphic composition are fixed in the spec.

## Open issues / risks
- Feature graphic: studio decision 2026-12-04 bans the dark-ground / text-left / icon-right layout (round-repeat, hook-across). This batch uses three different compositions; Mix Ledger's is the card stack left, text right, no icon tile.
- Red is reserved: meterless uses signal red, and safelight red is banned here. Dump status uses a muted red-brown, not a saturated red.

## Asks of the receiver
1. Adaptive launcher icon (foreground + background): a measuring graduate with tally marks on its side, palette pale steel #E6ECEF / deep teal #1D4E5F / amber #F2A93B. No bottle labels, no brand-like marks.
2. Theme tokens (colours for Fresh / In use / Near limit / Dump chips) handed to the builder as a Dart colour list or JSON, with contrast ≥ 4.5:1 for chip text.
3. `apps/mix-ledger/ASSETS.md` with one row per asset (source, licence, author) and the palette hexes.
4. Feature graphic brief recorded for growth-publisher: rendered from the app's own batch-card widgets, composition as in the spec.
