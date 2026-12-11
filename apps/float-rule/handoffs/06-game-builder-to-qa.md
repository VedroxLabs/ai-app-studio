# Handoff 06: game-builder → qa (QA attempt 3 rework)

- **App:** `float-rule` · **Stage:** build (QA rework 3) → qa · **Date:** 2026-12-02

## Delivered
- **apps/float-rule/app/lib/features/play/play_screen.dart:** the "Out of hints" sheet no longer overflows.
  - It opens with `isScrollControlled: true`, so it is no longer limited to 9/16 of the screen height.
  - Its content is a `SingleChildScrollView`. The padding includes the side and bottom safe-area insets, so the content scrolls above the nav bar.
  - The buttons sit in an `OverflowBar` aligned to the end, so they stack instead of overflowing sideways.
- **apps/float-rule/app/test/qa/qa_hint_sheet_test.dart** (QA's file, untracked): only the font lookup changed, in `_fontsDir()`. The 16 cases are unchanged.
  - It tries, in order:
    - `FLUTTER_ROOT` (subosito/flutter-action exports it)
    - every ancestor of the running `flutter_tester`, which lives under `<sdk>/bin/cache/artifacts/engine/<platform>/`
    - the parent of every `flutter` on `PATH`
  - It uses the first candidate that contains `bin/cache/artifacts/material_fonts/Roboto-Regular.ttf`.
  - If none does, it throws a `StateError` listing every path it tried. The test fails loudly and never skips.
- **apps/float-rule/app/lib/game/logic/verifier.dart:** `sharedRows` now also tries a horizontal mirror, alongside cyclic shift, colour swap and vertical offset. `--verify` and the generator both enforce it.
- **apps/float-rule/app/test/content_variety_test.dart:** new mirror cases.
- **apps/float-rule/app/assets/levels/:** regenerated, because the mirror rule rejected 11 shipped pairs: L9~L7, L26~L24, L27~L25, L27~L26, L31~L24, L39~L35, L40~L28, L40~L30, L48~L43, L53~L47, L60~L46.
- **apps/float-rule/ASSETS.md:** level rows updated with the new names.

## Levels changed (old → new)
26 files changed. L1–8 are unchanged, including the tutorial levels L1–5.
- L9 Rain & Bird → Cross & Ladder
- L11 Lattice → Rain
- L12 Rain & Chain → Lattice & Bird
- L15 Wave & Rain → Rain & Lattice
- L16 Twig & Pebble → Leaf & Rain
- L17 Leaf & Rain → Cross & Twig
- L26 Ladder & Moss → Twig & Pebble
- L27 Twig & Moss II → Pebble & Bird
- L29 Twig & Bird II → Ladder & Moss
- L31 Ladder & Checks II → Ladder & Fern
- L34 Pebble & Bird → Twig & Checks
- L36 Pebble & Bird II → Twig III
- L37 Fern & Ladder → Twig & Fern
- L38 Fern & Ladder II → Fern & Ladder
- L39 Zigzag & Twig → Zigzag & Bird
- L40 Ladder & Ripple III → Ripple & Pebble
- L43 Cross & Snowflake → Chain & Seed
- L44 Rain → Rain II
- L45 Cross & Lattice → Ripple & Cross II
- L47 Lattice & Seed II → Rain & Snowflake
- L48 Snowflake & Cross → Lattice & Seed II
- L49 Cross & Chain → Cross & Chain (same name, new chart)
- L51 Fir & Rain → Rain & Ring
- L58 Ring & Cross → Diamond & Chain
- L59 Fir & Wave → Fir & Leaf
- L60 Leaf & Rain II → Wave & Moss

All L51–60 names now:

| Level | Name |
|---|---|
| L51 | Rain & Ring |
| L52 | Diamond & Seed |
| L53 | Zigzag & Lattice |
| L54 | Ring & Leaf |
| L55 | Chain & Ring |
| L56 | Wave & Pine |
| L57 | Pine & Seed |
| L58 | Diamond & Chain |
| L59 | Fir & Leaf |
| L60 | Wave & Moss |

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test tool`: 44 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 108 passed, 0 failed, 0 skipped. This includes all 16 `qa_hint_sheet_test` cases.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. The output is deterministic (a second run is byte-identical).
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally. There are no native changes.

## Open issues / risks
- **Untracked QA test:** `qa_hint_sheet_test.dart` must be committed with this fix.
- **Uniqueness gate:** it should re-check the 26 regenerated levels.

## Asks of the receiver
1. QA: re-run the suite, and confirm the hint-sheet test finds Roboto on app-ci.
2. uniqueness-auditor: re-check content repetition. The mirror is now part of the rule that `--verify` enforces.
