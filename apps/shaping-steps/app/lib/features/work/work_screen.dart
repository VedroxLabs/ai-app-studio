import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../ads/ad_breaks.dart';
import '../plan/plan_models.dart';
import '../plan/plan_text.dart';
import '../storage/app_store.dart';
import 'screen_awake.dart';

/// Follow a plan row by row. Policy: **no ads on this screen** (accidental
/// taps). The completion interstitial is requested only after the user has
/// left Work mode.
class WorkScreen extends StatefulWidget {
  const WorkScreen({
    super.key,
    required this.services,
    required this.store,
    required this.planId,
  });

  final StudioServices services;
  final AppStore store;
  final String planId;

  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  bool _completedThisVisit = false;

  // A plan's spec never changes, so compute it once per terminology rather
  // than on every tap.
  ComputedPlan? _plan;
  Terminology? _planTerminology;

  ComputedPlan _computed(SavedPlan plan) {
    final term = widget.store.terminology;
    if (_plan == null || _planTerminology != term) {
      _plan = computePlan(plan.spec, terminology: term);
      _planTerminology = term;
    }
    return _plan!;
  }

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('work');
    ScreenAwake.set(widget.store.keepScreenOn);
  }

  @override
  void dispose() {
    ScreenAwake.set(false);
    super.dispose();
  }

  Future<void> _advance(SavedPlan plan) async {
    if (plan.isComplete) return;
    final updated = await widget.store.setStep(plan.id, plan.step + 1);
    if (updated != null && updated.isComplete) {
      _completedThisVisit = true;
      widget.services.analytics.logEvent('plan_complete');
    }
  }

  Future<void> _undo(SavedPlan plan) async {
    if (plan.step == 0) return;
    await widget.store.setStep(plan.id, plan.step - 1);
  }

  Future<void> _toggleKeepOn() async {
    final on = !widget.store.keepScreenOn;
    await widget.store.setKeepScreenOn(on);
    await ScreenAwake.set(on);
  }

  void _afterLeaving() {
    if (!_completedThisVisit) return;
    // Work mode is already gone from the screen here.
    naturalBreak(widget.services);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _afterLeaving();
      },
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final plan = widget.store.byId(widget.planId);
          if (plan == null) {
            return Scaffold(appBar: AppBar());
          }
          final computed = _computed(plan);
          final keepOn = widget.store.keepScreenOn;
          return Scaffold(
            appBar: AppBar(
              title: Text(plan.name, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  tooltip: Strings.keepScreenOn,
                  isSelected: keepOn,
                  icon: const Icon(Icons.light_mode_outlined),
                  selectedIcon: const Icon(Icons.light_mode),
                  onPressed: _toggleKeepOn,
                ),
                IconButton(
                  tooltip: Strings.undo,
                  icon: const Icon(Icons.undo),
                  onPressed: plan.step > 0 ? () => _undo(plan) : null,
                ),
              ],
            ),
            body: plan.isComplete
                ? _Complete(onBack: () => Navigator.of(context).maybePop())
                : GestureDetector(
                    key: const Key('work-tap-area'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _advance(plan),
                    child: _StepCard(plan: plan, computed: computed),
                  ),
          );
        },
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.plan, required this.computed});

  final SavedPlan plan;
  final ComputedPlan computed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final step = computed.steps[plan.step];
    final sts = step.stitchesAfter;

    String preview;
    if (computed.hasShapingPreview) {
      final next = computed.nextShapingIndex(plan.step);
      preview = next == null
          ? Strings.noMoreShaping
          : Strings.nextShaping(computed.unit, next + 1, next - plan.step);
    } else {
      preview = plan.step + 1 < computed.steps.length
          ? Strings.nextStep(computed.steps[plan.step + 1].instruction)
          : Strings.lastStep;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: plan.step / plan.total,
              color: scheme.secondary,
              minHeight: 6,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                color: step.isShaping
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHighest,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Strings.progress(
                          computed.unit,
                          step.number,
                          plan.total,
                        ),
                        key: const Key('work-progress'),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        step.instruction,
                        key: const Key('work-instruction'),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: step.isShaping
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (sts != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          Strings.stitchesAfter(sts),
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              preview,
              key: const Key('work-preview'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              Strings.tapToAdvance,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Complete extends StatelessWidget {
  const _Complete({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration_outlined,
              size: 96,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              Strings.completeTitle,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(Strings.completeBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onBack,
              child: const Text(Strings.backToPlans),
            ),
          ],
        ),
      ),
    );
  }
}
