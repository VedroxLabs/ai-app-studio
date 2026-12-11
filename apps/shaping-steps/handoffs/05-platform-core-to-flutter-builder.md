# Handoff 05: platform-core → flutter-builder

- **App:** `shaping-steps` (also applies to `yarn-runway`, `float-rule` and every future app) · **Stage:** legal gate defect 2 (shared-module fix) → build · **Date:** 2026-12-02

## Delivered
- `packages/studio_core/lib/src/licenses/studio_licenses.dart`: exported `registerStudioLicenses()`. It adds a `LicenseRegistry` entry under the package name "Material Icons" with the credit line "Material Icons font (MaterialIcons-Regular.otf) by Google, bundled from the Flutter SDK. Licensed under ... CC BY 4.0" followed by the full licence text. It is idempotent.
- `packages/studio_core/lib/src/licenses/material_icons_license_text.dart`: the exact text of the SDK's `bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt` (CC BY 4.0).
- `packages/studio_core/lib/src/bootstrap.dart`: `StudioBootstrap.run()` calls `registerStudioLicenses()` first. This is local only and the consent → ads order is unchanged.
- `packages/studio_core/test/licenses_test.dart`: checks that the entry appears in `LicenseRegistry` after `StudioBootstrap.run()`, that registering is idempotent, and that the text matches the SDK file byte for byte.
- `starter/flutter_app/lib/main.dart` and `starter/flame_game/lib/main.dart`: call `registerStudioLicenses()` before `runApp`.

## Definition of done (met?)
- [x] The Material Icons licence appears on the "Open-source licences" page (`StudioSettingsTiles` → `showLicensePage`) for every app that runs `StudioBootstrap`, with no app edits.
- [x] `flutter analyze` and `flutter test` pass, with no edits, in `apps/shaping-steps/app` (69 tests) and `apps/yarn-runway/app` (92 tests).

## Open issues / risks
- The entry is registered at runtime. It shows on the licence page but not in the build-time `NOTICES.Z` asset. Legal should verify on the licence page, not by grepping `NOTICES.Z`.
- Counsel note from legal.md: upstream material-design-icons is generally Apache-2.0. We credit under the CC BY 4.0 text the SDK ships, as legal-screen asked. Apache-2.0 needs no extra in-app text beyond what Flutter's NOTICES already covers.

## Asks of the receiver
1. Optional: in `lib/main.dart`, add `registerStudioLicenses();` right after `WidgetsFlutterBinding.ensureInitialized();` to match the starter. Bootstrap already covers it, so the app is compliant without this line.
2. Required by legal.md defect 2 (app-owned, not platform-core): add a credit line to `Strings.creditsBody`, for example "Icons: Material Icons by Google, licensed under CC BY 4.0".
3. asset-art: add ASSETS.md rows for the Material Icons font (SDK, CC-BY-4.0, credit yes) and for `store/feature-graphic.png` and `store/screenshots/*`, as legal.md asks.
4. Optional test: pump the settings screen, open the licence page, and expect "Material Icons" in it. Or assert on `LicenseRegistry.licenses` after `StudioBootstrap(fakeStudioServices()).run()`.
