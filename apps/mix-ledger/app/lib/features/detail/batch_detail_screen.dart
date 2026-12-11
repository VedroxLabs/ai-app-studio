import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../../theme/ml_palette.dart';
import '../batches/batch_card.dart';
import '../clip_test/clip_test_screen.dart';
import '../editor/batch_editor_screen.dart';
import '../engine/batch.dart';
import '../engine/limits.dart';
import '../engine/rules.dart';
import '../log_run/log_run_sheet.dart';

/// What happened during one visit to Batch detail. Batches reads it when the
/// user leaves, for the interstitial rule (only after a save).
class DetailVisit {
  bool saved = false;
}

/// One batch: header card, next time, run log. No ads on this screen.
class BatchDetailScreen extends StatefulWidget {
  const BatchDetailScreen({
    super.key,
    required this.scope,
    required this.batchId,
    required this.visit,
  });

  final AppScope scope;
  final int batchId;
  final DetailVisit visit;

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> {
  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('detail');
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            key: const Key('confirm-ok'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _logRun(Batch b) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LogRunSheet(scope: scope, batch: b),
    );
    if (saved ?? false) widget.visit.saved = true;
  }

  Future<void> _clipTest(Batch b) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ClipTestScreen(scope: scope, batch: b, visit: widget.visit),
      ),
    );
  }

  Future<void> _dump(Batch b) async {
    if (!await _confirm(
      Strings.dumpTitle,
      Strings.dumpBody,
      Strings.markDumped,
    )) {
      return;
    }
    b.dumpedOn = scope.today;
    await scope.store.update(b);
    await scope.reminders?.sync(b);
  }

  Future<void> _delete(Batch b) async {
    if (!await _confirm(
      Strings.deleteBatchTitle,
      Strings.deleteBatchBody,
      Strings.delete,
    )) {
      return;
    }
    await scope.reminders?.cancel(b);
    await scope.store.delete(b.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _deleteRun(Batch b, RunEntry r) async {
    if (!await _confirm(
      Strings.deleteRunTitle,
      Strings.runRow(r),
      Strings.delete,
    )) {
      return;
    }
    b.runs.remove(r);
    await scope.store.update(b);
  }

  Future<void> _edit(Batch b) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BatchEditorScreen(scope: scope, batch: b),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: scope.store,
      builder: (context, _) {
        final b = scope.store.byId(widget.batchId);
        if (b == null) return const Scaffold();
        return _build(context, b);
      },
    );
  }

  Widget _build(BuildContext context, Batch b) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final next = b.isDumped ? null : b.nextTimeSec();
    final runsFull = b.runs.length >= Limits.maxRunsPerBatch;
    final rule = b.rule;
    return Scaffold(
      appBar: AppBar(
        title: Text(b.label, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('edit-batch'),
            tooltip: Strings.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(b),
          ),
          IconButton(
            key: const Key('delete-batch'),
            tooltip: Strings.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(b),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('detail-list'),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            BatchCard(batch: b, today: scope.today),
            if (next != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Strings.nextRun(next),
                      key: const Key('next-time'),
                      style: text.headlineMedium?.copyWith(
                        color: MlPalette.deepTeal,
                      ),
                    ),
                    if (!b.oneShot)
                      Text(
                        Strings.rollNumber(ReuseRule.rollNumber(b.usedCenti)),
                        style: text.bodyMedium,
                      ),
                    Text(
                      b.oneShot || rule == null
                          ? Strings.oneShotRule
                          : Strings.ruleSpelled(rule),
                      key: const Key('rule-text'),
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            if (b.tempNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(b.tempNote, style: text.bodyMedium),
              ),
            if (!b.isDumped)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      key: const Key('log-run'),
                      onPressed: runsFull ? null : () => _logRun(b),
                      icon: const Icon(Icons.playlist_add),
                      label: const Text(Strings.logRun),
                    ),
                    if (runsFull)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          Strings.runLimit,
                          key: const Key('run-limit'),
                          style: TextStyle(color: scheme.error),
                        ),
                      ),
                    if (b.takesClipTests) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: const Key('clip-test'),
                        onPressed: () => _clipTest(b),
                        icon: const Icon(Icons.timer_outlined),
                        label: const Text(Strings.clipTest),
                      ),
                    ],
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('mark-dumped'),
                      onPressed: () => _dump(b),
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text(Strings.markDumped),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                Strings.disposalLine,
                key: const Key('disposal-line'),
                style: text.bodySmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(Strings.runLogTitle, style: text.titleSmall),
            ),
            if (b.runs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(Strings.noRuns),
              ),
            for (var i = b.runs.length - 1; i >= 0; i--)
              ListTile(
                key: Key('run-$i'),
                title: Text(Strings.runRow(b.runs[i])),
                subtitle: Text(
                  [
                    Strings.date(b.runs[i].at),
                    Strings.runFacts(b.runs[i]),
                    if (b.runs[i].note.isNotEmpty) b.runs[i].note,
                  ].join(' · '),
                ),
                trailing: IconButton(
                  key: Key('delete-run-$i'),
                  tooltip: Strings.deleteRun,
                  icon: const Icon(Icons.close),
                  onPressed: () => _deleteRun(b, b.runs[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
