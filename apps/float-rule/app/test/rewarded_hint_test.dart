import 'package:float_rule/features/ads/rewarded_hint.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/testing.dart';

class SilentAds extends FakeAdsService {
  @override
  Future<void> showRewarded({required void Function() onReward}) async {}
}

void main() {
  testWidgets('ads not ready: unavailable at once', (tester) async {
    var rewards = 0;
    final outcome = await requestRewarded(
      FakeAdsService(),
      onReward: () => rewards++,
    );
    expect(outcome, RewardedOutcome.unavailable);
    expect(rewards, 0);
  });

  testWidgets('reward earned: rewarded', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    var rewards = 0;
    final outcome = await requestRewarded(ads, onReward: () => rewards++);
    expect(outcome, RewardedOutcome.rewarded);
    expect(rewards, 1);
  });

  testWidgets('no ad within the timeout: unavailable', (tester) async {
    final ads = SilentAds();
    await ads.initialize();
    RewardedOutcome? outcome;
    requestRewarded(ads, onReward: () {}).then((o) => outcome = o);
    await tester.pump(const Duration(seconds: 9));
    expect(outcome, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(outcome, RewardedOutcome.unavailable);
  });

  testWidgets('ad shown then closed without reward: closed, no message', (
    tester,
  ) async {
    final ads = SilentAds();
    await ads.initialize();
    RewardedOutcome? outcome;
    requestRewarded(ads, onReward: () {}).then((o) => outcome = o);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    // Watching takes longer than the load timeout: still not "unavailable".
    await tester.pump(const Duration(seconds: 30));
    expect(outcome, isNull);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(outcome, RewardedOutcome.closed);
  });
}
