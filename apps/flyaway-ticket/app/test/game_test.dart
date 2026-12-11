// QA checklist: the game boots and updates one tick; levels load from
// JSON. AC 13: boot-and-tick Flame test.
import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/content.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/flyaway_game.dart';

import 'disk.dart';

void main() {
  group('FlyawayGame', () {
    final tester = FlameTester(
      () => FlyawayGame(chase: diskContent.chase(1), label: 'CHASE 01'),
    );

    tester.testGameWidget(
      'boots, loads the sprite sheets and plays one tick',
      setUp: (game, t) async {
        await game.ready();
        // setUp runs in real async time: wait for the atlases.
        for (var i = 0; i < 300 && !game.isLoadedAndReady; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        game.update(1 / 60);
        await t.pump();
      },
      verify: (game, _) async {
        expect(game.isLoadedAndReady, isTrue);
        expect(game.sim.time, greaterThan(0));
        expect(game.sim.state, ChaseState.intro);
        expect(game.painter!.overflow, 0);
      },
    );

    tester.testGameWidget(
      'renders frames without error; sprint moves Tove',
      setUp: (game, t) async {
        await game.ready();
        game.sim.skipIntro();
        final x0 = game.sim.x;
        game.sim.controls.right = true;
        for (var i = 0; i < 60; i++) {
          game.update(1 / 60);
          await t.pump();
        }
        expect(game.sim.x, greaterThan(x0 + 30));
        expect(game.sim.speed, greaterThan(60));
      },
    );

    tester.testGameWidget(
      'halted: the sim does not advance',
      setUp: (game, _) async {
        await game.ready();
        game.halted = true;
        game.update(1);
      },
      verify: (game, _) async => expect(game.sim.time, 0),
    );
  });

  testWidgets('chases load from the JSON assets', (tester) async {
    final content = await tester.runAsync(() => Content.load(rootBundle));
    expect(content, isNotNull);
    expect(content!.chases.length, 30);
    expect(content.chase(1).tutorial, isTrue);
    expect(content.chase(30).district.title, 'Ferry Steps');
  });
}
