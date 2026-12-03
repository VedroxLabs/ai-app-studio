# Handoff 03: flutter-builder → qa

- **App:** `hook-across` · **Stage:** build → qa · **Date:** 2026-12-03

## Delivered
- apps/hook-across/app/assets/terms.json: one data file for the converter and the glossary. It holds the detection lists (exactly the spec's US-only, UK-only and shared lists), 60 term rows (id, category, uk[], us[], one-way `alias`, `ambiguous` side, `convert` flag, note in our own words), 21 hook sizes (mm, US letter forms, bare letter, old UK number) and the hook-number ambiguity note. The glossary has 81 rows.
- apps/hook-across/app/assets/example_pattern.txt: original "Lilac Ripple Coaster" in UK terms (htr ×6, miss ×3, plus DK and 4 mm so the demo also shows yarn and hook conversion).
- apps/hook-across/app/lib/features/engine/: the pure-Dart engine (no Flutter imports).
  - `terms.dart`: model and glossary rows.
  - `scanner.dart`: case-insensitive whole-word longest-match trie and case keeping.
  - `detector.dart`: verdicts US / UK / Mostly / Mixed / Can't tell, with evidence and conflicts.
  - `converter.dart`: one left-to-right scan. Hook-size spans are regex-matched first and term spans are trie-matched in the gaps, so each source span converts at most once.
  - `engine.dart`: facade; inputs over 10,000 characters run in `Isolate.run`.
- apps/hook-across/app/lib/features/home/patterns_screen.dart: Patterns (home).
  - Cards show the title, a "UK → US" chip, the date and a delete button.
  - The empty state has 3 steps and "Try an example".
  - A pinned "Paste pattern" bar reads the clipboard into Detect.
  - Glossary and Settings are in the app bar.
  - It handles share intake.
- apps/hook-across/app/lib/features/detect/detect_screen.dart, verdict_card.dart: Detect.
  - Text field with a character counter, the inline 50,000 error, and Paste and Clear buttons.
  - Verdict card with read-only evidence chips, a conflicts line, and "Only shared terms found (…)".
  - A "Written in" US/UK segmented choice, with a confirm dialog if the user picks against the verdict.
  - Pinned "Convert to US/UK". There are no ads.
- apps/hook-across/app/lib/features/result/result_screen.dart, diff_text.dart: Result.
  - Lazy rendering, one line per item.
  - Changed terms: mint tint plus a solid underline. Ambiguous terms: amber tint plus a dotted underline.
  - Tapping a term opens a sheet with the original and the rule.
  - Summary line, a Changes sheet (48 dp rows; tapping a row opens the detail) and a Show-original switch.
  - Save (title dialog; at 100 the user picks one to delete), Copy and Share. Rename is offered for saved patterns.
  - No ads. Leaving the screen is the interstitial break.
- apps/hook-across/app/lib/features/glossary/glossary_screen.dart: search plus Stitches/Hooks/Yarn/Other filter chips (the filter is persisted), UK | US | note rows, and one in-content banner at the end.
- apps/hook-across/app/lib/features/settings/settings_screen.dart: StudioSettingsTiles (privacy policy, privacy options, licences) and Credits, including the Material Icons CC BY 4.0 line.
- apps/hook-across/app/lib/features/storage/app_store.dart, saved_pattern.dart: shared_preferences only.
  - A small index holds the cards. Each pattern (source, output, changes, detection) has its own key, decoded only when opened.
  - The limit is 100 patterns. Corrupt data loads as empty instead of crashing.
- apps/hook-across/app/lib/features/ads/ad_breaks.dart: `AdBreaks.leftResult()`, the only interstitial call. It requires the session's 2nd or later conversion and not the first session, and calls `AdsService.maybeShowInterstitial` (90 s pacer).
- apps/hook-across/app/lib/features/share/share_channel.dart and android/app/src/main/kotlin/com/vedroxlabs/hook_across/MainActivity.kt: one method channel `hook_across/share`.
  - Intake: `ACTION_SEND` `text/plain` text is held natively until Dart takes it (cold start and `onNewIntent`).
  - Export: an `ACTION_SEND` chooser.
  - No plugin, no permission.
- apps/hook-across/app/android/app/src/main/AndroidManifest.xml: added only the SEND `text/plain` intent filter. No `uses-permission`.
- apps/hook-across/app/lib/main.dart: `registerStudioLicenses()` before `runApp` (unchanged from scaffold). lib/app/strings.dart holds all UI strings. lib/app/theme.dart adds the diff styles. lib/app/app_scope.dart bundles the dependencies.
- Banners: `ContentBanner` from studio_core with `hideInFirstSession: true` on Patterns and Glossary. studio_core was not edited.
- Removed starter placeholders: assets/content/items.json, HomeScreen, ContentItem, DetailScreen, the starter app_test, and the items.json row in ASSETS.md. The app README was replaced.
- apps/hook-across/ASSETS.md: rows for terms.json, example_pattern.txt and the Material Icons font (as in float-rule), and the `shared_preferences` dependency row.
- Tests (156, all green):
  - test/engine/: detector 18, stitch 19, hook 21, yarn 18, round trip 5 (every paired Stitches/Other entry in both directions, 500 random UK strings and 500 random US strings with numbers, brackets, repeats, case styles, FP/BP prefixes and 2tog/3tog, and the example pattern), terms data 10.
  - test/app_test.dart: 26 widget tests. The full core loop and an "every other screen" pass each run at 320×568, 320×640 and 411×891 with 1.3× text.
  - test/ad_policy_test.dart: 18 tests (consent order, pacer, first session, banner placement, the interstitial rule, a 10 dp banner sweep on 5 layouts, and edge-to-edge insets).
  - Others: test/perf_test.dart 5, test/storage_test.dart 9, test/share_channel_test.dart 4, test/banner_bootstrap_test.dart 3 (starter, still valid).

## Definition of done (met?)
- [x] `flutter pub get`: OK
- [x] `dart format --set-exit-if-changed lib test`: 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 156 passed, 0 failed, 0 skipped
- [ ] `flutter build apk --debug`: NOT run, because the build sandbox has no Android SDK ("No Android SDK found"). The `app-ci` workflow must confirm it after the orchestrator pushes. Native change: MainActivity.kt (a method channel, standard `Intent` APIs only).
- [x] `python3 scripts/validate_repo.py`: passed
- [x] AC1: the bundled sample shows "Looks UK" with "htr ×6, miss ×3". "ch 4, 12 dc in ring, ss to join" shows "Can't tell" and "Only shared terms found (dc ×1, ch ×1, ss ×1)", with Convert disabled until a pick. "sc 2, htr 2" shows Mixed with an empty selection. 4 sc hits and 1 htr hit show "Mostly US" with "Conflicts: htr ×1". Covered by unit and widget tests.
- [x] AC2: "dtr, tr, dc, htr" ↔ "tr, dc, sc, hdc" in both directions, the round trip of every paired entry, and "5 mm" → US → UK returns "5 mm".
- [x] AC3: "*2 tr, miss 1* x3 [dc in next st] (6 sts)" → "*2 dc, skip 1* x3 [sc in next st] (6 sts)". Tr → Dc and TR → DC.
- [x] AC4: "H-8 hook" → "5 mm hook". "5 mm" → "5 mm (H-8)". "size 8 hook" → "4 mm (G-6) hook" (to US). tension ↔ gauge, DK ↔ light worsted. UK 4-ply and US worsted are left unchanged and flagged ambiguous. A lone "G" is untouched.
- [x] AC5: every change is tinted and underlined (span styles tested). The summary equals the change counts. A term tap shows the original and the rule. The Changes sheet has one row per change, each ≥ 48 dp.
- [x] AC6: shared text opens Detect prefilled, both on cold start and while running (fake channel plus channel unit tests). The main manifest adds no `uses-permission`. The release-manifest merge is unverified without an Android SDK (see Asks).
- [x] AC7: saved patterns with diff and evidence survive a restart. Rename and delete work. Over 50,000 characters gives an inline error, no truncation and Convert disabled; exactly 50,000 is accepted. At 100 saved, Save asks the user to delete one. Titles take the first line, are capped at 60 characters and cannot be empty.
- [x] AC8: no ad on any screen in the first session, even after 2 conversions and 10 minutes. No banner on Detect, Result or Settings. The interstitial only fires when leaving Result after the 2nd conversion, ≥ 90 s apart. A 10 dp sweep checks ≥ 32 dp plus a divider on Patterns (empty and long list), Patterns at 320×640 1.3×, Glossary, and filtered Glossary at 320×640 1.3×.
- [x] AC9: no overflow at 1.3× on 320×568, 320×640 and 411×891. `androidTapTargetGuideline` passes on Patterns, Glossary, Settings and Detect. Result controls are ≥ 48 dp; inline terms are mirrored in the Changes sheet. With a 48 dp nav-bar inset, the pinned bars and list ends sit above it, and the banner slot sees 0 dp.
- [x] AC10: test/perf_test.dart covers detect + convert of 50k in both directions (median 12–17 ms locally, budget 150 ms), 10× input costs ~7–10× time (budget 15×), the >10k isolate path, and the first frame of the 50k Result at 43 ms after warm-up (budget 300 ms; only visible lines are built).
- [x] AC11: detector 18, stitches 19, hooks 21, yarn 18 (each ≥ 15), plus 500 random round-trip strings per direction.
- [ ] AC12: `checklists/qa-release.md` is QA's to run.

## Deviations from the spec (with reasons)
1. **Engine path.** The engine is in `lib/features/engine/`, not `lib/engine/` as handoff 02 suggested. The builder rule is that app code lives under `lib/features/` (yarn-runway does the same with `lib/features/runway/`). It is still pure Dart.
2. **AC1 "sc ×4, htr ×1"** is read as hit counts (4 sc hits, 1 htr hit), not literal text. The literal string has one hit of each and is correctly Mixed. The test uses "sc, sc, sc, sc, htr"-style text.
3. **Old UK hook numbers** convert to mm only when the source is UK (to US). In a US source, "size 8 hook" could be a US or steel size, so it is flagged ambiguous and left as written, in line with "never guess". The note text is in terms.json.
4. **Bare "I"** converts only after "size " ("size I" → 5.5 mm), never before " hook", because "I hook loosely" is the pronoun. Other bare letters follow the spec. "size G" becomes "size 4 mm" (the word "size" is kept).
5. **Stocking.** UK "stocking stitch" ↔ US "stockinette stitch", and US "stockinette" → UK "stocking stitch". A bare UK "stocking" is not converted, so "Christmas stocking" stays.
6. **Slip stitch** ("ss" / "sl st") is not swapped. It is the same stitch in both dialects (shared list), so it appears as a glossary-only row.
7. **One-way forms** use explicit aliases in terms.json (UK "treble" → "double crochet", "double knitting" → "light worsted", "4 ply" is ambiguous like "4-ply", US "sk" → "miss", US "stockinette" → "stocking stitch"). Round-trip tests cover the paired forms; aliases are one-way by nature.
8. **Off-isolate** uses `dart:isolate` `Isolate.run` instead of Flutter's `compute`, which keeps the engine free of Flutter imports. The behaviour is the same.
9. **Lazy Result rendering** is per line rather than per paragraph. It is finer-grained and meets the same budget.
10. **The interstitial on leaving Result** also applies to a saved pattern reopened from Patterns, once the session has had 2 or more conversions. The spec ties the break to leaving Result after the 2nd conversion, and the pacer still enforces 90 s.
11. **Banner width.** On Patterns and Glossary the lists have no horizontal padding (cards pad themselves), so `ContentBanner` gets the full 320 dp on a 320 dp phone. With side padding, the reserved area shrank to 296 dp. The sweep tests caught this. No studio_core change was needed.

## Open issues / risks
- APK build and the release-manifest permission check are unverified locally (no Android SDK).
- Cold start under 3 s has not been measured on a device. Start-up loads one 15 KB JSON and the small pattern index; pattern bodies are decoded only when opened.
- Pattern text up to 50k × 100 saved can reach several MB in shared_preferences (per spec, shared_preferences only). Each pattern is its own key, so saving one does not re-encode the rest.
- Store copy (growth-publisher) must lead with detection, evidence, the refusal to guess and the diff, not single-pass conversion (pre-check note). Legal-screen should confirm the wording "for patterns you own"; the Credits text says "Convert patterns you own, for your own use."

## Asks of the receiver
1. Run `checklists/qa-release.md`, including the manual back-button, dark-mode and 1.3× font checks on a device or emulator.
2. Confirm `flutter build apk --debug` and the emulator smoke test (API 24 and 34) on the `app-ci` run. Record the link in `gates/qa.md`. Also check the merged release manifest for permissions (only SDK-merged ones, as in yarn-runway).
3. On a device, test a real share from Chrome or a PDF reader ("Share → Hook Across") on a cold start and while the app is running, and check that the Share button opens the system sheet.
4. Check each acceptance criterion against the tests listed above. Rule on deviations 2–5 if you read the spec differently.
