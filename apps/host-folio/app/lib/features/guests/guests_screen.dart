import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/models.dart';
import '../seating/seating.dart';

/// Screen 7: guest memory.
class GuestsScreen extends StatefulWidget {
  const GuestsScreen({super.key});

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final q = _query.trim().toLowerCase();
    final guests = c.guestsSorted
        .where((g) => q.isEmpty || g.name.toLowerCase().contains(q))
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(HfSpace.m, 0, HfSpace.m, 96),
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: Strings.searchGuests,
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: HfSpace.s),
        if (c.folio.guests.isEmpty)
          const EmptyState(glyph: 'guests', text: Strings.noGuests),
        for (final g in guests)
          Card(
            child: ListTile(
              title: Text(
                g.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: g.avoids.isEmpty && g.likes.isEmpty
                  ? null
                  : Text(
                      [
                        if (g.likes.isNotEmpty)
                          '${Strings.likesLabel}: ${g.likes}',
                        if (g.avoids.isNotEmpty)
                          '${Strings.avoidsLabel}: ${g.avoids.join(', ')}',
                      ].join('\n'),
                    ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GuestScreen(guestId: g.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Asks for a name and creates a guest. Returns the new id.
Future<String?> addGuestFlow(BuildContext context, {bool open = true}) async {
  final controller = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text(Strings.addGuest),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: Strings.guestNameLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text(Strings.add),
        ),
      ],
    ),
  );
  controller.dispose();
  if (name == null || name.trim().isEmpty || !context.mounted) return null;
  final guest = await FolioScope.read(context).addGuest(name);
  if (open && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GuestScreen(guestId: guest.id)),
    );
  }
  return guest.id;
}

/// Choose the dinner's guests, or quick-add a name.
Future<void> pickGuestsFlow(BuildContext context, String dinnerId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PickGuestsSheet(dinnerId: dinnerId),
    );

class _PickGuestsSheet extends StatelessWidget {
  const _PickGuestsSheet({required this.dinnerId});

  final String dinnerId;

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final d = c.folio.dinners[dinnerId]!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.symmetric(horizontal: HfSpace.m),
        children: [
          Text(
            Strings.pickGuests,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt),
            title: const Text(Strings.quickAddGuest),
            onTap: () async {
              final id = await addGuestFlow(context, open: false);
              if (id != null) {
                final current = c.folio.dinners[dinnerId]!;
                await c.setGuests(dinnerId, [...current.guestIds, id]);
              }
            },
          ),
          for (final g in c.guestsSorted)
            CheckboxListTile(
              value: d.guestIds.contains(g.id),
              title: Text(g.name),
              onChanged: (on) {
                final ids = [...d.guestIds];
                if (on == true) {
                  ids.add(g.id);
                } else {
                  ids.remove(g.id);
                }
                c.setGuests(dinnerId, ids);
              },
            ),
          const SizedBox(height: HfSpace.l),
        ],
      ),
    );
  }
}

/// A guest card: name, likes, avoids, private notes and history.
class GuestScreen extends StatefulWidget {
  const GuestScreen({super.key, required this.guestId});

  final String guestId;

  @override
  State<GuestScreen> createState() => _GuestScreenState();
}

class _GuestScreenState extends State<GuestScreen> {
  late final TextEditingController _name;
  late final TextEditingController _likes;
  late final TextEditingController _notes;
  final _avoid = TextEditingController();

  @override
  void initState() {
    super.initState();
    final g = FolioScope.read(context).folio.guests[widget.guestId];
    _name = TextEditingController(text: g?.name ?? '');
    _likes = TextEditingController(text: g?.likes ?? '');
    _notes = TextEditingController(text: g?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _likes.dispose();
    _notes.dispose();
    _avoid.dispose();
    super.dispose();
  }

  void _save(Guest Function(Guest) change) {
    final c = FolioScope.read(context);
    final g = c.folio.guests[widget.guestId];
    if (g != null) c.updateGuest(change(g));
  }

  void _addAvoid() {
    final phrase = _avoid.text.trim();
    if (phrase.isEmpty) return;
    _save((g) => g.copyWith(avoids: [...g.avoids, phrase]));
    _avoid.clear();
  }

  Future<void> _delete(Guest g) async {
    final ok = await confirm(
      context,
      message: Strings.deleteGuestConfirm(g.name),
      action: Strings.delete,
    );
    if (!ok || !mounted) return;
    final c = FolioScope.read(context);
    Navigator.of(context).pop();
    await c.deleteGuest(g.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final g = c.folio.guests[widget.guestId];
    if (g == null) return const Scaffold();
    final text = Theme.of(context).textTheme;
    final dinners =
        c.folio.dinners.values.where((d) => d.guestIds.contains(g.id)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final served = <(Day, String)>[
      for (final d in dinners)
        for (final k in d.dishKeys) (d.date, c.folio.dishes[k]?.name ?? k),
    ];
    // Neighbours at the most recent dinner with a seat for this guest.
    final lastSeated = dinners.where((d) => d.seats.containsValue(g.id));
    final neighbours = <String>[];
    if (lastSeated.isNotEmpty) {
      final d = lastSeated.first;
      final seat = d.seats.entries.firstWhere((e) => e.value == g.id).key;
      for (final n in TableGeometry(d.shape, d.seatCount).neighbours(seat)) {
        final other = c.folio.guests[d.seats[n]];
        if (other != null) neighbours.add(other.name);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(g.name),
        actions: [
          IconButton(
            tooltip: Strings.deleteGuest,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(g),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HfSpace.m),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: Strings.guestNameLabel,
            ),
            onChanged: (v) {
              if (v.trim().isNotEmpty) {
                _save((g) => g.copyWith(name: tidyName(v)));
              }
            },
          ),
          const SizedBox(height: HfSpace.m),
          TextField(
            controller: _likes,
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            decoration: const InputDecoration(labelText: Strings.likesLabel),
            onChanged: (v) => _save((g) => g.copyWith(likes: v)),
          ),
          const SectionLabel(Strings.avoidsLabel),
          Wrap(
            spacing: HfSpace.s,
            runSpacing: HfSpace.xs,
            children: [
              for (final a in g.avoids)
                InputChip(
                  label: Text(a),
                  deleteButtonTooltipMessage: Strings.removeAvoid(a),
                  onDeleted: () => _save(
                    (g) => g.copyWith(
                      avoids: g.avoids.where((x) => x != a).toList(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: HfSpace.s),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _avoid,
                  decoration: const InputDecoration(
                    labelText: Strings.avoidsLabel,
                    helperText: Strings.avoidsHelper,
                    helperMaxLines: 2,
                  ),
                  onSubmitted: (_) => _addAvoid(),
                ),
              ),
              const SizedBox(width: HfSpace.s),
              TextButton(
                onPressed: _addAvoid,
                child: const Text(Strings.addAvoid),
              ),
            ],
          ),
          const SizedBox(height: HfSpace.m),
          TextField(
            controller: _notes,
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: Strings.notesLabel,
              helperText: Strings.notesHelper,
              helperMaxLines: 2,
            ),
            onChanged: (v) => _save((g) => g.copyWith(notes: v)),
          ),
          const SectionLabel(Strings.historyLabel),
          if (dinners.isEmpty)
            Text(Strings.noHistory, style: text.bodyMedium)
          else ...[
            Text(Strings.dinnersAttended, style: text.titleMedium),
            for (final d in dinners)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${Strings.dateLong(d.date)} · '
                  '${d.occasion.trim().isEmpty ? Strings.untitledDinner : d.occasion}',
                ),
              ),
            const SizedBox(height: HfSpace.m),
            Text(Strings.dishesServed, style: text.titleMedium),
            for (final (date, dish) in served)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('${Strings.dateShort(date)} ${date.year} · $dish'),
              ),
            if (neighbours.isNotEmpty) ...[
              const SizedBox(height: HfSpace.m),
              Text(Strings.lastNeighbours, style: text.titleMedium),
              Text(neighbours.join(', ')),
            ],
          ],
        ],
      ),
    );
  }
}
