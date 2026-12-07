# Flyaway Ticket (`flyaway_ticket`)

Side-scrolling pixel chase (Flutter + Flame). Spec: `../spec.md`. Assets: `../ASSETS.md`.

- `lib/game/engine/`: pure-Dart rules. `wind.dart` (seeded gusts, tells, ticket path; never
  reads Tove), `chase_sim.dart` (fixed 60 Hz step), `rules.dart` (lunge, ring, stars),
  `chase_bot.dart` (scripted player for tests), `daily.dart` (Daily Wind seed).
- `lib/game/render/`: sprite sheets and a batched painter (no per-frame allocation).
- `assets/levels/chase_01.json … chase_30.json`: written by `tool/gen_chases.dart`
  (`dart run tool/gen_chases.dart --check` prints stats without writing).
- Audio: WAVs from `../audio/sounds.json` via `scripts/chiptune.py`, played with flame_audio.

```
flutter analyze && flutter test
```
