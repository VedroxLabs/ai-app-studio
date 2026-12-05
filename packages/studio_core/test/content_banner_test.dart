import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

Widget _host(Widget child, {double bottomInset = 0}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      padding: EdgeInsets.only(bottom: bottomInset),
      viewPadding: EdgeInsets.only(bottom: bottomInset),
    ),
    child: Scaffold(body: child),
  ),
);

Widget _inColumn(ContentBanner banner, {double bottomInset = 0}) => _host(
  Column(
    children: [
      const SizedBox(key: Key('above'), height: 10),
      banner,
      const SizedBox(key: Key('below'), height: 10),
    ],
  ),
  bottomInset: bottomInset,
);

void main() {
  final area = find.byKey(ContentBanner.areaKey);

  testWidgets('ads ready: reserves 320x50 with the 32 dp gap and dividers', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    await tester.pumpWidget(_inColumn(ContentBanner(ads: ads)));
    expect(tester.getSize(area), ContentBanner.size);
    final above = tester.getRect(find.byKey(const Key('above')));
    final below = tester.getRect(find.byKey(const Key('below')));
    final ad = tester.getRect(area);
    // gap + 1 dp divider on each side.
    expect(ad.top - above.bottom, ContentBanner.gap + 1);
    expect(below.top - ad.bottom, ContentBanner.gap + 1);
    expect(find.byType(Divider), findsNWidgets(2));
    expect(find.byType(BannerSlot), findsOneWidget);
    expect(ads.bannersCreated, 1);
    expect(ContentBanner.actionBarTopPadding, ContentBanner.gap);
  });

  testWidgets('ads not ready: 0 dp area, no banner request, then grows '
      'without recreating the slot', (tester) async {
    final ads = FakeAdsService();
    await tester.pumpWidget(_inColumn(ContentBanner(ads: ads)));
    expect(tester.getSize(area).height, 0);
    expect(ads.bannersCreated, 0);
    final slotState = tester.state(find.byType(BannerSlot));

    await ads.initialize();
    await tester.pump();
    expect(tester.getSize(area), ContentBanner.size);
    expect(ads.bannersCreated, 1);
    expect(tester.state(find.byType(BannerSlot)), same(slotState));

    await ads.disable(); // Consent withdrawn.
    await tester.pump();
    expect(tester.getSize(area).height, 0);
  });

  testWidgets('first session hidden with hideInFirstSession', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    final session = FakeSessionTracker(firstSession: true);
    await tester.pumpWidget(
      _inColumn(
        ContentBanner(ads: ads, session: session, hideInFirstSession: true),
      ),
    );
    expect(tester.getSize(area).height, 0);
    expect(ads.bannersCreated, 0);
  });

  testWidgets('returning session shows with hideInFirstSession', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    await tester.pumpWidget(
      _inColumn(
        ContentBanner(
          ads: ads,
          session: FakeSessionTracker(),
          hideInFirstSession: true,
        ),
      ),
    );
    expect(tester.getSize(area), ContentBanner.size);
    expect(ads.bannersCreated, 1);
  });

  testWidgets('system inset does not reach the ad; area stays 50 dp', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    await tester.pumpWidget(
      _inColumn(ContentBanner(ads: ads), bottomInset: 24),
    );
    expect(tester.getSize(area), ContentBanner.size);
    final slotContext = tester.element(find.byType(BannerSlot));
    expect(MediaQuery.paddingOf(slotContext), EdgeInsets.zero);
    expect(tester.getSize(find.byType(BannerSlot)).height, 50);
  });

  testWidgets('kept alive in a lazy list: no new request on scroll back', (
    tester,
  ) async {
    final ads = FakeAdsService();
    await ads.initialize();
    await tester.pumpWidget(
      _host(
        ListView.builder(
          itemCount: 40,
          itemBuilder: (context, i) => i == 0
              ? ContentBanner(ads: ads)
              : SizedBox(height: 100, child: Text('row $i')),
        ),
      ),
    );
    expect(ads.bannersCreated, 1);
    for (var i = 0; i < 3; i++) {
      await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, 3000), 3000);
      await tester.pumpAndSettle();
    }
    expect(area, findsOneWidget);
    expect(ads.bannersCreated, 1);
  });
}
