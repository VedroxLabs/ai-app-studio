# Starter changelog

Owner: platform-core. Every change to `starter/**` or `packages/studio_core` adds a line here,
noting whether existing apps must pick it up.

## Unreleased (2026-12-02)
- `studio_core` legal fix (legal-screen, shaping-steps defect 2): the bundled Material Icons
  font (`MaterialIcons-Regular.otf`, shipped because of `uses-material-design: true`) is now
  credited on the "Open-source licences" page. New exported `registerStudioLicenses()` adds a
  `LicenseRegistry` entry "Material Icons" with a "by Google, CC BY 4.0" credit line and the
  exact text of the SDK's `material_fonts/MaterialIcons_LICENSE.txt` (bundled as a Dart string in
  `lib/src/licenses/material_icons_license_text.dart`; a test checks it byte-for-byte against
  `$FLUTTER_ROOT`). Idempotent. `StudioBootstrap.run()` calls it first (local only, before
  consent; consent → ads order unchanged), so **existing apps pick it up on their next build
  with no code change**. Both starters' `main()` also call it before `runApp`; apps may add the
  same line (optional). Not covered here: the app's own Credits text and ASSETS.md rows (app
  owners; see `apps/shaping-steps/handoffs/05-platform-core-to-flutter-builder.md`). Note:
  the entry is added at runtime, so it shows in `showLicensePage` but not in the build-time
  `NOTICES.Z` file. Tests: `packages/studio_core/test/licenses_test.dart`.
- `studio_core` fix: `BannerSlot` now listens to the new `AdsService.readiness`
  (`ValueListenable<bool>`) and requests a banner when ads become ready after the first frame.
  Before, a slot built before `StudioBootstrap` finished never showed a banner (returning users
  on the home screen). Consent still gates ads: readiness flips only in `initialize()`, which
  bootstrap calls only after UMP allows ads. `enabled: false` still forces the slot off.
  Backward compatible: `BannerSlot(ads:, enabled:)` is unchanged; `FakeAdsService` and
  `GoogleAdsService` implement `readiness` (custom `AdsService` implementations must add it;
  none exist in apps). New tests in `packages/studio_core/test/banner_slot_test.dart`.
- `studio_core` compliance fix: withdrawing consent in the privacy options form now stops ads
  for the rest of the session. The `StudioSettingsTiles` "Privacy options" tile calls the new
  `StudioBootstrap.showPrivacyOptions()`, which shows the UMP form and then calls
  `applyConsent()`: if `canRequestAds()` is false (or the check throws), it calls the new
  `AdsService.disable()`. Readiness goes false, `BannerSlot` disposes its banner, the preloaded
  interstitial is discarded, and interstitials/rewarded ads are refused (loads still in flight
  are disposed on arrival). Re-granting consent re-enables ads without resetting pacer caps.
  New tests in `packages/studio_core/test/consent_withdrawal_test.dart`.
- `studio_core` fix: a banner that fails to load is no longer disposed twice. `createBanner`
  takes an optional `onFailed`; when it is given, the caller (`BannerSlot`) owns and disposes
  the failed banner exactly once and does not retry on rebuilds. Without it the service
  disposes as before. `BannerSlot` disposal is idempotent.
- API additions (`AdsService.disable()`, `createBanner(onFailed:)`) are implemented by
  `GoogleAdsService` and `FakeAdsService`. Custom `AdsService` implementations would need them;
  none exist in apps. No app call-site changes are needed for these two fixes.
- `flutter_app` starter: call sites no longer pass `ads.isReady` in `enabled`
  (home: `enabled: !services.session.isFirstSession`; detail: default). Tests cover
  bootstrap-after-runApp, consent denied and first session. `flame_game` has no banner; unchanged.
- `studio_core`: `BannerSlot` gains optional `session:` + `hideInFirstSession: true`. It reads
  the first-session rule lazily, including when ads readiness flips, so a home screen built
  before `StudioBootstrap` (when `PrefsSessionTracker` still reports "first session") shows the
  banner to returning users once bootstrap finishes. Bootstrap starts the tracker before ads
  become ready. A slot with no session counts as "first session" (hidden). `enabled:` still
  forces the slot off. New `mockPreviousSessions(n)` in `studio_core/testing.dart` lets tests
  use the real tracker without a `shared_preferences` dependency.
- `flutter_app` starter home now uses
  `BannerSlot(ads: services.ads, session: services.session, hideInFirstSession: true)`.
  The new `test/banner_bootstrap_test.dart` covers the real order (runApp, then bootstrap)
  with the real `PrefsSessionTracker`: returning user, first session, consent denied.
- **Pickup for apps with a first-session home banner:** replace
  `enabled: services.ads.isReady && !services.session.isFirstSession` (or the
  `ValueListenableBuilder` workaround in shaping-steps) with
  `session: services.session, hideInFirstSession: true`. The workaround stays correct, so
  migrating is optional. yarn-runway `projects_screen.dart` still has the bug.
- **Existing apps:** pick up the core fix automatically on next build. To get banners on
  screens built before bootstrap finishes (home), drop `services.ads.isReady &&` from
  `enabled:`. Old call sites compile and stay safe (no ad shown early) but remain hidden on
  those screens until the parent rebuilds.

## 0.1.0 (2026-12-01)
- Initial `studio_core` package: UMP consent → ads bootstrap order, `InterstitialPacer`
  (90 s cap, first-session guard), test ad IDs by default, settings compliance tiles, analytics facade.
- `flutter_app` starter: content list → detail flow, natural-break interstitial, banner slot,
  settings screen.
- `flame_game` starter: JSON-driven levels, tap-target sample loop, interstitials only between levels.
