// Regression for QA note / handoff 04: the real startup order is UI first,
// StudioBootstrap after (see lib/main.dart). Uses the real
// PrefsSessionTracker so "first session" is unknown until bootstrap runs.
import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

StudioServices realOrderServices({bool allowAds = true}) => StudioServices(
  consent: FakeConsentService(allowAds: allowAds),
  ads: FakeAdsService(),
  analytics: RecordingAnalyticsService(),
  session: PrefsSessionTracker(),
  privacyPolicyUrl: 'https://example.com/privacy',
);

Future<FakeAdsService> bootLikeMain(
  WidgetTester tester, {
  required int previousSessions,
  bool allowAds = true,
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    if (previousSessions > 0) 'studio.session_count': previousSessions,
  });
  final services = realOrderServices(allowAds: allowAds);
  // Same order as main.dart: runApp, then bootstrap.
  await tester.pumpWidget(StudioApp(services: services));
  await tester.pumpAndSettle();
  final ads = services.ads as FakeAdsService;
  expect(ads.bannersCreated, 0, reason: 'nothing before bootstrap');
  await StudioBootstrap(services).run();
  await tester.pumpAndSettle();
  return ads;
}

void main() {
  testWidgets('returning user: home banner requested after bootstrap', (
    tester,
  ) async {
    final ads = await bootLikeMain(tester, previousSessions: 3);
    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 1);
  });

  testWidgets('first session: no home banner after bootstrap', (tester) async {
    final ads = await bootLikeMain(tester, previousSessions: 0);
    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 0);
  });

  testWidgets('consent denied: no home banner', (tester) async {
    final ads = await bootLikeMain(
      tester,
      previousSessions: 3,
      allowAds: false,
    );
    expect(ads.isReady, isFalse);
    expect(ads.bannersCreated, 0);
  });
}
