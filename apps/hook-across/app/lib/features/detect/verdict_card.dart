import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../engine/engine.dart';

/// The detector's verdict with its evidence chips.
class VerdictCard extends StatelessWidget {
  const VerdictCard({super.key, required this.detection});

  final Detection detection;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final d = detection;
    final unsure =
        d.kind == VerdictKind.mixed || d.kind == VerdictKind.cantTell;
    return Card(
      key: const Key('verdict-card'),
      color: unsure ? scheme.tertiaryContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  unsure ? Icons.help_outline : Icons.fact_check_outlined,
                  color: unsure
                      ? scheme.onTertiaryContainer
                      : scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Strings.verdictTitle(d.kind),
                    key: const Key('verdict-title'),
                    style: text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (d.kind == VerdictKind.cantTell)
              Text(
                Strings.onlyShared(hitList(d.sharedHits)),
                key: const Key('verdict-evidence'),
              )
            else if (d.kind == VerdictKind.mixed)
              Text(
                Strings.mixedSides(hitList(d.usHits), hitList(d.ukHits)),
                key: const Key('verdict-evidence'),
              )
            else ...[
              Text(Strings.evidenceIntro(d.kind)),
              const SizedBox(height: 6),
              Semantics(
                label: hitList(d.evidence),
                child: ExcludeSemantics(
                  child: Wrap(
                    key: const Key('verdict-evidence'),
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final h in d.evidence)
                        _EvidenceChip(label: h.toString()),
                    ],
                  ),
                ),
              ),
            ],
            if (d.conflicts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                Strings.conflicts(hitList(d.conflicts)),
                key: const Key('verdict-conflicts'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A read-only chip (not tappable).
class _EvidenceChip extends StatelessWidget {
  const _EvidenceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
