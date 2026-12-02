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
  _lazyListTests();
  _insetTests();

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

Future<void> _readyAds(FakeAdsService ads) =>
    StudioBootstrap(_services(allowAds: true, ads: ads)).run();

/// A lazily built list with a banner at index 1 and enough rows to scroll it
/// far out of the viewport (and out of the cache extent).
Widget _lazyList(AdsService ads, {bool keepAlive = true}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(400, 600)),
    child: ListView.builder(
      itemCount: 200,
      itemBuilder: (context, i) => i == 1
          ? BannerSlot(ads: ads, keepAlive: keepAlive)
          : SizedBox(height: 100, child: Text('row $i')),
    ),
  ),
);

void _lazyListTests() {
  testWidgets('lazy list: scrolling away and back creates no new banner', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await _readyAds(ads);
    await tester.pumpWidget(_lazyList(ads));
    expect(ads.bannersCreated, 1);

    for (var i = 0; i < 5; i++) {
      await tester.fling(find.byType(ListView), const Offset(0, -6000), 3000);
      await tester.pumpAndSettle();
      expect(find.text('row 0', skipOffstage: true), findsNothing);
      await tester.fling(find.byType(ListView), const Offset(0, 6000), 3000);
      await tester.pumpAndSettle();
      expect(find.text('row 0'), findsOneWidget);
    }
    expect(ads.bannersCreated, 1);
  });

  testWidgets('lazy list: keepAlive false restores the old dispose behaviour', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await _readyAds(ads);
    await tester.pumpWidget(_lazyList(ads, keepAlive: false));
    expect(ads.bannersCreated, 1);
    await tester.drag(find.byType(ListView), const Offset(0, -8000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 8000));
    await tester.pumpAndSettle();
    expect(ads.bannersCreated, 2, reason: 'proves the list really disposes');
  });
}

/// 360 x 780 dp phone with a 24 dp gesture-navigation inset at the bottom.
Widget _phone(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 780),
      padding: EdgeInsets.only(bottom: 24),
      viewPadding: EdgeInsets.only(bottom: 24),
    ),
    child: child,
  ),
);

const _adKey = Key('ad');
const _ad = ColoredBox(key: _adKey, color: Color(0xFF000000));
const _banner = Size(320, 50);

void _insetTests() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.physicalSize = const Size(360, 780);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  testWidgets('bottom bar with 24 dp inset: full 50 dp ad, inset below it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _phone(
        const Align(
          alignment: Alignment.bottomCenter,
          child: BannerSlotFrame(size: _banner, child: _ad),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_adKey)), _banner);
    expect(tester.getSize(find.byType(BannerSlotFrame)).height, 50 + 24);
    expect(tester.getBottomLeft(find.byKey(_adKey)).dy, 780 - 24);
  });

  testWidgets('inline in a list with 24 dp inset: full ad in a 50 dp box', (
    tester,
  ) async {
    late BuildContext adContext;
    await tester.pumpWidget(
      _phone(
        ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            0,
          ), // Inset not consumed.
          children: [
            const SizedBox(height: 100),
            Center(
              child: SizedBox(
                width: 320,
                height: 50, // Parent reserves exactly the ad height.
                child: BannerSlotFrame(
                  size: _banner,
                  child: Builder(
                    builder: (context) {
                      adContext = context;
                      return _ad;
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_adKey)), _banner);
    expect(MediaQuery.paddingOf(adContext), EdgeInsets.zero);
    expect(
      BannerSlotFrame.resolveInline(adContext, null),
      isTrue,
      reason: 'auto-detected from the vertical Scrollable',
    );
  });

  testWidgets('inline: true outside a list still keeps the full ad size', (
    tester,
  ) async {
    await tester.pumpWidget(
      _phone(
        const Center(
          child: SizedBox(
            width: 320,
            height: 50,
            child: BannerSlotFrame(size: _banner, inline: true, child: _ad),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_adKey)), _banner);
  });

  testWidgets('inline: false inside a list forces bottom-bar layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      _phone(
        ListView(
          padding: EdgeInsets.zero, // Inset not consumed by the list.
          children: const [
            Center(
              child: BannerSlotFrame(size: _banner, inline: false, child: _ad),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_adKey)), _banner);
    expect(tester.getSize(find.byType(BannerSlotFrame)).height, 50 + 24);
  });

  testWidgets('a horizontal PageView does not make a bottom bar inline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _phone(
        PageView(
          children: const [
            Align(
              alignment: Alignment.bottomCenter,
              child: BannerSlotFrame(size: _banner, child: _ad),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(BannerSlotFrame)).height, 50 + 24);
  });
}
