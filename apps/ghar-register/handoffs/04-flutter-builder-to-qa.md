# Handoff 04: flutter-builder → qa

- **App:** `ghar-register` · **Stage:** build → qa · **Date:** 2026-12-06

## Delivered
- `apps/ghar-register/app/`: v1, spec screens 1–9 (commit `997e5fc`).
- `apps/ghar-register/ASSETS.md`: art copied into `app/`, presets/ARB rows, dependency licences.
- `apps/ghar-register/handoffs/03-flutter-builder-to-platform-core.md`: G ad rating and Hindi settings tiles.

## Definition of done (met?)
- [x] `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze` (clean),
  `flutter test` (61 tests) pass locally.
- [x] `flutter build apk --debug`: no local Android SDK, so this comes from CI. app-ci run
  https://github.com/VedroxLabs/ai-app-studio/actions/runs/47615820460 (head `74e67ef`, contains
  `997e5fc`): `build (ghar-register)` passed (analyze, test, debug APK, artifact `ghar-register-debug-apk`).
- [x] AC1–5, 7, 9, 11, 12 covered by tests (`test/bill_test.dart`, `register_test.dart`,
  `app_flow_test.dart`, `ads_test.dart` incl. the ≥ 24 dp banner sweep, `compliance_test.dart`,
  `layout_test.dart` at 1.3× on 360 × 640 in Hindi and English).
- [x] AC6: card PNG 1080 × 1350 and the rasterised year PDF render in tests; share deletes the cache file.
- [x] AC8: source manifest adds only POST_NOTIFICATIONS + RECEIVE_BOOT_COMPLETED; VIBRATE (from
  flutter_local_notifications) is removed with `tools:node="remove"`; inexact schedule only.
- [ ] Max ad content rating G (GR-4): still PG in committed studio_core. Request 03 is open.
- [ ] AC10 (AAB ≤ 15 MB, 60 fps, cold start ≤ 2 s) not measured: no device or SDK here.

## Open issues / risks
- Choices the spec did not settle: a vendor's register starts on the 1st of the month it is added in (no
  start-date field, per GR-3). For presence vendors, both "Didn't come" and "Leave" count against
  the free-leave allowance. In the first session, or when consent blocks ads, the year PDF is made
  without an ad. A failed ad load offers "Try again" and "Make PDF now".
- `StudioSettingsTiles` labels are English on the Hindi screen (request 03).
- Hindi strings, the reminder explanation and the privacy copy need a fluent review before listing.
- The merged release manifest must be checked with `app-ci` `release_inspect=true`.

## Asks of the receiver
1. Run `checklists/qa-release.md` on the CI debug APK. Then write `apps/ghar-register/gates/qa.md`.
2. Check the merged release manifest permissions against GR-1.
