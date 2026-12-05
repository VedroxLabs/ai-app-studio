// QA gate (float-rule, attempt 1): stitch touch-target size.
//
// Reference device: 360 x 640 dp portrait (the most common small Android
// phone). Every tappable stitch must be at least 24 x 24 dp, the WCAG 2.2
// AA floor (2.5.8 Target Size, Minimum). Material recommends 48 dp. A
// zoom/pan mode counts only if it is what the test measures, so update
// [effectiveCell] if the fix adds one.
import 'package:flame/game.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

const double minTarget = 24;

double effectiveCell(FloatRuleGame game) => game.board.cellSize;

void main() {
  final catalog = loadCatalogFromDisk();

  testWidgets('every level: stitches >= 24 dp on a 360 x 640 phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
    final ctx = GameContext(
      services: fakeStudioServices(),
      store: await ProgressStore.load(),
      catalog: catalog,
    );
    final tooSmall = <String>[];
    for (final level in catalog.levels) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(level.id),
          home: PlayScreen(ctx: ctx, level: level),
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
      final cell = effectiveCell(game);
      if (cell < minTarget) {
        tooSmall.add(
          'L${level.id} (${level.stitches} sts): '
          '${cell.toStringAsFixed(1)} dp',
        );
      }
    }
    expect(tooSmall, isEmpty, reason: 'Stitches under $minTarget dp');
  });
}
