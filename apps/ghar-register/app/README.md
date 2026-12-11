# Ghar Register (`ghar-register`)

Hindi/English household register for doorstep services. Spec: `../spec.md`. Assets and
dependencies: `../ASSETS.md`.

- Strings: `lib/l10n/app_hi.arb`, `lib/l10n/app_en.arb` (generated `app_localizations*.dart` by
  `flutter gen-l10n`, which `flutter pub get` also runs).
- Register: `lib/features/register/` (bill maths in `bill.dart`, SQLite in `sqlite_store.dart`).
- Checks: `flutter analyze`, `flutter test`, `dart format --set-exit-if-changed lib test`.
