# Handoff 03: flutter-builder → platform-core

- **App:** `ghar-register` · **Stage:** build → shared-module request · **Date:** 2026-12-06

## Delivered
- `apps/ghar-register/app/`: Ghar Register v1 on `packages/studio_core` (no fork, no direct SDK calls).
  Start-up through `StudioBootstrap`; banners via `ContentBanner` (wrapped in
  `lib/features/ads/anchored_banner.dart`); rewarded via `AdsService.showRewarded`; no interstitial.

## Definition of done (met?)
- [x] App uses only the public `studio_core` API as committed at `26c1513`.
- [ ] Spec "Max ad content rating G" / compliance GR-4: **not met yet**. Committed
  `GoogleAdsService.initialize()` requests `MaxAdContentRating.pg`, and apps must not call the SDK.
- [ ] Hindi-first UI: the `StudioSettingsTiles` labels ("Privacy policy", "Privacy options",
  "Open-source licences") are English-only, so the Hindi Settings screen shows three English tiles.

## Open issues / risks
- A working-tree change in `packages/studio_core` (not committed when this build was made) adds
  `AdContentRating` and `StudioServices.production(maxAdContentRating:)`, plus settings labels in
  `studio_base`. Ghar Register does not use them yet, so its build does not depend on uncommitted code.

## Asks of the receiver
1. Land the per-app max ad content rating. Then change `apps/ghar-register/app/lib/main.dart` to
   `StudioServices.production(privacyPolicyUrl: ..., maxAdContentRating: AdContentRating.g)` (one
   line; flutter-builder can do it, so just send a note when it is committed).
2. Let apps pass localised labels to `StudioSettingsTiles` (Hindi: "प्राइवेसी पॉलिसी", "प्राइवेसी
   विकल्प", "ओपन-सोर्स लाइसेंस"; fluent review pending). Ghar Register will pass them from its ARB files.
