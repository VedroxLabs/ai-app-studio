import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../new_plan/new_plan_screen.dart';
import '../plan/plan_models.dart';
import '../plan/plan_text.dart';
import '../result/plan_result_screen.dart';
import '../settings/settings_screen.dart';
import '../storage/app_store.dart';

/// The instruction used by the empty state's "Try this example" button.
const PlanSpec examplePlan = PlanSpec(
  kind: PlanKind.overRows,
  start: 60,
  target: 48,
  rows: 40,
  placement: Placement.eachEnd,
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services, required this.store});

  final StudioServices services;
  final AppStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('plans');
  }

  void _newPlan([PlanSpec? initial]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewPlanScreen(
          services: widget.services,
          store: widget.store,
          initial: initial,
        ),
      ),
    );
  }

  void _open(SavedPlan plan) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlanResultScreen(
          services: widget.services,
          store: widget.store,
          spec: plan.spec,
          savedId: plan.id,
          name: plan.name,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(SavedPlan plan) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.deletePlanTitle),
        content: const Text(Strings.deletePlanBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Strings.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) await widget.store.delete(plan.id);
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    SettingsScreen(services: services, store: widget.store),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final plans = widget.store.plans;
          if (plans.isEmpty) {
            return _EmptyState(onNew: () => _newPlan(), onExample: _newPlan);
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 104),
            itemCount: plans.length,
            itemBuilder: (context, i) => _PlanCard(
              plan: plans[i],
              onTap: () => _open(plans[i]),
              onDelete: () => _confirmDelete(plans[i]),
            ),
          );
        },
      ),
      // The empty state has its own buttons, so the FAB never covers them.
      floatingActionButton: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => widget.store.plans.isEmpty
            ? const SizedBox.shrink()
            // Extra 16 dp on top of the Scaffold's 16 dp margin keeps the
            // FAB >= 32 dp above the banner (C24).
            : Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FloatingActionButton.extended(
                  onPressed: _newPlan,
                  icon: const Icon(Icons.add),
                  label: const Text(Strings.newPlan),
                ),
              ),
      ),
      // Policy: no ads on the first screen of the first session.
      // BannerSlot handles ads readiness itself. The rebuild on readiness
      // re-reads isFirstSession: home is built before StudioBootstrap has
      // started the session tracker, which reports "first session" until
      // then, and bootstrap starts the session before ads become ready.
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: services.ads.readiness,
        builder: (context, _, _) => Column(
          key: const Key('banner-area'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            BannerSlot(
              ads: services.ads,
              enabled: !services.session.isFirstSession,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onNew, required this.onExample});

  final VoidCallback onNew;
  final void Function(PlanSpec) onExample;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        // Bottom padding keeps New plan >= 32 dp from the banner (C24).
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.stairs_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(Strings.emptyTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            const Text(Strings.emptyBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(
              Strings.emptyExample,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => onExample(examplePlan),
              child: const Text(Strings.tryExample),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onNew,
              icon: const Icon(Icons.add),
              label: const Text(Strings.newPlan),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.onTap,
    required this.onDelete,
  });

  final SavedPlan plan;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = plan.isComplete
        ? Strings.planDone
        : Strings.progress(unitFor(plan.spec), plan.step + 1, plan.total);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        title: Text(plan.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(progress),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: plan.total == 0 ? 0 : plan.step / plan.total,
                color: scheme.secondary,
              ),
            ],
          ),
        ),
        onTap: onTap,
        trailing: IconButton(
          tooltip: Strings.delete,
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
