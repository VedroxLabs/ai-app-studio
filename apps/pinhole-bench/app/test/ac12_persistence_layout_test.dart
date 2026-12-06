// AC 12: persistence, inline limits, layout at 320 × 640 dp with 1.3× text,
// tap targets ≥ 48 dp. Portrait lock is checked in ac13_identity_test.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import 'support/harness.dart';

Frame frame(String id, double s, {DateTime? endAt}) => Frame(
  id: id,
  cameraName: 'Box 40',
  filmName: 'My film',
  seconds: s,
  note: 'frame 4, 3:40, overcast',
  endAt: endAt,
);

void main() {
  setUp(clearAssets);

  group('persistence', () {
    testWidgets('a designed camera survives restart', (tester) async {
      resetData();
      await boot(tester, await readyServices());
      await tapFinder(tester, find.text(Strings.modeMeasured));
      await enter(tester, 'measured', '0.4');
      await tapKey(tester, 'save-camera');
      await tester.enterText(find.byKey(const Key('camera-name')), 'Can A');
      await tester.pump();
      await tester.tap(find.byKey(const Key('camera-name-save')));
      await tester.pumpAndSettle();
      await restart(tester);
      expect(find.text('Can A'), findsOneWidget);
      expect(find.text('Ø 0.4 mm · f/125'), findsOneWidget);
    });

    testWidgets('editing a camera keeps its id and updates the card', (
      tester,
    ) async {
      resetData(cameras: [camera50()]);
      await boot(tester, await readyServices());
      await tester.tap(find.byKey(const Key('camera-menu-c50')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.edit));
      await tester.pumpAndSettle();
      expect(find.text(Strings.editCameraTitle), findsOneWidget);
      await enter(tester, 'focal', '100');
      await tapKey(tester, 'save-camera');
      await tester.tap(find.byKey(const Key('camera-name-save')));
      await tester.pumpAndSettle();
      expect(find.text('Tin 50'), findsOneWidget);
      expect(find.text('100 mm · 135 (36×24)'), findsOneWidget);
      await restart(tester);
      expect(find.text('100 mm · 135 (36×24)'), findsOneWidget);
    });

    testWidgets('a film with a table survives restart; bad tables cannot be '
        'saved', (tester) async {
      resetData(cameras: [camera40()]);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-film');
      await enter(tester, 'film-name', 'Slow pan');
      await enter(tester, 'film-iso', '100');
      await tapFinder(tester, find.text(Strings.model(ReciprocityKind.table)));
      bool canSave() => tester
          .widget<FilledButton>(find.byKey(const Key('save-film')))
          .enabled;
      // 2 points: cannot save (third row empty).
      await enter(tester, 'metered-0', '1');
      await enter(tester, 'corrected-0', '1');
      await enter(tester, 'metered-1', '10');
      await enter(tester, 'corrected-1', '20');
      expect(canSave(), isFalse);
      // Falling value: cannot save.
      await enter(tester, 'metered-2', '100');
      await enter(tester, 'corrected-2', '15');
      expect(canSave(), isFalse);
      expect(
        await readText(tester, 'table-error'),
        Strings.tableError(TableError.notRising),
      );
      await enter(tester, 'corrected-2', '400');
      expect(canSave(), isTrue);
      await reveal(tester, find.byKey(const Key('curve')));
      expect(find.byKey(const Key('curve')), findsOneWidget);
      await tapKey(tester, 'save-film');
      expect(find.text('Slow pan'), findsOneWidget);
      await restart(tester);
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      expect(find.text('ISO 100 · Table, 3 points'), findsOneWidget);
    });

    testWidgets('power-law exponent is limited to 1.0–2.0', (tester) async {
      resetData(cameras: [camera40()]);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-film');
      await enter(tester, 'film-name', 'Fast pan');
      await enter(tester, 'film-iso', '400');
      await tapFinder(tester, find.text(Strings.model(ReciprocityKind.power)));
      await enter(tester, 'exponent', '2.5');
      expect(find.text('Enter 1.0–2.0'), findsOneWidget);
      await enter(tester, 'exponent', '1.31');
      await tapKey(tester, 'save-film');
      expect(find.text('ISO 400 · Power law, p 1.31'), findsOneWidget);
    });
  });

  group('limits are enforced inline', () {
    testWidgets('30 cameras', (tester) async {
      resetData(
        cameras: [
          for (var i = 0; i < maxCameras; i++)
            camera50(id: 'c$i', name: 'Camera $i'),
        ],
      );
      await boot(tester, await readyServices());
      expect(find.text(Strings.camerasFull), findsOneWidget);
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('design-camera')))
            .enabled,
        isFalse,
      );
    });

    testWidgets('50 films', (tester) async {
      resetData(
        cameras: [camera40()],
        films: [for (var i = 0; i < maxFilms; i++) film(id: 'f$i')],
      );
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      expect(find.text(Strings.filmsFull), findsOneWidget);
    });

    testWidgets('50 solargraphy cards', (tester) async {
      resetData(
        cameras: [camera40()],
        solar: [
          for (var i = 0; i < maxSolarCards; i++)
            SolarCard(id: 's$i', label: 'Can $i', start: DateTime(2026, 6)),
        ],
      );
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.solarTitle));
      await tester.pumpAndSettle();
      expect(find.text(Strings.solarFull), findsOneWidget);
    });
  });

  group('320 × 640 dp, 1.3× text: no overflow, tap targets ≥ 48 dp', () {
    Future<void> check(WidgetTester tester, String name) async {
      expect(tester.takeException(), isNull, reason: name);
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: name,
      );
      // Scroll through and check again at the end.
      final lists = find.byElementPredicate(
        (e) =>
            e.widget is Scrollable &&
            (e.widget as Scrollable).axisDirection == AxisDirection.down &&
            e.findAncestorWidgetOfExactType<EditableText>() == null,
      );
      if (lists.evaluate().isNotEmpty) {
        await scrollToEnd(tester, list: lists.first);
        expect(tester.takeException(), isNull, reason: '$name (end)');
        await expectLater(
          tester,
          meetsGuideline(androidTapTargetGuideline),
          reason: '$name (end)',
        );
      }
    }

    testWidgets('every screen', (tester) async {
      setPhone(tester, const Size(320, 640));
      final handle = tester.ensureSemantics();
      resetData(
        cameras: [camera40(), camera50()],
        films: [
          film(
            r: const Reciprocity.table([
              TablePoint(1, 1),
              TablePoint(10, 20),
              TablePoint(100, 400),
            ]),
          ),
        ],
        frames: [frame('a', 220), frame('b', 4)],
        solar: [
          SolarCard(
            id: 's',
            label: 'Can 3, north fence',
            start: DateTime(2026, 6, 21),
            end: DateTime(2026, 12, 21),
            place: 'garden fence',
            note: 'beer can, RC paper',
            reminder: true,
          ),
        ],
      );
      await boot(tester, await readyServices());
      await check(tester, 'Cameras');

      await tapKey(tester, 'design-camera');
      await check(tester, 'Designer');
      tester.state<ScrollableState>(mainList()).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tapFinder(tester, find.text(Strings.modeMeasured));
      await choose(tester, 'format', 'Paper / custom W×H');
      await choose(tester, 'constant', 'Custom');
      await check(tester, 'Designer, measured + custom');
      await back(tester);

      await tapFinder(tester, find.text('Box 40'));
      await enter(tester, 'meter-time', '2');
      await choose(tester, 'film', 'My film');
      await tapKey(tester, 'no-meter');
      await check(tester, 'Exposure');

      await tester.tap(find.byKey(const Key('open-countdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('start-a')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'Countdown');
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: 'Countdown',
      );
      await tester.tap(find.byKey(const Key('stop-a')));
      await tester.pump(const Duration(milliseconds: 300));
      await back(tester);
      await back(tester);

      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      await check(tester, 'Films');
      await tapFinder(tester, find.text('My film'));
      await check(tester, 'Film editor');
      await back(tester);
      await back(tester);

      await tester.tap(find.byTooltip(Strings.solarTitle));
      await tester.pumpAndSettle();
      await check(tester, 'Solargraphy');
      await tapFinder(tester, find.text('Can 3, north fence'));
      await check(tester, 'Card editor');
      await back(tester);
      await back(tester);

      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await check(tester, 'Settings');
      await tester.tap(find.text(Strings.formulasTitle));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Formulas');
      handle.dispose();
    });
  });

  testWidgets('settings has the studio tiles, formulas and credits', (
    tester,
  ) async {
    resetData(cameras: [camera40()]);
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text(Strings.formulasTitle), findsOneWidget);
    expect(find.text(Strings.credits), findsOneWidget);
  });
}
