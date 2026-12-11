import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/src/ads/full_screen_coordinator.dart';
import 'package:studio_core/src/ads/rewarded_attempt.dart';

/// The production rules behind GoogleAdsService: one full-screen ad at a
/// time, plus cancel. `load` stands in for `RewardedAd.load`.
void main() {
  late bool ready;
  late FullScreenCoordinator fs;
  RewardedAttempt? pending;
  late int loads;

  void holdLoad(RewardedAttempt a) {
    loads++;
    pending = a;
  }

  setUp(() {
    ready = true;
    pending = null;
    loads = 0;
    fs = FullScreenCoordinator(isReady: () => ready);
  });

  testWidgets('idle: not busy, interstitial allowed and then released', (
    tester,
  ) async {
    expect(fs.isBusy, isFalse);
    expect(fs.tryBeginInterstitial(), isTrue);
    expect(fs.isInterstitialShowing, isTrue);
    expect(fs.isBusy, isTrue);
    fs.endInterstitial();
    expect(fs.isBusy, isFalse);
  });

  testWidgets('not ready: rewarded unavailable without load, no '
      'interstitial', (tester) async {
    ready = false;
    expect(
      await fs.requestRewarded(onReward: () {}, load: holdLoad),
      RewardedResult.unavailable,
    );
    expect(loads, 0);
    expect(fs.tryBeginInterstitial(), isFalse);
  });

  testWidgets('rewarded loading: interstitial refused until it settles', (
    tester,
  ) async {
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    expect(fs.isRewardedInFlight, isTrue);
    expect(fs.tryBeginInterstitial(), isFalse);
    pending!.loadFailed();
    expect(fs.isBusy, isFalse, reason: 'cleared synchronously');
    expect(fs.tryBeginInterstitial(), isTrue);
    await tester.pump();
    expect(result, RewardedResult.unavailable);
  });

  testWidgets('rewarded showing: interstitial refused until dismissed', (
    tester,
  ) async {
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    expect(pending!.adLoaded(), isTrue);
    await tester.pump(const Duration(minutes: 1)); // Watching.
    expect(fs.isBusy, isTrue);
    expect(fs.tryBeginInterstitial(), isFalse);
    pending!.earned();
    pending!.dismissed();
    expect(fs.isBusy, isFalse);
    expect(fs.tryBeginInterstitial(), isTrue);
    await tester.pump();
    expect(result, RewardedResult.rewarded);
  });

  testWidgets('interstitial showing: rewarded unavailable without load', (
    tester,
  ) async {
    expect(fs.tryBeginInterstitial(), isTrue);
    var rewards = 0;
    expect(
      await fs.requestRewarded(onReward: () => rewards++, load: holdLoad),
      RewardedResult.unavailable,
    );
    expect(loads, 0);
    expect(rewards, 0);
    fs.endInterstitial();
    fs.requestRewarded(onReward: () {}, load: holdLoad);
    expect(loads, 1);
    pending!.loadFailed();
  });

  testWidgets('second rewarded request while one is in flight: unavailable', (
    tester,
  ) async {
    fs.requestRewarded(onReward: () {}, load: holdLoad);
    expect(
      await fs.requestRewarded(onReward: () {}, load: holdLoad),
      RewardedResult.unavailable,
    );
    expect(loads, 1);
    pending!.loadFailed();
  });

  testWidgets('cancel while loading: cancelled, not busy, late load refused', (
    tester,
  ) async {
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    expect(fs.cancelRewarded(), isTrue);
    expect(fs.isBusy, isFalse);
    expect(pending!.adLoaded(), isFalse, reason: 'caller disposes it');
    await tester.pump();
    expect(result, RewardedResult.cancelled);
    expect(fs.tryBeginInterstitial(), isTrue);
  });

  testWidgets('cancel while showing: no-op, stays busy until dismissed', (
    tester,
  ) async {
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    expect(pending!.adLoaded(), isTrue);
    expect(fs.cancelRewarded(), isFalse);
    expect(fs.isBusy, isTrue);
    pending!.dismissed();
    await tester.pump();
    expect(result, RewardedResult.notRewarded);
  });

  testWidgets('cancel with nothing in flight: false', (tester) async {
    expect(fs.cancelRewarded(), isFalse);
  });

  testWidgets('load that never completes: unavailable after the timeout, '
      'then not busy', (tester) async {
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    await tester.pump(const Duration(seconds: 9));
    expect(result, isNull);
    expect(fs.isBusy, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(result, RewardedResult.unavailable);
    expect(fs.isBusy, isFalse);
    expect(pending!.adLoaded(), isFalse);
  });

  testWidgets('load that throws: unavailable, not busy', (tester) async {
    expect(
      await fs.requestRewarded(
        onReward: () {},
        load: (_) => throw StateError('channel'),
      ),
      RewardedResult.unavailable,
    );
    expect(fs.isBusy, isFalse);
  });

  testWidgets('custom load timeout is honoured', (tester) async {
    fs = FullScreenCoordinator(
      isReady: () => true,
      rewardedLoadTimeout: const Duration(seconds: 3),
    );
    RewardedResult? result;
    fs.requestRewarded(onReward: () {}, load: holdLoad).then((r) => result = r);
    await tester.pump(const Duration(seconds: 3));
    expect(result, RewardedResult.unavailable);
  });
}
