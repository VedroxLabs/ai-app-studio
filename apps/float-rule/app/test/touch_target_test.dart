// Stitches stay >= 24 dp (WCAG 2.2 AA 2.5.8) on the smallest supported
// phone width, 320 dp, for every level, at 1.0x and 1.3x text.
// (QA's test/qa/qa_touch_target_test.dart checks 360 x 640.)
import 'package:flame/game.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalogFromDisk();

  for (final scale in [1.0, 1.3]) {
    testWidgets('every level >= 24 dp on 320 x 568 at ${scale}x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568) * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({});
      final ctx = GameContext(
        services: fakeStudioServices(),
        store: await ProgressStore.load(),
        catalog: catalog,
      );
      final small = <String>[];
      for (final level in catalog.levels) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(level.id),
            home: PlayScreen(ctx: ctx, level: level),
          ),
        );
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final game = tester
            .widget<GameWidget<FloatRuleGame>>(
              find.byType(GameWidget<FloatRuleGame>),
            )
            .game!;
        if (game.board.cellSize < 24) {
          small.add('L${level.id}: ${game.board.cellSize.toStringAsFixed(1)}');
        }
        // Taps still land on the right stitch in the compact layout.
        final at = game.board.stitchCentre(0, level.stitches - 1);
        expect(game.board.stitchAt(at.x, at.y), (0, level.stitches - 1));
      }
      expect(small, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
