# Handoff 03: flutter-builder → qa

- **App:** `shaping-steps` · **Stage:** build → qa · **Date:** 2026-12-02

## Delivered
- apps/shaping-steps/app/lib/features/plan/plan_models.dart: pure-Dart types (PlanSpec, enums, PlanException, StitchCountError, balancedSplit)
- apps/shaping-steps/app/lib/features/plan/in_row.dart: (a) in-row even spacing, balanced remainder method, internal stitch check
- apps/shaping-steps/app/lib/features/plan/over_rows.dart: (b) over-rows two-interval shaping (every (a+1)th ×k, then every a-th ×m; last shaping row = last row), internal stitch check
- apps/shaping-steps/app/lib/features/plan/buttonholes.dart: (c) buttonhole spacing, equal edge margins ±1 and gaps ±1, internal stitch check
- apps/shaping-steps/app/lib/features/plan/plan_text.dart: knit/crochet and US/UK wording, summary line, stitch-check line, numbered steps, error messages
- apps/shaping-steps/app/lib/features/storage/app_store.dart: local-only storage (shared_preferences) for plans, progress, terminology, keep-screen-on
- apps/shaping-steps/app/lib/features/home/home_screen.dart: Plans (home) with empty state + "Try this example"
- apps/shaping-steps/app/lib/features/new_plan/new_plan_screen.dart: New plan (Across a row / Over rows / Buttonholes)
- apps/shaping-steps/app/lib/features/result/plan_result_screen.dart: Plan result (summary, stitch check, row list, Save / Start working)
- apps/shaping-steps/app/lib/features/work/work_screen.dart + screen_awake.dart: Work mode (tap anywhere to advance, undo, keep-screen-on toggle, completion screen, no ads)
- apps/shaping-steps/app/lib/features/settings/settings_screen.dart: US/UK terminology + studio_core StudioSettingsTiles (privacy policy, privacy options, licences) + Credits
- apps/shaping-steps/app/lib/features/ads/ad_breaks.dart: interstitial helper (adds "never in first session" on top of the shared pacer)
- apps/shaping-steps/app/lib/app/strings.dart, theme.dart (oatmeal #F3ECE2 / teal #1F5C5B / terracotta #C4673F, dark variant), studio_app.dart
- apps/shaping-steps/app/android/app/src/main/kotlin/com/vedroxlabs/shaping_steps/MainActivity.kt: one MethodChannel `shaping_steps/screen` that sets/clears FLAG_KEEP_SCREEN_ON (no permission, no package)
- apps/shaping-steps/app/test/plan/*.dart (unit), test/app_test.dart (widget), test/studio_policy_test.dart (consent order + pacer)
- Removed starter placeholder: assets/content/items.json, ContentItem, DetailScreen; asset entry removed from pubspec.yaml and row removed from ASSETS.md

## Definition of done (met?)
- [x] `flutter pub get`: OK
- [x] `dart format --set-exit-if-changed lib test`: 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 58 passed, 0 failed, 0 skipped
- [ ] `flutter build apk --debug`: NOT run (no Android SDK in the build sandbox). Must be confirmed by the `app-ci` workflow after the orchestrator pushes; it also compiles the edited MainActivity.kt.
- [x] Unit tests ≥ 10 per algorithm: in-row 11, over-rows 11, buttonholes 10 (+8 wording tests), each with an exhaustive/random sweep asserting the stitch check
- [x] AC1 (64→72), AC2 (60→48 each end / 40 rows → 6 shaping rows, last on row 40, ends at 48), AC3 (80→50 each end / 10 rows → error, no plan; also widget-tested), AC4 (7 holes on 100 sts), AC5 (restart keeps row, undo), AC7 (no banner on first screen of first session; no BannerSlot / interstitial in Work mode) all covered by tests
- [x] No new Android permissions; no data collection; ads only via studio_core (BannerSlot, maybeShowInterstitial); test ad IDs untouched
- [x] Only new pub.dev dependency: shared_preferences ^2.5.6 (BSD-3-Clause), recorded in ASSETS.md
- [x] `python3 scripts/validate_repo.py`: passed

## Open issues / risks
- APK build unverified locally (see above).
- Keep-screen-on uses a small MainActivity channel instead of wakelock_plus, because wakelock_plus pulls in `dbus` (MPL-2.0), which is not on the permissive list.
- Keep-screen-on defaults to ON in Work mode (user can toggle; setting persisted).
- Over-rows shaping does not force shaping onto right-side rows; intervals can be odd (e.g. every 7th row). Wording is generic ("Dec 1 at each end").

## Asks of the receiver
1. Run `checklists/qa-release.md`, including the manual items at 1.3× font (an automated 1.3× small-phone smoke test is in test/app_test.dart) and dark mode.
2. Confirm `flutter build apk --debug` and the emulator smoke test on the `app-ci` run and record the link in `gates/qa.md`.
3. Check each spec acceptance criterion against the tests listed above.

## Rework 1 (2026-12-02): QA defect 1 (O(rows²) plan on the UI thread)
- (a) O(rows): `OverRowsPlan.isShapingRow` and the count loop in `shapeOverRows` now use a `Set<int>` (lib/features/plan/over_rows.dart). Largest allowed plan (2000 → 1 sts, one edge, 2000 rows) computes in ~15 ms cold / ~5 ms warm (JIT, local).
- (b) Input limits in `PlanLimits` (lib/features/plan/plan_models.dart): stitches ≤ 2000 (start, target, band), rows ≤ 2000, buttonholes ≤ 100, stitches per buttonhole ≤ 20. Over-limit input throws `PlanException` with new codes (`stitchesOverLimit`, `rowsOverLimit`, `holesOverLimit`, `holeSizeOverLimit`); messages in lib/app/strings.dart, shown in the New plan error card. Number fields now accept at most 4 digits.
- (c) Caching: Plan result and Work mode compute the plan once per terminology (kept in State) instead of on every build/tap. `AppStore.load` uses new `planStepCount(spec)` (runs and validates the calculator, builds no text).
- (d) Tests: new test/plan/limits_test.dart (every max-limit plan < 100 ms warm, a cold one < 200 ms; over-limit stitches/rows/holes/hole size give the right message; exactly-at-limit allowed; `planStepCount` matches `computePlan`) and a widget test "over-limit input shows an error, not a plan" in test/app_test.dart. QA's test/qa_dark_mode_test.dart kept unchanged.
- Commands (from apps/shaping-steps/app, Flutter 3.50.1): `flutter pub get` OK; `dart format --set-exit-if-changed lib test` 26 files, 0 changed; `flutter analyze` No issues found; `flutter test` 66 passed, 0 failed, 0 skipped. `flutter build apk --debug` not run locally (no Android SDK); needs the app-ci re-run. No Android or studio_core changes in this rework.
- Ask for product-spec: record the limits above in the spec acceptance table.

## Rework 2 (2026-12-02): apply handoff 04 (BannerSlot readiness, studio_core 58544ac)
- `new_plan_screen.dart`, `plan_result_screen.dart`: `BannerSlot(ads: ...)` with no `enabled:` (default true; the slot waits for ads readiness itself). Work mode still has no BannerSlot.
- `home_screen.dart`: `enabled: !services.session.isFirstSession` (no `isReady`), wrapped in a `ValueListenableBuilder` on `services.ads.readiness`. Reason: home is built before `StudioBootstrap` runs `session.start()`, and `PrefsSessionTracker` reports "first session" until then. Without the rebuild, returning users would still get `enabled: false` on home. Bootstrap starts the session before ads become ready, so the rebuild on readiness reads the correct value.
- New test/banner_bootstrap_test.dart uses the real order (pump `StudioApp`, then `StudioBootstrap.run()`) with the real `PrefsSessionTracker` and mocked prefs. It checks: returning user gets 1 home banner; first session gets 0; consent denied gets 0; and 0 before bootstrap in each case. Verified: without the readiness rebuild, the returning-user test fails.
- Commands (apps/shaping-steps/app): `flutter pub get` OK; `dart format --set-exit-if-changed lib test` 27 files, 0 changed; `flutter analyze` No issues found; `flutter test` 69 passed, 0 failed, 0 skipped. APK build not run locally (no Android SDK); needs the app-ci re-run.

## Rework 3 (ship gates) (2026-12-02): compliance defect 1 + legal defect 2
- Compliance C24 (banner spacing):
  - Plan result: the banner is out of the pinned bar. That bar now holds only Save plan / Start working, with a top Divider and 24 dp top padding. The banner (`Key('result-banner-area')`) sits in the scrolling content after the Stitch check card: 24 dp, Divider, 24 dp, banner, 24 dp, then "Row by row".
  - New plan: scroll bottom padding is 40 dp, and the bottom area is a Divider plus the banner (`Key('banner-area')`).
  - Home: the FAB has an extra 16 dp of bottom padding (32 dp in total above the banner), and the bottom area is a Divider plus the banner. The empty state has 48 dp of bottom padding. The readiness rebuild and first-session rule from Rework 2 are unchanged.
- New test/ad_spacing_test.dart runs on a 360x640 dp phone at 1.0x and 1.3x text and checks:
  - Home: FAB to banner >= 32 dp.
  - Empty home: New plan button to banner >= 32 dp.
  - New plan, scrolled to the end: Make plan to banner >= 32 dp.
  - Plan result: the banner is not inside the action bar and is inside the ListView. Check card to banner >= 24 dp, with a Divider between them. Banner to the next item >= 24 dp. List bottom edge to the pinned buttons >= 24 dp, so a scrolled banner is never closer than that.
- Legal (Material Icons CC BY 4.0):
  - `Strings.creditsBody` now says "Icons: Material Icons by Google, licensed under CC BY 4.0 (creativecommons.org/licenses/by/4.0)".
  - `main.dart` calls `registerStudioLicenses()` before `runApp`.
  - New test in test/studio_policy_test.dart checks that the LicenseRegistry has a "Material Icons" entry and that the credits text includes it.
- Store screenshots regenerated (`flutter test test_store/store_screenshots_test.dart --update-goldens`). Changed: 01-plans, 02-new-plan, 03-plan-result, 05-across-a-row, 06-buttonholes. Unchanged: 04-work-mode and feature-graphic. Re-run without `--update-goldens` passes.
- Commands (apps/shaping-steps/app): `flutter pub get` OK; `dart format --set-exit-if-changed lib test` 0 changed; `flutter analyze` No issues found; `flutter test` 78 passed, 0 failed, 0 skipped (includes QA's dark-mode test). APK not built locally; needs the app-ci re-run.
