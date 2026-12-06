# Handoff 03: game-builder → qa

- **App:** `float-rule` · **Stage:** build → qa · **Date:** 2026-12-02

## Delivered
- apps/float-rule/app/lib/game/logic/row_rules.dart: canonical rules 2, 3, 5 (count, float limit, wrap in the round); row states open / valid / broken
- apps/float-rule/app/lib/game/logic/line_solver.dart: line-logic solver (count rule, float rule, gap-capacity rule), `nextDeduction` (hints), brute-force `countCompletions` (uniqueness)
- apps/float-rule/app/lib/game/logic/level_data.dart, verifier.dart: level/pack JSON schema and the verifier used by the tool and the tests
- apps/float-rule/app/tool/gen_levels.dart, tool/motifs.dart: deterministic generator + `--verify`; 26 original peerie motif tiles (geometric/nature), stacked in bands
- apps/float-rule/app/assets/levels/level_001..060.json + index.json: 60 levels in 3 packs (Flat · max 3 / Flat · max 2 / In the round; unlock at 0 / 40 / 90 stars)
- apps/float-rule/app/lib/game/float_rule_game.dart, board_component.dart, puzzle_state.dart, stitch_palette.dart: Flame game; chart and clue chips drawn with canvas transforms (no sprites, no per-frame allocation); tap cycles empty → main → contrast → empty; undo, restart, hints, mistakes, stars; reveal morphs squares into V-stitches row by row from the bottom
- apps/float-rule/app/lib/features/menu, pack, play (tutorial_overlay, complete_panel), settings: Menu, Pack (level grid), Play, Complete (panel replaces the controls under the knitted motif), Settings (sound, colour-blind palette, studio tiles, Credits)
- apps/float-rule/app/lib/features/progress/progress_store.dart: local-only shared_preferences store (stars, hints, one work-in-progress slot, settings)
- apps/float-rule/app/lib/features/ads/ad_breaks.dart: the only interstitial call (Complete → Next) and the rewarded-hint gate
- apps/float-rule/app/test/: logic/row_rules_test, logic/line_solver_test, levels_test (verifier over all 60 shipped levels), puzzle_state_test, game_test (boots + one tick, real taps, reveal), progress_store_test, ads_policy_test, app_test (widget flows, 1.3× text on 320×568 and 411×891)
- apps/float-rule/ASSETS.md: rows for index.json and all 60 level files; Dependencies flame (MIT), shared_preferences (BSD-3-Clause), flame_test (dev, MIT). The starter placeholder row `assets/content/items.json` was removed (file never existed in this app). Icon rows / Visual identity are asset-art's.
- Removed starter placeholders: `StudioGame`, `Target`, `Level`, `StudioGameApp`, level_001-003 placeholder JSON, old test/game_test.dart.

## Definition of done (met?)
- [x] `flutter pub get`: OK
- [x] `dart format --set-exit-if-changed lib test`: 0 changed (tool/ also clean)
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 72 passed, 0 failed, 0 skipped
- [x] `dart run tool/gen_levels.dart --verify`: "OK: 60 levels, every row has exactly one solution and line logic alone solves it." Regenerating reproduces the files byte for byte.
- [x] Game test boots the game and plays one tick (test/game_test.dart "boots and plays one tick")
- [ ] `flutter build apk --debug`: NOT run (no Android SDK in the build sandbox). Must be confirmed by `app-ci`. No native code, no manifest or permission changes by game-builder.
- [x] AC1 verifier (test/levels_test.dart runs it over every shipped level)
- [x] AC2 row validation per rule incl. wrap-around (test/logic/row_rules_test.dart)
- [x] AC3 L1-5 need only the overlays: L1 is 6×4 and solvable with rule 2 alone (no float badge); L2 adds "max 3" and needs it; L3 anchors, L4 gaps, L5 stars/hints. Extra overlays at L21 (max 2) and L41 (round); help button re-opens the rules.
- [x] AC4 no ad before L3 completes (interstitial, rewarded offer and Pack banner all gated); interstitial ≥ 90 s (shared pacer) AND ≥ 2 levels apart; first session also waits 90 s (ads_policy_test, app_test)
- [x] AC5 stars, hints, settings and work in progress survive a simulated restart (progress_store_test, app_test)
- [x] AC6 colour-blind palette: cream + black, dot on every contrast stitch and on the clue swatch; valid/broken rows also carry tick/cross shapes (game_test, app_test)
- [x] Banner only on the Pack screen, bottom bar with 32 dp gap + divider above it, nav-bar inset below; none on Menu, Play, Complete or Settings
- [x] registerStudioLicenses() before runApp; Material Icons (CC BY 4.0) in Credits and on the licences page
- [x] No data collection, no new permissions, no native code; test ad IDs untouched
- [x] `python3 scripts/validate_repo.py`: passed

## Spec deviations / decisions (two-way doors)
- **Generator is Dart, not Python:** `tool/gen_levels.dart` (spec: `tools/gen_levels.py`) so the solver is the same code the game uses for hints. AC1 command becomes `dart run tool/gen_levels.dart --verify` (run from `apps/float-rule/app`).
- **Motifs are in code** (`tool/motifs.dart`, original tiles by game-builder), not bitmaps from asset-art, per the orchestrator's brief. Under max 3 / max 2 every motif must be a small repeating "peerie" pattern, so charts are banded textures (Fir, Snowflake, Wave, Ladder...) rather than large pictures.
- **"Line logic" defined as:** count rule, float rule, and a gap-capacity rule (per gap of empty stitches, min/max contrast it can hold next to its fixed neighbours; summed against the clue; cells common to every fit of a short gap are placed). All rules are sound; the verifier also brute-forces exactly one solution per row. Rows are independent (no column clues), so a unique row is always solvable by exhaustive line logic; the weaker rule set keeps each step human-sized.
- **L1 float limit** is 6 (= width, badge hidden) so L1 teaches rule 2 alone and L2 "introduces the float limit" as the spec says.
- **Pack 3 (In the round)** uses max 3; widths 12 (L41-50) and 16 (L51-60). Pack 2 is max 2 at 12 stitches.
- **Stars:** 1 for finishing, +1 no hints, +1 no mistakes. A mistake = leaving a row red (rule broken) and moving to another stitch or taking a hint. Cycling the same stitch through main on the way to contrast is not a mistake.
- **Hints:** reveal-and-pin one stitch (fixes a wrong stitch first, else the next line-logic deduction). 3 free, +1 per rewarded ad, cap 5 held. The rewarded offer appears only when out of hints, after L3, with ads ready.
- **Locking:** levels unlock in order inside a pack; a pack's first level opens with the pack (40 / 90 total stars).
- **Sound** setting toggles the built-in system click (SystemSound), so no audio assets are needed.
- **No banner on the Menu** at all (spec says none in the first session); the Pack banner also waits for L3.

## Open issues / risks
- APK build and emulator smoke test unverified locally (see above).
- Stitches are ~20 dp on 16-stitch rows on a 360 dp phone (no zoom). Smaller than 48 dp, like other picture-logic games; worth a look on a device.
- Pack 2 (max 2) draws from 10 tiles, so its motif names repeat with numerals (e.g. "Ladder & Moss II").
- Work in progress keeps one slot (the last level touched).

## Asks of the receiver
1. Run `checklists/qa-release.md`, including manual 1.3× font, back button and offline launch checks.
2. Confirm `flutter build apk --debug` and the emulator smoke test on the `app-ci` run, and record the link in `gates/qa.md`.
3. Check each spec acceptance criterion against the tests listed above. AC1 is `cd apps/float-rule/app && dart run tool/gen_levels.dart --verify`.
4. product-spec: please fill "Acceptance (filled by product-spec after build)" and note the tool path change (tools/gen_levels.py → app/tool/gen_levels.dart).
