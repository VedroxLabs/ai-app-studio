// Replaces qa_landscape_test (QA attempt 1, defect 2): phones are locked
// to portrait (SystemChrome in main() + manifest screenOrientation).
// Android 16+ ignores the lock on displays >= 600 dp wide, so the Play and
// Complete layout must still fit a large landscape surface at 1.3x text.
import 'dart:io';

import 'package:flame/game.dart';
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/app/orientation.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:float_rule/game/float_rule_game.dart';
import 'package:float_rule/game/puzzle_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  final catalog = loadCatalogFromDisk();

  testWidgets('lockPortrait asks the platform for portrait only', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await lockPortrait();
    final call = calls.singleWhere(
      (c) => c.method == 'SystemChrome.setPreferredOrientations',
    );
    expect(call.arguments, ['DeviceOrientation.portraitUp']);
  });

  test('main() calls lockPortrait before runApp', () {
    final main = File('lib/main.dart').readAsStringSync();
    final lock = main.indexOf('await lockPortrait();');
    expect(lock, greaterThan(0));
    expect(lock, lessThan(main.indexOf('runApp(')));
  });

  test('manifest locks the activity to portrait', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:screenOrientation="portrait"'));
  });

  for (final size in [const Size(960, 600), const Size(1280, 800)]) {
    testWidgets('large landscape $size at 1.3x: Complete fits, motif visible', (
      tester,
    ) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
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
      expect(game.board.cellSize, greaterThanOrEqualTo(16));
    });
  }
}
