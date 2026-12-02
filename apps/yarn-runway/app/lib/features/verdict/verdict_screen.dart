import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../ads/ad_breaks.dart';
import '../ads/content_banner.dart';
import '../projects/project.dart';
import '../runway/runway.dart';
import '../storage/app_store.dart';
import '../units/units.dart';
import 'advice.dart';
import 'reweigh_dialog.dart';
import 'verdict_widgets.dart';

class VerdictScreen extends StatefulWidget {
  const VerdictScreen({
    super.key,
    required this.services,
    required this.store,
    required this.projectId,
  });

  final StudioServices services;
  final AppStore store;
  final String projectId;

  @override
  State<VerdictScreen> createState() => _VerdictScreenState();
}

class _VerdictScreenState extends State<VerdictScreen> {
  double? _dragMargin;

  // While the margin slider is dragged: one copy per slider value, so the
  // store's memo applies and each step is computed once.
  Project? _dragBase;
  final Map<double, Project> _dragCopies = {};

  Project _withMargin(Project saved, double margin) {
    if (!identical(_dragBase, saved)) {
      _dragBase = saved;
      _dragCopies.clear();
    }
    return _dragCopies.putIfAbsent(
      margin,
      () => saved.copyWith(marginPercent: margin),
    );
  }

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('verdict');
  }

  Future<void> _reweigh(Project project) async {
    final updated = await showDialog<Project>(
      context: context,
      builder: (_) =>
          ReweighDialog(project: project, unit: widget.store.weightUnit),
    );
    if (updated != null) await widget.store.update(updated);
  }

  void _later() {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(Strings.savedNote)));
  }

  @override
  Widget build(BuildContext context) {
    // Leaving Verdict (back, or "Re-weigh later") is the one interstitial
    // break in the app.
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) leftVerdict(widget.services);
      },
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final project = widget.store.byId(widget.projectId);
          return Scaffold(
            appBar: AppBar(title: Text(project?.name ?? Strings.verdictTitle)),
            body: project == null ? const SizedBox.shrink() : _body(project),
            bottomNavigationBar: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (project != null) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        actionBarTopPadding,
                        16,
                        8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('reweigh-later'),
                              onPressed: _later,
                              icon: const Icon(Icons.schedule),
                              label: const Text(Strings.reweighLater),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              key: const Key('reweigh-now'),
                              onPressed: () => _reweigh(project),
                              icon: const Icon(Icons.scale),
                              label: const Text(Strings.reweighNow),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _body(Project saved) {
    final store = widget.store;
    final project = _dragMargin == null
        ? saved
        : _withMargin(saved, _dragMargin!);
    final r = store.resultFor(project);
    if (r == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(Strings.invalidSaved, textAlign: TextAlign.center),
        ),
      );
    }
    final unit = store.weightUnit;
    final rounds = project.kind == RowKind.round;
    final theme = Theme.of(context);
    final (bg, fg) = AppTheme.verdictColors(r.verdict, theme.brightness);
    String w(double g) => formatWeight(g, unit);
    final firstCost = r.colours.first.nextRowCost;
    final costLine = project.isStriped
        ? null
        : project.shaping == null
        ? Strings.perRowCost(rounds, w(firstCost))
        : Strings.perRowCostShaped(rounds, w(firstCost), w(r.lastRowCost));
    final leftText = r.capped
        ? Strings.atLeast(r.rowsLeft)
        : '${r.rowsLeft < 0 ? 0 : r.rowsLeft}';

    return ListView(
      // The pinned bar normally consumes the system inset; include
      // whatever is left so the list never ends under the navigation bar.
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Icon(verdictIcon(r.verdict), color: fg, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  Strings.headline(r.verdict, r.spare, rounds),
                  key: const Key('verdict-headline'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        RunwayBar(
          rowsLeft: r.rowsLeft,
          rowsNeeded: r.rowsNeeded,
          verdict: r.verdict,
        ),
        Row(
          children: [
            Text(Strings.runwayStart, style: theme.textTheme.bodySmall),
            const Spacer(),
            Text(Strings.runwayFinish, style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Stat(
                key: const Key('rows-left'),
                value: leftText,
                label: Strings.rowsLeftLabel(rounds),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Stat(
                key: const Key('rows-needed'),
                value: '${r.rowsNeeded}',
                label: Strings.rowsNeededLabel(rounds),
              ),
            ),
          ],
        ),
        if (costLine != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(costLine, style: theme.textTheme.bodyMedium),
          ),
        const SizedBox(height: 12),
        for (final line in adviceLines(
          project,
          r,
          unit,
          bindOffRows: store.bindOffRows,
        ))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2, right: 8),
                  child: Icon(Icons.chevron_right, size: 18),
                ),
                Expanded(child: Text(line)),
              ],
            ),
          ),
        if (project.isStriped) ...[
          const SizedBox(height: 12),
          Text(Strings.coloursTitle, style: theme.textTheme.titleMedium),
          for (var c = 0; c < project.colours.length; c++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                r.colours[c].shortfall > 0
                    ? Icons.report_outlined
                    : Icons.check_circle_outline,
                color: r.colours[c].shortfall > 0 ? AppTheme.shortRed : null,
              ),
              title: Text(project.colours[c].name),
              subtitle: Text(
                '${Strings.colourLine(w(r.colours[c].remaining), w(r.colours[c].needed))}\n'
                '${Strings.perRowCost(rounds, w(r.colours[c].nextRowCost))}',
              ),
              isThreeLine: true,
            ),
        ],
        const SizedBox(height: 8),
        Text(
          Strings.marginOnVerdict(project.marginPercent.round()),
          style: theme.textTheme.titleSmall,
        ),
        Slider(
          key: const Key('verdict-margin'),
          value: project.marginPercent,
          max: maxMarginPercent,
          divisions: maxMarginPercent.round(),
          label: '${project.marginPercent.round()} %',
          onChanged: (v) => setState(() => _dragMargin = v),
          onChangeEnd: (v) async {
            await store.update(saved.copyWith(marginPercent: v));
            if (mounted) setState(() => _dragMargin = null);
          },
        ),
        Text(
          Strings.weighedTimes(project.weighings),
          style: theme.textTheme.bodySmall,
        ),
        // Away from the pinned Re-weigh buttons (accidental-click policy).
        ContentBanner(services: widget.services),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
