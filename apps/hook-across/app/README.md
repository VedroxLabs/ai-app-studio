# Hook Across (app)

Offline US ↔ UK crochet pattern converter. Detects the pattern's dialect and
shows its evidence, refuses to guess when only shared terms appear, and shows
every swap in a tinted diff. Spec: `../spec.md`.

- Engine (pure Dart): `lib/features/engine/` (term table, detector, converter)
- Term data and glossary: `assets/terms.json`; example: `assets/example_pattern.txt`
- Share intake/export: `lib/features/share/share_channel.dart` +
  `android/app/src/main/kotlin/.../MainActivity.kt` (no permissions)
- Shared studio code: `packages/studio_core` (by path, never forked)

Checks: `dart format --set-exit-if-changed lib test`, `flutter analyze`,
`flutter test`, `flutter build apk --debug`.
