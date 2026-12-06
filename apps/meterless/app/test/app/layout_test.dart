// AC 13: portrait lock, 1.3× text on 320 × 640 dp, touch targets >= 48 dp.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/app/orientation.dart';
import 'package:meterless/features/notes/field_notes_screen.dart';
import 'package:meterless/features/rolls/roll_select_screen.dart';
import 'package:meterless/features/settings/settings_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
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

  test('main() locks portrait before runApp; manifest locks too', () {
    final main = File('lib/main.dart').readAsStringSync();
    final lock = main.indexOf('await lockPortrait();');
    expect(lock, greaterThan(0));
    expect(lock, lessThan(main.indexOf('runApp(')));
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('android:screenOrientation="portrait"'),
    );
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('320 × 640 at ${scale}x: every screen, no overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640) * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      freshPrefs(starsUpTo(49, 2));
      final ads = FakeAdsService();
      await ads.initialize();
      final ctx = await makeCtx(ads: ads);
      for (final n in content.notes) {
        await ctx.store.unlockNote(n.id);
      }
      await pumpHome(tester, ctx);
      expect(tester.takeException(), isNull, reason: 'home');

      for (final screen in <Widget>[
        RollSelectScreen(ctx: ctx),
        FieldNotesScreen(ctx: ctx),
        SettingsScreen(ctx: ctx),
      ]) {
        await push(tester, screen);
        expect(tester.takeException(), isNull, reason: '$screen');
        await tester.pageBack();
        await pumpFor(tester, const Duration(seconds: 1));
      }

      // Shoot on every camera, with the film card, coach line and spot reading.
      for (final id in [1, 26, 27, 28, 46]) {
        await push(tester, ShootScreen(ctx: ctx, roll: content.roll(id)));
        expect(find.byKey(const Key('film-card')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'film card R$id');
        await pumpFor(tester, ShootScreen.filmCardTime);
        await tapRewarded(tester, find.byKey(const Key('spot-meter')));
        expect(find.byKey(const Key('spot-reading')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'shoot R$id');
        // Touch targets.
        for (final k in [
          'aperture-minus',
          'aperture-plus',
          'shutter-minus',
          'shutter-plus',
          'shutter-button',
          'spot-meter',
        ]) {
          final s = tester.getSize(find.byKey(Key(k)));
          expect(s.width, greaterThanOrEqualTo(48), reason: '$k R$id');
          expect(s.height, greaterThanOrEqualTo(48), reason: '$k R$id');
        }
        // The viewfinder keeps a usable size.
        expect(
          tester.getSize(find.byType(AspectRatio).first).height,
          greaterThan(120),
        );
        await tester.pageBack();
        await pumpFor(tester, const Duration(milliseconds: 400));
        if (find.text('Leave').evaluate().isNotEmpty) {
          await tapAndWait(tester, find.text('Leave'));
        }
        await pumpFor(tester, const Duration(seconds: 1));
      }

      // 36-frame contact sheet with a new note, and the reason sheet.
      freshPrefs();
      final fresh = await makeCtx();
      await pumpSheet(
        tester,
        fresh,
        finishedSession(content.roll(1), perfect: true),
      );
      expect(tester.takeException(), isNull, reason: 'sheet R1');
      for (final k in ['reshoot', 'next-roll', 'sheet-home']) {
        await tester.scrollUntilVisible(find.byKey(Key(k)), 200);
        expect(
          tester.getSize(find.byKey(Key(k))).height,
          greaterThanOrEqualTo(48),
        );
      }
      await pumpSheet(
        tester,
        ctx,
        finishedSession(
          content.roll(46),
          av: apertureIndex('f/8'),
          tv: shutterIndex('1/125'),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'sheet R46');
      await tapRewarded(tester, find.byKey(const Key('frame-0')));
      expect(find.byKey(const Key('reason-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'reason sheet');
    });
  }

  testWidgets('home buttons are >= 48 dp tall', (tester) async {
    tester.view.physicalSize = const Size(320, 640) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    freshPrefs();
    final ctx = await makeCtx();
    await pumpHome(tester, ctx);
    for (final k in [
      'load-film',
      'all-rolls',
      'daily-roll',
      'free-play',
      'field-notes',
    ]) {
      expect(
        tester.getSize(find.byKey(Key(k))).height,
        greaterThanOrEqualTo(48),
        reason: k,
      );
    }
  });
}
