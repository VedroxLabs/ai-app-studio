// QA: back-button behaviour on every screen and re-shoot flow edges.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/notes/field_notes_screen.dart';
import 'package:meterless/features/rolls/roll_select_screen.dart';
import 'package:meterless/features/settings/settings_screen.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await pumpFor(tester, const Duration(milliseconds: 800));
  }

  testWidgets('system back on Rolls, Field notes and Settings returns Home', (
    tester,
  ) async {
    final ctx = await makeCtx();
    await pumpHome(tester, ctx);
    for (final s in <Widget>[
      RollSelectScreen(ctx: ctx),
      FieldNotesScreen(ctx: ctx),
      SettingsScreen(ctx: ctx),
    ]) {
      await push(tester, s);
      await systemBack(tester);
      expect(find.byKey(const Key('load-film')), findsOneWidget, reason: '$s');
    }
  });

  testWidgets('Shoot: back on frame 1 leaves at once (film card up or not)', (
    tester,
  ) async {
    final ctx = await makeCtx();
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(1)),
    );
    expect(find.byKey(const Key('film-card')), findsOneWidget);
    await systemBack(tester);
    expect(find.byType(ShootScreen), findsNothing);
    expect(find.byKey(const Key('load-film')), findsOneWidget);
  });

  testWidgets('Shoot mid-roll: back asks; Keep shooting keeps the frame', (
    tester,
  ) async {
    final ctx = await makeCtx();
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(2)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(find.text('3 / 8'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Leave this roll?'), findsOneWidget);
    await tapAndWait(tester, find.text('Keep shooting'));
    expect(find.text('3 / 8'), findsOneWidget);
    expect(find.byType(ShootScreen), findsOneWidget);
    await systemBack(tester);
    await tapAndWait(tester, find.text('Leave'), const Duration(seconds: 1));
    expect(find.byType(ShootScreen), findsNothing);
    expect(
      ctx.store.starsFor(2),
      0,
      reason: 'an abandoned roll records nothing',
    );
  });

  testWidgets('shutter is ignored while the film card is up', (tester) async {
    final ctx = await makeCtx();
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(1)),
    );
    await tester.tap(
      find.byKey(const Key('shutter-button')),
      warnIfMissed: false,
    );
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(find.text('1 / 4'), findsOneWidget);
  });

  testWidgets('Contact sheet: system back goes Home, once', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads);
    await pumpSheet(
      tester,
      ctx,
      finishedSession(content.roll(1), perfect: true),
    );
    await systemBack(tester);
    expect(find.byType(ContactSheetScreen), findsNothing);
    expect(find.byKey(const Key('load-film')), findsOneWidget);
    expect(ads.interstitialsShown, lessThanOrEqualTo(1));
  });

  testWidgets('Re-shoot screen: back returns to the sheet; the use is spent '
      '(accepted behaviour) and the frame keeps its first result', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(
      content.roll(1),
      av: apertureIndex('f/2'),
      tv: shutterIndex('1/60'),
    );
    final before = s.results[1].errorThirds;
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(
      tester,
      find.byKey(const Key('frame-1')),
      const Duration(seconds: 1),
    );
    expect(find.text('Re-shoot frame 2'), findsOneWidget);
    await systemBack(tester);
    expect(find.byType(ContactSheetScreen), findsOneWidget);
    expect(s.reshootUsed, 1);
    expect(s.results[1].errorThirds, before);
    expect(s.results[1].reshot, isFalse);
    expect(find.byKey(const Key('reshoot')), findsNothing);
  });

  testWidgets('a re-shoot that lifts the roll to 50 % unlocks the next roll', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final ctx = await makeCtx(ads: ads);
    // R1: frames 1 and 2 Perfect, 3 and 4 Miss → 2/4 = 50 % already, so
    // start from 1/4 by spoiling frame 2 too.
    final s = finishedSession(
      content.roll(1),
      av: apertureIndex('f/16'),
      tv: shutterIndex('1/500'),
    );
    for (final i in [1, 2, 3]) {
      s.grantReshoot(i);
      s.setDials(apertureIndex('f/2'), shutterIndex('1/60'));
      s.applyReshoot(i);
      s.reshootUsed = 0;
    }
    expect(s.keepers, 1);
    await pumpSheet(tester, ctx, s);
    expect(find.byKey(const Key('next-roll')), findsNothing);
    expect(ctx.store.isUnlocked(2), isFalse);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(
      tester,
      find.byKey(const Key('frame-3')),
      const Duration(seconds: 1),
    );
    // Dials come back at the old f/2 1/60; set f/16 1/500.
    for (var i = 0; i < 6; i++) {
      await tapAndWait(
        tester,
        find.byKey(const Key('aperture-plus')),
        const Duration(milliseconds: 100),
      );
    }
    for (var i = 0; i < 3; i++) {
      await tapAndWait(
        tester,
        find.byKey(const Key('shutter-plus')),
        const Duration(milliseconds: 100),
      );
    }
    expect(find.text('f/16'), findsOneWidget);
    expect(find.text('1/500'), findsOneWidget);
    await tapAndWait(
      tester,
      find.byKey(const Key('shutter-button')),
      const Duration(seconds: 1),
    );
    expect(find.text('2 of 4 keepers'), findsOneWidget);
    expect(ctx.store.starsFor(1), 1);
    expect(ctx.store.isUnlocked(2), isTrue);
    expect(find.byKey(const Key('next-roll')), findsOneWidget);
    expect(find.byKey(const Key('new-note')), findsOneWidget);
  });
}
