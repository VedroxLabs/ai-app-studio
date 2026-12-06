import 'package:flame_test/flame_test.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/logic/row_rules.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:float_rule/game/stitch_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:float_rule/game/level_catalog.dart';

import 'helpers.dart';

(int, int) firstFree(PuzzleState p) {
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] == lockNone) return (r, c);
    }
  }
  throw StateError('no free stitch');
}

void solve(FloatRuleGame game) {
  final p = game.puzzle;
  for (var r = 0; r < p.rows; r++) {
    for (var c = 0; c < p.stitches; c++) {
      if (p.locked[r][c] != lockNone) continue;
      while (p.cells[r][c] != p.solution[r][c]) {
        game.tapStitch(r, c);
      }
    }
  }
}

void main() {
  final level1 = loadLevelFile(1);
  final level41 = loadLevelFile(41);

  group('FloatRuleGame', () {
    var solvedCalls = 0;
    var revealedCalls = 0;
    final tester = FlameTester(
      () => FloatRuleGame(
        level: level1,
        onSolved: () => solvedCalls++,
        onRevealed: () => revealedCalls++,
      ),
    );

    tester.testGameWidget(
      'boots and plays one tick',
      setUp: (game, _) async {
        await game.ready();
        game.update(1 / 60);
      },
      verify: (game, _) async {
        expect(game.ticks, greaterThanOrEqualTo(1));
        expect(game.board.isMounted, isTrue);
        expect(game.board.cellSize, greaterThan(0));
        expect(game.puzzle.solved, isFalse);
        expect(game.reveal, 0);
      },
    );

    tester.testGameWidget(
      'a tap on a stitch places a main stitch',
      verify: (game, widgetTester) async {
        final (r, c) = firstFree(game.puzzle);
        final at = game.board.stitchCentre(r, c);
        await widgetTester.tapAt(Offset(at.x, at.y));
        await widgetTester.pump(const Duration(seconds: 1));
        expect(game.puzzle.cells[r][c], mainStitch);
        expect(game.changes.value, 1);
      },
    );

    tester.testGameWidget(
      'taps outside the chart do nothing',
      verify: (game, widgetTester) async {
        await widgetTester.tapAt(const Offset(1, 1));
        await widgetTester.pump(const Duration(seconds: 1));
        expect(game.changes.value, 0);
      },
    );

    tester.testGameWidget(
      'solving reveals the knitted motif once',
      setUp: (game, _) async {
        solvedCalls = 0;
        revealedCalls = 0;
        await game.ready();
      },
      verify: (game, _) async {
        solve(game);
        expect(game.puzzle.solved, isTrue);
        expect(solvedCalls, 1);
        for (var i = 0; i < 60; i++) {
          game.update(1 / 30);
        }
        expect(game.reveal, 1);
        expect(game.revealDone, isTrue);
        expect(revealedCalls, 1);
        // Further taps are ignored once solved.
        game.tapStitch(0, 0);
        expect(solvedCalls, 1);
      },
    );
  });

  group('colour-blind palette, in the round', () {
    final tester = FlameTester(
      () => FloatRuleGame(level: level41, palette: StitchPalette.colourBlind),
    );
    tester.testGameWidget(
      'renders and plays with markers on',
      verify: (game, widgetTester) async {
        expect(game.palette.markContrast, isTrue);
        solve(game);
        for (var i = 0; i < 10; i++) {
          game.update(0.1);
          await widgetTester.pump(const Duration(seconds: 1));
        }
        expect(game.puzzle.solved, isTrue);
      },
    );
  });

  testWidgets('levels load from the JSON assets', (tester) async {
    final catalog = await tester.runAsync(() => LevelCatalog.load(rootBundle));
    expect(catalog!.levels.length, 60);
    expect(catalog.packs.length, 3);
    expect(catalog.byId(1)!.stitches, 6);
  });
}
