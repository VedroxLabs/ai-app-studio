import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';

/// Discloses the reward before every opt-in rewarded ad ("Watch a short ad
/// to …") with "Watch ad" / "Not now" of equal size, 32 dp apart. True only
/// for "Watch ad"; "Not now", back or a tap outside load no ad.
Future<bool> showRewardedOffer(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final watch = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) {
      final insets = MediaQuery.paddingOf(c);
      return SingleChildScrollView(
        key: const Key('rewarded-offer'),
        padding: EdgeInsets.fromLTRB(
          24 + insets.left,
          0,
          24 + insets.right,
          24 + insets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(body),
            const SizedBox(height: 24),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 160,
                    child: OutlinedButton(
                      key: const Key('not-now'),
                      onPressed: () => Navigator.of(c).pop(false),
                      child: const Text(Strings.notNow),
                    ),
                  ),
                  const SizedBox(width: offerButtonGap),
                  SizedBox(
                    width: 160,
                    child: FilledButton.icon(
                      key: const Key('watch-ad'),
                      icon: const Icon(Icons.ondemand_video),
                      onPressed: () => Navigator.of(c).pop(true),
                      label: const Text(Strings.watchAd),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
  return watch == true;
}

/// Space between the two offer buttons (spec: >= 32 dp).
const double offerButtonGap = 32;

enum RewardedOutcome { declined, granted, notGranted, unavailable }

/// Opt-in rewarded request. Never throws; any error reads as unavailable.
Future<RewardedResult> requestRewarded(
  AdsService ads, {
  required void Function() onReward,
}) async {
  if (!ads.isReady) return RewardedResult.unavailable;
  try {
    return await ads.showRewarded(onReward: onReward);
  } catch (_) {
    return RewardedResult.unavailable;
  }
}

/// The whole opt-in flow: offer sheet, then (only after "Watch ad") a
/// "Loading ad…" dialog with Cancel while the ad loads (the service also
/// times the load out), then the result. "No ad right now" when nothing
/// could be shown; never a penalty. The reward is only the thing the offer
/// names; nothing is stored and no currency exists.
Future<RewardedOutcome> runRewarded(
  BuildContext context, {
  required AdsService ads,
  required String title,
  required String body,
}) async {
  final watch = await showRewardedOffer(context, title: title, body: body);
  if (!watch || !context.mounted) return RewardedOutcome.declined;
  final nav = Navigator.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  var loadingOpen = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ads.cancelRewarded();
      },
      child: AlertDialog(
        key: const Key('ad-loading'),
        content: const Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Flexible(child: Text(Strings.loadingAd)),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('cancel-ad'),
            onPressed: ads.cancelRewarded,
            child: const Text(Strings.cancel),
          ),
        ],
      ),
    ),
  ).whenComplete(() => loadingOpen = false);
  var earned = false;
  final result = await requestRewarded(ads, onReward: () => earned = true);
  if (loadingOpen) nav.pop();
  if (earned) return RewardedOutcome.granted;
  if (result == RewardedResult.unavailable) {
    messenger?.showSnackBar(const SnackBar(content: Text(Strings.noAdNow)));
    return RewardedOutcome.unavailable;
  }
  return RewardedOutcome.notGranted;
}
