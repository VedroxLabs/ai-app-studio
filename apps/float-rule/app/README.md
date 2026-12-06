# Float Rule

Deduction puzzle: fill each row of stitches so it has the clue's number of
contrast stitches and no colour runs longer than the float limit. Solved
charts reveal an original knitted motif. Spec: `../spec.md`.

## Layout
- `lib/game/logic/`: pure-Dart rules, line-logic solver, level schema and
  verifier (shared by the game, hints and the generator).
- `lib/game/`: Flame game (`FloatRuleGame`, `BoardComponent`), puzzle state.
- `lib/features/`: Menu, Pack, Play (tutorial + Complete), Settings, local
  progress store, ad placement rules.
- `assets/levels/`: 60 generated levels + `index.json` (3 packs).
- `tool/gen_levels.dart`, `tool/motifs.dart`: level generator / verifier.

## Commands
```
dart run tool/gen_levels.dart            # regenerate assets/levels (deterministic)
dart run tool/gen_levels.dart --verify   # every row unique + line-logic solvable
flutter test
```
