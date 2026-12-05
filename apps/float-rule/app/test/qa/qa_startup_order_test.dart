// QA gate (float-rule, attempt 1): real start-up order, first session.
//
// main() runs the app first and StudioBootstrap afterwards. Whatever the
// order, the first screen of the first session (Menu) shows no ad, the
// SDK initialises only after consent, and no interstitial is attempted.
import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  final catalog = loadCatalogFromDisk();

  for (final l3Done in [false, true]) {
    testWidgets('first session menu: no ad (L3 done: $l3Done)', (tester) async {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(
        l3Done ? {'float_rule.stars': '{"1":3,"2":3,"3":3}'} : {},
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
      await tester.pumpWidget(
        FloatRuleApp(
          services: services,
          store: await ProgressStore.load(),
          catalog: catalog,
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => StudioBootstrap(services).run());
      await tester.pumpAndSettle();
      expect(ads.isReady, isTrue);
      expect(
        consent.calls.indexOf('ads.initialize'),
        greaterThan(consent.calls.indexOf('canRequestAds')),
      );
      expect(find.byKey(const Key('play')), findsOneWidget);
      expect(find.byType(BannerSlot), findsNothing);
      expect(ads.bannersCreated, 0);
      expect(ads.interstitialsShown, 0);
    });
  }
}
