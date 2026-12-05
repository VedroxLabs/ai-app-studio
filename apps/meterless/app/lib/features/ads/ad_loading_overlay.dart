import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';

/// Full-screen "Loading ad…" state with Cancel, shown while an opt-in
/// rewarded ad loads. It covers the whole screen (AppBar included), so the
/// game cannot move on under the ad and a reward is never lost. Screens
/// treat system back as Cancel while it is up.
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
                      Strings.loadingAd,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      key: const Key('cancel-ad'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(88, 48),
                      ),
                      onPressed: onCancel,
                      child: const Text(Strings.cancel),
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
