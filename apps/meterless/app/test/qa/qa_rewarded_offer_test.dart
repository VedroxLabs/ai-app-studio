// QA attempt 3: the rewarded offer sheet added for compliance C25/E47.
// Declining (Not now, back, tap outside) never requests an ad or spends a
// use; Watch ad then cancel / timeout / grant behaves as before; the sheet
// fits small phones with large text and a nav bar.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/features/sheet/contact_sheet_screen.dart';
import 'package:meterless/features/shoot/shoot_screen.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  Future<FakeAdsService> ready({
    bool hold = false,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final ads = FakeAdsService(rewardedLoadTimeout: timeout)
      ..holdRewardedLoad = hold;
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

  final offer = find.byKey(const Key('rewarded-offer'));

  testWidgets('Spot: Not now, then shoot; later Watch ad still works', (
    tester,
  ) async {
    final ads = await ready();
    await startR7(tester, ads);
    await tapAndWait(tester, find.byKey(const Key('spot-meter')));
    expect(offer, findsOneWidget);
    expect(find.textContaining('Watch a short ad'), findsOneWidget);
    expect(find.textContaining('2 left this roll.'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('not-now')));
    expect(offer, findsNothing);
    expect(ads.rewardedRequests, 0);
    expect(find.text('2 left this roll'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    expect(find.text('2 / 12'), findsOneWidget);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(ads.rewardedRequests, 1);
    expect(find.byKey(const Key('spot-reading')), findsOneWidget);
    // The next offer states the remaining count.
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    await tapAndWait(tester, find.byKey(const Key('spot-meter')));
    expect(find.textContaining('1 left this roll.'), findsOneWidget);
  });

  testWidgets('Spot: tap outside closes the offer; no ad, nothing spent', (
    tester,
  ) async {
    final ads = await ready();
    await startR7(tester, ads);
    await tapAndWait(tester, find.byKey(const Key('spot-meter')));
    await tester.tapAt(const Offset(20, 80));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(offer, findsNothing);
    expect(ads.rewardedRequests, 0);
    expect(find.text('2 left this roll'), findsOneWidget);
  });

  testWidgets('Spot mid-roll: back closes only the offer, no leave dialog', (
    tester,
  ) async {
    final ads = await ready();
    await startR7(tester, ads);
    await tapAndWait(tester, find.byKey(const Key('shutter-button')));
    await tapAndWait(tester, find.byKey(const Key('spot-meter')));
    await tester.binding.handlePopRoute();
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(offer, findsNothing);
    expect(find.text('Leave this roll?'), findsNothing);
    expect(find.text('2 / 12'), findsOneWidget);
    expect(ads.rewardedRequests, 0);
  });

  testWidgets('Spot: Watch ad, load times out: overlay clears, nothing spent', (
    tester,
  ) async {
    final ads = await ready(hold: true, timeout: const Duration(seconds: 2));
    await startR7(tester, ads);
    await tapRewarded(tester, find.byKey(const Key('spot-meter')));
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    await pumpFor(tester, const Duration(seconds: 3));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(find.text('No ad right now. Nothing was used.'), findsOneWidget);
    expect(find.text('2 left this roll'), findsOneWidget);
  });

  testWidgets('Re-shoot: back on the offer stays on the sheet, nothing spent', (
    tester,
  ) async {
    final ads = await ready();
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1));
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapAndWait(tester, find.byKey(const Key('frame-0')));
    expect(offer, findsOneWidget);
    expect(find.textContaining('shoot frame 1 again'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(offer, findsNothing);
    expect(find.byType(ContactSheetScreen), findsOneWidget);
    expect(ads.rewardedRequests, 0);
    expect(ads.interstitialsShown, 0, reason: 'did not leave the sheet');
    expect(s.reshootUsed, 0);
    expect(find.byKey(const Key('reshoot')), findsOneWidget);
  });

  testWidgets('Re-shoot: Watch ad then Cancel, Watch ad then grant', (
    tester,
  ) async {
    final ads = await ready(hold: true);
    final ctx = await makeCtx(ads: ads);
    final s = finishedSession(content.roll(1));
    await pumpSheet(tester, ctx, s);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    await tapAndWait(tester, find.byKey(const Key('cancel-ad')));
    expect(s.reshootUsed, 0);
    await tapAndWait(tester, find.byKey(const Key('reshoot')));
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    ads.completeRewardedLoad();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(s.reshootUsed, 1);
    expect(find.text('Re-shoot frame 1'), findsOneWidget);
    expect(ads.rewardedShown, 1);
  });

  for (final size in [const Size(320, 568), const Size(360, 640)]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('offer fits $size @ ${scale}x with a 48 dp nav bar', (
        tester,
      ) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        tester.view.padding = const FakeViewPadding(bottom: 96);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final ads = await ready();

        Future<void> checkOffer(String where) async {
          expect(offer, findsOneWidget, reason: where);
          expect(tester.takeException(), isNull, reason: where);
          for (final k in ['not-now', 'watch-ad']) {
            final f = find.byKey(Key(k));
            await tester.ensureVisible(f);
            await tester.pump();
            final r = tester.getRect(f);
            expect(r.height, greaterThanOrEqualTo(48), reason: '$where $k');
            expect(r.top, greaterThanOrEqualTo(0), reason: '$where $k');
            expect(
              r.bottom,
              lessThanOrEqualTo(size.height - 48),
              reason: '$where $k above the nav bar',
            );
          }
        }

        await startR7(tester, ads);
        await tapAndWait(tester, find.byKey(const Key('spot-meter')));
        await checkOffer('spot');
        await tapAndWait(tester, find.byKey(const Key('not-now')));

        final ctx = await makeCtx(ads: ads);
        await pumpSheet(tester, ctx, finishedSession(content.roll(1)));
        await tester.scrollUntilVisible(find.byKey(const Key('reshoot')), 200);
        await tapAndWait(tester, find.byKey(const Key('reshoot')));
        await tester.scrollUntilVisible(find.byKey(const Key('frame-0')), -200);
        await tapAndWait(tester, find.byKey(const Key('frame-0')));
        await checkOffer('re-shoot');
        await tapAndWait(tester, find.byKey(const Key('watch-ad')));
        expect(ads.rewardedRequests, 1);
      });
    }
  }
}
