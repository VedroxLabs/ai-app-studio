// AC 11: ads. Consent first, nothing in the first session, banners only on
// Cameras, Designer and Films with 32 dp + divider at every 10 dp of
// scroll, interstitial only on leaving Countdown after a completed frame.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/storage/models.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'support/harness.dart';

Frame frame(String id, double s) =>
    Frame(id: id, cameraName: 'Box 40', filmName: '', seconds: s);

Future<void> toCountdown(WidgetTester tester) async {
  await tester.tap(find.text('Box 40'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open-countdown')));
  await tester.pumpAndSettle();
  expect(find.byType(CountdownScreen), findsOneWidget);
}

/// Countdown → Exposure → Cameras.
Future<void> leaveCountdown(WidgetTester tester) async {
  await back(tester);
  await back(tester);
}

Future<void> runFrame(WidgetTester tester, String id, Duration d) async {
  await tester.tap(find.byKey(Key('start-$id')));
  await tester.pump();
  clock.advance(d);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUp(clearAssets);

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

    test('interstitials respect the 90 s cap (AdsService + pacer)', () async {
      var now = DateTime(2026, 12, 5, 10);
      final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
      await ads.initialize();
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
      now = now.add(const Duration(seconds: 89));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
      now = now.add(const Duration(seconds: 2));
      expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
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

  group('first session: no ad anywhere', () {
    testWidgets('no banner and no interstitial, even after a completed frame '
        'and 10 minutes', (tester) async {
      final c = FakeClock();
      resetData(cameras: [camera40()], frames: [frame('a', 20)]);
      final services = await readyServices(
        firstSession: true,
        pacer: InterstitialPacer(clock: c.call),
      );
      await boot(tester, services, withClock: c);
      expect(adsOf(services).bannersCreated, 0);
      await tapKey(tester, 'design-camera'); // Designer
      await scrollToEnd(tester);
      await back(tester);
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      await back(tester);
      c.advance(const Duration(minutes: 10));
      await toCountdown(tester);
      await runFrame(tester, 'a', const Duration(seconds: 21));
      await leaveCountdown(tester);
      expect(adsOf(services).interstitialsShown, 0);
      expect(adsOf(services).bannersCreated, 0);
    });
  });

  group('returning user', () {
    testWidgets('banners on Cameras, Designer and Films only', (tester) async {
      resetData(
        cameras: [camera40()],
        films: [film()],
        frames: [frame('a', 20)],
      );
      final services = await readyServices();
      await boot(tester, services);
      expect(adsOf(services).bannersCreated, 1); // Cameras
      await tapKey(tester, 'design-camera');
      await scrollToEnd(tester);
      expect(find.byType(BannerSlot), findsOneWidget);
      expect(adsOf(services).bannersCreated, 2); // Designer
      await back(tester);
      await tester.tap(find.byTooltip(Strings.filmsTitle));
      await tester.pumpAndSettle();
      expect(adsOf(services).bannersCreated, 3); // Films
      // Film editor: none.
      await tester.tap(find.text('My film'));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing);
      await back(tester);
      await tapKey(tester, 'add-film');
      expect(find.byType(BannerSlot), findsNothing);
      await back(tester);
      await back(tester);
      final before = adsOf(services).bannersCreated;

      // Exposure, Countdown, Solargraphy, card editor, Settings: none.
      await tester.tap(find.text('Box 40'));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      expect(find.byType(BannerSlot), findsNothing);
      await tester.tap(find.byKey(const Key('open-countdown')));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing);
      await leaveCountdown(tester);
      await tester.tap(find.byTooltip(Strings.solarTitle));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing);
      await tapKey(tester, 'add-card');
      expect(find.byType(BannerSlot), findsNothing);
      await back(tester);
      await back(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(find.byType(BannerSlot), findsNothing);
      await back(tester);
      expect(adsOf(services).bannersCreated, before);
    });

    testWidgets('interstitial only when leaving Countdown after a completed '
        'frame, ≥ 90 s apart, never when the frame ends', (tester) async {
      final c = FakeClock();
      resetData(cameras: [camera40()], frames: [frame('a', 20)]);
      final services = await readyServices(
        pacer: InterstitialPacer(clock: c.call),
      );
      await boot(tester, services, withClock: c);
      final ads = adsOf(services);

      // Leaving with no completed frame: none.
      await toCountdown(tester);
      await leaveCountdown(tester);
      expect(ads.interstitialsShown, 0);

      // The frame ends while on Countdown: none at that moment.
      await toCountdown(tester);
      await runFrame(tester, 'a', const Duration(seconds: 21));
      expect(find.text(Strings.closeShutter), findsOneWidget);
      expect(ads.interstitialsShown, 0, reason: 'not when the frame ends');
      await tester.pump(const Duration(seconds: 2));
      expect(ads.interstitialsShown, 0);
      await back(tester); // leave Countdown
      expect(ads.interstitialsShown, 1);
      await back(tester);

      // Another completed frame within 90 s: capped.
      c.advance(const Duration(seconds: 30));
      await toCountdown(tester);
      await runFrame(tester, 'a', const Duration(seconds: 21));
      await leaveCountdown(tester);
      expect(ads.interstitialsShown, 1, reason: '< 90 s');

      // Later, with a new completed frame: allowed again.
      c.advance(const Duration(seconds: 60));
      await toCountdown(tester);
      await leaveCountdown(tester);
      expect(ads.interstitialsShown, 2);

      // No new completed frame since the last break: none.
      c.advance(const Duration(seconds: 120));
      await toCountdown(tester);
      await leaveCountdown(tester);
      expect(ads.interstitialsShown, 2);
    });

    testWidgets('no interstitial while a frame is running', (tester) async {
      final c = FakeClock();
      resetData(
        cameras: [camera40()],
        frames: [frame('a', 20), frame('b', 600)],
      );
      final services = await readyServices(
        pacer: InterstitialPacer(clock: c.call),
      );
      await boot(tester, services, withClock: c);
      await toCountdown(tester);
      await runFrame(tester, 'a', const Duration(seconds: 21));
      await tester.tap(find.byKey(const Key('start-b')));
      await tester.pump();
      await back(tester);
      expect(adsOf(services).interstitialsShown, 0);
      await back(tester);
    });

    testWidgets('no interstitial when leaving Designer, Exposure, Films, '
        'Solargraphy or Settings', (tester) async {
      resetData(cameras: [camera40()], films: [film()]);
      final services = await readyServices();
      await boot(tester, services);
      await tapKey(tester, 'design-camera');
      await back(tester);
      await tester.tap(find.text('Box 40'));
      await tester.pumpAndSettle();
      await back(tester);
      for (final tip in [
        Strings.filmsTitle,
        Strings.solarTitle,
        Strings.settingsTitle,
      ]) {
        await tester.tap(find.byTooltip(tip));
        await tester.pumpAndSettle();
        await back(tester);
      }
      expect(adsOf(services).interstitialsShown, 0);
    });
  });

  group('accidental clicks: ≥ 32 dp and a divider between banner and every '
      'tappable at every 10 dp of scroll', () {
    final manyCameras = [
      for (var i = 0; i < 12; i++) camera50(id: 'c$i', name: 'Camera $i'),
    ];
    final manyFilms = [
      for (var i = 0; i < 14; i++)
        film(
          id: 'f$i',
          name: 'Film $i',
          r: i.isEven ? const Reciprocity.power(1.3) : const Reciprocity.none(),
        ),
    ];

    for (final small in [false, true]) {
      final tag = small ? ' at 320 × 640 dp, 1.3× text' : '';

      testWidgets('Cameras, empty$tag', (tester) async {
        if (small) setPhone(tester, const Size(320, 640));
        resetData();
        await boot(tester, await readyServices());
        await back(tester); // Designer opens first with no camera
        await expectBannerClearWhileScrolling(tester);
      });

      testWidgets('Cameras, long list$tag', (tester) async {
        if (small) setPhone(tester, const Size(320, 640));
        resetData(cameras: manyCameras);
        await boot(tester, await readyServices());
        await expectBannerClearWhileScrolling(tester);
      });

      testWidgets('Designer$tag', (tester) async {
        if (small) setPhone(tester, const Size(320, 640));
        resetData(cameras: manyCameras);
        await boot(tester, await readyServices());
        await tapKey(tester, 'design-camera');
        await expectBannerClearWhileScrolling(tester);
        // Measured mode adds a field.
        tester.state<ScrollableState>(mainList()).position.jumpTo(0);
        await tester.pumpAndSettle();
        await tapFinder(tester, find.text(Strings.modeMeasured));
        await expectBannerClearWhileScrolling(tester);
      });

      testWidgets('Films, empty$tag', (tester) async {
        if (small) setPhone(tester, const Size(320, 640));
        resetData(cameras: manyCameras);
        await boot(tester, await readyServices());
        await tester.tap(find.byTooltip(Strings.filmsTitle));
        await tester.pumpAndSettle();
        await expectBannerClearWhileScrolling(tester);
      });

      testWidgets('Films, long$tag', (tester) async {
        if (small) setPhone(tester, const Size(320, 640));
        resetData(cameras: manyCameras, films: manyFilms);
        await boot(tester, await readyServices());
        await tester.tap(find.byTooltip(Strings.filmsTitle));
        await tester.pumpAndSettle();
        await expectBannerClearWhileScrolling(tester);
      });
    }
  });
}
