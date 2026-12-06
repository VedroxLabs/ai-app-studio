# Handoff 05: game-builder → qa (polish from the gates)

- **App:** `float-rule` · **Stage:** build (gate polish) → qa / uniqueness-auditor · **Date:** 2026-12-02

## Delivered
- **apps/float-rule/app/tool/motifs.dart:** "Snowflake" is redrawn as an X-shaped flake with side sparks: `#...#.` / `.#.#..` / `#.#..#` / `.#.#..` / `#...#.`. The old version was "Diamond" shifted by 3 stitches.
- **apps/float-rule/app/tool/gen_levels.dart:** two new content rules.
  - `duplicateTiles()` rejects any two tiles that are the same after repeating to a common width, up to a cyclic shift, a mirror or a colour swap. The tool exits 1, in both generate and `--verify` modes. I checked it: the old Snowflake is reported as "tile Snowflake is Diamond shifted/mirrored/swapped".
  - The generator skips any candidate chart that is `tooSimilar` to an earlier level.
- **apps/float-rule/app/lib/game/logic/verifier.dart:** new `sharedRows` and `tooSimilar`, and `verifyCatalogue` now flags any pair of levels that is too similar.
  - Two charts are too similar when they share more than half the rows of either one.
  - Rows are compared under one whole-chart transform: a cyclic sideways shift, an optional colour swap, and a vertical offset.
  - Rows are matched only at aligned positions. If any row could match any row, the common one-row borders would match everywhere.
- **apps/float-rule/app/assets/levels/:** regenerated. 29 files changed, listed below. `--verify` reports OK and a second run is byte-identical.
- **apps/float-rule/ASSETS.md:**
  - All 60 level rows now carry the current motif names.
  - Added a Material Icons font row, copied from yarn-runway's ASSETS.md.
- **apps/float-rule/app/lib/app/strings.dart:** `hintsLater` now reads "Hints are used up. Keep solving with logic: count the gaps." It is shown when no ad is offered.
  - The ad offer reads "Watch an optional ad for another hint, or keep solving with logic. You can hold up to 5 hints."
  - Removed the unused `hintsFull`.
- **apps/float-rule/app/lib/game/stitch_palette.dart and board_component.dart:** new `clueText` palette colour. In the colour-blind palette, the clue numbers on unfinished rows are black; the standard palette keeps indigo.
- **apps/float-rule/app/test/content_variety_test.dart (new):** covers no duplicate tiles, unique tile names, `sharedRows` under shift, swap and offset, no too-similar pair among the shipped levels, and the colour-blind clue colour.

## Levels changed (old name → new name)
L1–50 could not stay byte-identical, for two reasons:
- **Rule violations:** some earlier levels broke the new rule (for example L6 vs L4, L9 vs L8, and several pack 2 pairs), and L47 used the old Snowflake.
- **Cascade:** the generator balances tile use across levels and numbers repeated names, so one change shifts later choices.

The tutorial levels L1–5 are unchanged.

- L6 Cross & Chain → Ripple & Cross
- L8 Rain → Ladder & Chain
- L10 Ladder & Lattice → Cross & Pebble
- L11 Fir & Seed → Lattice
- L12 Cross & Diamond → Rain & Chain
- L13 Cross & Pebble → Fir & Snowflake
- L15 Rain & Lattice → Wave & Rain
- L19 Leaf & Checks → Ladder & Snowflake
- L20 Twig & Ripple → Pine & Leaf
- L24 Ladder & Zigzag → Ladder & Checks
- L25 Ladder & Ring → Twig & Moss
- L27 Twig & Moss → Twig & Moss II
- L31 Ladder & Checks → Ladder & Checks II
- L34 Ladder & Fern → Pebble & Bird
- L35 Ladder & Moss II → Fern & Zigzag
- L36 Pebble & Bird → Pebble & Bird II
- L37 Twig & Fern → Fern & Ladder
- L38 Ladder → Fern & Ladder II
- L40 Ladder & Checks II → Ladder & Ripple III
- L43 Chain & Seed → Cross & Snowflake
- L44 Rain II → Rain
- L46 Leaf → Rain & Fir
- L47 Rain & Snowflake → Lattice & Seed II
- L48 Rain & Pine → Snowflake & Cross
- L49 Cross & Chain II → Cross & Chain
- L55 Snowflake & Seed → Chain & Ring
- L56 Fir & Diamond → Wave & Pine
- L58 Cross & Wave → Ring & Cross
- L60 Snowflake & Fern → Leaf & Rain II

All L51–60 names now:

| Level | Name |
|---|---|
| L51 | Fir & Rain |
| L52 | Diamond & Seed |
| L53 | Zigzag & Lattice |
| L54 | Ring & Leaf |
| L55 | Chain & Ring |
| L56 | Wave & Pine |
| L57 | Pine & Seed |
| L58 | Ring & Cross |
| L59 | Fir & Wave |
| L60 | Leaf & Rain II |

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test tool`: 43 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 92 passed, 0 failed, 0 skipped (test/qa/ included)
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. The output is deterministic.
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally. There are no native or manifest changes in this round.

## Open issues / risks
- **Repeated tile pairs:** pack 2 (max 2) still draws from only 10 tiles, so some pairs repeat with numerals (for example "Fern & Ladder II"). These levels pass the more-than-half-rows rule.
- **Uniqueness gate:** it scored the earlier level set, so it may want to re-run its content-repetition check on this one.

## Asks of the receiver
1. QA: re-run the automated items. Only content, strings and colours changed.
2. uniqueness-auditor: re-check content repetition. `--verify` now enforces the more-than-half-rows rule and the tile-equivalence rule.
