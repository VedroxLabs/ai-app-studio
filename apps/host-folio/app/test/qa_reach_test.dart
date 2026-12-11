import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/strings.dart';
import 'package:host_folio/app/studio_app.dart';
import 'package:host_folio/features/common/widgets.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/dinners/dinner_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/testing.dart';

import 'support.dart';

Finder _scrollable() => find
    .descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  setUp(rootBundle.clear);

  void phone(WidgetTester tester, {double text = 1}) {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('QA: Add dish shows the guard before confirming and never '
        'blocks (font x$scale)', (tester) async {
      phone(tester, text: scale);
      final c = await tester.runAsync(sampleController);
      await tester.pumpWidget(
        StudioApp(services: fakeStudioBaseServices(), controller: c!),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('New Year supper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Year supper'));
      await tester.pumpAndSettle();
      final add = find.byTooltip('${Strings.addDish}: ${Strings.courseMain}');
      await tester.scrollUntilVisible(add, 200, scrollable: _scrollable());
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField).first, 'Roast squash soup');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AddDishSheet),
          matching: find.text('From your notes: Priya had this on 12 Oct 2026'),
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).first, 'Olive tapenade');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AddDishSheet),
          matching: find.textContaining('Mei avoids olives'),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text(Strings.addToMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.addToMenu));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        c.folio.dinners['sample-d3']!.dishKeys,
        contains(dishKey('Olive tapenade')),
      );
    });

    testWidgets('QA: Dish book, a dish page, Monogram and Settings are '
        'reachable (font x$scale)', (tester) async {
      phone(tester, text: scale);
      final c = await tester.runAsync(sampleController);
      await tester.pumpWidget(
        StudioApp(services: fakeStudioBaseServices(), controller: c!),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.navDishBook));
      await tester.pumpAndSettle();
      expect(find.text(Strings.dishBookTitle), findsWidgets);
      final tart = find.text('Pear and cardamom tart');
      await tester.scrollUntilVisible(tart, 200, scrollable: _scrollable());
      await tester.ensureVisible(tart);
      await tester.pumpAndSettle();
      await tester.tap(tart);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is SectionLabel && w.text == Strings.whoHadIt,
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('12 Oct 2026'),
        200,
        scrollable: _scrollable(),
      );
      expect(find.textContaining('12 Oct 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(Strings.monogramTitle));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
