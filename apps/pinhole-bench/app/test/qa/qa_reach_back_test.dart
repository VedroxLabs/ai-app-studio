// QA: every screen in spec.md is reachable from a fresh install, the back
// button unwinds each one, and every screen renders in dark mode at 1.3×
// on 320 × 640 dp without an exception.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/cameras/cameras_screen.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/designer/designer_screen.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:pinhole_bench/features/films/film_editor_screen.dart';
import 'package:pinhole_bench/features/films/films_screen.dart';
import 'package:pinhole_bench/features/settings/settings_screen.dart';
import 'package:pinhole_bench/features/solargraphy/solar_card_editor.dart';
import 'package:pinhole_bench/features/solargraphy/solargraphy_screen.dart';

import '../support/harness.dart';

Future<void> walkAll(WidgetTester tester) async {
  // 2 Designer first, then save a camera.
  expect(find.byType(DesignerScreen), findsOneWidget);
  await tapKey(tester, 'save-camera');
  await tester.enterText(find.byKey(const Key('camera-name')), 'QA cam');
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('camera-name-save')));
  await tester.pumpAndSettle();
  // 1 Cameras.
  expect(find.byType(CamerasScreen), findsOneWidget);
  expect(find.byType(DesignerScreen), findsNothing);

  // 3 Exposure → 4 Countdown, back to Exposure, back to Cameras.
  await tester.tap(find.text('QA cam'));
  await tester.pumpAndSettle();
  expect(find.byType(ExposureScreen), findsOneWidget);
  await tapKey(tester, 'go-countdown');
  expect(find.byType(CountdownScreen), findsOneWidget);
  await back(tester);
  expect(find.byType(ExposureScreen), findsOneWidget);
  await back(tester);
  expect(find.byType(CamerasScreen), findsOneWidget);

  // 5 Films → editor → back → back.
  await tester.tap(find.byTooltip(Strings.filmsTitle));
  await tester.pumpAndSettle();
  expect(find.byType(FilmsScreen), findsOneWidget);
  await tapKey(tester, 'add-film');
  expect(find.byType(FilmEditorScreen), findsOneWidget);
  await back(tester);
  expect(find.byType(FilmsScreen), findsOneWidget);
  await back(tester);

  // 6 Solargraphy → card editor → back → back.
  await tester.tap(find.byTooltip(Strings.solarTitle));
  await tester.pumpAndSettle();
  expect(find.byType(SolargraphyScreen), findsOneWidget);
  await tapKey(tester, 'add-card');
  expect(find.byType(SolarCardEditor), findsOneWidget);
  await back(tester);
  expect(find.byType(SolargraphyScreen), findsOneWidget);
  await back(tester);

  // 7 Settings.
  await tester.tap(find.byTooltip(Strings.settingsTitle));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
  await back(tester);

  // Edit camera opens Designer, back returns to Cameras.
  await tester.tap(
    find.byKey(
      find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('camera-menu-'),
          )
          .evaluate()
          .single
          .widget
          .key!,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(Strings.edit));
  await tester.pumpAndSettle();
  expect(find.byType(DesignerScreen), findsOneWidget);
  await back(tester);
  expect(find.byType(CamerasScreen), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  setUp(() {
    resetData();
    clearAssets();
  });

  testWidgets('fresh install: all 7 screens and both editors reachable; '
      'back unwinds each', (tester) async {
    await boot(tester, await readyServices(firstSession: true));
    await walkAll(tester);
  });

  testWidgets('back from the first-run Designer lands on an empty Cameras '
      'with the Design a camera bar', (tester) async {
    await boot(tester, await readyServices(firstSession: true));
    expect(find.byType(DesignerScreen), findsOneWidget);
    await back(tester);
    expect(find.byType(CamerasScreen), findsOneWidget);
    expect(find.byKey(const Key('design-camera')), findsOneWidget);
    await tapKey(tester, 'design-camera');
    expect(find.byType(DesignerScreen), findsOneWidget);
  });

  testWidgets('dark mode, 1.3× text, 320 × 640: every screen renders', (
    tester,
  ) async {
    setPhone(tester, const Size(320, 640));
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester, await readyServices(firstSession: true));
    expect(
      Theme.of(tester.element(find.byType(DesignerScreen))).brightness,
      Brightness.dark,
    );
    await walkAll(tester);
  });
}
