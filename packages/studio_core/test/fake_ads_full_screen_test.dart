import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// FakeAdsService mirrors GoogleAdsService's full-screen rules so apps can
/// test them.
void main() {
  late FakeAdsService ads;
  late int rewards;

  setUp(() async {
    ads = FakeAdsService();
    await ads.initialize();
    rewards = 0;
  });

  testWidgets('defaults unchanged: rewarded at once, interstitial closes', (
    tester,
  ) async {
    expect(
      await ads.showRewarded(onReward: () => rewards++),
      RewardedResult.rewarded,
    );
    expect(rewards, 1);
    expect(ads.rewardedShown, 1);
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    expect(ads.isFullScreenBusy, isFalse);
  });

  testWidgets('held load: interstitial refused while loading', (tester) async {
    ads.holdRewardedLoad = true;
    RewardedResult? result;
    ads.showRewarded(onReward: () => rewards++).then((r) => result = r);
    expect(ads.isRewardedLoadPending, isTrue);
    expect(ads.isFullScreenBusy, isTrue);
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isFalse);
    expect(ads.interstitialsShown, 0);
    ads.completeRewardedLoad();
    await tester.pump();
    expect(result, RewardedResult.rewarded);
    expect(rewards, 1);
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
  });

  testWidgets('held interstitial: rewarded unavailable until dismissed', (
    tester,
  ) async {
    ads.holdInterstitial = true;
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
    expect(ads.isInterstitialShowing, isTrue);
    expect(
      await ads.showRewarded(onReward: () => rewards++),
      RewardedResult.unavailable,
    );
    expect(ads.rewardedShown, 0);
    expect(
      await ads.maybeShowInterstitial(isFirstSession: false),
      isFalse,
      reason: 'no interstitial on top of an interstitial',
    );
    ads.dismissInterstitial();
    expect(
      await ads.showRewarded(onReward: () => rewards++),
      RewardedResult.rewarded,
    );
  });

  testWidgets('load that never completes: unavailable after the timeout; a '
      'late completion is discarded', (tester) async {
    ads.holdRewardedLoad = true;
    RewardedResult? result;
    ads.showRewarded(onReward: () => rewards++).then((r) => result = r);
    await tester.pump(const Duration(seconds: 9));
    expect(result, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(result, RewardedResult.unavailable);
    expect(ads.isFullScreenBusy, isFalse);
    ads.completeRewardedLoad();
    expect(ads.lateRewardedDiscarded, 1);
    expect(ads.rewardedShown, 0);
    expect(rewards, 0);
  });

  testWidgets('cancel mid-load: cancelled, late load discarded, '
      'interstitial allowed again', (tester) async {
    ads.holdRewardedLoad = true;
    RewardedResult? result;
    ads.showRewarded(onReward: () => rewards++).then((r) => result = r);
    expect(ads.cancelRewarded(), isTrue);
    await tester.pump();
    expect(result, RewardedResult.cancelled);
    expect(ads.isFullScreenBusy, isFalse);
    ads.completeRewardedLoad();
    expect(ads.lateRewardedDiscarded, 1);
    expect(ads.rewardedShown, 0);
    expect(rewards, 0);
    expect(await ads.maybeShowInterstitial(isFirstSession: false), isTrue);
  });

  testWidgets('cancel with nothing in flight, or after the ad showed: false', (
    tester,
  ) async {
    expect(ads.cancelRewarded(), isFalse);
    await ads.showRewarded(onReward: () => rewards++);
    expect(ads.cancelRewarded(), isFalse);
    expect(rewards, 1);
  });

  testWidgets('rewardedResult outcomes', (tester) async {
    for (final (setting, expected) in [
      (RewardedResult.notRewarded, RewardedResult.notRewarded),
      (RewardedResult.unavailable, RewardedResult.unavailable),
      (RewardedResult.cancelled, RewardedResult.cancelled),
    ]) {
      ads.rewardedResult = setting;
      expect(await ads.showRewarded(onReward: () => rewards++), expected);
    }
    expect(rewards, 0);
    expect(ads.rewardedShown, 1); // notRewarded only.
  });

  testWidgets('consent withdrawn mid-load: late load discarded', (
    tester,
  ) async {
    ads.holdRewardedLoad = true;
    RewardedResult? result;
    ads.showRewarded(onReward: () => rewards++).then((r) => result = r);
    await ads.disable();
    ads.completeRewardedLoad();
    await tester.pump();
    expect(result, RewardedResult.unavailable);
    expect(ads.lateRewardedDiscarded, 1);
    expect(rewards, 0);
  });

  testWidgets('second rewarded request while one is loading: unavailable', (
    tester,
  ) async {
    ads.holdRewardedLoad = true;
    ads.showRewarded(onReward: () => rewards++);
    expect(
      await ads.showRewarded(onReward: () => rewards++),
      RewardedResult.unavailable,
    );
    ads.completeRewardedLoad();
    expect(rewards, 1);
  });
}
