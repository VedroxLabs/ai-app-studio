// AC 1: Designer first [B2]; Exposure only from a saved camera.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/cameras/cameras_screen.dart';
import 'package:pinhole_bench/features/designer/designer_screen.dart';
import 'package:pinhole_bench/features/exposure/exposure_screen.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetData();
    clearAssets();
  });

  testWidgets('fresh install: consent, then straight to Designer', (
    tester,
  ) async {
    mockPreviousSessions(0);
    final consent = FakeConsentService();
    final services = StudioServices(
      consent: consent,
      ads: FakeAdsService(),
      analytics: RecordingAnalyticsService(),
      session: PrefsSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    await boot(tester, services);
    await StudioBootstrap(services).run();
    await tester.pumpAndSettle();
    expect(consent.calls, contains('gatherConsent'));
    expect(find.byType(DesignerScreen), findsOneWidget);
    expect(find.text(Strings.designerTitle), findsOneWidget);
    expect(find.byType(ExposureScreen), findsNothing);
  });

  testWidgets('no camera: no route to Exposure from any screen', (
    tester,
  ) async {
    await boot(tester, await readyServices(firstSession: true));
    expect(find.byType(DesignerScreen), findsOneWidget);
    // Nothing on Designer leads to Exposure or Countdown.
    expect(find.byTooltip(Strings.openCountdown), findsNothing);
    expect(find.text(Strings.exposureTitle), findsNothing);
    await back(tester);
    expect(find.byType(CamerasScreen), findsOneWidget);
    expect(find.text(Strings.emptyCamerasTitle), findsOneWidget);
    // Cameras: only Films, Solargraphy, Settings and Design a camera.
    expect(find.byTooltip(Strings.openCountdown), findsNothing);
    expect(find.text(Strings.exposureTitle), findsNothing);
    for (final tip in [
      Strings.filmsTitle,
      Strings.solarTitle,
      Strings.settingsTitle,
    ]) {
      await tester.tap(find.byTooltip(tip));
      await tester.pumpAndSettle();
      expect(find.byType(ExposureScreen), findsNothing);
      expect(find.byTooltip(Strings.openCountdown), findsNothing);
      expect(find.text(Strings.exposureTitle), findsNothing);
      await back(tester);
    }
  });

  testWidgets('saving a camera lands on Cameras; its card opens Exposure', (
    tester,
  ) async {
    await boot(tester, await readyServices(firstSession: true));
    await tapKey(tester, 'save-camera');
    await tester.enterText(find.byKey(const Key('camera-name')), 'Tin 50');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('camera-name-save')));
    await tester.pumpAndSettle();
    expect(find.byType(CamerasScreen), findsOneWidget);
    expect(find.byType(DesignerScreen), findsNothing);
    expect(find.text('Tin 50'), findsOneWidget);
    await tester.tap(find.text('Tin 50'));
    await tester.pumpAndSettle();
    expect(find.byType(ExposureScreen), findsOneWidget);
  });

  testWidgets('returning with a camera saved opens Cameras', (tester) async {
    resetData(cameras: [camera50()]);
    await boot(tester, await readyServices());
    expect(find.byType(CamerasScreen), findsOneWidget);
    expect(find.byType(DesignerScreen), findsNothing);
  });
}
