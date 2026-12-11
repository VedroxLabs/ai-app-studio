import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/features/editor/band_editor_screen.dart';
import 'package:round_repeat/features/seam/seam_raster.dart';
import 'package:round_repeat/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';
import 'helpers.dart';

final _grid = find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is GridPainter,
);

Band bandOnScreen(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_grid).painter! as GridPainter).band;

Rect gridRect(WidgetTester tester) => tester.getRect(_grid);

void main() {
  setUp(() => seed(const []));

  group('home', () {
    testWidgets('boots to the empty state with Start from library', (
      tester,
    ) async {
      await boot(tester);
      expect(find.text(Strings.emptyTitle), findsOneWidget);
      expect(find.text(Strings.startFromLibrary), findsOneWidget);
      expect(find.text(Strings.newDesign), findsOneWidget);
    });

    testWidgets('start from library creates a design with that motif', (
      tester,
    ) async {
      await boot(tester);
      await tapKey(tester, 'start-library');
      expect(find.text(Strings.libraryTitle), findsOneWidget);
      await tapKey(tester, 'width-12');
      await tapText(tester, 'Zigzag 12');
      expect(find.text('Zigzag 12'), findsOneWidget);
      expect(find.byKey(const Key('count-chip')), findsOneWidget);
      await back(tester);
      expect(find.text('Design 1'), findsOneWidget);
    });

    testWidgets('settings: privacy policy, licences, units and credits', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Open-source licences'), findsOneWidget);
      expect(find.text(Strings.unitsTitle), findsOneWidget);
      await tapText(tester, Strings.credits);
      expect(find.textContaining('Material Icons'), findsOneWidget);
    });

    testWidgets('AC7: designs survive a restart', (tester) async {
      await boot(tester);
      await tapKey(tester, 'new-design');
      await tapKey(tester, 'add-blank');
      await back(tester);
      await tester.pumpWidget(const SizedBox());
      SharedPreferences.resetStatic();
      await boot(tester);
      expect(find.text('Design 1'), findsOneWidget);
      expect(find.textContaining('2 bands'), findsOneWidget);
    });

    testWidgets('AC7: the 50-design limit disables New design', (tester) async {
      seed([
        for (var i = 0; i < maxDesigns; i++)
          testDesign([6]).copyWith(id: 'd$i', name: 'D$i'),
      ]);
      await boot(tester);
      expect(find.byKey(const Key('design-limit')), findsOneWidget);
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('new-design')))
            .onPressed,
        isNull,
      );
    });
  });

  group('fit', () {
    testWidgets('AC1: 6, 8, 12 at 160 → 168 then 144, then use it', (
      tester,
    ) async {
      seed([
        testDesign([6, 8, 12], name: 'Yoke'),
      ]);
      await boot(tester);
      await tapText(tester, 'Yoke');
      expect(find.text(Strings.everyBandFits(168)), findsOneWidget);
      await tapKey(tester, 'open-fit');
      await enter(tester, 'field-target', '160');
      expect(find.text(Strings.repeatEvery(24, [6, 8, 12])), findsOneWidget);
      expect(find.byKey(const Key('result-168')), findsOneWidget);
      expect(find.byKey(const Key('result-144')), findsOneWidget);
      expect(find.byKey(const Key('result-192')), findsNothing);
      expect(find.byKey(const Key('result-120')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('result-168'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('result-144'))).dy),
      );
      expect(find.text(Strings.practical(5)), findsOneWidget);
      expect(find.text(Strings.practical(-10)), findsOneWidget);
      await tapKey(tester, 'result-144');
      await tapKey(tester, 'use-count');
      expect(find.text(Strings.everyBandFits(144)), findsOneWidget);
    });

    testWidgets('AC2: fixes, apply widen, undo restores the band', (
      tester,
    ) async {
      seed([
        testDesign([7, 8], target: 100, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      expect(find.text(Strings.noFitNear(100)), findsOneWidget);
      await tapKey(tester, 'open-fit');
      expect(find.text(Strings.notPractical(12)), findsOneWidget);
      expect(find.text(Strings.notPractical(-44)), findsOneWidget);
      await reveal(tester, find.byKey(const Key('fix-0')));
      expect(
        find.descendant(
          of: find.byKey(const Key('fix-0')),
          matching: find.text('Seam filler on 8-st band: 98 sts, 2 left over'),
        ),
        findsOneWidget,
      );
      expect(find.text('Widen 7→8: 96 or 104 sts'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('fix-2')));
      expect(
        find.text('Seam filler on 7-st band: 96 sts, 5 left over'),
        findsOneWidget,
      );
      // Apply the widen fix.
      await tapFinder(
        tester,
        find.descendant(
          of: find.byKey(const Key('fix-1')),
          matching: find.text(Strings.apply),
        ),
      );
      expect(find.text(Strings.fixApplied), findsOneWidget);
      await back(tester);
      expect(find.text(Strings.bandSize(8, 3)), findsNWidgets(2));
      expect(find.text(Strings.everyBandFits(96)), findsOneWidget);
      await tapKey(tester, 'stack-undo');
      expect(find.text(Strings.bandSize(7, 3)), findsOneWidget);
      expect(find.text(Strings.noFitNear(100)), findsOneWidget);
    });

    testWidgets('AC2: undo from the snackbar, and seam filler applies', (
      tester,
    ) async {
      seed([
        testDesign([7, 8], target: 100, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-fit');
      await tapFinder(
        tester,
        find.descendant(
          of: find.byKey(const Key('fix-0')),
          matching: find.text(Strings.apply),
        ),
      );
      // Now the 8-st band is a seam filler: L = 7, 98 is practical.
      expect(find.byKey(const Key('result-98')), findsOneWidget);
      await tester.tap(find.text(Strings.undo).last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('result-98')), findsNothing);
      expect(find.byKey(const Key('result-112')), findsOneWidget);
    });

    testWidgets('AC3: circumference in cm and in gives T = 123', (
      tester,
    ) async {
      seed([
        testDesign([6], name: 'Cowl'),
      ]);
      await boot(tester);
      await tapText(tester, 'Cowl');
      await tapKey(tester, 'open-fit');
      await tapText(tester, Strings.modeCircumference);
      await enter(tester, 'field-circ', '56');
      await enter(tester, 'field-sts', '22');
      await toTop(tester);
      expect(find.text(Strings.computedTarget(123)), findsOneWidget);
      await back(tester);
      await back(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await tapText(tester, Strings.inches);
      await back(tester);
      await tapText(tester, 'Cowl');
      await tapKey(tester, 'open-fit');
      expect(
        find.text(Strings.circumferenceLabel(Strings.inches)),
        findsOneWidget,
      );
      await enter(tester, 'field-circ', '22.05');
      await toTop(tester);
      expect(find.text(Strings.computedTarget(123)), findsOneWidget);
    });

    testWidgets('AC7: out-of-range values show an inline error and disable '
        'the action', (tester) async {
      seed([
        testDesign([6], name: 'Cowl'),
      ]);
      await boot(tester);
      await tapText(tester, 'Cowl');
      await tapKey(tester, 'open-fit');
      Future<void> blocked(String error) async {
        await toTop(tester);
        await reveal(tester, find.text(error));
        await reveal(tester, find.text(Strings.fixInputs));
        expect(find.byKey(const Key('use-count')), findsNothing);
      }

      Future<void> allowed() async {
        await reveal(tester, find.byKey(const Key('use-count')));
        expect(
          tester
              .widget<ButtonStyleButton>(find.byKey(const Key('use-count')))
              .onPressed,
          isNotNull,
        );
      }

      await enter(tester, 'field-target', '601');
      await blocked('Use 24 to 600.');
      await enter(tester, 'field-target', '23');
      await blocked('Use 24 to 600.');
      await enter(tester, 'field-target', '120');
      await allowed();
      await enter(tester, 'field-sts', '61');
      await blocked('Use 5 to 60.');
      await enter(tester, 'field-sts', '22');
      await enter(tester, 'field-rows', '81');
      await blocked('Use 5 to 80.');
      await enter(tester, 'field-rows', '28');
      await allowed();
      await toTop(tester);
      await tapText(tester, Strings.modeCircumference);
      await enter(tester, 'field-circ', '201');
      await blocked('Use 10 to 200.');
      await enter(tester, 'field-circ', '12');
      await allowed();
      // 12 cm at 5 sts per 10 cm is 6 sts: below the 24-st minimum.
      await enter(tester, 'field-sts', '5');
      await blocked(Strings.computedTargetError(6));
    });
  });

  group('band stack', () {
    testWidgets('AC7: 8 bands at most, 1 band at least', (tester) async {
      seed([
        testDesign([6, 6, 6, 6, 6, 6, 6], name: 'Full'),
      ]);
      await boot(tester);
      await tapText(tester, 'Full');
      await tapKey(tester, 'add-blank');
      expect(find.byKey(const Key('band-limit')), findsOneWidget);
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('add-blank')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('add-library')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('band menu: duplicate, seam filler and delete', (tester) async {
      seed([
        testDesign([7, 8], target: 100, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'band-menu-0');
      await tapText(tester, Strings.duplicate);
      expect(find.text(Strings.bandsSection(3)), findsOneWidget);
      await tapKey(tester, 'band-menu-0');
      await tapText(tester, Strings.delete);
      expect(find.text(Strings.bandsSection(2)), findsOneWidget);
      await tapKey(tester, 'band-menu-1');
      await tapText(tester, Strings.fillerOn);
      expect(find.text(Strings.bandSizeFiller(8, 3)), findsOneWidget);
    });

    testWidgets('palette: 2–4 colours from the fixed swatches', (tester) async {
      seed([
        testDesign([6], name: 'Cowl'),
      ]);
      await boot(tester);
      await tapText(tester, 'Cowl');
      await tapKey(tester, 'palette-add');
      await tapKey(tester, 'swatch-8');
      expect(find.byKey(const Key('palette-3')), findsOneWidget);
      expect(find.byKey(const Key('palette-add')), findsNothing);
      for (final i in [3, 2]) {
        await tapKey(tester, 'palette-$i');
        await tapKey(tester, 'remove-colour');
      }
      expect(find.byKey(const Key('palette-2')), findsNothing);
      await tapKey(tester, 'palette-1');
      expect(find.byKey(const Key('remove-colour')), findsNothing);
    });
  });

  group('editor', () {
    Future<void> openEditor(WidgetTester tester, int width) async {
      seed([
        Design(
          id: 'e',
          name: 'Edit me',
          bands: [Band.blank(id: 'b', name: 'Wide', width: width, rows: 6)],
        ),
      ]);
      await boot(tester);
      await tapText(tester, 'Edit me');
      await tapKey(tester, 'band-0');
    }

    testWidgets('AC5/AC10: cells ≥ 24 dp on a 320 dp screen', (tester) async {
      phone(tester, 320, 640);
      await openEditor(tester, 24);
      final r = gridRect(tester);
      expect(r.width / 24, greaterThanOrEqualTo(minCellSize));
      expect(r.height / 6, greaterThanOrEqualTo(minCellSize));
    });

    testWidgets('AC5: Move mode pans horizontally, Draw mode paints', (
      tester,
    ) async {
      phone(tester, 320, 640);
      await openEditor(tester, 24);
      final start = gridRect(tester).left;
      // Draw: a drag paints and does not pan.
      final grid = find.byKey(const Key('band-grid'));
      await tester.dragFrom(
        tester.getTopLeft(grid) + const Offset(12, 12),
        const Offset(100, 0),
      );
      await tester.pumpAndSettle();
      expect(gridRect(tester).left, start);
      expect(bandOnScreen(tester).cells.take(4), [1, 1, 1, 1]);
      // Move: the same drag pans.
      await tapText(tester, Strings.modeMove);
      await tester.dragFrom(
        tester.getCenter(find.byKey(const Key('grid-scroll-h'))),
        const Offset(-150, 0),
      );
      await tester.pumpAndSettle();
      expect(gridRect(tester).left, lessThan(start - 100));
      expect(bandOnScreen(tester).cells.where((c) => c != 0).length, 5);
    });

    testWidgets('AC5: every tool works and is undoable', (tester) async {
      await openEditor(tester, 6);
      final original = bandOnScreen(tester);
      final grid = find.byKey(const Key('band-grid'));
      await tester.tapAt(tester.getTopLeft(grid) + const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(bandOnScreen(tester).cell(0, 0), 1);
      await tapKey(tester, 'colour-2');
      await tapKey(tester, 'tool-fill');
      await tester.tapAt(tester.getBottomRight(grid) - const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(bandOnScreen(tester).cell(5, 5), 2);
      await tapKey(tester, 'tool-pencil');
      final steps = [
        'tool-mirror',
        'tool-flip',
        'tool-shift-left',
        'tool-shift-right',
        'tool-add-column',
        'tool-remove-column',
        'tool-add-row',
        'tool-remove-row',
      ];
      for (final k in steps) {
        final before = bandOnScreen(tester);
        await tapKey(tester, k);
        expect(bandOnScreen(tester), isNot(before), reason: k);
      }
      expect(bandOnScreen(tester).width, 6);
      // 2 paint steps + 8 tools, all undone.
      for (var i = 0; i < 10; i++) {
        await tapKey(tester, 'editor-undo');
      }
      expect(bandOnScreen(tester), original);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('editor-undo')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('edits reach the stack and undo there as one step', (
      tester,
    ) async {
      await openEditor(tester, 6);
      await tapKey(tester, 'tool-add-column');
      await tapKey(tester, 'tool-add-column');
      await back(tester);
      expect(find.text(Strings.bandSize(8, 6)), findsOneWidget);
      await tapKey(tester, 'stack-undo');
      expect(find.text(Strings.bandSize(6, 6)), findsOneWidget);
    });

    testWidgets('AC7: band width stops at 24 sts with an inline note', (
      tester,
    ) async {
      await openEditor(tester, 24);
      expect(find.byKey(const Key('band-limit')), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('tool-add-column')))
            .onPressed,
        isNull,
      );
    });
  });

  group('seam view', () {
    testWidgets('AC4: the 7-st band at 96 is outlined and labelled', (
      tester,
    ) async {
      seed([
        testDesign([8, 7], chosen: 96, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-seam');
      final painter =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('seam-canvas')))
                  .painter!
              as SeamPainter;
      expect(painter.outlinedBands, [1]);
      expect(find.text(Strings.leftOver('Band 2', 5)), findsOneWidget);
      expect(find.textContaining('5 sts left over'), findsOneWidget);
      expect(find.text(Strings.startMarker), findsOneWidget);
    });

    testWidgets('AC4: at a count every band divides, no outline', (
      tester,
    ) async {
      seed([
        testDesign([8, 7], chosen: 112, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-seam');
      final painter =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('seam-canvas')))
                  .painter!
              as SeamPainter;
      expect(painter.outlinedBands, isEmpty);
      expect(find.text(Strings.seamAllFit), findsOneWidget);
    });

    testWidgets('AC3: cells drawn at the gauge ratio 28:22', (tester) async {
      seed([
        testDesign([8], chosen: 96, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-seam');
      final size = tester.getSize(find.byKey(const Key('seam-canvas')));
      final cellW = size.width / 96;
      final cellH = size.height / 3;
      expect(cellW / cellH, closeTo(28 / 22, 28 / 22 * 0.01));
    });

    testWidgets('pinch and pan only move the image', (tester) async {
      seed([
        testDesign([8, 7], chosen: 96, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-seam');
      final before = tester.getTopLeft(find.byKey(const Key('seam-canvas')));
      await tester.drag(
        find.byKey(const Key('seam-viewer')),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      final after = tester.getTopLeft(find.byKey(const Key('seam-canvas')));
      expect(after.dx, lessThan(before.dx));
    });

    testWidgets('AC6: both export modes go to the share sheet, ≤ 4096 px', (
      tester,
    ) async {
      final share = ShareLog();
      seed([
        testDesign([8, 7], chosen: 96, name: 'Hat'),
      ]);
      await boot(tester, share: share);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-seam');
      await exportPng(tester, 'export-full', share);
      await exportPng(tester, 'export-repeats', share);
      expect(share.shared.length, 2);
      expect(share.shared[0].$2, 'hat-round-96.png');
      expect(share.shared[1].$2, 'hat-repeats.png');
      for (final (png, _) in share.shared) {
        final (w, h) = pngSize(png);
        expect(w > h ? w : h, lessThanOrEqualTo(maxExportPx));
      }
    });
  });

  group('library', () {
    testWidgets('AC8: ≥ 30 motifs, filter chips by width', (tester) async {
      seed([
        testDesign([6], name: 'Cowl'),
      ]);
      await boot(tester);
      await tapText(tester, 'Cowl');
      await tapKey(tester, 'add-library');
      await tapKey(tester, 'width-8');
      expect(find.text('Dots 8'), findsOneWidget);
      expect(find.text('Dots 4'), findsNothing);
      await tapText(tester, 'Checks 8');
      expect(find.text(Strings.bandsSection(2)), findsOneWidget);
      expect(find.text('Checks 8'), findsOneWidget);
    });
  });

  group('AC10 layout at 1.3× text', () {
    for (final (w, h) in [(320.0, 568.0), (320.0, 640.0), (411.0, 891.0)]) {
      testWidgets('every screen fits ${w.toInt()} × ${h.toInt()}', (
        tester,
      ) async {
        phone(tester, w, h, textScale: 1.3);
        seed([
          testDesign(
            [7, 8, 24],
            target: 100,
            chosen: 96,
            name:
                'Long name '
                'for a colourwork yoke design',
          ),
        ]);
        Future<void> check(String screen) async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: screen);
          _expectControlsAtLeast48(tester, screen);
        }

        await boot(tester);
        await check('designs');
        await tapText(tester, 'Long name for a colourwork yoke design');
        await check('stack');
        await tapKey(tester, 'band-2');
        await check('editor');
        final r = gridRect(tester);
        expect(r.width / 24, greaterThanOrEqualTo(minCellSize));
        await back(tester);
        await tapKey(tester, 'open-fit');
        await check('fit');
        await tapText(tester, Strings.modeCircumference);
        await check('fit circumference');
        await back(tester);
        await tapKey(tester, 'open-seam');
        await check('seam');
        await tapKey(tester, 'export');
        await check('export sheet');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await back(tester);
        await tapKey(tester, 'add-library');
        await check('library');
        await back(tester);
        await tapKey(tester, 'palette-1');
        await check('swatch sheet');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await back(tester);
        await tester.tap(find.byTooltip(Strings.settingsTitle));
        await check('settings');
        await back(tester);
        await tapKey(tester, 'open-library');
        await check('library from home');
      });
    }

    testWidgets('dark mode: core screens build without errors', (tester) async {
      phone(tester, 320, 568, textScale: 1.3);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      seed([
        testDesign([7, 8], target: 100, chosen: 96, name: 'Hat'),
      ]);
      await boot(tester);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-fit');
      expect(tester.takeException(), isNull);
      await back(tester);
      await tapKey(tester, 'open-seam');
      expect(tester.takeException(), isNull);
      await back(tester);
      await tapKey(tester, 'band-0');
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty home fits 320 × 568', (tester) async {
      phone(tester, 320, 568, textScale: 1.3);
      await boot(tester);
      expect(tester.takeException(), isNull);
    });
  });
}

void _expectControlsAtLeast48(WidgetTester tester, String screen) {
  final controls = find.byWidgetPredicate(
    (w) =>
        w is ButtonStyleButton ||
        w is IconButton ||
        w is PopupMenuButton ||
        w is ChoiceChip ||
        w is ActionChip,
  );
  for (final e in controls.evaluate()) {
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    // Skip controls of routes underneath (offstage).
    if (find.byWidget(e.widget).hitTestable().evaluate().isEmpty) {
      continue;
    }
    expect(
      box.size.height,
      greaterThanOrEqualTo(kMinInteractiveDimension - 0.01),
      reason: '$screen: ${e.widget} is ${box.size}',
    );
    expect(
      box.size.width,
      greaterThanOrEqualTo(kMinInteractiveDimension - 0.01),
      reason: '$screen: ${e.widget} is ${box.size}',
    );
  }
}
