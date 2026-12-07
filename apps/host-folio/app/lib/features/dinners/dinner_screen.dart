import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../cards/cards_screen.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';
import '../data/models.dart';
import '../guard/guard.dart';
import '../guests/guests_screen.dart';
import '../table/table_screen.dart';

/// Screen 3: the core screen. Guests, menu by course with the guard notes
/// inline on each dish, then Table and Cards.
class DinnerScreen extends StatefulWidget {
  const DinnerScreen({super.key, required this.dinnerId});

  final String dinnerId;

  @override
  State<DinnerScreen> createState() => _DinnerScreenState();
}

class _DinnerScreenState extends State<DinnerScreen> {
  TextEditingController? _occasion;

  @override
  void dispose() {
    _occasion?.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FolioController c, Dinner d) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: d.date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      await c.saveDinner(d.copyWith(date: Day.fromDateTime(picked)));
    }
  }

  Future<void> _renameCourse(FolioController c, Dinner d, int i) async {
    final name = await _askText(
      context,
      title: Strings.renameCourse,
      label: Strings.courseName,
      initial: d.courses[i].name,
    );
    if (name == null || name.trim().isEmpty) return;
    final courses = [...d.courses];
    courses[i] = courses[i].copyWith(name: tidyName(name));
    await c.saveDinner(d.copyWith(courses: courses));
  }

  Future<void> _addCourse(FolioController c, Dinner d) async {
    final name = await _askText(
      context,
      title: Strings.addCourse,
      label: Strings.courseName,
    );
    if (name == null || name.trim().isEmpty) return;
    await c.saveDinner(
      d.copyWith(
        courses: [
          ...d.courses,
          Course(name: tidyName(name)),
        ],
      ),
    );
  }

  Future<void> _delete(FolioController c) async {
    final ok = await confirm(
      context,
      message: Strings.deleteDinnerConfirm,
      action: Strings.delete,
    );
    if (!ok || !mounted) return;
    Navigator.of(context).pop();
    await c.deleteDinner(widget.dinnerId);
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final d = c.folio.dinners[widget.dinnerId];
    if (d == null) return const Scaffold();
    _occasion ??= TextEditingController(text: d.occasion);
    final guard = guardForDinner(c.folio, d, today: c.today);
    final active = guard.values
        .map((n) => activeNotes(d, n).length)
        .fold(0, (a, b) => a + b);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.dinnerTitle),
        actions: [
          IconButton(
            tooltip: Strings.deleteDinner,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(c),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(HfSpace.m, 0, HfSpace.m, HfSpace.xl),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: const Text(Strings.dateLabel),
            subtitle: Text(Strings.dateLong(d.date), style: text.titleMedium),
            onTap: () => _pickDate(c, d),
          ),
          TextField(
            controller: _occasion,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: Strings.occasionLabel,
              hintText: Strings.occasionHint,
            ),
            onChanged: (v) {
              final current = c.folio.dinners[d.id];
              if (current != null) c.saveDinner(current.copyWith(occasion: v));
            },
          ),
          const SectionLabel(Strings.guestsLabel),
          if (d.guestIds.isEmpty)
            Text(
              Strings.noGuestsYet,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          Wrap(
            spacing: HfSpace.s,
            runSpacing: HfSpace.xs,
            children: [
              for (final id in d.guestIds)
                if (c.folio.guests[id] != null)
                  InputChip(
                    label: Text(c.folio.guests[id]!.name),
                    onDeleted: () => c.setGuests(
                      d.id,
                      d.guestIds.where((g) => g != id).toList(),
                    ),
                  ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Glyph('guests', size: 20),
              label: const Text(Strings.pickGuests),
              onPressed: () => pickGuestsFlow(context, d.id),
            ),
          ),
          const SectionLabel(Strings.menuLabel),
          _SummaryStrip(count: active),
          for (var i = 0; i < d.courses.length; i++)
            _CourseBlock(
              dinner: d,
              index: i,
              guard: guard,
              onRename: () => _renameCourse(c, d, i),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text(Strings.addCourse),
              onPressed: () => _addCourse(c, d),
            ),
          ),
          const SizedBox(height: HfSpace.l),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Glyph('table', size: 20),
                  label: const Text(Strings.tableButton),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TableScreen(dinnerId: d.id),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: HfSpace.m),
              Expanded(
                child: FilledButton.icon(
                  icon: const Glyph('cards', size: 20),
                  label: const Text(Strings.cardsButton),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CardsScreen(dinnerId: d.id),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: AnimatedContainer(
        duration: HfMotion.medium,
        curve: HfMotion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: HfSpace.m,
          vertical: HfSpace.s,
        ),
        decoration: BoxDecoration(
          color: count == 0
              ? scheme.surfaceContainer
              : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(HfSpace.radius),
          border: Border.all(color: scheme.outlineVariant, width: 0.6),
        ),
        child: Row(
          children: [
            Glyph('note', size: 20, color: scheme.secondary),
            const SizedBox(width: HfSpace.s),
            Expanded(
              child: Text(
                count == 0 ? Strings.summaryClear : Strings.summaryNotes(count),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseBlock extends StatelessWidget {
  const _CourseBlock({
    required this.dinner,
    required this.index,
    required this.guard,
    required this.onRename,
  });

  final Dinner dinner;
  final int index;
  final Map<String, List<GuardNote>> guard;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final course = dinner.courses[index];
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: HfSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(course.name, style: text.titleMedium),
                ),
              ),
              IconButton(
                tooltip: '${Strings.renameCourse}: ${course.name}',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: onRename,
              ),
              IconButton(
                tooltip: '${Strings.addDish}: ${course.name}',
                icon: const Icon(Icons.add),
                onPressed: () => showAddDish(context, dinner.id, index),
              ),
            ],
          ),
          for (final key in course.dishKeys)
            _DishRow(
              dinner: dinner,
              course: index,
              dishKey: key,
              name: c.folio.dishes[key]?.name ?? key,
              notes: guard[key] ?? const [],
            ),
          const Divider(),
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dinner,
    required this.course,
    required this.dishKey,
    required this.name,
    required this.notes,
  });

  final Dinner dinner;
  final int course;
  final String dishKey;
  final String name;
  final List<GuardNote> notes;

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final active = activeNotes(dinner, notes);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HfSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                tooltip: '${Strings.removeDish}: $name',
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => c.removeDish(dinner.id, course, dishKey),
              ),
            ],
          ),
          AnimatedSize(
            duration: HfMotion.medium,
            curve: HfMotion.curve,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (final note in active)
                  GuardNoteTile(
                    note: note,
                    onKeep: () {
                      HapticFeedback.lightImpact();
                      c.keepAnyway(dinner.id, note);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One inline guard note. A reminder: never blocks.
class GuardNoteTile extends StatelessWidget {
  const GuardNoteTile({super.key, required this.note, this.onKeep});

  final GuardNote note;
  final VoidCallback? onKeep;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: HfSpace.xs),
      padding: const EdgeInsets.fromLTRB(HfSpace.s, HfSpace.xs, 0, HfSpace.xs),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: scheme.secondary, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Glyph('note', size: 18, color: scheme.secondary),
              ),
              const SizedBox(width: HfSpace.s),
              Expanded(
                child: Text(
                  note.text,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
          if (onKeep != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onKeep,
                child: const Text(Strings.keepAnyway),
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text(Strings.save),
        ),
      ],
    ),
  ).whenComplete(controller.dispose);
}

/// Screen 4: Add dish. Autocomplete from the dish book; guard result shown
/// before confirming.
Future<void> showAddDish(BuildContext context, String dinnerId, int course) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddDishSheet(dinnerId: dinnerId, course: course),
    );

class AddDishSheet extends StatefulWidget {
  const AddDishSheet({super.key, required this.dinnerId, required this.course});

  final String dinnerId;
  final int course;

  @override
  State<AddDishSheet> createState() => _AddDishSheetState();
}

class _AddDishSheetState extends State<AddDishSheet> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  bool _notesTouched = false;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _choose(Dish dish) {
    setState(() {
      _name.text = dish.name;
      _notes.text = dish.notes;
      _notesTouched = false;
    });
  }

  Future<void> _add() async {
    final c = FolioScope.read(context);
    if (dishKey(_name.text).isEmpty) return;
    HapticFeedback.lightImpact();
    await c.addDish(
      widget.dinnerId,
      widget.course,
      _name.text,
      notes: _notesTouched || c.folio.dishes[dishKey(_name.text)] == null
          ? _notes.text
          : null,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final dinner = c.folio.dinners[widget.dinnerId]!;
    final key = dishKey(_name.text);
    final known = c.folio.dishes[key];
    final suggestions = c
        .suggestDishes(_name.text)
        .where((d) => d.key != key)
        .toList();
    final preview = key.isEmpty
        ? const <GuardNote>[]
        : guardForDish(
            folio: c.folio,
            dinner: dinner,
            dishKey: key,
            dishName: _name.text,
            dishNotes: _notes.text,
            today: c.today,
          );
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        left: HfSpace.m,
        right: HfSpace.m,
        bottom: MediaQuery.of(context).viewInsets.bottom + HfSpace.m,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${Strings.addDish} · ${dinner.courses[widget.course].name}',
              style: text.titleLarge,
            ),
            const SizedBox(height: HfSpace.m),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: Strings.dishNameLabel,
              ),
              onChanged: (_) => setState(() {
                final k = dishKey(_name.text);
                if (!_notesTouched) {
                  _notes.text = c.folio.dishes[k]?.notes ?? '';
                }
              }),
            ),
            if (suggestions.isNotEmpty) ...[
              const SectionLabel(Strings.fromDishBook),
              Wrap(
                spacing: HfSpace.s,
                children: [
                  for (final s in suggestions)
                    ActionChip(
                      label: Text(s.name),
                      onPressed: () => _choose(s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: HfSpace.m),
            TextField(
              controller: _notes,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: Strings.dishNotesLabel,
                hintText: Strings.dishNotesHint,
              ),
              onChanged: (_) => setState(() => _notesTouched = true),
            ),
            const SizedBox(height: HfSpace.m),
            if (key.isNotEmpty)
              Semantics(
                liveRegion: true,
                child: preview.isEmpty
                    ? Text(
                        Strings.noNotesForDish,
                        style: text.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        children: [
                          for (final n in preview) GuardNoteTile(note: n),
                        ],
                      ),
              ),
            const SizedBox(height: HfSpace.m),
            FilledButton(
              onPressed: key.isEmpty ? null : _add,
              child: Text(
                known == null ? Strings.addToMenu : Strings.addToMenu,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
