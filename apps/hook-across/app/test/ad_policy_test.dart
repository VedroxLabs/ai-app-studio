// Ads (AC8) and edge-to-edge (AC9) policy tests.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'support/fixtures.dart';
import 'support/harness.dart';

/// Patterns → Paste → type → (pick) → Convert. Ends on Result.
Future<void> convertOnce(
  WidgetTester tester, {
  String text = '2 tr, miss 1',
}) async {
  await tapKey(tester, 'paste-pattern');
  await typePattern(tester, text);
  await tapKey(tester, 'convert');
  expect(find.byKey(const Key('summary')), findsOneWidget);
}

/// Result → Detect → Patterns.
Future<void> backHome(WidgetTester tester) async {
  await back(tester);
  await back(tester);
}

Finder glossaryList() => find
    .descendant(
      of: find.byKey(const Key('glossary-list')),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  setUp(() {
    resetPrefs();
    rootBundle.clear();
  });

  group('consent and pacing (studio_core)', () {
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

    test('interstitials respect the 90 s cap', () async {
      var now = DateTime(2026, 12, 3, 10);
      final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads.initialize();
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
      now = now.add(const Duration(seconds: 89));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
      now = now.add(const Duration(seconds: 2));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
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

  group('first session: no ad on any screen', () {
    testWidgets('no banner and no interstitial, even after 2 conversions '
        'and 10 minutes', (tester) async {
      var now = DateTime(2026, 12, 3, 10);
      final services = await readyServices(
        firstSession: true,
        pacer: InterstitialPacer(clock: () => now),
      );
      now = now.add(const Duration(minutes: 10));
      await boot(tester, services);
      expect(adsOf(services).bannersCreated, 0);
      await convertOnce(tester);
      await backHome(tester);
      await convertOnce(tester);
      await backHome(tester);
      expect(adsOf(services).interstitialsShown, 0);
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      await back(tester);
      await scrollToEnd(tester);
      expect(adsOf(services).bannersCreated, 0);
    });
  });

  group('returning user', () {
    testWidgets('banners on Patterns and Glossary only', (tester) async {
      final services = await readyServices();
      await boot(tester, services);
      expect(adsOf(services).bannersCreated, 1); // Patterns
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      expect(find.byType(BannerSlot), findsOneWidget);
      expect(adsOf(services).bannersCreated, 2);
      await back(tester);

      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await back(tester);
      expect(adsOf(services).bannersCreated, 2);
    });

    testWidgets('no banner on Detect, Result or Settings', (tester) async {
      final services = await readyServices();
      await boot(tester, services);
      await tapKey(tester, 'try-example');
      expect(find.byType(BannerSlot), findsNothing); // onstage only
      await tapKey(tester, 'convert');
      expect(find.byType(BannerSlot), findsNothing);
      await backHome(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing);
      expect(adsOf(services).bannersCreated, 1);
    });

    testWidgets('interstitial only when leaving Result after the 2nd '
        'conversion, ≥ 90 s apart', (tester) async {
      var now = DateTime(2026, 12, 3, 10);
      final services = await readyServices(
        pacer: InterstitialPacer(clock: () => now),
      );
      await boot(tester, services);
      await convertOnce(tester);
      await back(tester); // leave Result after the 1st conversion
      expect(adsOf(services).interstitialsShown, 0);
      await back(tester);

      await convertOnce(tester);
      expect(adsOf(services).interstitialsShown, 0, reason: 'not on entry');
      await back(tester); // leave Result after the 2nd conversion
      expect(adsOf(services).interstitialsShown, 1);
      await back(tester);

      now = now.add(const Duration(seconds: 60));
      await convertOnce(tester);
      await back(tester);
      expect(adsOf(services).interstitialsShown, 1, reason: '< 90 s');
      await back(tester);

      now = now.add(const Duration(seconds: 31));
      await convertOnce(tester);
      await back(tester);
      expect(adsOf(services).interstitialsShown, 2);
    });

    testWidgets('no interstitial when leaving Detect, Glossary or Settings', (
      tester,
    ) async {
      final services = await readyServices();
      await boot(tester, services);
      await convertOnce(tester);
      await backHome(tester);
      await convertOnce(tester);
      await tapKey(tester, 'save');
      await tapKey(tester, 'title-save');
      // Leaving Result counts; reset the count of shown ads after it.
      await back(tester);
      final shown = adsOf(services).interstitialsShown;
      await back(tester); // leave Detect
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await back(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await back(tester);
      expect(adsOf(services).interstitialsShown, shown);
    });
  });

  group('accidental clicks: ≥ 32 dp and a divider between banner and '
      'buttons at every 10 dp of scroll', () {
    testWidgets('Patterns, empty state', (tester) async {
      await boot(tester, await readyServices());
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Patterns, long list (pinned Paste pattern)', (tester) async {
      resetPrefs(savedPrefs(12));
      await boot(tester, await readyServices());
      await scrollToEnd(tester);
      expect(find.text('Pattern 11'), findsOneWidget);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Patterns at 320 × 640 dp, 1.3× text', (tester) async {
      setPhone(tester, const Size(320, 640));
      resetPrefs(savedPrefs(5));
      await boot(tester, await readyServices());
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Glossary', (tester) async {
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await expectBannerClearWhileScrolling(tester, list: glossaryList());
    });

    testWidgets('Glossary filtered short list at 320 × 640 dp, 1.3× text', (
      tester,
    ) async {
      setPhone(tester, const Size(320, 640));
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await tapKey(tester, 'filter-yarn');
      await expectBannerClearWhileScrolling(tester, list: glossaryList());
    });
  });

  group('edge-to-edge: content ends above the navigation bar', () {
    const inset = 48.0;
    const screen = Size(360, 690);

    Future<void> setInset(WidgetTester tester) async {
      tester.view.physicalSize = screen * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(bottom: inset * 3);
      tester.view.viewPadding = const FakeViewPadding(bottom: inset * 3);
      addTearDown(tester.view.reset);
    }

    double slotInset(WidgetTester tester) =>
        MediaQuery.paddingOf(tester.element(find.byType(BannerSlot))).bottom;

    testWidgets('Patterns: pinned bar above the inset; banner sees 0 dp', (
      tester,
    ) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      final bar = tester.getRect(find.byKey(const Key('paste-pattern')));
      expect(bar.bottom, lessThanOrEqualTo(screen.height - inset));
      await scrollToEnd(tester);
      expect(slotInset(tester), 0);
      final area = tester.getRect(find.byKey(ContentBanner.areaKey));
      expect(area.size, ContentBanner.size);
      expect(area.bottom + ContentBanner.gap, lessThanOrEqualTo(bar.top));
    });

    testWidgets('Glossary: list ends above the inset; banner sees 0 dp', (
      tester,
    ) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await scrollToEnd(tester, list: glossaryList());
      expect(slotInset(tester), 0);
      final area = tester.getRect(find.byKey(ContentBanner.areaKey));
      expect(area.size, ContentBanner.size);
      expect(
        area.bottom + ContentBanner.gap,
        lessThanOrEqualTo(screen.height - inset),
      );
    });

    testWidgets('Detect and Result: pinned bars above the inset', (
      tester,
    ) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      await tapKey(tester, 'try-example');
      expect(
        tester.getRect(find.byKey(const Key('convert'))).bottom,
        lessThanOrEqualTo(screen.height - inset),
      );
      await tapKey(tester, 'convert');
      for (final key in ['save', 'copy', 'share']) {
        expect(
          tester.getRect(find.byKey(Key(key))).bottom,
          lessThanOrEqualTo(screen.height - inset),
          reason: key,
        );
      }
      await scrollToEnd(tester);
      final lastLine = find.textContaining('press lightly');
      expect(
        tester.getRect(lastLine).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(const Key('save'))).top),
      );
    });

    testWidgets('Settings: last tile above the inset', (tester) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      expect(
        tester.getRect(find.text(Strings.credits)).bottom,
        lessThanOrEqualTo(screen.height - inset),
      );
    });
  });
}
