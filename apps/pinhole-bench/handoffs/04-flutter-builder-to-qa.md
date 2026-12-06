# Handoff 04: flutter-builder → qa

- **App:** `pinhole-bench` (store name **Needle Hour**) · **Stage:** build → qa · **Date:** 2026-12-05

## Delivered
- apps/pinhole-bench/app/: scaffolded with `python3 scripts/new_app.py pinhole-bench --name "Needle Hour" --kind app`; `art/*` copied in (launcher mipmaps, `assets/icon/`, `assets/images/`, `lib/theme/nh_palette.dart`).
- `lib/features/engine/`: pure-Dart maths. `optics.dart` covers diameter, f-number, angle of view, falloff, cut-off and nearest drill. `exposure.dart` covers meter transfer, the ⅓-stop lists, time parsing and the 6 Sunny-16 rows. `reciprocity.dart` covers none, power and log-log table, with extrapolation and validation. `time_format.dart` and `content.dart` complete the engine.
- `assets/formats.json` (5 formats) and `assets/drill_sizes.json` (19 sizes, 0.10–1.00 mm).
- Screens:
  - `cameras/` (home)
  - `designer/` [B2]
  - `exposure/` (built only with a `Camera`)
  - `countdown/` (screen and wall-clock controller)
  - `films/` (list, editor, log-log curve preview)
  - `solargraphy/` (list, card editor, reminders)
  - `settings/` (studio tiles, About the formulas, Credits)
- `lib/features/ads/ad_breaks.dart`: the only interstitial placement, on leaving Countdown.
- `lib/features/storage/`: one JSON file in app-private storage (path_provider).
- `lib/features/platform/`:
  - `device.dart`: clock, haptics, screen-on and reminder seams.
  - `notifications.dart`: flutter_local_notifications, inexact.
- `android/.../MainActivity.kt`: `needle_hour/screen` channel (`keepOn` uses FLAG_KEEP_SCREEN_ON; `vibrate` uses the Vibrator service).
- Manifest:
  - portrait lock
  - `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` (approved 2026-12-05, studio/decisions/log.md, matrix row 13)
  - the plugin's two receivers
  - Gradle core-library desugaring
- Tests: 104 in `test/`, with one file per AC group (ac01…ac13, ad_policy, banner_bootstrap, engine/*, platform_channels).

## Definition of done (met?)
- [x] `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze` (0 issues), `flutter test` (104 pass)
- [ ] `flutter build apk --debug`: not run. There is no local Android SDK, and nothing was pushed or committed (orchestrator instruction). It needs an `app-ci` run.
- [x] Only `studio_core` imports (`studio_core.dart`, `testing.dart`). studio_core and studio_base were not modified.

## Open issues / risks
- Deviations from spec, with reasons:
  - Cameras uses a pinned "Design a camera" bar instead of a FAB. A floating FAB would pass over the in-list banner and break the 32 dp rule (same pattern as hook-across).
  - Engine lives in `lib/features/engine/` (builder rule: app code under `lib/features/`), not `lib/engine/`.
  - AC 2 diameters are 2-decimal displays. The exact values are 0.3151 and 0.2587 mm and are tested at ±0.5 %; the displays "0.32" and "0.26" are tested exactly.
  - First run: the Designer opens over Cameras whenever no camera is saved, not only on the very first launch.
  - Times of 1 h or more show as unbounded m:ss (e.g. 75:12).
- Unverified until CI:
  - The merged manifest: AD_ID, INTERNET and ACCESS_NETWORK_STATE come from the ads SDK; POST_NOTIFICATIONS and VIBRATE come from the plugin as well.
  - Desugaring and the Kotlin channel compile.
  - flutter_local_notifications is held at ^22 because 23.x needs compileSdk 37 and Flutter's default is 36.
- Legal: the transitive `dbus` (MPL-2.0) comes in via flutter_local_notifications_linux. It is Linux-only and not in the Android build, but legal-screen should confirm.
- Petzval stays 1.56 as specified. No better-sourced value was proposed.

## Asks of the receiver
1. Run `checklists/qa-release.md`, including the `app-ci` debug build and the merged-manifest permission check.
2. On a device: a reminder toggle on Android 13+ shows the permission prompt once. A scheduled reminder arrives around 09:00 (inexact) and survives a reboot. The countdown vibrates at T−10 s and at 0, and the screen stays on only while a frame runs.
