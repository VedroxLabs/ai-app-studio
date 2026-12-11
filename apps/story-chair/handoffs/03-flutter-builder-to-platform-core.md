# Handoff 03: flutter-builder → platform-core

- **App:** `story-chair` (Baithak Voice) · **Stage:** build → shared modules · **Date:** 2026-12-06

## Delivered
- Nothing in `packages/` was changed. This is a change request for `packages/studio_core`.

## Definition of done (met?)
- [x] App built on `studio_core` by path, start-up through `StudioBootstrap`, ads only via `AdsService` / `ContentBanner`.
- [ ] Spec/SC-10 "max ad content rating **G**": **not met by the app**, because `GoogleAdsService.initialize()` hard-codes `MaxAdContentRating.pg` and apps must not call the SDK.

## Open issues / risks
- SC-10 requires `RequestConfiguration(maxAdContentRating: G)` for this senior app. Until studio_core can do it, compliance will see PG at the full gate.
- `StudioSettingsTiles` labels ("Privacy policy", "Privacy options", "Open-source licences") are English only. Spec acceptance 14 wants every string in Hindi and English.

## Asks of the receiver
1. Add a per-app max ad content rating to studio_core (for example `GoogleAdsService({MaxAdContentRating maxAdContentRating = MaxAdContentRating.pg})` and a matching `StudioServices.production(..., maxAdContentRating:)`), keeping PG as the default so other apps do not change. Baithak Voice will then pass G in `lib/main.dart`.
2. Let `StudioSettingsTiles` / `StudioBaseSettingsTiles` take optional label overrides (privacy policy, privacy options + subtitle, licences), so the app can pass Hindi text from `lib/app/strings.dart`.
3. Hand back with the new API; flutter-builder will wire both in one small change.
