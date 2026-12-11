// Boot-and-tick game test; level data loads from JSON assets.
import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/content.dart';
import 'package:meterless/game/meterless_game.dart';

import 'helpers.dart';

void main() {
  final frames = content.framesFor(content.roll(1));

  group('MeterlessGame', () {
    final tester = FlameTester(() => MeterlessGame(frame: frames.first));

    tester.testGameWidget(
      'boots and plays one tick',
      setUp: (game, _) async {
        await game.ready();
        game.update(1 / 60);
      },
      verify: (game, t) async {
        expect(game.ticks, greaterThanOrEqualTo(1));
        expect(game.viewfinder.isMounted, isTrue);
        await t.pump();
        expect(game.viewfinder.recordings, 1);
      },
    );

    tester.testGameWidget(
      'ticks do not re-record the scene (no per-frame allocation)',
      setUp: (game, t) async {
        await game.ready();
        await t.pump();
        for (var i = 0; i < 30; i++) {
          game.update(1 / 60);
          await t.pump(const Duration(milliseconds: 16));
        }
      },
      verify: (game, _) async {
        expect(game.ticks, greaterThanOrEqualTo(30));
        expect(game.viewfinder.recordings, 1);
      },
    );

    tester.testGameWidget(
      'shutter curtain closes and reopens; next frame records once',
      setUp: (game, t) async {
        await game.ready();
        await t.pump();
        game.fireShutter();
        expect(game.viewfinder.curtain, greaterThan(0));
        game.showFrame(frames[1]);
        for (var i = 0; i < 20; i++) {
          game.update(1 / 60);
          await t.pump(const Duration(milliseconds: 16));
        }
      },
      verify: (game, _) async {
        expect(game.viewfinder.curtain, 0);
        expect(game.frame, frames[1]);
        expect(game.viewfinder.recordings, 2);
      },
    );
  });

  testWidgets('content loads from the JSON assets', (tester) async {
    final c = await tester.runAsync(() => Content.load(rootBundle));
    expect(c, isNotNull);
    expect(c!.rolls, hasLength(50));
    expect(c.scenes, hasLength(26));
    expect(c.notes.length, greaterThanOrEqualTo(12));
  });
}
