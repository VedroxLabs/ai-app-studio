import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../storage/app_store.dart';
import '../storage/models.dart';
import 'reminders.dart';

/// Create or edit a solargraphy card. No ads.
class SolarCardEditor extends StatefulWidget {
  const SolarCardEditor({super.key, required this.scope, this.card});

  final AppScope scope;
  final SolarCard? card;

  @override
  State<SolarCardEditor> createState() => _SolarCardEditorState();
}

class _SolarCardEditorState extends State<SolarCardEditor> {
  late final TextEditingController _label;
  late final TextEditingController _place;
  late final TextEditingController _note;
  late DateTime _start;
  DateTime? _end;
  late bool _reminder;
  String? _saveError;

  AppScope get scope => widget.scope;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    final c = widget.card;
    _label = TextEditingController(text: c?.label ?? '');
    _place = TextEditingController(text: c?.place ?? '');
    _note = TextEditingController(text: c?.note ?? '');
    _start = c?.start ?? _day(scope.clock());
    _end = c?.end;
    _reminder = c?.reminder ?? false;
  }

  @override
  void dispose() {
    _label.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  String? get _endError {
    final end = _end;
    if (end == null) return null;
    if (end.isBefore(_start)) return Strings.endBeforeStart;
    return null;
  }

  /// Why the reminder switch is off-limits (null when it can be used).
  String? get _reminderBlock {
    final end = _end;
    if (end == null) return Strings.reminderNeedsEnd;
    final at = DateTime(end.year, end.month, end.day, 9);
    if (!at.isAfter(scope.clock())) return Strings.reminderPast;
    return null;
  }

  String? _permissionNote;

  /// Turning a reminder on asks for notification permission (Android 13+);
  /// if it is refused the switch stays off with a short note.
  Future<void> _toggleReminder(bool on) async {
    if (!on) {
      setState(() => _reminder = false);
      return;
    }
    final granted = await scope.reminders.requestPermission();
    if (!mounted) return;
    setState(() {
      _reminder = granted;
      _permissionNote = granted ? null : Strings.reminderDenied;
    });
  }

  bool get _canSave => _label.text.trim().isNotEmpty && _endError == null;

  Future<void> _pick({required bool end}) async {
    final now = scope.clock();
    final initial = end ? (_end ?? _start) : _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (end) {
        _end = _day(picked);
      } else {
        _start = _day(picked);
      }
      if (_reminderBlock != null) _reminder = false;
    });
  }

  Future<void> _save() async {
    if (!_canSave) return;
    final store = scope.store;
    final card = SolarCard(
      id: widget.card?.id ?? store.newId(),
      label: _label.text.trim(),
      start: _start,
      place: _place.text.trim(),
      end: _end,
      reminder: _reminder && _reminderBlock == null,
      note: _note.text.trim(),
    );
    try {
      await store.saveSolar(card);
    } on LimitReached {
      setState(() => _saveError = Strings.solarFull);
      return;
    }
    await syncReminder(card, scope.reminders, scope.clock());
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final card = widget.card!;
    final ok = await confirmDelete(
      context,
      title: Strings.deleteCardTitle,
      body: Strings.deleteCardBody,
      cancel: Strings.cancel,
      delete: Strings.delete,
    );
    if (!ok) return;
    await scope.store.deleteSolar(card.id);
    await syncReminder(
      SolarCard(id: card.id, label: card.label, start: card.start),
      scope.reminders,
      scope.clock(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final block = _reminderBlock;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.card == null ? Strings.newCardTitle : Strings.editCardTitle,
        ),
        actions: [
          if (widget.card != null)
            IconButton(
              key: const Key('delete-card'),
              tooltip: Strings.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        key: const Key('card-editor-list'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          TextField(
            key: const Key('card-label'),
            controller: _label,
            maxLength: maxNameLength,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: Strings.cardLabel,
              hintText: Strings.cardLabelHint,
            ),
          ),
          gap,
          ListTile(
            key: const Key('start-date'),
            contentPadding: EdgeInsets.zero,
            title: const Text(Strings.startDate),
            subtitle: Text(Strings.date(_start)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () => _pick(end: false),
          ),
          ListTile(
            key: const Key('end-date'),
            contentPadding: EdgeInsets.zero,
            title: const Text(Strings.endDate),
            subtitle: Text(
              _end == null
                  ? Strings.noEndDate
                  : _endError ?? Strings.date(_end!),
              style: _endError == null
                  ? null
                  : TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            trailing: _end == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    key: const Key('clear-end'),
                    tooltip: Strings.clearDate,
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                      _end = null;
                      _reminder = false;
                    }),
                  ),
            onTap: () => _pick(end: true),
          ),
          gap,
          TextField(
            key: const Key('card-place'),
            controller: _place,
            maxLength: maxNoteLength,
            decoration: const InputDecoration(
              labelText: Strings.placeLabel,
              hintText: Strings.placeHint,
            ),
          ),
          gap,
          TextField(
            key: const Key('card-note'),
            controller: _note,
            maxLength: maxNoteLength,
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(labelText: Strings.note),
          ),
          if (scope.reminders.isAvailable)
            SwitchListTile(
              key: const Key('reminder'),
              contentPadding: EdgeInsets.zero,
              title: const Text(Strings.reminderLabel),
              subtitle: block != null
                  ? Text(block)
                  : _permissionNote == null
                  ? null
                  : Text(_permissionNote!),
              value: _reminder && block == null,
              onChanged: block == null ? _toggleReminder : null,
            ),
          gap,
          Text(Strings.sunLine, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: PinnedBar(
        message: _saveError,
        child: FilledButton(
          key: const Key('save-card'),
          onPressed: _canSave ? _save : null,
          child: const Text(Strings.save),
        ),
      ),
    );
  }
}
