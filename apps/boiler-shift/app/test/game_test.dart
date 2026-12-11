// QA checklist: the game boots and updates one tick; a level loads from
// JSON. AC 10: boot-and-tick Flame test.
import 'package:boiler_shift/game/boiler_shift_game.dart';
import 'package:boiler_shift/game/content.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'disk.dart';

void main() {
  group('BoilerShiftGame', () {
    final tester = FlameTester(
      () => BoilerShiftGame(room: diskContent.shift(1), label: 'SHIFT 01'),
    );

    tester.testGameWidget(
      'boots, loads the sprite sheets and plays one tick',
      setUp: (game, t) async {
        await game.ready();
        // setUp already runs in real async time: wait for the atlases.
        for (var i = 0; i < 300 && !game.isLoadedAndReady; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        game.update(1 / 60);
        await t.pump();
      },
      verify: (game, _) async {
        expect(game.isLoadedAndReady, isTrue);
        expect(game.sim.time, greaterThan(0));
        expect(game.sim.state, ShiftState.running);
      },
    );

    tester.testGameWidget(
      'renders frames without error, input moves Ebba',
      setUp: (game, t) async {
        await game.ready();
        final x0 = game.sim.x;
        game.sim.controls.right = true;
        for (var i = 0; i < 30; i++) {
          game.update(1 / 60);
          await t.pump();
        }
        expect(game.sim.x, greaterThan(x0));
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

  testWidgets('rooms load from the JSON assets', (tester) async {
    final content = await tester.runAsync(() => Content.load(rootBundle));
    expect(content, isNotNull);
    expect(content!.shifts.length, 30);
    expect(content.shift(1).gauges.length, 3);
    expect(content.overtime.isOvertime, isTrue);
  });
}
