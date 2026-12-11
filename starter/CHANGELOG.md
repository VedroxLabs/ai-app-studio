# Starter changelog

Owner: platform-core. Every change to `starter/**` or `packages/studio_core` adds a line here,
noting whether existing apps must pick it up.

## Unreleased (2026-12-06, story-chair handoff 03)
- `studio_core` ads: per-app max ad content rating. New enum `AdContentRating { g, pg, t, ma }`
  (exported from `studio_core.dart`, so apps never import the SDK).
  `GoogleAdsService(maxAdContentRating:)` and
  `StudioServices.production(privacyPolicyUrl:, maxAdContentRating:)` default to
  `AdContentRating.pg`, the value used until now.
- `studio_base` settings: new `StudioSettingsLabels` (`english` default, `hindi`,
  `forLanguageCode('hi')`, or custom). `StudioBaseSettingsTiles` and `StudioSettingsTiles`
  take an optional `labels:` that defaults to the old English text.
- `validate_repo.py` now refuses tracked private-key files: `*.pem`, `*.p12`, `*.hfkey`, plus
  `*.jks` and `*.keystore`, matched case-insensitively (Host Folio spec).
- **Pickup:** none required. Opt in with
  `StudioServices.production(..., maxAdContentRating: AdContentRating.g)` and
  `StudioSettingsTiles(..., labels: StudioSettingsLabels.hindi)`. Tested: studio_base,
  studio_core, 3 starters and 9 committed apps. boiler-shift and ghar-register are in
  progress elsewhere and were not run.

## Unreleased (2026-12-06)
- Retro audio decision (`docs/retro-audio.md`): play our own pre-rendered chiptune WAVs with
  `flame_audio` (MIT). There is no runtime synth module. New stdlib renderer `scripts/chiptune.py`
  (square, pulse, triangle and noise channels, SFX sweeps, pitch sets), tested in
  `scripts/tests/test_chiptune.py`. No starter or core code changed, so existing apps
  (meterless, float-rule) need no pickup.

## Unreleased (2026-12-05)
- New package `packages/studio_base` (host-folio compliance-prebuild HF-1): the ads-free half
  of the core. It holds `AnalyticsService`, `SessionTracker`, `registerStudioLicenses()` and
  the licence text, plus new `StudioBaseServices`, `StudioBaseBootstrap`,
  `StudioBaseSettingsTiles` and `testing.dart` (`FakeSessionTracker`,
  `RecordingAnalyticsService`, `mockPreviousSessions`, `fakeStudioBaseServices`). It has no
  `google_mobile_ads` or UMP dependency, and a test guards its `pubspec.lock`.
  - `studio_core` now depends on `studio_base` and re-exports all of it from `studio_core.dart`
    and `testing.dart`. `StudioServices` extends `StudioBaseServices` with the same
    constructor. `StudioSettingsTiles` wraps `StudioBaseSettingsTiles` with the same API and
    behaviour.
  - Backward compatible: no app source changes. Existing apps only need `flutter pub get`
    (their `pubspec.lock` gains `studio_base`). Imports of `package:studio_core/src/...` for
    analytics, session or licences would break, but no app has any.
  - New starter `starter/flutter_app_noads` and `new_app.py --no-ads` (kind app only). It uses
    `studio_base` only, has no AdMob App ID and no lint workaround, and its main manifest gets
    `tools:node="remove"` for INTERNET, ACCESS_NETWORK_STATE and AD_ID.
    `release_check.py --units none` checks ads-free apps. starter-ci tests `studio_base` and
    the new starter.

  **Pickup:**
  - Existing and in-progress ad-supported apps: run `flutter pub get` and commit the updated
    `pubspec.lock`. Nothing else.
  - host-folio (and any other paid / ads-free app): scaffold with `--no-ads`.
- `validate_repo.py` accepts the gate file `compliance-prebuild`. `gate_status.py` never
  counts it as the `compliance` ship gate (tested).

## Unreleased (2026-12-03)
- `studio_core` ads: new public `ContentBanner` widget (`package:studio_core/studio_core.dart`),
  moved from yarn-runway's `features/ads/content_banner.dart` for hook-across and round-repeat.
  - It is an in-content banner: 32 dp gap, divider, a reserved 320x50 area (0 dp while ads are
    off), divider, 32 dp gap.
  - System insets are removed around a forced `BannerSlot(inline: true)`, and it stays alive in
    lazy lists.
  - API: `ContentBanner({Key? key, required AdsService ads, SessionTracker? session,
    bool hideInFirstSession = false})`, plus the statics `ContentBanner.gap` (32),
    `ContentBanner.actionBarTopPadding` (32), `ContentBanner.size` (320x50) and
    `ContentBanner.areaKey` (`Key('banner-area')`).
  - The app version took `StudioServices`. The core version takes `ads` + `session`, like
    `BannerSlot`.
  - Tests: `content_banner_test.dart` (6). Backward compatible, additive only.

  **Pickup:**
  - yarn-runway: switched, with no behaviour change. It drops its local file, the call sites
    pass `ads:` (and `session:` on Projects), and `bannerGap`/`bannerSize`/`actionBarTopPadding`
    become the `ContentBanner.*` statics. All 108 tests pass unchanged.
  - shaping-steps: not switched. Its Plan result banner has 24 dp gaps, one divider and no
    reserved height, so switching would change its layout.
  - Starters: README pointer only. They keep the bottom-bar `BannerSlot`.

## Unreleased (2026-12-02)
- `studio_core` ads (float-rule compliance attempt 3 BLOCK, Defect 1 fix (a)): one full-screen ad
  at a time, plus rewarded cancel. Both `GoogleAdsService` and `FakeAdsService` use the new
  internal `FullScreenCoordinator`, so app tests run the production rules.
  - While a rewarded request is loading or showing, `maybeShowInterstitial` returns false and
    shows nothing.
  - While an interstitial is on screen (show until dismissed or failed to show), `showRewarded`
    returns `unavailable` without loading. A second concurrent rewarded request is also
    `unavailable`.
  - New `AdsService.isFullScreenBusy` and `AdsService.cancelRewarded()`. Cancelling before the
    ad loads completes the request with the new `RewardedResult.cancelled`, and a load that
    completes later is disposed, never shown. After the ad has loaded (it is on screen), cancel
    is a no-op that returns false.
  - `FakeAdsService` gains:
    - `holdRewardedLoad` and `completeRewardedLoad()`. Never completing models a load that
      never completes, which then ends by timeout or cancel.
    - `holdInterstitial` and `dismissInterstitial()`.
    - `rewardedLoadTimeout`, `rewardedShown`, `lateRewardedDiscarded`, `isRewardedLoadPending`,
      `isRewardedInFlight` and `isInterstitialShowing`.

    Defaults keep the old instant behaviour.

  **Compatibility:** `showRewarded`'s signature is unchanged, so existing overrides compile.
  Only `implements AdsService` classes must add the two new members, and none exist outside
  studio_core. `switch` statements over `RewardedResult` must handle `cancelled`; none exist
  today.
  **Pickup:** float-rule must call `cancelRewarded()` when leaving the Play screen or level
  (game-builder, handoff 09). shaping-steps and yarn-runway have no rewarded ads. Their
  interstitial behaviour is unchanged when no rewarded request is in flight.
- `studio_core` ads (float-rule QA: fragile rewarded-hint heuristic): `AdsService.showRewarded`
  now returns `Future<RewardedResult>` (`rewarded`, `notRewarded`, `unavailable`; plus
  `wasShown`), driven by the SDK load and full-screen callbacks via the new internal
  `RewardedAttempt` state machine. The future completes after the ad is closed, or as soon as
  no ad can show (not ready, no fill, load error, show failure, or the new load timeout,
  `GoogleAdsService(rewardedLoadTimeout:)`, default 10 s). An ad that loads after the timeout or
  after consent withdrawal is disposed, never shown. `onReward` fires at most once.
  `FakeAdsService` gains `rewardedResult` (default `rewarded`, so old tests behave the same) and
  `rewardedRequests`. **Compatibility:** callers that `await` and ignore the result are
  unaffected. Classes that override `showRewarded` with `Future<void>` must change the return
  type; the only ones were float-rule test fakes, updated here. Note: the future now completes
  after the ad closes, not when the load call returns.
  **Pickup:** float-rule `rewarded_hint.dart` now wraps the result (lifecycle listener and 10 s
  timer removed). shaping-steps and yarn-runway do not use rewarded ads: no change.
- `studio_core` ads fix (yarn-runway QA attempt 4, defect 1): the banner ad view is now always
  the full banner size whatever system inset reaches the slot (gesture bar; edge-to-edge is
  enforced at targetSdk 36 on Android 15+). New optional `BannerSlot(inline:)`:
  - `null` (default) auto-detects: inline inside a vertical `Scrollable`, bottom bar otherwise.
    A horizontal `PageView` does not count.
  - Bottom bar: unchanged, `SafeArea(top: false)` outside the exact-size ad box, so the slot
    is ad height + inset tall.
  - Inline: no SafeArea, and `MediaQuery.removePadding` below the slot, so a parent box of
    exactly 50 dp holds the whole ad (before, a fixed 50 dp parent squeezed the ad to about
    26 dp).

  Layout is in the new `@visibleForTesting BannerSlotFrame`; tests use a 24 dp inset for
  bottom bar, inline, forced modes and PageView. Backward compatible.
  **Pickup:** shaping-steps needs no change (its inline Plan result banner sits in a Scaffold
  with a `bottomNavigationBar`, so the body sees no bottom inset, and it has no fixed parent
  box). yarn-runway's `ContentBanner` got a minimal call-site change, because QA's test
  measures the inset at the `BannerSlot` element, which is above anything `studio_core` can
  wrap: `MediaQuery.removePadding` around `BannerSlot` plus `inline: true`.
- `studio_core` ads fix (QA attempt 3, shaping-steps): `BannerSlot` now keeps itself alive in
  lazy lists (`AutomaticKeepAliveClientMixin`). Before, a slot inside `ListView.builder` was
  disposed when scrolled off and requested a new banner when scrolled back, so user scrolling
  refreshed ads faster than AdMob's 30 s minimum (5 flings: 3 → 8 requests). New optional
  `keepAlive` parameter (default `true`; `false` restores the old behaviour). Backward
  compatible, no effect outside lazy lists, and **no app change needed**: apps get it on their
  next build. yarn-runway's own keep-alive `ContentBanner` wrapper still works and is now
  redundant, so it can be removed later. Tests: lazy-list cases in
  `packages/studio_core/test/banner_slot_test.dart`.
- Android release builds (all apps): `flutter build apk/appbundle --release` failed
  deterministically in `:webview_flutter_android:lintVitalAnalyzeRelease` (a lint crash on
  `AndroidWebkitLibrary.g.kt`; the plugin comes in via `google_mobile_ads`; 4.14.1 is the latest
  version, so there is nothing to pin). `scripts/new_app.py` now adds
  `lint { checkReleaseBuilds = false }` to `android/app/build.gradle(.kts)` (marker comment
  `studio: release lintVital workaround`). The same edit was applied to the `android/` folders
  of shaping-steps and yarn-runway, so apps need no change. Trade-off: release builds skip
  lintVital's fatal checks for our thin Android module too; Dart is still covered by
  `flutter analyze`. Remove the workaround once lint or the plugin is fixed. A script test
  checks that every app has it.
- CI: build retries now go through `scripts/retry_on_network.sh`, which retries only on
  network or download failures (Maven 429/5xx, resets, timeouts, DNS) and fails at once on
  anything else. Used in `app-ci` (debug and release-manifest builds) and in the `starter-ci`
  scaffold build.
- CI/scripts (compliance, shaping-steps defects 3 and 4): new `scripts/release_check.py <slug>
  [--units banner,interstitial]`, the release guard. It fails if `PRIVACY_POLICY_URL` is unset,
  not https, or a placeholder (example.com, `{{...}}`); if `ADMOB_APP_ID` or a required unit ID
  is unset, malformed or Google's test publisher; if the release build type is debug-signed or
  has no signingConfig; or if a keystore is inside the app tree. It never prints values. Tests:
  `scripts/tests/test_release_check.py`. `app-ci.yml` has a new dispatch-only `release_inspect`
  input that runs two independent jobs: `release-guard` (secrets `ADMOB_*` plus the
  `privacy_policy_url` input; expected to FAIL until RP-1/RP-3/RP-4) and `release-manifest`
  (`flutter build apk --release` with test IDs, no secrets, with the Gradle cache and retry
  loop, then `apkanalyzer manifest print/permissions` into the artifact
  `<slug>-release-manifest`, with permissions and services printed to the log and job summary).
  No app change needed to run these. To pass the guard later, apps need an upload-key
  `signingConfig` read from CI secrets (RP-4).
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
