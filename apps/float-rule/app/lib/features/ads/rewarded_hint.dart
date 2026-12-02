import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:studio_core/studio_core.dart';

/// What happened to an opt-in rewarded ad request.
enum RewardedOutcome {
  /// The user earned the reward.
  rewarded,

  /// An ad showed and was closed without a reward.
  closed,

  /// No ad loaded or showed (no fill, network, consent withdrawn).
  unavailable,
}

/// Requests a rewarded ad and reports whether one actually appeared.
///
/// `AdsService.showRewarded` has no failure callback, so this watches the
/// app lifecycle: a full-screen ad takes the app out of `resumed`. If that
/// has not happened within [timeout] and no reward came, the ad is treated
/// as unavailable. [onReward] is always honoured, even if it arrives late.
Future<RewardedOutcome> requestRewarded(
  AdsService ads, {
  required void Function() onReward,
  Duration timeout = const Duration(seconds: 10),
}) async {
  if (!ads.isReady) return RewardedOutcome.unavailable;
  final done = Completer<RewardedOutcome>();
  void finish(RewardedOutcome outcome) {
    if (!done.isCompleted) done.complete(outcome);
  }

  var shown = false;
  Timer? timer;
  final listener = AppLifecycleListener(
    onStateChange: (state) {
      if (state == AppLifecycleState.resumed) {
        // Ad closed. The reward callback may land just after resume.
        if (shown) {
          Timer(
            const Duration(milliseconds: 500),
            () => finish(RewardedOutcome.closed),
          );
        }
      } else {
        shown = true;
        timer?.cancel();
      }
    },
  );
  timer = Timer(timeout, () {
    if (!shown) finish(RewardedOutcome.unavailable);
  });
  try {
    await ads.showRewarded(
      onReward: () {
        onReward();
        finish(RewardedOutcome.rewarded);
      },
    );
  } catch (_) {
    finish(RewardedOutcome.unavailable);
  }
  final outcome = await done.future;
  timer.cancel();
  listener.dispose();
  return outcome;
}
