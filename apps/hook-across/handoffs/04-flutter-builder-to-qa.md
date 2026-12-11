# Handoff 04: flutter-builder → qa (rework for QA attempt 1)

- **App:** `hook-across` · **Stage:** build (rework) → qa · **Date:** 2026-12-03
- **Input:** gates/qa.md attempt 1 (BLOCK, D1–D6) and the coordinator's rulings (D3 hook context, D4 files via path_provider).

## Delivered
- **D1, plural stitch abbreviations.**
  - Changes:
    - `assets/terms.json` gains `detect.plural` (sc, hdc, htr, dc, tr, dtr, trtr, qtr).
    - `scanner.dart` lets those forms match with one trailing "s" when no letter follows.
    - The converter converts the stem and keeps the "s" as written (trs → dcs, TRS → DCS, FPtrs → FPdcs).
    - The detector counts plurals as evidence ("4 htrs, miss 1" gives 2 UK hits).
  - Untouched: "sts", "trims", "scss" and other longer words.
- **D2, "yarn over hook".** US alias "yarn over hook" → "yarn round hook" on the yrh row. Longest match prevents "hook hook".
- **D3, mm sizes only in hook context (coordinator ruling).**
  - `Converter._mmInHookContext` decides which bare mm sizes get a US letter when converting to US. A size counts as a hook size when any of these holds:
    - "hook"/"hooks" is within 3 words on the same line, before or after ("5 mm hook", "Hook: 5 mm"; the "mm" tokens are not counted);
    - its line holds only sizes and separators ("5 mm" on its own, "5 mm / 6 mm");
    - it is in a run of sizes joined by `,` `;` `/` and/or/to with one of the above ("Hooks: 4 mm, 5 mm and 6 mm").
  - Everything else is left as written: safety eyes, buttons, beads, needles, "Eyes: 9 mm".
  - The to-UK direction, the paired forms and the old UK numbers are unchanged.
  - spec.md "Hook sizes" rule text is updated to match.
- **D4, pattern bodies in files.**
  - `app_store.dart` keeps only the index (`hook_across.index`) and the glossary filter in shared_preferences.
  - Each body (source, output, changes, detection) is a JSON file `<id>.json` in `<app documents>/patterns/`. The folder comes from `path_provider` (`getApplicationDocumentsDirectory`) and needs no permission.
  - Bodies are read only when a pattern is opened, and the file is deleted on delete.
  - On load, bodies stored in prefs by the earlier build (`hook_across.pattern.<id>`) are written to files and the pref keys are removed. If a write fails, the pref copy is kept for the next start.
  - Orphan files (no index entry) are removed. Corrupt data still loads as empty or unopenable, never a crash.
  - At 100 × 50k, shared_preferences now holds **10,708 characters** (was 26 M).
- **D5, warm share with Result open.** `AdBreaks.withoutBreak(pop)` suppresses `leftResult()` during the programmatic `popUntil` in `PatternsScreen._takeShared`. A user back-press from Result still counts.
- **D6, long single lines.**
  - `DiffDocument` now splits text lines longer than 1,200 characters into display chunks, cut after whitespace (not shorter than 600 characters) and never inside a change span.
  - One 50,000-character line builds **1,198 characters** in the first frame (71 ms on this host). The multi-line 50k first frame is 59 ms.
- **pubspec.yaml / ASSETS.md:** `path_provider ^2.1.6` (BSD-3-Clause) added and recorded. The shared_preferences row is reworded (index and filter only).
- **Tests:**
  - New `test/engine/qa_fixes_test.dart`: 16 cases (plural case and rules, FP plurals, untouched words, plural evidence, plural round trip, yarn over hook case, D3 window/lists/size-only lines/mixed lines/to-UK unaffected, D6 chunk integrity, span safety, short lines, no-whitespace cut).
  - `test/storage_test.dart`:
    - added "bodies live in files; prefs hold only index and filter", "legacy prefs bodies are migrated" and "orphan files removed";
    - "delete removes the text too" now also checks the file;
    - the old "shared_preferences only" case is replaced by the files case, with no weaker assertion.
  - `test/engine/stitch_test.dart`: the untouched-words case now uses "hdcx, trsx", since "hdcs" is a real plural now.
  - Harness: `test/flutter_test_config.dart` plus `resetPrefs()` give every test a fresh temporary folder for bodies (`AppStore.patternsDirectory`).
  - QA's 5 files under `test/qa/` are unchanged and all pass.

## Definition of done (met?)
- [x] `flutter pub get`: OK
- [x] `dart format --set-exit-if-changed lib test`: 44 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: **214 passed, 0 failed, 0 skipped** (QA's test/qa/* included: conversion 18, footprint 2, share 6, large input 1, layout 13)
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally (no Android SDK). `path_provider` adds the `path_provider_android` plugin, which declares no permissions. Please confirm on `app-ci`, including the release-manifest permission list (it should still be the same 9 SDK-merged permissions).

## Deviations from the spec (new)
12. **D3, hook context.** The coordinator's ruling says hook context only, but QA's acceptance test and AC4 both require a bare "5 mm" to gain "(H-8)". I reconciled them by counting "a line that holds only sizes" as hook context. A bare "5 mm" alone on a line converts; "Eyes: 9 mm" does not. The 3-word window is lexical: a verb "hook" within 3 words still counts ("hook the 6 mm safety eyes in" gains a letter). This known limit is documented in a test.
13. **D4, file I/O is synchronous** (`readAsStringSync`/`writeAsStringSync` with flush) on the UI isolate. It runs once per open or save. A 260 k-character body takes a few milliseconds, and keeping it synchronous keeps widget tests deterministic. If QA wants it off the UI isolate, the body JSON can move into `Isolate.run`.

## Open issues / risks
- APK and release manifest are unverified locally (see above).
- Not fixed, QA notes 2–4 (observations, not defects): the keyboard covers the pinned Convert bar; "Miss" in a title converts to "Skip"; Title Case keeps only the first capital; "tension" in yarn handling converts to "gauge". QA also asked for device checks: a second MainActivity under `taskAffinity=""` + `singleTop` when sharing from another task, and SEND re-delivery from Recents.
- The second-MainActivity check matters more now: the index is in prefs and the bodies are in files, so two engines would still risk index overwrites.
- Nothing is committed. QA's `test/qa/` files and these changes need to go in together.

## Asks of the receiver
1. Re-run QA attempt 2 against D1–D6 (all six acceptance tests are green locally).
2. On `app-ci`, confirm the debug APK, the emulator smoke test and the release-manifest permission list after the `path_provider` addition.
3. Rule on deviation 12 (the size-only line counts as hook context) and deviation 13 (synchronous body I/O).
4. Device checks from QA notes 3 and 4 are still pending.
