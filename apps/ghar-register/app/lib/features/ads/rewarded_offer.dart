import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';

/// States the reward before every opt-in rewarded ad (GR-6, AdMob rewarded
/// policy), with explicit "Watch ad" / "Not now". Returns true only for
/// "Watch ad"; "Not now", back or a scrim tap make no ad request.
Future<bool> showRewardedOffer(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final s = context.s;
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
                  onPressed: () => Navigator.of(c).pop(false),
                  child: Text(s.notNow),
                ),
                FilledButton.icon(
                  key: const Key('watch-ad'),
                  icon: const Icon(Icons.ondemand_video),
                  onPressed: () => Navigator.of(c).pop(true),
                  label: Text(s.watchAd),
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

/// "Loading ad…" with Cancel over the Settings content while an opt-in
/// rewarded ad loads. The load itself times out in studio_core.
class AdLoadingOverlay extends StatelessWidget {
  const AdLoadingOverlay({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0x99000000)),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              key: const Key('ad-loading'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      context.s.loadingAd,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      key: const Key('cancel-ad'),
                      onPressed: onCancel,
                      child: Text(context.s.cancel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
