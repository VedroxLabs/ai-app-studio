// QA gate (float-rule, attempt 1): the Play/Complete layout in landscape.
//
// The activity is not locked to portrait, so a phone held sideways gets a
// 568-640 x 320-360 dp Play screen. The Complete panel must fit at 1.3x
// text and leave the knitted motif visible. If the fix locks phones to
// portrait instead, replace this test with one that checks the lock.
import 'package:flame/game.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  final catalog = loadCatalogFromDisk();

  for (final size in [const Size(568, 320), const Size(640, 360)]) {
    testWidgets('landscape $size at 1.3x: Complete fits, motif visible', (
      tester,
    ) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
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
      await tester.pumpWidget(
        MaterialApp(
          home: PlayScreen(ctx: ctx, level: catalog.byId(60)!),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final game = tester
          .widget<GameWidget<FloatRuleGame>>(
            find.byType(GameWidget<FloatRuleGame>),
          )
          .game!;
      final p = game.puzzle;
      for (var r = 0; r < p.rows; r++) {
        for (var c = 0; c < p.stitches; c++) {
          if (p.locked[r][c] != lockNone) continue;
          while (p.cells[r][c] != p.solution[r][c]) {
            game.tapStitch(r, c);
          }
        }
      }
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const Key('complete')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'overflow');
      // The reveal is the reward: the motif must stay readable.
      expect(game.board.cellSize, greaterThanOrEqualTo(8));
    });
  }
}
