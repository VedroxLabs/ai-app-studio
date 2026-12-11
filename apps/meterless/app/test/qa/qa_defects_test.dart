// QA attempt 1 defects 1, 5 and 6, kept as regression tests.
//
// Defect 1 (from QA's defect_spot_honesty_test.dart): the player must never
// sit through a rewarded ad that grants nothing. QA's original asserted that
// the shutter tap went through ("2 / 12"); the fix blocks the shutter with a
// modal "Loading ad…" overlay instead (QA's report lists "or the shutter is
// blocked" as an accepted fix), so this version expects frame 1 to stay put
// and the reading to arrive on it. The core assertion is unchanged.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/audio/sfx.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> heldAds() async {
    final ads = FakeAdsService()..holdRewardedLoad = true;
    await ads.initialize();
    return ads;
  }

  Future<void> startR7(WidgetTester tester, FakeAdsService ads) async {
    final ctx = await makeCtx(ads: ads);
    await pumpOverHome(
      tester,
      ctx,
      ShootScreen(ctx: ctx, roll: content.roll(7)),
    );
    await pumpFor(tester, ShootScreen.filmCardTime);
  }

  testWidgets(
    'Spot meter honesty: pressing the shutter while the ad loads must not '
    'leave the player watching an ad that grants nothing',
    (tester) async {
      final ads = await heldAds();
      await startR7(tester, ads);
      await tapRewarded(tester, find.byKey(const Key('spot-meter')));
      expect(ads.isRewardedLoadPending, isTrue);
      expect(find.byKey(const Key('ad-loading')), findsOneWidget);
      expect(find.text('Loading ad…'), findsOneWidget);
      // The overlay blocks the shutter and the dials.
      await tester.tap(
        find.byKey(const Key('shutter-button')),
        warnIfMissed: false,
      );
      await tester.tap(
        find.byKey(const Key('aperture-plus')),
        warnIfMissed: false,
      );
      await pumpFor(tester, const Duration(milliseconds: 500));
      expect(find.text('1 / 12'), findsOneWidget);
      expect(find.text('f/8'), findsOneWidget);
      ads.completeRewardedLoad();
      await pumpFor(tester, const Duration(milliseconds: 300));
      final rewardedForNothing =
          ads.rewardedShown == 1 &&
          find.byKey(const Key('spot-reading')).evaluate().isEmpty &&
          find.text('2 left this roll').evaluate().isNotEmpty;
      expect(rewardedForNothing, isFalse);
      expect(ads.rewardedShown, 1);
      expect(find.byKey(const Key('spot-reading')), findsOneWidget);
      expect(find.text('1 left this roll'), findsOneWidget);
      expect(find.byKey(const Key('ad-loading')), findsNothing);
    },
  );

  testWidgets('Spot meter: Cancel discards the late ad; nothing is used', (
    tester,
  ) async {
    final ads = await heldAds();
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
    expect(find.text('2 left this roll'), findsOneWidget);
    // Shooting works again.
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(find.text('2 / 12'), findsOneWidget);
  });

  testWidgets('Spot meter: system back while loading acts as Cancel', (
    tester,
  ) async {
    final ads = await heldAds();
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    await tester.binding.handlePopRoute();
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text('Leave this roll?'), findsNothing);
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(ads.rewardedShown, 0);
  });

  testWidgets('Re-shoot shows the loading overlay too (defect 5)', (
    tester,
  ) async {
    final ads = await heldAds();
    final ctx = await makeCtx(ads: ads);
    await pumpSheet(tester, ctx, finishedSession(content.roll(1)));
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text('Re-shoot frame 1'), findsOneWidget);
  });

  testWidgets('audio setup failures are caught (defect 6)', (tester) async {
    // No audio plugin in the test host, so every player call (init, create,
    // setPlayerMode, setReleaseMode, play) fails with MissingPluginException.
    // The setup runs inside the try in sfx.dart, so nothing escapes as an
    // unhandled async error, which would fail this test. Only the plugin's
    // global event stream is stubbed (its subscription is plugin-internal,
    // not our code).
    const events = MethodChannel('xyz.luan/audioplayers.global/events');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      events,
      (_) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        events,
        null,
      ),
    );
    final sfx = AudioSfx(enabled: () => true);
    sfx
      ..shutter()
      ..advance()
      ..develop();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
