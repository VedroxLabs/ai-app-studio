# Handoff 04: platform-core → flutter-builder

- **App:** `shaping-steps` (also applies to `yarn-runway`) · **Stage:** build (shared-module fix) → build · **Date:** 2026-12-02

## Delivered
- `packages/studio_core/lib/src/ads/ads_service.dart`: new `ValueListenable<bool> readiness` on `AdsService`. It flips to true only inside `initialize()`, which `StudioBootstrap` calls only after consent allows ads.
- `packages/studio_core/lib/src/ads/banner_slot.dart`: `BannerSlot` listens to `readiness` and requests a banner when ads become ready after the first frame. `enabled: false` still forces it off.
- `packages/studio_core/lib/testing.dart`: `FakeAdsService` implements `readiness`.
- `packages/studio_core/test/banner_slot_test.dart`: tests for ready-after-build, consent denied, `enabled: false`, and the legacy call site.
- `starter/flutter_app`: call sites updated as described below.

## Definition of done (met?)
- [x] Existing `BannerSlot(ads: ..., enabled: ...)` call sites compile unchanged. `flutter analyze` and `flutter test` pass in `apps/shaping-steps/app` (66 tests) and `apps/yarn-runway/app` (87 tests) with no edits.
- [x] Consent still gates ads.

## Open issues / risks
- With no edits, the app is safe but the QA defect stays open on **home**. `enabled: services.ads.isReady && ...` is still a snapshot taken at build time, so the home banner stays hidden for returning users until home rebuilds. Screens pushed after bootstrap work either way.

## Asks of the receiver
1. Recommended call-site change. Stop passing `isReady` in `enabled`, because `BannerSlot` now handles readiness itself:
   - `lib/features/home/home_screen.dart`: `enabled: !services.session.isFirstSession,`
   - `lib/features/new_plan/new_plan_screen.dart` and `lib/features/result/plan_result_screen.dart`: drop the `enabled:` argument (the default is `true`).
   - yarn-runway: do the same in `projects_screen.dart` (keep the first-session rule), `buy_screen.dart`, `verdict_screen.dart` and `check_screen.dart`.
2. Optional regression test, following `starter/flutter_app/test/app_test.dart`: pump the app with `fakeStudioServices()`, then run `StudioBootstrap(services).run()`, then `pumpAndSettle`, then expect `bannersCreated == 1`. Expect `0` when `allowAds: false` and when `firstSession: true`.
3. Tests that only check `find.byType(BannerSlot)` or `bannersCreated` after a pre-ready `initialize()` keep working.
