import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/stitch_palette.dart';

/// The Complete screen: shown over the knitted motif once the reveal ends.
class CompletePanel extends StatelessWidget {
  const CompletePanel({
    super.key,
    required this.name,
    required this.stars,
    required this.noHints,
    required this.noMistakes,
    required this.onLevels,
    required this.onNext,
  });

  final String name;
  final int stars;
  final bool noHints;
  final bool noMistakes;
  final VoidCallback onLevels;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final outline = Theme.of(context).colorScheme.outline;
    Widget fact(bool ok, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.cancel_outlined,
          size: 18,
          color: ok ? StitchPalette.valid : outline,
        ),
        const SizedBox(width: 4),
        Flexible(child: Text(label, style: text.bodyMedium)),
      ],
    );
    return Align(
      alignment: Alignment.bottomCenter,
      child: Card(
        key: const Key('complete'),
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Semantics(
                label: '$stars of 3 stars',
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var s = 1; s <= 3; s++)
                      Icon(
                        s <= stars ? Icons.star : Icons.star_border,
                        size: 36,
                        color: s <= stars ? StitchPalette.rust : outline,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 4,
                children: [
                  fact(noHints, Strings.noHints),
                  fact(noMistakes, Strings.noMistakes),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('levels'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: onLevels,
                      child: const Text(Strings.levels),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('next'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: onNext,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(Strings.next),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
