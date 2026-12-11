// QA: ad placement across a whole session, driven through the real app
// shell (MeterlessApp) and the UI only. First session: no ad of any kind
// anywhere. Later sessions: banners only on Home, Rolls and Field notes;
// interstitials only when leaving the Contact sheet.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/app/meterless_app.dart';
import 'package:meterless/features/audio/sfx.dart';
import 'package:meterless/features/progress/progress_store.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  late DateTime now;

  Future<FakeAdsService> pumpApp(
    WidgetTester tester, {
    required bool firstSession,
  }) async {
    tester.view.physicalSize = const Size(360, 760) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
    final services = StudioServices(
      consent: FakeConsentService(),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: firstSession),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    await tester.pumpWidget(
      MeterlessApp(
        services: services,
        store: await ProgressStore.load(),
        content: content,
        sfx: const SilentSfx(),
        clock: () => DateTime(2026, 12, 5, 9),
      ),
    );
    await StudioBootstrap(services).run();
    await pumpFor(tester, const Duration(milliseconds: 500));
    return ads;
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await pumpFor(tester, const Duration(milliseconds: 800));
  }

  Future<void> open(WidgetTester tester, String key) =>
      tapAndWait(tester, find.byKey(Key(key)), const Duration(seconds: 1));

  bool bannerVisible(WidgetTester tester) {
    final area = find.byKey(ContentBanner.areaKey);
    if (area.evaluate().isEmpty) return false;
    return tester.getSize(area).height > 0;
  }

  /// Shoots R1 perfectly through the UI (f/16 1/500 is Perfect on every R1
  /// frame: all are clear front-lit on Colour Neg 400).
  Future<void> shootRoll1(WidgetTester tester) async {
    await open(tester, 'load-film');
    expect(find.byType(ShootScreen), findsOneWidget);
    await pumpFor(tester, ShootScreen.filmCardTime);
    // f/8 → f/16: two full stops; 1/60 → 1/500: three.
    for (var i = 0; i < 2; i++) {
      await tapAndWait(tester, find.byKey(const Key('aperture-plus')));
    }
    for (var i = 0; i < 3; i++) {
      await tapAndWait(tester, find.byKey(const Key('shutter-plus')));
    }
    expect(find.text('f/16'), findsOneWidget);
    expect(find.text('1/500'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byType(ContentBanner), findsNothing, reason: 'Shoot');
      await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    }
    await pumpFor(tester, ContactSheetScreen.developTime);
    expect(find.byType(ContactSheetScreen), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing, reason: 'Sheet');
  }

  setUp(() {
    freshPrefs();
    now = DateTime(2026, 12, 5, 10);
  });

  testWidgets('first session: no ad anywhere, whole journey', (tester) async {
    final ads = await pumpApp(tester, firstSession: true);
    expect(ads.isReady, isTrue);
    for (final k in ['all-rolls', 'field-notes', 'open-settings']) {
      await open(tester, k);
      if (find.byType(ListView).evaluate().isNotEmpty) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
        await pumpFor(tester, const Duration(milliseconds: 300));
      }
      expect(bannerVisible(tester), isFalse, reason: k);
      await back(tester);
    }
    await shootRoll1(tester);
    expect(find.text('4 of 4 keepers'), findsOneWidget);
    now = now.add(const Duration(minutes: 10));
    await tester.scrollUntilVisible(find.byKey(const Key('next-roll')), 200);
    await open(tester, 'next-roll');
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
    expect(ads.rewardedRequests, 0);
    expect(bannerVisible(tester), isFalse);
  });

  testWidgets('later session: banners only on Home, Rolls, Field notes; '
      'one interstitial when leaving the sheet', (tester) async {
    final ads = await pumpApp(tester, firstSession: false);
    expect(find.byType(ContentBanner), findsOneWidget, reason: 'Home');
    for (final k in ['all-rolls', 'field-notes']) {
      await open(tester, k);
      // The banner sits at the end of the list (lazy): scroll to it.
      await tester.scrollUntilVisible(
        find.byType(ContentBanner),
        500,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byType(ContentBanner), findsOneWidget, reason: k);
      await back(tester);
    }
    await open(tester, 'open-settings');
    expect(find.byType(ContentBanner), findsNothing, reason: 'Settings');
    await back(tester);
    final interstitialsBefore = ads.interstitialsShown;
    now = now.add(const Duration(minutes: 10));
    await shootRoll1(tester);
    expect(
      ads.interstitialsShown,
      interstitialsBefore,
      reason: 'none during the roll',
    );
    await tester.scrollUntilVisible(find.byKey(const Key('sheet-home')), 200);
    await open(tester, 'sheet-home');
    expect(ads.interstitialsShown, interstitialsBefore + 1);
    expect(find.byKey(const Key('load-film')), findsOneWidget);
    expect(ads.rewardedRequests, 0, reason: 'rewarded is opt-in only');
  });

  test('R1 frames are all hit by f/16 1/500 (coach line is honest)', () {
    final r1 = content.roll(1);
    for (final f in content.framesFor(r1)) {
      expect(
        f.targetThirds(r1.film),
        setEv(apertureIndex('f/16'), shutterIndex('1/500')),
      );
    }
    expect(r1.coach, contains('f/16 at 1/500'));
  });
}
