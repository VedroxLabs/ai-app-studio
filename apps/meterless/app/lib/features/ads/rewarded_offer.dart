import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';

/// Discloses the reward before every opt-in rewarded ad (AdMob rewarded
/// policy): what the player gets, with explicit "Watch ad" / "Not now".
/// Returns true only if the player chose "Watch ad". "Not now", back or a
/// tap outside spend nothing and show no ad.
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
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                TextButton(
                  key: const Key('not-now'),
                  style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: () => Navigator.of(c).pop(false),
                  child: const Text(Strings.notNow),
                ),
                FilledButton.icon(
                  key: const Key('watch-ad'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 48),
                  ),
                  icon: const Icon(Icons.ondemand_video),
                  onPressed: () => Navigator.of(c).pop(true),
                  label: const Text(Strings.watchAd),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
  return watch == true;
}
