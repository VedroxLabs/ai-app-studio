# Handoff 05: flutter-builder → qa

- **App:** `mix-ledger` · **Stage:** build → qa · **Date:** 2026-12-05

## Delivered
- apps/mix-ledger/app/: Flutter app scaffolded with `scripts/new_app.py` (package `com.vedroxlabs.mix_ledger`). Art copied from `art/` (launcher mipmaps, icon SVGs, `lib/theme/ml_palette.dart`, dart-formatted only).
- Rule engine (pure Dart): `lib/features/engine/` (numbers, formats, rules, status, clip, calculator, batch model).
- Screens: Batches (home), Batch editor, Batch detail, Log a run (sheet), Clip test, Mix calculator, Settings.
- Tests: 91, one or more per AC (engine: `test/engine/`; UI: `test/*_test.dart`).
- apps/mix-ledger/ASSETS.md: `assets/formats.json` row; `path_provider`, `shared_preferences` dependencies.

## Definition of done (met?)
- [x] `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze` (0 issues), `flutter test` (91 passed) run locally.
- [ ] `flutter build apk --debug`: no local Android SDK; needs the `app-ci` run.
- [x] Ads only through studio_core (`ContentBanner`, `InterstitialPacer` via `AdsService`, `SessionTracker`); Google test IDs only; studio_core unchanged.

## Open issues / risks
- **AC9 reminders are built but switched off** (`AppConfig.dumpRemindersEnabled = false`): there's no compliance pre-approval for `POST_NOTIFICATIONS` / `RECEIVE_BOOT_COMPLETED`. See handoff 04. The manifest has no added permissions.
- Deviation: "Mix a batch" is a pinned full-width bottom button, not a floating FAB. A FAB would float over the end-of-list banner and break the 32 dp sweep (same pattern as hook-across).
- Deviation: the engine is in `lib/features/engine/`, not `lib/engine/` (builder rule: app code under `lib/features/`).
- Builder-chosen ranges the spec leaves open (inline errors): volume 1–20000 ml, capacity 0.1–1000 rolls, shelf life 1–3650 d, clip time 0.1–600 s, ≤ 500 clip tests per batch, ≤ 99 pieces per format per run, ≤ 10 custom formats (name ≤ 20), temperature note ≤ 200, calculator n ≤ 1000 and V ≤ 20000 ml.
- Interpretations: base time and reuse rule apply to Developer only. One-shot hides capacity and rule, uses the base time, and is Dump after its first run. The capacity warning shows live in the sheet once the new total is above capacity (exactly reaching it gives no warning; the batch becomes Dump). The clip multiplier choices are 2×, 2.5× and 3×.
- The banner sweep checks list and bottom-bar tappables (buttons, InkWells, IconButtons). The app-bar overflow button is out of scope, as in hook-across.
- Light theme only (no dark mode).

## Asks of the receiver
1. Run `checklists/qa-release.md`; link the `app-ci` debug APK build and the emulator smoke run.
2. Check the merged manifest permissions from CI (only SDK-merged entries expected).
