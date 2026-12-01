import 'dart:math';

import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/testing.dart';
import 'package:studio_game/app/studio_game_app.dart';
import 'package:studio_game/game/level.dart';
import 'package:studio_game/game/studio_game.dart';

const _level = Level(
  id: 1,
  name: 'Test',
  targets: 3,
  timeLimitSeconds: 4,
  targetRadius: 20,
  targetLifetimeSeconds: 10,
);

void main() {
  setUp(rootBundle.clear);

  group('StudioGame', () {
    GameResult? result;
    final tester = FlameTester(
      () => StudioGame(
        level: _level,
        random: Random(1),
        onFinished: (r, _) => result = r,
      ),
    );

    tester.testGameWidget(
      'boots and spawns a target after one interval',
      setUp: (game, _) async {
        game.update(1.1);
        await game.ready();
      },
      verify: (game, _) async {
        expect(game.spawned, 1);
        expect(game.finished, isFalse);
      },
    );

    tester.testGameWidget(
      'finishes when the time limit runs out',
      setUp: (game, _) async {
        for (var i = 0; i < 50; i++) {
          game.update(0.1);
        }
      },
      verify: (game, _) async {
        expect(game.finished, isTrue);
        expect(result, GameResult.lost);
      },
    );
  });

  testWidgets('levels load from JSON assets', (tester) async {
    final levels = await tester.runAsync(() => Level.loadAll(rootBundle));
    expect(levels, isNotNull);
    expect(levels!.length, greaterThanOrEqualTo(3));
    expect(levels.first.targets, greaterThan(0));
  });

  testWidgets('menu boots and lists levels', (tester) async {
    await tester.pumpWidget(StudioGameApp(services: fakeStudioServices()));
    await tester.pumpAndSettle();
    expect(find.text('Level 1'), findsOneWidget);
  });
}
