// AC9 (ads) and AC10 (edge-to-edge): placement, first-session rule,
// interstitial pacing, banner spacing and system insets.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'harness.dart';
import 'helpers.dart';

Design hat({int chosen = 96}) =>
    testDesign([8, 7], target: 100, chosen: chosen, name: 'Hat');

final _buttons = find.byWidgetPredicate(
  (w) =>
      w is ButtonStyleButton ||
      w is IconButton ||
      w is PopupMenuButton ||
      w is ChoiceChip ||
      w is ActionChip,
);

/// Checks the visible part of the reserved 320 × 50 banner area against
/// every visible control: at least [ContentBanner.gap] apart with a divider
/// in between. Returns false when no part of the banner is on screen.
bool checkBannerClear(WidgetTester tester, Finder list, Rect viewport) {
  final area = find.byKey(ContentBanner.areaKey);
  if (area.evaluate().isEmpty) return false;
  final full = tester.getRect(area);
  expect(full.size, ContentBanner.size);
  final banner = full.intersect(viewport);
  if (banner.width <= 0 || banner.height <= 0) return false;
  final inList = find
      .descendant(of: list, matching: _buttons)
      .evaluate()
      .toSet();
  final dividerFinder = find.byType(Divider);
  final dividers = [
    for (var i = 0; i < dividerFinder.evaluate().length; i++)
      tester.getRect(dividerFinder.at(i)),
  ];
  final count = _buttons.evaluate().length;
  for (var i = 0; i < count; i++) {
    final e = _buttons.evaluate().elementAt(i);
    var r = tester.getRect(_buttons.at(i));
    if (inList.contains(e)) r = r.intersect(viewport);
    if (r.width <= 0 || r.height <= 0) continue; // scrolled out of view
    if (r.bottom <= viewport.top) continue; // app bar
    final below = r.top >= banner.bottom;
    final gap = below ? r.top - banner.bottom : banner.top - r.bottom;
    expect(gap, greaterThanOrEqualTo(ContentBanner.gap), reason: '${e.widget}');
    final lo = below ? banner.bottom : r.bottom;
    final hi = below ? r.top : banner.top;
    expect(
      dividers.any((d) => d.center.dy >= lo && d.center.dy <= hi),
      isTrue,
      reason: 'no divider between banner and ${e.widget}',
    );
  }
  return true;
}

/// Sweeps every scroll position in 10 dp steps, from the end of the list
/// back to the top, and checks the banner against the controls each time.
Future<void> expectBannerClearWhileScrolling(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(list).position;
  // Lazy lists grow their extent as they build: jump until it is stable.
  for (var i = 0; i < 10; i++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  final viewport = tester.getRect(list);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    if (checkBannerClear(tester, list, viewport)) checked++;
    if (p <= 0) break;
  }
  expect(checked, greaterThan(0), reason: 'banner never came into view');
}

void main() {
  setUp(() => seed([hat()]));

  group('first session', () {
    testWidgets('no ad on any screen, no interstitial after export', (
      tester,
    ) async {
      final share = ShareLog();
      final services = await readyServices(firstSession: true);
      await boot(tester, services: services, share: share);
      await tapText(tester, 'Hat');
      await tapKey(tester, 'open-fit');
      await back(tester);
      await tapKey(tester, 'add-library');
      await back(tester);
      await tapKey(tester, 'band-0');
      await back(tester);
      await tapKey(tester, 'open-seam');
      await exportPng(tester, 'export-full', share);
      await back(tester);
      expect(adsOf(services).bannersCreated, 0);
      expect(adsOf(services).interstitialsShown, 0);
    });

    testWidgets('real startup order: no banner after bootstrap', (
      tester,
    ) async {
      mockPreviousSessions(0);
      final services = StudioServices(
        consent: FakeConsentService(),
        ads: FakeAdsService(),
        analytics: RecordingAnalyticsService(),
        session: PrefsSessionTracker(),
        privacyPolicyUrl: 'https://example.com/privacy',
      );
      seed(const []);
      await boot(tester, services: services);
      await StudioBootstrap(services).run();
      await tester.pumpAndSettle();
      expect(services.ads.isReady, isTrue);
      expect(adsOf(services).bannersCreated, 0);
    });
  });

  group('returning user', () {
    testWidgets('banners on Designs, Band stack, Fit and Library only', (
      tester,
    ) async {
      final services = await readyServices();
      await boot(tester, services: services);
      expect(find.byType(BannerSlot), findsOneWidget, reason: 'Designs');
      await tapText(tester, 'Hat');
      await reveal(tester, find.byType(BannerSlot));
      expect(find.byType(BannerSlot), findsOneWidget, reason: 'Band stack');
      await tapKey(tester, 'band-0');
      expect(find.byType(BannerSlot), findsNothing, reason: 'Band editor');
      await back(tester);
      await tapKey(tester, 'open-seam');
      expect(find.byType(BannerSlot), findsNothing, reason: 'Seam view');
      await back(tester);
      await tapKey(tester, 'open-fit');
      await reveal(tester, find.byType(BannerSlot));
      expect(find.byType(BannerSlot), findsOneWidget, reason: 'Fit');
      await back(tester);
      await tapKey(tester, 'add-library');
      await reveal(tester, find.byType(BannerSlot));
      expect(find.byType(BannerSlot), findsOneWidget, reason: 'Library');
      await back(tester);
      await back(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle).hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing, reason: 'Settings');
    });

    testWidgets('banner appears when ads become ready after first frame', (
      tester,
    ) async {
      final services = fakeStudioServices();
      await boot(tester, services: services);
      expect(adsOf(services).bannersCreated, 0);
      await StudioBootstrap(services).run();
      await tester.pumpAndSettle();
      expect(adsOf(services).bannersCreated, 1);
    });

    testWidgets('no banner when consent disallows ads', (tester) async {
      final services = fakeStudioServices(allowAds: false);
      await boot(tester, services: services);
      await StudioBootstrap(services).run();
      await tester.pumpAndSettle();
      expect(adsOf(services).bannersCreated, 0);
    });
  });

  group('interstitial: only leaving Seam view after an export', () {
    testWidgets('never without an export, never within 90 s', (tester) async {
      var now = DateTime(2026, 12, 3, 10);
      final share = ShareLog();
      final services = await readyServices(
        pacer: InterstitialPacer(clock: () => now),
      );
      await boot(tester, services: services, share: share);
      await tapText(tester, 'Hat');
      // Leaving without an export: no ad.
      await tapKey(tester, 'open-seam');
      await back(tester);
      expect(adsOf(services).interstitialsShown, 0);
      // Other screens are never a break.
      await tapKey(tester, 'open-fit');
      await back(tester);
      await tapKey(tester, 'band-0');
      await back(tester);
      expect(adsOf(services).interstitialsShown, 0);
      // Export, then leave: one ad.
      await tapKey(tester, 'open-seam');
      await exportPng(tester, 'export-full', share);
      expect(adsOf(services).interstitialsShown, 0, reason: 'not while here');
      await back(tester);
      expect(adsOf(services).interstitialsShown, 1);
      // Again 60 s later: capped.
      now = now.add(const Duration(seconds: 60));
      await tapKey(tester, 'open-seam');
      await exportPng(tester, 'export-repeats', share);
      await back(tester);
      expect(adsOf(services).interstitialsShown, 1);
      // 91 s after the first one: allowed.
      now = now.add(const Duration(seconds: 31));
      await tapKey(tester, 'open-seam');
      await exportPng(tester, 'export-full', share);
      await back(tester);
      expect(adsOf(services).interstitialsShown, 2);
    });
  });

  group(
    'AC9: banner ≥ 32 dp and a divider from every control, every 10 dp',
    () {
      for (final (w, h) in [(320.0, 568.0), (411.0, 891.0)]) {
        testWidgets('Designs list ${w.toInt()} × ${h.toInt()}', (tester) async {
          phone(tester, w, h, textScale: 1.3);
          seed([
            for (var i = 0; i < 12; i++)
              hat().copyWith(id: 'h$i', name: 'Hat $i'),
          ]);
          await boot(tester);
          await expectBannerClearWhileScrolling(tester);
        });

        testWidgets('Band stack ${w.toInt()} × ${h.toInt()}', (tester) async {
          phone(tester, w, h, textScale: 1.3);
          seed([
            testDesign([6, 7, 8, 9, 10, 11, 12, 13], name: 'Hat'),
          ]);
          await boot(tester);
          await tapText(tester, 'Hat');
          await expectBannerClearWhileScrolling(tester);
        });

        testWidgets('Fit with fixes ${w.toInt()} × ${h.toInt()}', (
          tester,
        ) async {
          phone(tester, w, h, textScale: 1.3);
          await boot(tester);
          await tapText(tester, 'Hat');
          await tapKey(tester, 'open-fit');
          await expectBannerClearWhileScrolling(tester);
        });

        testWidgets('Library ${w.toInt()} × ${h.toInt()}', (tester) async {
          phone(tester, w, h, textScale: 1.3);
          await boot(tester);
          await tapText(tester, 'Hat');
          await tapKey(tester, 'add-library');
          await expectBannerClearWhileScrolling(tester);
        });
      }

      testWidgets('empty Designs', (tester) async {
        phone(tester, 320, 568, textScale: 1.3);
        seed(const []);
        await boot(tester);
        await expectBannerClearWhileScrolling(tester);
      });
    },
  );

  group('AC10 edge-to-edge (24 dp gesture bar)', () {
    Future<void> toEnd(WidgetTester tester) async {
      final list = find.byType(Scrollable).first;
      final p = tester.state<ScrollableState>(list).position;
      for (var i = 0; i < 10; i++) {
        p.jumpTo(p.maxScrollExtent);
        await tester.pumpAndSettle();
      }
    }

    double slotInset(WidgetTester tester) =>
        MediaQuery.paddingOf(tester.element(find.byType(BannerSlot))).bottom;

    testWidgets('banner slots see 0 dp inset; pinned bars end above it', (
      tester,
    ) async {
      phone(tester, 360, 780, bottomInset: 24);
      await boot(tester);
      await toEnd(tester);
      expect(slotInset(tester), 0, reason: 'Designs');
      expect(
        tester.getRect(find.byKey(const Key('new-design'))).bottom,
        lessThanOrEqualTo(780 - 24),
      );
      final list = tester.getRect(find.byType(Scrollable).first);
      expect(list.bottom, lessThanOrEqualTo(780 - 24));
      await tapText(tester, 'Hat');
      await toEnd(tester);
      expect(slotInset(tester), 0, reason: 'Band stack');
      expect(
        tester.getRect(find.byKey(const Key('open-seam'))).bottom,
        lessThanOrEqualTo(780 - 24),
      );
      await tapKey(tester, 'open-fit');
      await toEnd(tester);
      expect(slotInset(tester), 0, reason: 'Fit');
      final fitList = find.byType(Scrollable).first;
      final last = tester.getRect(find.byKey(ContentBanner.areaKey));
      expect(
        last.bottom + ContentBanner.gap,
        lessThanOrEqualTo(tester.getRect(fitList).bottom - 24 + 0.01),
        reason: 'Fit content ends above the gesture bar',
      );
      await back(tester);
      await tapKey(tester, 'add-library');
      await toEnd(tester);
      expect(slotInset(tester), 0, reason: 'Library');
    });
  });

  group('studio policy', () {
    test('consent completes before the ads SDK initialises', () async {
      final consent = FakeConsentService();
      final ads = FakeAdsService()..orderLog = consent.calls;
      final services = StudioServices(
        consent: consent,
        ads: ads,
        analytics: RecordingAnalyticsService(),
        session: FakeSessionTracker(),
        privacyPolicyUrl: 'https://example.com/privacy',
      );
      await StudioBootstrap(services).run();
      expect(consent.calls, [
        'gatherConsent',
        'canRequestAds',
        'ads.initialize',
      ]);
    });

    test('ads never initialise without consent', () async {
      final services = fakeStudioServices(allowAds: false);
      await StudioBootstrap(services).run();
      expect(adsOf(services).initializeCalls, 0);
      expect(services.ads.isReady, isFalse);
    });

    test(
      'Material Icons (CC BY 4.0) is credited and on the licences page',
      () async {
        expect(Strings.creditsBody, contains('Material Icons'));
        expect(Strings.creditsBody, contains('CC BY 4.0'));
        registerStudioLicenses();
        final packages = <String>{};
        await for (final l in LicenseRegistry.licenses) {
          packages.addAll(l.packages);
        }
        expect(packages, contains(materialIconsLicensePackage));
      },
    );
  });
}
