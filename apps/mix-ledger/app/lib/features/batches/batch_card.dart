import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/ml_palette.dart';
import '../engine/batch.dart';
import '../engine/status.dart';

/// Status chip: colour plus its text label, always.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final BatchStatus status;

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.chipFor(status);
    return Container(
      key: const Key('status-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        Strings.status(status),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: c.foreground),
      ),
    );
  }
}

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final BathType type;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      border: Border.all(color: MlPalette.deepTeal),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      Strings.type(type),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: MlPalette.deepTeal),
    ),
  );
}

/// The batch card used on Batches and as the Detail header.
class BatchCard extends StatelessWidget {
  const BatchCard({
    super.key,
    required this.batch,
    required this.today,
    this.onTap,
  });

  final Batch batch;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final b = batch;
    final status = b.status(today);
    final cap = b.capacityCenti;
    final next = b.isDumped ? null : b.nextTimeSec();
    final content = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  b.label,
                  style: text.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: status),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TypeChip(type: b.type),
              Text(
                '${Strings.mixedOn(b.mixed)} · '
                '${Strings.ageDays(b.ageDays(today))}',
                style: text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            cap == null
                ? Strings.rolls(b.usedCenti)
                : Strings.rollsOf(b.usedCenti, cap),
            key: const Key('card-rolls'),
            style: text.bodyMedium,
          ),
          if (cap != null) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (b.usedCenti / cap).clamp(0.0, 1.0),
              color: status == BatchStatus.nearLimit
                  ? MlPalette.amber
                  : status == BatchStatus.dump
                  ? AppTheme.dumpRedBrown
                  : MlPalette.deepTeal,
              backgroundColor: MlPalette.paleSteel,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
          if (next != null) ...[
            const SizedBox(height: 6),
            Text(
              Strings.nextShort(next),
              key: const Key('card-next'),
              style: text.titleSmall?.copyWith(color: MlPalette.deepTeal),
            ),
          ],
          if (b.replenishedCentiMl > 0) ...[
            const SizedBox(height: 4),
            Text(
              Strings.replenishedTotal(b.replenishedCentiMl),
              style: text.bodySmall,
            ),
          ],
          if (b.dumpedOn != null) ...[
            const SizedBox(height: 4),
            Text(Strings.dumpedOn(b.dumpedOn!), style: text.bodySmall),
          ],
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
