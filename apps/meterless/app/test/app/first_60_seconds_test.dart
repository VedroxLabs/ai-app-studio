// AC 8: scripted first 60 seconds from a cold start, no ad anywhere in the
// first session.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/app/meterless_app.dart';
import 'package:meterless/features/audio/sfx.dart';
import 'package:meterless/features/progress/progress_store.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  testWidgets('cold start → R1 contact sheet in <= 60 s of simulated play', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    freshPrefs();
    final consent = FakeConsentService();
    final ads = FakeAdsService()..orderLog = consent.calls;
    final services = StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: true),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    final store = await ProgressStore.load();

    // The simulated clock: every pump plus the scripted player's think time.
    var elapsed = Duration.zero;
    Future<void> wait(int ms) async {
      final d = Duration(milliseconds: ms);
      await pumpFor(tester, d);
      elapsed += d;
    }

    Future<void> tap(Finder f, [int ms = 600]) async {
      await tester.tap(f);
      await wait(ms);
    }

    // Launch: UI first, consent then ads in the background (studio_core).
    await tester.pumpWidget(
      MeterlessApp(
        services: services,
        store: store,
        content: content,
        sfx: const SilentSfx(),
      ),
    );
    await StudioBootstrap(services).run();
    expect(consent.calls, ['gatherConsent', 'canRequestAds', 'ads.initialize']);
    expect(ads.isReady, isTrue, reason: 'ads are live, so the rules matter');
    await wait(500);

    // Home, no ad.
    expect(find.byKey(const Key('load-film')), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);

    // "Load film" → film card (~3 s).
    await tap(find.byKey(const Key('load-film')), 1000);
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(
      find.text('Colour Neg 400: forgiving, 1 under / 2 over'),
      findsOneWidget,
    );
    await wait(ShootScreen.filmCardTime.inMilliseconds);
    expect(find.byKey(const Key('film-card')), findsNothing);

    // Frame 1: bright front-lit street, the one coach line, dials parked.
    expect(
      find.text('Bright sun. Fast film. Try f/16 at 1/500.'),
      findsOneWidget,
    );
    expect(find.text('1 / 4'), findsOneWidget);
    expect(find.text('f/8'), findsOneWidget);
    expect(find.text('1/60'), findsOneWidget);
    await wait(4000); // reads the line
    for (var i = 0; i < 2; i++) {
      await tap(find.byKey(const Key('aperture-plus')));
    }
    for (var i = 0; i < 3; i++) {
      await tap(find.byKey(const Key('shutter-plus')));
    }
    expect(find.text('f/16'), findsOneWidget);
    expect(find.text('1/500'), findsOneWidget);
    await tap(find.byKey(const Key('shutter-button')), 700);

    // Frames 2–4 without coaching.
    for (var f = 2; f <= 4; f++) {
      expect(find.text('$f / 4'), findsOneWidget);
      expect(find.byKey(const Key('coach')), findsNothing);
      await wait(5000);
      await tap(find.byKey(const Key('shutter-button')), 700);
    }

    // Contact sheet develops (2 s) with tags and reasons, then stars.
    expect(find.byType(ContactSheetScreen), findsOneWidget);
    await wait(ContactSheetScreen.developTime.inMilliseconds);
    expect(find.text('4 of 4 keepers'), findsOneWidget);
    expect(find.text('★★★'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('tag-$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('next-roll')), findsOneWidget);

    expect(
      elapsed,
      lessThanOrEqualTo(const Duration(seconds: 60)),
      reason: 'contact sheet on screen at $elapsed',
    );

    // "Next roll": still no interstitial in the first session.
    await tapAndWait(
      tester,
      find.byKey(const Key('next-roll')),
      const Duration(seconds: 1),
    );
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(store.starsFor(1), 3);
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
    expect(ads.rewardedRequests, 0);
  });
}
