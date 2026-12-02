import 'package:float_rule/features/ads/rewarded_hint.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/testing.dart';

class ThrowingAds extends FakeAdsService {
  @override
  Future<RewardedResult> showRewarded({
    required void Function() onReward,
  }) async => throw StateError('platform channel gone');
}

void main() {
  testWidgets('ads not ready: unavailable at once, SDK not asked', (
    tester,
  ) async {
    var rewards = 0;
    final ads = FakeAdsService();
    final outcome = await requestRewarded(ads, onReward: () => rewards++);
    expect(outcome, RewardedResult.unavailable);
    expect(rewards, 0);
    expect(ads.rewardedRequests, 0);
  });

  testWidgets('reward earned: rewarded', (tester) async {
    final ads = FakeAdsService();
    await ads.initialize();
    var rewards = 0;
    final outcome = await requestRewarded(ads, onReward: () => rewards++);
    expect(outcome, RewardedResult.rewarded);
    expect(rewards, 1);
  });

  testWidgets('no fill / load failure: unavailable', (tester) async {
    final ads = FakeAdsService()..rewardedResult = RewardedResult.unavailable;
    await ads.initialize();
    var rewards = 0;
    final outcome = await requestRewarded(ads, onReward: () => rewards++);
    expect(outcome, RewardedResult.unavailable);
    expect(rewards, 0);
  });

  testWidgets('ad shown then closed without reward: notRewarded', (
    tester,
  ) async {
    final ads = FakeAdsService()..rewardedResult = RewardedResult.notRewarded;
    await ads.initialize();
    var rewards = 0;
    final outcome = await requestRewarded(ads, onReward: () => rewards++);
    expect(outcome, RewardedResult.notRewarded);
    expect(rewards, 0);
  });

  testWidgets('notification shade (lifecycle change) does not change the '
      'outcome', (tester) async {
    final ads = FakeAdsService()..rewardedResult = RewardedResult.unavailable;
    await ads.initialize();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    final outcome = await requestRewarded(ads, onReward: () {});
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(outcome, RewardedResult.unavailable);
  });

  testWidgets('unexpected error: unavailable, never throws', (tester) async {
    final ads = ThrowingAds();
    await ads.initialize();
    final outcome = await requestRewarded(ads, onReward: () {});
    expect(outcome, RewardedResult.unavailable);
  });
}
