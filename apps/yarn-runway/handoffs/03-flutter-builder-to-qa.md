# Handoff 03: flutter-builder → qa

- **App:** `yarn-runway` · **Stage:** build → qa · **Date:** 2026-12-02

## Delivered
- apps/yarn-runway/app/lib/features/runway/runway.dart: pure-Dart runway engine (verdict rule, bind-off allowance, safety margin, shaping, stripes, validation)
- apps/yarn-runway/app/lib/features/buy/buy_estimate.dart: pure-Dart swatch-weight buy estimate (pieces × count, extra %, balls rounded up)
- apps/yarn-runway/app/lib/features/units/units.dart: g↔oz, cm↔in, number parsing (accepts "47,6") and formatting
- apps/yarn-runway/app/lib/features/projects/project.dart: saved check model, JSON, re-weigh
- apps/yarn-runway/app/lib/features/storage/app_store.dart: local-only storage (shared_preferences) for projects, readings, units, bind-off allowance
- apps/yarn-runway/app/lib/features/home/projects_screen.dart: Projects (home) with verdict chips, FAB "New check", empty-state walkthrough of the 50 g → 47.6 g example
- apps/yarn-runway/app/lib/features/check/check_screen.dart: Runway check (One ball / Stripes, Rows / Rounds, 3 numbered steps, finish line, optional shaping, 0–15 % margin slider, inline errors)
- apps/yarn-runway/app/lib/features/verdict/verdict_screen.dart, verdict_widgets.dart, advice.dart, reweigh_dialog.dart: Verdict (big verdict, runway bar, rows left vs to go, advice lines, per-colour breakdown, live margin slider, Re-weigh now / Re-weigh later)
- apps/yarn-runway/app/lib/features/buy/buy_screen.dart: Buy estimate (pinned live result, swatch, pieces, ball-size chips, extra %)
- apps/yarn-runway/app/lib/features/settings/settings_screen.dart: units (g/oz, cm/in), bind-off allowance, studio_core StudioSettingsTiles (privacy policy, privacy options, licences), Credits
- apps/yarn-runway/app/lib/features/ads/ad_breaks.dart: `leftVerdict()`, the only interstitial call; adds "never in first session" on top of the shared 90 s pacer
- apps/yarn-runway/app/lib/app/strings.dart, theme.dart (sky #A9D3EE / charcoal #2E3338 / sunflower #F2C230, red #C8423B only for Short; dark variant), studio_app.dart
- apps/yarn-runway/app/test/runway/{runway,shaping,stripes}_test.dart, test/buy/buy_estimate_test.dart, test/storage/storage_test.dart (unit); test/app_test.dart (widget); test/studio_policy_test.dart (consent order + pacer)
- Removed the starter placeholder: assets/content/items.json, ContentItem, DetailScreen, HomeScreen; asset entry removed from pubspec.yaml and the row removed from ASSETS.md

## Definition of done (met?)
- [x] `flutter pub get`: OK
- [x] `dart format --set-exit-if-changed lib test`: 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 83 passed, 0 failed, 0 skipped
- [ ] `flutter build apk --debug`: NOT run (no Android SDK in the build sandbox). Must be confirmed by the `app-ci` workflow after the orchestrator pushes. No native code was changed.
- [x] Unit tests ≥ 10 per area: runway 15, shaping 14, stripes 12, buy estimate 12 (plus 6 storage/units tests)
- [x] AC1: 50 → 47.6 g, 18 rows → 18 left, Tight (0 spare); 20 rows → "Short by ~2 rows" (unit + widget tests); 2000-case random check against floor((remaining − 1.5g)/g)
- [x] AC2: "+2 sts every 4 rows" → higher per-row cost, rows left 17 instead of 18 (unit + widget)
- [x] AC3: g ↔ oz same verdict (500 random unit cases, shaping and stripes cases, widget test switching units on a saved check and typing in oz); cm ↔ in same buy estimate
- [x] AC4: second weight ≥ first → inline error on the field, no verdict (unit + widget)
- [x] AC5: readings and settings survive restart; re-weigh 30 g / 8 rows turns Tight into "Makes it with ~3 rows spare" and persists (unit + widget)
- [x] Ads: no banner on Projects during the first session; banners on Projects (returning), Check, Verdict, Buy; none on Settings; interstitial only when leaving Verdict, ≥ 90 s apart, never in a first session (even after 10 min); consent before ads init (all tested)
- [x] No new Android permissions, no native code, no data collection; test ad IDs untouched
- [x] Only new pub.dev dependency: shared_preferences ^2.5.6 (BSD-3-Clause), recorded in ASSETS.md
- [x] `python3 scripts/validate_repo.py`: passed

## Spec ambiguities resolved by the builder
- Safety margin: every row's cost is raised by the margin % (so the bind-off allowance rises too), not taken off the remaining weight.
- Bind-off allowance is a Settings value (1, 1.5 default, 2, 3 rows), sized on the stitch count of the last row to work.
- Shaping: the first shaping row is n rows after the weighed row; cost scales linearly with stitch count from the weighed row. Decreases that hit 0 stitches before the finish are an input error; beyond the finish counts are clamped to 1.
- Step 2 accepts several rows between weighings (cost = Δ ÷ rows) for yarn too light to register one row.
- Stripes: each colour is weighed before and after one full stripe; colours are listed in working order starting with the next stripe; the bind-off is charged to the colour of the last row. The colour that runs out first limits the runway.
- "Rows left" is not clamped below 0: if even the bind-off does not fit, the formula's negative value gives Short (shown as 0 rows left plus "join new yarn now").
- "Start the bind-off by row N" appears only if the optional "rows already worked" is filled (N = done + rows left + 1); otherwise "after ~N more rows". Re-weigh advances "rows already worked" by the drop in rows to go.
- Buy estimate adds a default 10 % extra (slider 0–30 %); in ounces the grams are shown too.
- Re-weigh keeps the measured per-row cost and asks only for today's weight(s), rows to go and (if shaping) stitches now.

## Open issues / risks
- APK build unverified locally (see above).
- The app's README.md under app/ is still the starter text (not user-facing).

## Asks of the receiver
1. Run `checklists/qa-release.md`, including the manual 1.3× font and dark-mode checks (automated small-phone 1.3× and dark-mode smoke tests are in test/app_test.dart).
2. Confirm `flutter build apk --debug` and the emulator smoke test on the `app-ci` run and record the link in `gates/qa.md`.
3. Check each spec acceptance criterion against the tests listed above.

## Rework 1 (2026-12-02): QA attempt 1, defect 1
- Fixed: the Projects banner for returning users never appeared in the production start-up order (`runApp` before `StudioBootstrap`). projects_screen.dart now uses `BannerSlot(ads:, session:, hideInFirstSession: true)` (studio_core 49434c4), which waits for consent-gated ads readiness and reads the first-session flag lazily.
- check_screen.dart, verdict_screen.dart, buy_screen.dart: dropped `enabled: ads.isReady`. They now use `BannerSlot(ads:)`. Settings still has no banner.
- QA note (non-blocking): runway results are memoised in `AppStore.resultFor` (Expando per immutable project + bind-off setting). The Verdict margin slider reuses one project copy per slider step, so each value is computed once. New unit test in test/storage/storage_test.dart.
- QA test files under test/qa/ are kept unchanged. `qa_startup_order_test.dart` is now green.
- DoD: `flutter pub get` OK; `dart format --set-exit-if-changed lib test` 0 changed; `flutter analyze` no issues; `flutter test` 90 passed, 0 failed; `validate_repo.py` passed. `flutter build apk --debug` is left to `app-ci` (defect 2 is the orchestrator's: dispatch the emulator run and don't push while it runs).

## Rework 2 (pre-gate, 2026-12-02): lessons from the shaping-steps compliance and legal blocks
- Accidental clicks (C24): no banner is pinned under buttons any more. The new `lib/features/ads/content_banner.dart` (`ContentBanner`) puts the banner at the end of the scrolling content, with 32 dp of space and a divider above and below. It stays alive when scrolled out of view, and the tree around `BannerSlot` never changes, so no second banner is requested. Projects (FAB, first session hidden via `hideInFirstSession`), Runway check (See verdict pinned at the bottom with a divider), Verdict (Re-weigh buttons pinned with a divider) and Buy estimate all use it. Projects leaves 88 dp after the banner so the FAB stays clear when the list is scrolled to the end.
- Widget tests measure the gaps: test/app_test.dart group "accidental-click policy", 6 cases (Projects empty, Projects long list scrolled to the end with the FAB, Check, Verdict, Verdict at 1.3× on a small phone, Buy). Each asserts that every button is at least 32 dp from the banner with a divider in between.
- Licences: `registerStudioLicenses()` is called in `lib/main.dart` before `runApp`. The Credits text now has the line "Material Icons by Google, licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)". Tested in test/studio_policy_test.dart.
- Copy and layout: the empty state now says "Weigh the ball, work one row, weigh it again: those two kitchen-scale readings…" instead of "Three weighings". In Buy estimate the "Piece N" header is now a fixed 48 dp row with 12 dp before the fields, so it no longer crowds the Width label.
- Banner-count test updated: banners at the end of long lists are counted after scrolling there. Saving the first check swaps Projects from the walkthrough to the list, and that re-creates its slot once.
- Store screenshots regenerated (`flutter test test_store/store_screenshots_test.dart --update-goldens`). The same run also rewrote store/feature-graphic.png.
- DoD: `flutter pub get` OK; `dart format --set-exit-if-changed lib test test_store` 0 changed; `flutter analyze` no issues; `flutter test` 99 passed, 0 failed (QA's test/qa/* unchanged and green); `validate_repo.py` passed. APK build is left to `app-ci`.

## Rework 3 (2026-12-02): QA attempt 3, defect 1
- Projects: the floating "New check" FAB is gone. A pinned bottom bar (divider, then a full-width `FilledButton` "New check", key `new-check`) replaces it, so nothing can float over the in-content banner at any scroll position. The pinned bars on Projects, Runway check and Verdict now have `actionBarTopPadding` = 32 dp between the divider and the button, so a banner scrolling under the bar's edge still keeps ≥ 32 dp.
- `ContentBanner` reserves the real 320 × 50 dp (`AdSize.banner`) while ads are on (`Key('banner-area')`). Tests therefore measure a real-size banner, and the layout no longer jumps when an ad loads.
- The Projects banner has a `GlobalKey`, so adding or deleting projects, and the switch between the walkthrough and the list, keep the same slot. New test: "Projects keeps its banner when projects are added or deleted". The banner-count test is back to one banner per screen.
- Accidental-click group: every case now sweeps scroll positions in 10 dp steps from the end back to the top. At each one it checks the visible part of the 320 × 50 area against every visible button (≥ 32 dp and a divider in between). Cases: Projects empty and long list, Check, Verdict, Verdict at 1.3×, Buy.
- QA's test/qa/qa_banner_scroll_test.dart is kept, with two minimal adaptations, both marked with comments: (1) it finds the pinned `new-check` button instead of the FAB; (2) the `reason:` string is guarded, because `overlaps.first` was evaluated while building the message and threw `StateError` whenever `overlaps` was empty, so the test could never pass. The sweep, the 320 × 50 model and the assertions are unchanged, and it passes.
- Store screenshots regenerated (01-projects now shows the pinned button; the run also rewrote store/feature-graphic.png).
- DoD: `flutter pub get` OK; `dart format --set-exit-if-changed lib test test_store` 0 changed; `flutter analyze` no issues; `flutter test` 101 passed, 0 failed; `validate_repo.py` passed. APK build is left to `app-ci`.

## Rework 4 (2026-12-02): QA attempt 4 follow-up (edge-to-edge insets)
- Buy estimate: the ListView bottom padding is now `MediaQuery.paddingOf(context).bottom + 16`, so the end of the list (the banner's trailing gap) sits above the system navigation bar at targetSdk 36 edge-to-edge.
- Checked the other scrolling screens. Projects (list and walkthrough), Runway check and Verdict have a pinned bottom bar whose `SafeArea` consumes the inset (Scaffold removes it from the body). Their lists still add `MediaQuery.paddingOf(context).bottom` defensively. Settings uses ListView's automatic safe-area padding (no explicit padding).
- Kept platform-core's `content_banner.dart` change (`MediaQuery.removePadding` + `inline: true`) as is.
- New tests (test/app_test.dart, group "edge-to-edge"): with a 48 dp bottom system inset, the Buy estimate and Settings lists end above it, the pinned New check / See verdict buttons sit above it, and the Check banner keeps ≥ 32 dp from the bar.
- Verdict margin slider: results were already cached per margin value. While dragging, Verdict reuses one project copy per slider value, and `AppStore.resultFor` memoises per project copy and bind-off allowance (Rework 1), so each value is computed once. No change needed.
- Store screenshots unchanged: the screenshot test passes against the existing goldens, so they were not regenerated.
- DoD: `dart format --set-exit-if-changed lib test test_store` 0 changed; `flutter analyze` no issues; `flutter test` 108 passed, 0 failed (incl. test/qa/*); `validate_repo.py` passed. APK build is left to `app-ci`.
