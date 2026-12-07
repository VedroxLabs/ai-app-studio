# Cable Harp (`cable-harp`)

One-touch pixel swing game (Flutter + Flame). Hold to grab a hanger cable,
let go to fly; every catch plucks a note, so a run composes a melody.

- Rules (pure Dart): `lib/game/engine/` (`swing_sim.dart`, `span_rules.dart`,
  `long_span.dart`, `scoring.dart`, `melody.dart`).
- Content: `assets/levels/span_01..30.json`, `long_span.json`; regenerate with
  `dart run tool/make_spans.dart` (fixed seeds, output checked by `SpanRules`).
- Audio: pre-rendered WAVs from `../audio/sounds.json` (`scripts/chiptune.py`),
  played through `lib/game/audio/game_audio.dart` (one interface).
- Spec: `../spec.md`. Assets and licences: `../ASSETS.md`.

```
flutter analyze && flutter test
```
