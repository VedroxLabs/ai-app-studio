import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/batch.dart';
import '../engine/formats.dart';
import '../engine/limits.dart';

/// Record a developing session: pieces per format → roll equivalents.
/// Pops `true` when a run was saved. No ads.
class LogRunSheet extends StatefulWidget {
  const LogRunSheet({super.key, required this.scope, required this.batch});

  final AppScope scope;
  final Batch batch;

  @override
  State<LogRunSheet> createState() => _LogRunSheetState();
}

class _LogRunSheetState extends State<LogRunSheet> {
  final Map<String, int> _counts = {};
  final _note = TextEditingController();
  bool _saving = false;

  FormatTable get _table => widget.scope.settings.formats;

  @override
  void initState() {
    super.initState();
    widget.scope.services.analytics.logScreen('log_run');
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _step(String id, int delta) {
    final v = (_counts[id] ?? 0) + delta;
    if (v < 0 || v > Limits.maxPiecesPerFormat) return;
    setState(() => _counts[id] = v);
  }

  Future<void> _save(int total) async {
    if (_saving) return;
    _saving = true;
    final b = widget.batch;
    final table = _table;
    final rule = b.rule;
    b.runs.add(
      RunEntry(
        at: widget.scope.clock(),
        lines: [
          for (final f in table.formats)
            if ((_counts[f.id] ?? 0) > 0)
              RunLine(
                label: f.label,
                eqCenti: f.eqCenti,
                count: _counts[f.id]!,
              ),
        ],
        equivCenti: total,
        timeSec: b.nextTimeSec(),
        replenishCentiMl: b.isDeveloper && !b.oneShot && rule != null
            ? rule.replenishCentiMl(total)
            : 0,
        note: _note.text.trim(),
      ),
    );
    await widget.scope.store.update(b);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final b = widget.batch;
    final total = _table.equivalents(_counts);
    final cap = b.capacityCenti;
    final after = b.usedCenti + total;
    final over = cap != null && total > 0 && after > cap;
    final time = b.nextTimeSec();
    final noteError = _note.text.length > Limits.maxNote
        ? Strings.tooLong(Limits.maxNote)
        : null;
    final full = b.runs.length >= Limits.maxRunsPerBatch;
    final canSave = total > 0 && noteError == null && !full;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        key: const Key('log-run-list'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(Strings.logRun, style: text.titleLarge),
          const SizedBox(height: 8),
          for (final f in _table.formats)
            Row(
              children: [
                Expanded(child: Text(f.label, style: text.bodyLarge)),
                IconButton(
                  key: Key('dec-${f.id}'),
                  tooltip: Strings.decrease(f.label),
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: (_counts[f.id] ?? 0) > 0
                      ? () => _step(f.id, -1)
                      : null,
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '${_counts[f.id] ?? 0}',
                    key: Key('count-${f.id}'),
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                IconButton(
                  key: Key('inc-${f.id}'),
                  tooltip: Strings.increase(f.label),
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _step(f.id, 1),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            Strings.runTotal(total),
            key: const Key('run-total'),
            style: text.titleLarge,
          ),
          if (time != null)
            Text(
              Strings.runUses(time),
              key: const Key('run-time'),
              style: text.titleMedium,
            ),
          if (over)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                Strings.capacityWarning(after, cap),
                key: const Key('capacity-warning'),
                style: TextStyle(color: scheme.error),
              ),
            ),
          if (full)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                Strings.runLimit,
                style: TextStyle(color: scheme.error),
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('run-note'),
            controller: _note,
            decoration: InputDecoration(
              labelText: Strings.noteLabel,
              errorText: noteError,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('save-run'),
            onPressed: canSave ? () => _save(total) : null,
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}
