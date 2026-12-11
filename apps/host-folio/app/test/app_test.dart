import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/strings.dart';
import 'package:host_folio/app/studio_app.dart';
import 'package:host_folio/features/data/folio_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/testing.dart';

import 'support.dart';

Future<void> _pump(WidgetTester tester, FolioController c) async {
  await tester.pumpWidget(
    StudioApp(services: fakeStudioBaseServices(), controller: c),
  );
  await tester.pumpAndSettle();
}

/// 360 x 640 dp phone, optionally at 200% font.
void _phone(WidgetTester tester, {double text = 1}) {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _see(WidgetTester tester, Finder f, [double dy = 250]) async {
  if (f.evaluate().isNotEmpty) {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    return;
  }
  await tester.scrollUntilVisible(
    f,
    dy,
    scrollable: find
        .descendant(
          of: find.byType(Scaffold).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('first run: initials, Start fresh, New dinner (3 taps)', (
    tester,
  ) async {
    _phone(tester);
    final c = await tester.runAsync(newController);
    await _pump(tester, c!);
    await _see(tester, find.text(Strings.privacyLine));
    expect(find.text(Strings.privacyLine), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ev');
    await tester.pump();
    await _see(tester, find.text(Strings.startFresh));
    await tester.tap(find.text(Strings.startFresh)); // tap 1
    await tester.pumpAndSettle();
    expect(c.initials, 'EV');
    expect(find.text(Strings.noDinners), findsOneWidget);
    await tester.tap(find.text(Strings.newDinner)); // tap 2
    await tester.pumpAndSettle();
    expect(find.text(Strings.dinnerTitle), findsOneWidget);
    expect(find.text(Strings.courseStarter), findsOneWidget);
  });

  testWidgets('sample table: guard notes inline, Keep anyway, remove sample', (
    tester,
  ) async {
    _phone(tester);
    final c = await tester.runAsync(newController);
    await _pump(tester, c!);
    await _see(tester, find.text(Strings.trySample));
    await tester.tap(find.text(Strings.trySample));
    await tester.pumpAndSettle();
    expect(find.text('New Year supper'), findsOneWidget);
    await tester.tap(find.text('New Year supper'));
    await tester.pumpAndSettle();
    final served = find.text('From your notes: Priya had this on 12 Oct 2026');
    await _see(tester, served, 200);
    expect(served, findsOneWidget);
    await tester.drag(
      find
          .descendant(
            of: find.byType(Scaffold).last,
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, 2000),
    );
    await tester.pumpAndSettle();
    final strip = find.textContaining('notes for this menu');
    expect(strip, findsOneWidget);
    final before = (tester.widget<Text>(strip)).data!;
    final avoid = find.text('Your note says: Priya avoids mushrooms');
    await _see(tester, avoid, 200);
    final keep = find.descendant(
      of: find.ancestor(of: avoid, matching: find.byType(Column)).first,
      matching: find.text(Strings.keepAnyway),
    );
    await tester.tap(keep);
    await tester.pumpAndSettle();
    expect(avoid, findsNothing);
    await tester.drag(
      find
          .descendant(
            of: find.byType(Scaffold).last,
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, 3000),
    );
    await tester.pumpAndSettle();
    expect(
      (tester.widget<Text>(find.textContaining('for this menu'))).data,
      isNot(before),
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text(Strings.removeSample));
    await tester.pumpAndSettle();
    expect(find.text(Strings.noDinners), findsOneWidget);
  });

  testWidgets('table and cards screens open for a sample dinner', (
    tester,
  ) async {
    _phone(tester);
    final c = await tester.runAsync(sampleController);
    await _pump(tester, c!);
    await tester.tap(find.text('New Year supper'));
    await tester.pumpAndSettle();
    await _see(tester, find.text(Strings.tableButton), 300);
    await tester.tap(find.text(Strings.tableButton));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Seat 1, ')), findsOneWidget);
    await _see(tester, find.text(Strings.mixItUp));
    await tester.tap(find.text(Strings.mixItUp));
    await tester.pumpAndSettle();
    expect(c.folio.dinners['sample-d3']!.seats.length, 4);
    await tester.pump(const Duration(seconds: 6)); // let the snack bar go
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _see(tester, find.text(Strings.cardsButton));
    await tester.tap(find.text(Strings.cardsButton));
    await tester.pumpAndSettle();
    expect(find.text(Strings.layoutName('menu-salon')), findsOneWidget);
    expect(find.text(Strings.layoutName('founding-menu')), findsNothing);
    await tester.tap(find.text(Strings.typePlace));
    await tester.pumpAndSettle();
    expect(find.text(Strings.layoutName('place-tent')), findsOneWidget);
  });

  testWidgets(
    'monogram & edition: the no-code line; codes inactive without key',
    (tester) async {
      _phone(tester);
      final c = await tester.runAsync(sampleController);
      await _pump(tester, c!);
      await tester.tap(find.byTooltip(Strings.monogramTitle));
      await tester.pumpAndSettle();
      await _see(tester, find.text(Strings.codesInactive), 300);
      expect(find.text(Strings.editionLine), findsOneWidget);
      expect(find.text(Strings.codesInactive), findsOneWidget);
    },
  );

  testWidgets(
    'settings: privacy policy, licences, backup, delete all; no ad options',
    (tester) async {
      _phone(tester);
      final c = await tester.runAsync(sampleController);
      await _pump(tester, c!);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(find.text(Strings.makeBackup), findsOneWidget);
      await _see(tester, find.text('Open-source licences'), 300);
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Privacy options'), findsNothing);
      await _see(tester, find.text(Strings.deleteAll), -300);
      await tester.tap(find.text(Strings.deleteAll));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.delete));
      await tester.pumpAndSettle();
      expect(
        find.text(Strings.welcomeTitle),
        findsOneWidget,
      ); // back to Welcome
    },
  );

  testWidgets('settings: Credits shows the Material Icons credit (legal D1)', (
    tester,
  ) async {
    _phone(tester);
    final c = await tester.runAsync(sampleController);
    await _pump(tester, c!);
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    final credit = find.textContaining('Material Icons by Google (CC BY 4.0)');
    await _see(tester, credit, 300);
    expect(credit, findsOneWidget);
    expect(find.textContaining('Cormorant Garamond'), findsOneWidget);
    expect(find.textContaining('Inter by Rasmus'), findsOneWidget);
  });

  testWidgets(
    'backup asks for the passphrase twice with the lost-passphrase warning',
    (tester) async {
      _phone(tester);
      final c = await tester.runAsync(sampleController);
      await _pump(tester, c!);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.makeBackup));
      await tester.pumpAndSettle();
      expect(find.text(Strings.lostPassphraseWarning), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'short');
      await tester.enterText(find.byType(TextField).at(1), 'short');
      await tester.tap(find.text(Strings.save));
      await tester.pumpAndSettle();
      expect(find.text(Strings.passphraseShort), findsOneWidget);
    },
  );

  for (final dark in [false, true]) {
    testWidgets('200% font at 360x640 without overflow (dark: $dark)', (
      tester,
    ) async {
      _phone(tester, text: 2);
      final c = await tester.runAsync(sampleController);
      if (dark) await tester.runAsync(() => c!.setTheme('dark'));
      await _pump(tester, c!);
      expect(tester.takeException(), isNull);
      await _see(tester, find.text('Harvest lunch'));
      await tester.tap(find.text('Harvest lunch'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _see(tester, find.text(Strings.tableButton), 300);
      await tester.tap(find.text(Strings.tableButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await _see(tester, find.text(Strings.cardsButton));
      await _see(tester, find.text(Strings.cardsButton));
      await tester.tap(find.text(Strings.cardsButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.navGuests));
      await tester.pumpAndSettle();
      await _see(tester, find.text('Priya N.'));
      await tester.tap(find.text('Priya N.'));
      await tester.pumpAndSettle();
      await _see(tester, find.text(Strings.avoidsHelper));
      expect(find.text(Strings.avoidsHelper), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
