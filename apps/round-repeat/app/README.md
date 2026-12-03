# Round Repeat (`round_repeat`)

Stack colourwork motif bands with different repeat widths, find a stitch
count every band divides into (or a one-stitch fix), and check the unrolled
round at true gauge in the Seam view. Spec: `../spec.md`.

- `lib/engine/`: pure-Dart solver, gauge maths, band and design models, seam layout
- `lib/data/motifs.dart`: the original starter motif library (generated in code)
- `lib/features/`: screens (designs, band stack, editor, fit, seam, library, settings)
- `lib/strings.dart`: every user-facing string

Shared consent, ads, analytics and settings tiles come from
`packages/studio_core` (by path). Ads use Google's test IDs only.

```
flutter pub get
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```
