# Handoff 04: flutter-builder → qa

- **App:** `story-chair` (Baithak Voice) · **Stage:** build → qa · **Date:** 2026-12-06

## Delivered
- `apps/story-chair/app/`: Flutter app made with `scripts/new_app.py story-chair --name "Baithak Voice" --kind app` (ads build). Screens 1-9 of `spec.md`: Language, Setup, Today, Mic explanation, Recording, Saved, Mic declined, My Stories, Settings (+ own-questions editor).
- `app/assets/questions/en.json`, `hi.json`: 365 + 365 original questions in 9 decks, paired by id.
- `app/assets/{icon,glyphs,fonts}`, launcher mipmaps, `lib/theme/bv_palette.dart`: copied from `art/` as ASSETS.md says; fonts and glyphs registered in `pubspec.yaml`; OFL texts registered with `LicenseRegistry` (`lib/main.dart`).
- `app/android/app/src/main/kotlin/.../ReminderScheduler.kt` + `MainActivity.kt`: daily inexact reminder (AlarmManager `setInexactRepeating`), boot/app-update receiver, generic text only.
- `app/android/app/src/main/res/xml/data_extraction_rules.xml`, `backup_rules.xml`: recordings, cards and cache excluded from cloud backup; device transfer allowed (SC-7).
- `app/test/` (81 tests): queue rules, content quota and word scan, store/delete/zip, strings and banned words, WCAG contrast from tokens, picture-card PNG, Android manifest/backup/plugin-permission checks, and widget flows (first run, three-tap Speak → Stop → Send, mic explanation/declined, lifecycle/focus-loss/15-min cap auto-save, My Stories delete/Send all, ads placement, reminder permission flow, language switch, own questions, 200% font on 360 × 640 dp in both languages).
- `apps/story-chair/ASSETS.md`: question decks, notification icon, and every added package with licence.

## Definition of done (met?)
- [x] `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze` (no issues), `flutter test` (81 passing) — run locally on 2026-12-06.
- [ ] `flutter build apk --debug`: **not run**. No Android SDK on this machine and `dl.google.com` is blocked by the egress proxy. `app-ci` runs only on PRs and pushes to `main`, so the Kotlin code (`MainActivity.kt`, `ReminderScheduler.kt`) is **not compiled yet**.
- [x] Permissions in the app manifest: `RECORD_AUDIO`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` only. Plugin manifests vetted: only `record_android` merges `RECORD_AUDIO`; none merges WAKE_LOCK, VIBRATE, FOREGROUND_SERVICE, MODIFY_AUDIO_SETTINGS or storage. No `tools:node="remove"` used. Merged release manifest (with the AdMob/UMP set) still to be confirmed by `app-ci` `release_inspect`.
- [x] Ads: one `ContentBanner` on My Stories only, below the backup note, `hideInFirstSession`; no interstitial, app-open or rewarded calls anywhere. Test IDs only (starter default).
- [ ] Max ad content rating G: blocked on platform-core (handoff 03); studio_core sets PG.

## Open issues / risks
- Hindi decks and Hindi UI copy need the fluent review before listing (spec, content set).
- `StudioSettingsTiles` labels are English only (handoff 03).
- "Send all" shares the zip via the share sheet only; the optional SAF "save" path was not built (spec allows "shares or saves").
- "Record again" keeps the earlier clip on the shelf (no silent deletion); the user can delete it there.
- Similarity re-run under the new name and the store name search are still due (handoff 02).

## Asks of the receiver
1. Run `checklists/qa-release.md` against `apps/story-chair/app`, including a device run of the mic path (explanation → record → stop → send) and a screen capture for the Play mic-use question.
2. Get a debug APK built (dispatch `app-ci` with slug `story-chair`, or open a PR) and run `release_inspect` to record the merged permission list.
3. On a device, check: notification after a reboot, recording stops on an incoming call and on screen-off, Devanagari on screens, card and notification.
