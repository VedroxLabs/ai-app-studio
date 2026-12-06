import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../storage/models.dart';
import 'solar_card_editor.dart';

/// Long-exposure log. No ads on this screen.
class SolargraphyScreen extends StatelessWidget {
  const SolargraphyScreen({super.key, required this.scope});

  final AppScope scope;

  Future<void> _edit(BuildContext context, [SolarCard? card]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SolarCardEditor(scope: scope, card: card),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.solarTitle)),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final cards = scope.store.solarCards;
          return ListView(
            key: const Key('solar-list'),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.secondary,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Theme.of(context).colorScheme.onSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          Strings.sunLine,
                          key: const Key('sun-line'),
                          style: t.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (cards.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 24, 12, 0),
                  child: Text(Strings.emptySolar, textAlign: TextAlign.center),
                ),
              for (final c in cards)
                Card(
                  key: ValueKey(c.id),
                  child: ListTile(
                    key: Key('solar-${c.id}'),
                    title: Text(c.label),
                    subtitle: Text(
                      [
                        Strings.cardDates(
                          Strings.date(c.start),
                          c.end == null ? null : Strings.date(c.end!),
                        ),
                        if (c.place.isNotEmpty) c.place,
                        if (c.note.isNotEmpty) c.note,
                        if (c.reminder && scope.reminders.isAvailable)
                          Strings.reminderOn,
                      ].join('\n'),
                    ),
                    isThreeLine: true,
                    onTap: () => _edit(context, c),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final full = scope.store.solarCards.length >= maxSolarCards;
          return PinnedBar(
            message: full ? Strings.solarFull : null,
            child: FilledButton.icon(
              key: const Key('add-card'),
              onPressed: full ? null : () => _edit(context),
              icon: const Icon(Icons.add),
              label: const Text(Strings.addCard),
            ),
          );
        },
      ),
    );
  }
}
