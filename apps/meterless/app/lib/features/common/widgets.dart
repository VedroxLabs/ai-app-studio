import 'package:material_ui/material_ui.dart';

import '../../theme/mt_palette.dart';

String starString(int stars) => '★' * stars + '☆' * (3 - stars);

/// Stars as text, with a spoken label (never colour alone).
class StarsText extends StatelessWidget {
  const StarsText(this.stars, {super.key, this.style});
  final int stars;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    excludeSemantics: true,
    child: Text(starString(stars), style: style),
  );
}

/// Small outlined label: film, camera, dial step.
class InfoChip extends StatelessWidget {
  const InfoChip(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      border: Border.all(color: MtPalette.ink.withValues(alpha: 0.5)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(text, style: Theme.of(context).textTheme.labelMedium),
  );
}
