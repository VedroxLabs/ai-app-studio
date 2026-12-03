import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/app/studio_app.dart';
import 'package:round_repeat/app/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

void main() {
  // Asset loads are cached across tests. A cached future from a previous
  // test's fake-async zone never completes in the next one.
  setUp(rootBundle.clear);

  testWidgets('boots to home and lists content', (tester) async {
    await tester.pumpWidget(StudioApp(services: fakeStudioServices()));
    await tester.pumpAndSettle();
    expect(find.text('Sample item one'), findsOneWidget);
  });

  testWidgets('settings has privacy policy and licences', (tester) async {
    await tester.pumpWidget(StudioApp(services: fakeStudioServices()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
  });

  testWidgets('no banner on the first screen of the first session', (
    tester,
  ) async {
    final services = fakeStudioServices(firstSession: true);
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 0);
  });

  testWidgets('returning user gets a banner slot on home', (tester) async {
    final services = fakeStudioServices();
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 1);
  });

  testWidgets('home banner appears when ads become ready after first frame', (
    tester,
  ) async {
    // Same order as main.dart: runApp first, bootstrap in the background.
    final services = fakeStudioServices();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 0);
    await StudioBootstrap(services).run();
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 1);
  });

  testWidgets('no home banner after bootstrap when consent disallows ads', (
    tester,
  ) async {
    final services = fakeStudioServices(allowAds: false);
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    await StudioBootstrap(services).run();
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 0);
  });

  testWidgets('no home banner after bootstrap in the first session', (
    tester,
  ) async {
    final services = fakeStudioServices(firstSession: true);
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    await StudioBootstrap(services).run();
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).bannersCreated, 0);
  });

  testWidgets('opening an item and returning is a natural break', (
    tester,
  ) async {
    final services = fakeStudioServices();
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample item one'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect((services.ads as FakeAdsService).interstitialsShown, 1);
    expect(find.byType(BannerSlot), findsOneWidget);
  });
}
