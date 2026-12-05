# Handoff 02: product-spec → asset-art

- **App:** `meterless` · **Stage:** spec → art · **Date:** 2026-12-05

## Delivered
- apps/meterless/spec.md: one-page spec; see "Visual direction", Content set and ACs 10–11

## Definition of done (met?)
- [x] Pre-check PASS; binding conditions 3 (procedural vector scenes), 4 (fictional films/cameras, no brand silhouettes) and 6 (palette, icon) are carried into the spec.
- [x] Palette, icon idea and feature-graphic composition are fixed in the spec.

## Open issues / risks
- Scenes are drawn in code by the builder. Art owns the look: provide layer shapes, colours per light condition, and the tone-curve reference, not bitmaps.
- 16+ positioning must show in the art: muted, realistic flat vector, no characters, mascots or people.
- Feature graphic: dark-ground / text-left / icon-right is banned (decision 2026-12-04). Meterless uses the full-width contact-strip composition.

## Asks of the receiver
1. Adaptive launcher icon: aperture dial with a small sun glyph in place of the f/16 mark. Palette warm grey #ECEAE6 / ink #151515 / signal red #D7263D. No "f/16" text-only icon, no brand-like dial engraving, no camera body.
2. A scene style sheet for the 26 archetypes (sky, ground, building, tree, window-light and street-lamp layer colours per condition) as JSON or Dart constants, plus the tone-curve control points.
3. Optional SFX (shutter click, film advance, develop) generated with jsfxr or CC0, each with a row in ASSETS.md.
4. `apps/meterless/ASSETS.md` with one row per asset and the palette hexes.
