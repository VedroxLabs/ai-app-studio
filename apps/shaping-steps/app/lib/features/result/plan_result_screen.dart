import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../ads/ad_breaks.dart';
import '../plan/plan_models.dart';
import '../plan/plan_text.dart';
import '../storage/app_store.dart';
import '../work/work_screen.dart';

class PlanResultScreen extends StatefulWidget {
  const PlanResultScreen({
    super.key,
    required this.services,
    required this.store,
    required this.spec,
    required this.name,
    this.savedId,
  });

  final StudioServices services;
  final AppStore store;
  final PlanSpec spec;
  final String name;

  /// Set when showing an already saved plan.
  final String? savedId;

  @override
  State<PlanResultScreen> createState() => _PlanResultScreenState();
}

class _PlanResultScreenState extends State<PlanResultScreen> {
  bool _busy = false;

  // Computed once per terminology, not on every build.
  ComputedPlan? _plan;
  Terminology? _planTerminology;

  ComputedPlan _computed() {
    final term = widget.store.terminology;
    if (_plan == null || _planTerminology != term) {
      _plan = computePlan(widget.spec, terminology: term);
      _planTerminology = term;
    }
    return _plan!;
  }

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('plan_result');
  }

  Future<void> _save() async {
    if (_busy) return;
    _busy = true;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await widget.store.add(widget.name, widget.spec);
    navigator.popUntil((route) => route.isFirst);
    messenger.showSnackBar(const SnackBar(content: Text(Strings.saved)));
    // Leaving Plan result after saving is a natural break.
    await naturalBreak(widget.services);
  }

  Future<void> _startWorking() async {
    if (_busy) return;
    _busy = true;
    final navigator = Navigator.of(context);
    final id =
        widget.savedId ?? (await widget.store.add(widget.name, widget.spec)).id;
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => WorkScreen(
          services: widget.services,
          store: widget.store,
          planId: id,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.savedId == null
        ? null
        : widget.store.byId(widget.savedId!);
    final plan = _computed();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = saved?.step;

    final header = <Widget>[
      Text(widget.name, style: theme.textTheme.headlineSmall),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Strings.summaryHeading, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                plan.summary,
                key: const Key('plan-summary'),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
      Card(
        child: ListTile(
          leading: Icon(Icons.check_circle_outline, color: scheme.primary),
          title: const Text(Strings.checkHeading),
          subtitle: Text(plan.check, key: const Key('plan-check')),
        ),
      ),
      // Ad policy (C24): the banner lives in the scrolling content, away
      // from the pinned buttons, with a divider and >= 24 dp either side.
      const SizedBox(height: 24),
      const Divider(height: 1),
      const SizedBox(height: 24),
      KeyedSubtree(
        key: const Key('result-banner-area'),
        child: BannerSlot(ads: widget.services.ads),
      ),
      const SizedBox(height: 24),
      Text(Strings.stepsHeading, style: theme.textTheme.titleMedium),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.resultTitle)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: header.length + plan.steps.length,
        itemBuilder: (context, i) {
          if (i < header.length) return header[i];
          final step = plan.steps[i - header.length];
          final done = current != null && step.number - 1 < current;
          final sts = step.stitchesAfter;
          return ListTile(
            dense: true,
            leading: SizedBox(
              width: 80,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${plan.unit} ${step.number}',
                  style: TextStyle(
                    fontWeight: step.isShaping ? FontWeight.bold : null,
                    color: step.isShaping ? scheme.secondary : null,
                  ),
                ),
              ),
            ),
            title: Text(
              step.instruction,
              style: TextStyle(
                fontWeight: step.isShaping ? FontWeight.w600 : null,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            trailing: sts == null ? null : Text('$sts'),
          );
        },
      ),
      // Actions stay on screen however long the row list is. This bar is
      // kept ad-free.
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            // 24 dp top padding: wherever the scrolling banner sits, it
            // stays >= 24 dp from these buttons (C24).
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                key: const Key('result-actions'),
                children: [
                  if (saved == null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text(Strings.savePlan),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _startWorking,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        current != null && current > 0
                            ? Strings.continueWorking
                            : Strings.startWorking,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
