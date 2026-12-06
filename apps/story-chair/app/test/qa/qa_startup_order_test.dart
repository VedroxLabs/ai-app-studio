// QA (attempt 1): main() runs the app first and StudioBootstrap afterwards.
// The SDK must initialise only after consent, and the first screen of the
// first session (Language on a fresh install, Today for a returning user in
// a new install session) must never show an ad. No interstitial ever.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:baithak_voice/app/studio_app.dart';
import 'package:baithak_voice/features/core/app_controller.dart';
import 'package:baithak_voice/app/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  for (final returning in [false, true]) {
    testWidgets('consent before ads; first screen of first session has no ad '
        '(returning prefs: $returning)', (tester) async {
      final h = Harness();
      addTearDown(h.dispose);
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(
        returning ? Harness.returning() : {},
      );
      final consent = FakeConsentService();
      final ads = FakeAdsService()..orderLog = consent.calls;
      final services = StudioServices(
        consent: consent,
        ads: ads,
        analytics: RecordingAnalyticsService(),
        session: FakeSessionTracker(firstSession: true),
        privacyPolicyUrl: 'https://example.com/privacy',
      );
      final controller = await AppController.load(
        bank: loadBank(),
        deviceLang: AppLang.en,
      );
      await tester.pumpWidget(
        StudioApp(services: services, controller: controller, deps: h.deps),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => StudioBootstrap(services).run());
      await tester.pumpAndSettle();
      expect(ads.isReady, isTrue);
      expect(
        consent.calls.indexOf('ads.initialize'),
        greaterThan(consent.calls.indexOf('canRequestAds')),
      );
      expect(
        find.text(returning ? en.speak : en.englishButton),
        findsOneWidget,
      );
      expect(find.byType(BannerSlot), findsNothing);
      expect(find.byType(ContentBanner), findsNothing);
      expect(ads.bannersCreated, 0);
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    });
  }
}
