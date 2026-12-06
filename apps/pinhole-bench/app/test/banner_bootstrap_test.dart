// Real startup order (see lib/main.dart): runApp first, StudioBootstrap after.
// Uses the production PrefsSessionTracker, which reports "first session"
// until bootstrap starts it, with mocked storage.
import 'package:flutter_test/flutter_test.dart';
import 'package:pinhole_bench/app/studio_app.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'support/harness.dart';

Future<FakeAdsService> bootLikeMain(
  WidgetTester tester, {
  required int previousSessions,
  bool allowAds = true,
}) async {
  mockPreviousSessions(previousSessions);
  final services = StudioServices(
    consent: FakeConsentService(allowAds: allowAds),
    ads: FakeAdsService(),
    analytics: RecordingAnalyticsService(),
    session: PrefsSessionTracker(),
    privacyPolicyUrl: 'https://example.com/privacy',
  );
  await tester.pumpWidget(StudioApp(services: services));
  await tester.pumpAndSettle();
  final ads = services.ads as FakeAdsService;
  expect(ads.bannersCreated, 0, reason: 'nothing before bootstrap');
  await StudioBootstrap(services).run();
  await tester.pumpAndSettle();
  return ads;
}

void main() {
  setUp(() {
    clearAssets();
    useTempDataDirectory();
  });

  testWidgets('returning user: Cameras banner requested after bootstrap', (
    tester,
  ) async {
    resetData(cameras: [camera40()]);
    final ads = await bootLikeMain(tester, previousSessions: 3);
    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 1);
  });

  testWidgets('first session: no banner after bootstrap (Designer)', (
    tester,
  ) async {
    final ads = await bootLikeMain(tester, previousSessions: 0);
    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 0);
  });

  testWidgets('consent denied: no banner', (tester) async {
    resetData(cameras: [camera40()]);
    final ads = await bootLikeMain(
      tester,
      previousSessions: 3,
      allowAds: false,
    );
    expect(ads.isReady, isFalse);
    expect(ads.bannersCreated, 0);
  });
}
