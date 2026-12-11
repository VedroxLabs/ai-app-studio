import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/models.dart';
import '../guard/guard.dart';
import 'dinner_screen.dart';

/// Screen 2: upcoming and past dinners.
class DinnersScreen extends StatelessWidget {
  const DinnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final upcoming = c.upcoming;
    final past = c.past;
    return ListView(
      padding: const EdgeInsets.fromLTRB(HfSpace.m, 0, HfSpace.m, 96),
      children: [
        if (c.folio.hasSample)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(HfSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(Strings.sampleBanner),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: c.removeSample,
                      child: const Text(Strings.removeSample),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (upcoming.isEmpty && past.isEmpty)
          const EmptyState(glyph: 'dinner', text: Strings.noDinners),
        if (upcoming.isNotEmpty) ...[
          const SectionLabel(Strings.upcoming),
          for (final d in upcoming) _DinnerTile(dinner: d),
        ],
        if (past.isNotEmpty) ...[
          const SectionLabel(Strings.past),
          for (final d in past) _DinnerTile(dinner: d),
        ],
      ],
    );
  }
}

class _DinnerTile extends StatelessWidget {
  const _DinnerTile({required this.dinner});

  final Dinner dinner;

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final notes = activeNoteCount(c.folio, dinner, today: c.today);
    final scheme = Theme.of(context).colorScheme;
    final title = dinner.occasion.trim().isEmpty
        ? Strings.untitledDinner
        : dinner.occasion.trim();
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: HfSpace.m,
          vertical: HfSpace.xs,
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          '${Strings.dateLong(dinner.date)} · '
          '${Strings.guestCount(dinner.guestIds.length)}',
        ),
        trailing: notes == 0
            ? null
            : Chip(
                avatar: Glyph('note', size: 16, color: scheme.secondary),
                label: Text(Strings.noteBadge(notes)),
                visualDensity: VisualDensity.compact,
              ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DinnerScreen(dinnerId: dinner.id),
          ),
        ),
      ),
    );
  }
}
