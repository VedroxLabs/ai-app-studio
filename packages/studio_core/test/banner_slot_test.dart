import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// Mirrors the starters: the UI is built first, bootstrap runs afterwards.
Widget _slot(AdsService ads, {bool enabled = true}) => Directionality(
  textDirection: TextDirection.ltr,
  child: BannerSlot(ads: ads, enabled: enabled),
);

StudioServices _services({required bool allowAds, FakeAdsService? ads}) =>
    StudioServices(
      consent: FakeConsentService(allowAds: allowAds),
      ads: ads ?? FakeAdsService(),
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );

void main() {
  testWidgets('banner is requested once ads become ready after build', (
    tester,
  ) async {
    final ads = FakeAdsService();
    final services = _services(allowAds: true, ads: ads);

    await tester.pumpWidget(_slot(ads));
    expect(ads.bannersCreated, 0, reason: 'not ready yet, nothing requested');

    await StudioBootstrap(services).run();
    await tester.pump();

    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 1);

    // Further rebuilds do not request extra banners.
    await tester.pumpWidget(_slot(ads));
    await tester.pump();
    expect(ads.bannersCreated, 1);
  });

  testWidgets('banner stays hidden when consent does not allow ads', (
    tester,
  ) async {
    final ads = FakeAdsService();
    final services = _services(allowAds: false, ads: ads);

    await tester.pumpWidget(_slot(ads));
    await StudioBootstrap(services).run();
    await tester.pump();

    expect(ads.isReady, isFalse);
    expect(ads.bannersCreated, 0);
    expect(find.byType(SizedBox), findsOneWidget);
  });

  testWidgets('enabled: false keeps the banner off when ads become ready', (
    tester,
  ) async {
    final ads = FakeAdsService();
    final services = _services(allowAds: true, ads: ads);

    await tester.pumpWidget(_slot(ads, enabled: false));
    await StudioBootstrap(services).run();
    await tester.pump();

    expect(ads.isReady, isTrue);
    expect(ads.bannersCreated, 0);
  });

  testWidgets('flipping enabled off releases and on re-requests the banner', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();

    await tester.pumpWidget(_slot(ads));
    expect(ads.bannersCreated, 1);

    await tester.pumpWidget(_slot(ads, enabled: false));
    expect(ads.bannersCreated, 1);

    await tester.pumpWidget(_slot(ads));
    expect(ads.bannersCreated, 2);
  });

  testWidgets('legacy call site enabled: ads.isReady still works', (
    tester,
  ) async {
    final ads = FakeAdsService();

    // Built before bootstrap: the snapshot is false, so the caller forces it
    // off. Safe (no ad), and it recovers on the parent's next rebuild.
    await tester.pumpWidget(_slot(ads, enabled: ads.isReady));
    await ads.initialize();
    await tester.pump();
    expect(ads.bannersCreated, 0);

    await tester.pumpWidget(_slot(ads, enabled: ads.isReady));
    expect(ads.bannersCreated, 1);
  });

  testWidgets('removing the slot stops listening to readiness', (tester) async {
    final ads = FakeAdsService();
    await tester.pumpWidget(_slot(ads));
    await tester.pumpWidget(const SizedBox());
    await ads.initialize();
    await tester.pump();
    expect(ads.bannersCreated, 0);
  });

  group('hideInFirstSession is evaluated lazily', () {
    Widget slot(AdsService ads, SessionTracker session) => Directionality(
      textDirection: TextDirection.ltr,
      child: BannerSlot(ads: ads, session: session, hideInFirstSession: true),
    );

    Future<FakeAdsService> boot(
      WidgetTester tester, {
      required int previousSessions,
    }) async {
      mockPreviousSessions(previousSessions);
      final ads = FakeAdsService();
      final services = StudioServices(
        consent: FakeConsentService(),
        ads: ads,
        analytics: RecordingAnalyticsService(),
        session: PrefsSessionTracker(),
        privacyPolicyUrl: 'https://example.com/privacy',
      );
      // Built before bootstrap: the real tracker still says "first session".
      await tester.pumpWidget(slot(ads, services.session));
      expect(services.session.isFirstSession, isTrue);
      await StudioBootstrap(services).run();
      await tester.pump();
      return ads;
    }

    testWidgets('returning user gets a banner once bootstrap finishes', (
      tester,
    ) async {
      final ads = await boot(tester, previousSessions: 2);
      expect(ads.bannersCreated, 1);
    });

    testWidgets('first session stays hidden after bootstrap', (tester) async {
      final ads = await boot(tester, previousSessions: 0);
      expect(ads.isReady, isTrue);
      expect(ads.bannersCreated, 0);
    });

    testWidgets('enabled: false still wins', (tester) async {
      final ads = FakeAdsService();
      await ads.initialize();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: BannerSlot(
            ads: ads,
            enabled: false,
            session: FakeSessionTracker(),
            hideInFirstSession: true,
          ),
        ),
      );
      expect(ads.bannersCreated, 0);
    });
  });
}
