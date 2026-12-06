import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/src/ads/rewarded_attempt.dart';
import 'package:studio_core/testing.dart';

void main() {
  group('RewardedAttempt (SDK callback state machine)', () {
    late int rewards;
    late bool ready;
    RewardedResult? result;

    RewardedAttempt start() {
      result = null;
      final a = RewardedAttempt(onReward: () => rewards++, isReady: () => ready)
        ..start();
      a.result.then((r) => result = r);
      return a;
    }

    setUp(() {
      rewards = 0;
      ready = true;
    });

    testWidgets('loaded, reward earned, dismissed: rewarded', (tester) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      a.earned();
      a.dismissed();
      await tester.pump();
      expect(result, RewardedResult.rewarded);
      expect(rewards, 1);
    });

    testWidgets('loaded, dismissed without reward: notRewarded', (
      tester,
    ) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      // Watching can take longer than the load timeout.
      await tester.pump(const Duration(minutes: 1));
      expect(result, isNull);
      a.dismissed();
      await tester.pump();
      expect(result, RewardedResult.notRewarded);
      expect(rewards, 0);
    });

    testWidgets('load failure: unavailable at once', (tester) async {
      start().loadFailed();
      await tester.pump();
      expect(result, RewardedResult.unavailable);
      expect(rewards, 0);
    });

    testWidgets('show failure: unavailable', (tester) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      a.showFailed();
      await tester.pump();
      expect(result, RewardedResult.unavailable);
    });

    testWidgets('load timeout: unavailable, and a late ad is never shown', (
      tester,
    ) async {
      final a = start();
      await tester.pump(const Duration(seconds: 9));
      expect(result, isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(result, RewardedResult.unavailable);
      expect(a.adLoaded(), isFalse, reason: 'caller must dispose it');
      await tester.pump();
      expect(result, RewardedResult.unavailable);
      expect(rewards, 0);
    });

    testWidgets('ads disabled while loading: loaded ad is refused', (
      tester,
    ) async {
      final a = start();
      ready = false; // Consent withdrawn mid-load.
      expect(a.adLoaded(), isFalse);
      await tester.pump();
      expect(result, RewardedResult.unavailable);
    });

    testWidgets('reward is paid once and a late reward is still honoured', (
      tester,
    ) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      a.dismissed();
      a.earned();
      a.earned();
      await tester.pump();
      expect(result, RewardedResult.notRewarded);
      expect(rewards, 1);
    });

    testWidgets('result completes once; later callbacks are ignored', (
      tester,
    ) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      a.earned();
      a.dismissed();
      a.showFailed();
      a.loadFailed();
      await tester.pump(const Duration(minutes: 1));
      expect(result, RewardedResult.rewarded);
      expect(a.isComplete, isTrue);
    });
    testWidgets('cancel before load: cancelled, late ad refused', (
      tester,
    ) async {
      final a = start();
      expect(a.cancel(), isTrue);
      await tester.pump();
      expect(result, RewardedResult.cancelled);
      expect(a.adLoaded(), isFalse, reason: 'caller must dispose it');
      await tester.pump(const Duration(seconds: 30));
      expect(result, RewardedResult.cancelled);
      expect(rewards, 0);
    });

    testWidgets('cancel after the ad loaded is a no-op', (tester) async {
      final a = start();
      expect(a.adLoaded(), isTrue);
      expect(a.isShowing, isTrue);
      expect(a.cancel(), isFalse);
      a.earned();
      a.dismissed();
      await tester.pump();
      expect(result, RewardedResult.rewarded);
      expect(rewards, 1);
    });

    testWidgets('cancel after timeout or failure is a no-op', (tester) async {
      final a = start();
      await tester.pump(const Duration(seconds: 11));
      expect(a.cancel(), isFalse);
      expect(result, RewardedResult.unavailable);
      final b = start();
      b.loadFailed();
      expect(b.cancel(), isFalse);
      await tester.pump();
      expect(result, RewardedResult.unavailable);
    });

    testWidgets('onSettled runs synchronously, once', (tester) async {
      final settled = <RewardedResult>[];
      final a = RewardedAttempt(
        onReward: () {},
        isReady: () => true,
        onSettled: settled.add,
      )..start();
      a.cancel();
      expect(settled, [RewardedResult.cancelled]);
      a.loadFailed();
      a.dismissed();
      expect(settled, [RewardedResult.cancelled]);
    });
  });

  group('RewardedResult', () {
    test('wasShown', () {
      expect(RewardedResult.rewarded.wasShown, isTrue);
      expect(RewardedResult.notRewarded.wasShown, isTrue);
      expect(RewardedResult.unavailable.wasShown, isFalse);
      expect(RewardedResult.cancelled.wasShown, isFalse);
    });
  });

  group('FakeAdsService.showRewarded', () {
    test('not ready: unavailable, no reward', () async {
      var rewards = 0;
      final ads = FakeAdsService();
      expect(
        await ads.showRewarded(onReward: () => rewards++),
        RewardedResult.unavailable,
      );
      expect(rewards, 0);
      expect(ads.rewardedRequests, 1);
    });

    test('ready: rewarded by default, configurable outcome', () async {
      var rewards = 0;
      final ads = FakeAdsService();
      await ads.initialize();
      expect(
        await ads.showRewarded(onReward: () => rewards++),
        RewardedResult.rewarded,
      );
      expect(rewards, 1);
      ads.rewardedResult = RewardedResult.notRewarded;
      expect(
        await ads.showRewarded(onReward: () => rewards++),
        RewardedResult.notRewarded,
      );
      ads.rewardedResult = RewardedResult.unavailable;
      expect(
        await ads.showRewarded(onReward: () => rewards++),
        RewardedResult.unavailable,
      );
      expect(rewards, 1);
    });
  });
}
