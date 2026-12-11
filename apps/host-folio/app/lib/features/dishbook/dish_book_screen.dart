import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';

/// Screen 8: every dish, its notes and who had it when.
class DishBookScreen extends StatelessWidget {
  const DishBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final dishes = c.dishesSorted;
    if (dishes.isEmpty) {
      return const Center(
        child: EmptyState(glyph: 'note', text: Strings.noDishes),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(HfSpace.m, 0, HfSpace.m, HfSpace.xl),
      children: [
        for (final d in dishes)
          Card(
            child: ListTile(
              title: Text(
                d.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(_servedLine(c, d.key)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DishScreen(dishKey: d.key),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _servedLine(FolioController c, String key) {
  final dinners = c.dinnersWithDish(key);
  if (dinners.isEmpty) return Strings.notServedYet;
  return Strings.dateLong(dinners.first.date);
}

class DishScreen extends StatefulWidget {
  const DishScreen({super.key, required this.dishKey});

  final String dishKey;

  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> {
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(
      text: FolioScope.read(context).folio.dishes[widget.dishKey]?.notes ?? '',
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final dish = c.folio.dishes[widget.dishKey];
    if (dish == null) return const Scaffold();
    final dinners = c.dinnersWithDish(dish.key);
    return Scaffold(
      appBar: AppBar(title: Text(dish.name)),
      body: ListView(
        padding: const EdgeInsets.all(HfSpace.m),
        children: [
          TextField(
            controller: _notes,
            maxLines: null,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: Strings.dishNotesLabel,
              hintText: Strings.dishNotesHint,
            ),
            onChanged: (v) => c.updateDish(dish.copyWith(notes: v)),
          ),
          const SectionLabel(Strings.whoHadIt),
          if (dinners.isEmpty) const Text(Strings.notServedYet),
          for (final d in dinners)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: HfSpace.xs),
              child: Text(
                Strings.servedOn(
                  Strings.dateLong(d.date),
                  [
                    for (final g in d.guestIds)
                      if (c.folio.guests[g] != null) c.folio.guests[g]!.name,
                  ].join(', '),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
