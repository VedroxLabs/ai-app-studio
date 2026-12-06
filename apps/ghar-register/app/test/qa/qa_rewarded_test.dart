// QA (attempt 1): the rewarded "year PDF" ad (GR-6) and the studio rule for
// rewarded ads: an offer sheet that states the reward, with "Watch ad" and
// "Not now", before any ad request; and leaving the screen must not let a
// late ad appear over another screen.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../helpers.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets('QA: offer sheet with Watch ad / Not now before any request', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await tapKey(tester, 'tab-settings');
    await tester.tap(find.byKey(const Key('year-pdf')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      app.ads.rewardedRequests,
      0,
      reason: 'no ad request before the user accepts an offer',
    );
    expect(find.text('Watch ad'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(
      find.textContaining('PDF'),
      findsWidgets,
      reason: 'the offer states the reward',
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(app.ads.rewardedRequests, 0);
    expect(app.pdf.made, 0);
  });

  testWidgets('QA: leaving Settings mid-load never shows the ad elsewhere', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    app.ads.holdRewardedLoad = true;
    await tapKey(tester, 'tab-settings');
    await tester.tap(find.byKey(const Key('year-pdf')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    if (find.text('Watch ad').evaluate().isNotEmpty) {
      await tester.tap(find.text('Watch ad'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(app.ads.isRewardedLoadPending, isTrue);
    await tester.tap(find.byKey(const Key('tab-aaj')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    if (app.ads.isRewardedLoadPending) app.ads.completeRewardedLoad();
    await tester.pumpAndSettle();
    expect(
      app.ads.rewardedShown,
      0,
      reason: 'a rewarded ad appeared over Aaj after the user left Settings',
    );
    expect(app.ads.isFullScreenBusy, isFalse);
    expect(app.ads.rewardedResult, RewardedResult.rewarded);
  });
}
