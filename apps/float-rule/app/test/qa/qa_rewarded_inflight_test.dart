// QA gate (float-rule, attempt 5): one rewarded request at a time.
//
// A rewarded ad can take up to 10 s to load (studio_core timeout). While a
// request is in flight, tapping Hint again must not start a second request,
// or two full-screen ads can load and show back to back. Once the first
// request ends, a new opt-in request is allowed again.
import 'dart:async';

import 'package:float_rule/app/float_rule_app.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

/// Rewarded requests stay pending until the test completes them.
class SlowRewardedAds extends FakeAdsService {
  final pending = <Completer<RewardedResult>>[];

  @override
  Future<RewardedResult> showRewarded({required void Function() onReward}) {
    rewardedRequests++;
    final c = Completer<RewardedResult>();
    pending.add(c);
    return c.future;
  }
}

void main() {
  testWidgets('Hint during a pending rewarded request starts no second one', (
    tester,
  ) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'float_rule.hints': 0,
      'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
    });
    final ads = SlowRewardedAds();
    await ads.initialize();
    await tester.pumpWidget(
      FloatRuleApp(
        services: StudioServices(
          consent: FakeConsentService(),
          ads: ads,
          analytics: RecordingAnalyticsService(),
          session: FakeSessionTracker(firstSession: false),
          privacyPolicyUrl: 'https://example.com/privacy',
        ),
        store: await ProgressStore.load(),
        catalog: loadCatalogFromDisk(),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> frames([int n = 5]) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.byKey(const Key('play')));
    await frames();
    await tester.tap(find.byKey(const Key('hint')));
    await frames();
    await tester.tap(find.byKey(const Key('watch-ad')));
    await frames();
    expect(ads.rewardedRequests, 1);

    // The player sees nothing happen yet and taps Hint again.
    await tester.tap(find.byKey(const Key('hint')), warnIfMissed: false);
    await frames();
    if (find.byKey(const Key('watch-ad')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('watch-ad')));
      await frames();
    }
    expect(ads.rewardedRequests, 1, reason: 'second request while loading');

    // After the first request ends (no fill), a new request is allowed.
    ads.pending.single.complete(RewardedResult.unavailable);
    await frames(10);
    await tester.tap(find.byKey(const Key('hint')));
    await frames();
    expect(find.byKey(const Key('watch-ad')), findsOneWidget);
  });
}
