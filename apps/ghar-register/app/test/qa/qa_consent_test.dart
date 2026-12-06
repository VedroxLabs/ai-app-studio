// QA (attempt 1): consent runs before the ads SDK, in the app's own start-up
// order (UI first, then StudioBootstrap), and no banner exists before that.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/studio_app.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

class LoggingConsent extends FakeConsentService {
  LoggingConsent(this.log);

  final List<String> log;

  @override
  Future<void> gatherConsent() async => log.add('gatherConsent');

  @override
  Future<bool> canRequestAds() async {
    log.add('canRequestAds');
    return true;
  }
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('QA: consent completes before AdsService initialises', (
    tester,
  ) async {
    final log = <String>[];
    final ads = FakeAdsService()..orderLog = log;
    final services = StudioServices(
      consent: LoggingConsent(log),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    final cache = Directory.systemTemp.createTempSync('gr_qa');
    addTearDown(() => cache.deleteSync(recursive: true));
    await tester.pumpWidget(
      StudioApp(
        services: services,
        store: seededStore(),
        clock: () => testNow,
        reminders: FakeReminders(),
        sharer: FakeSharer(),
        cacheDir: () async => cache,
        yearPdf: FakePdfMaker(),
        deviceLanguage: 'en',
      ),
    );
    await settle(tester);
    // UI is up before bootstrap (main.dart order): no banner yet.
    expect(find.byType(ContentBanner), findsNothing);
    expect(ads.bannersCreated, 0);
    await tester.runAsync(() => StudioBootstrap(services).run());
    await settle(tester);
    expect(log, ['gatherConsent', 'canRequestAds', 'ads.initialize']);
    expect(find.byType(ContentBanner), findsOneWidget);
  });
}
