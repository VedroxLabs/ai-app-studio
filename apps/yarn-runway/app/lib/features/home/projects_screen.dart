import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../buy/buy_screen.dart';
import '../check/check_screen.dart';
import '../projects/project.dart';
import '../runway/runway.dart';
import '../settings/settings_screen.dart';
import '../storage/app_store.dart';
import '../verdict/verdict_screen.dart';
import '../verdict/verdict_widgets.dart';

/// The worked example from the empty state (spec acceptance criterion 1).
const Project exampleProject = Project(
  id: '',
  name: Strings.defaultProjectName,
  colours: [YarnColour(before: 50, after: 47.6)],
  rowsNeeded: 18,
);

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({
    super.key,
    required this.services,
    required this.store,
  });

  final StudioServices services;
  final AppStore store;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'projects-banner');

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('projects');
  }

  void _push(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  void _newCheck([Project? initial]) => _push(
    CheckScreen(
      services: widget.services,
      store: widget.store,
      initial: initial,
    ),
  );

  void _open(Project p) => _push(
    VerdictScreen(
      services: widget.services,
      store: widget.store,
      projectId: p.id,
    ),
  );

  Future<void> _confirmDelete(Project p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.deleteTitle),
        content: const Text(Strings.deleteBody),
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
    if (ok ?? false) await widget.store.delete(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    // Policy: no ads on this screen during the first session. Projects is
    // built before StudioBootstrap finishes, so the slot waits for ads
    // readiness and reads the session lazily. It sits at the end of the
    // content, never pinned under the New check button.
    // Global key: the same slot (and banner) survives adding or deleting a
    // project and the switch between the walkthrough and the list.
    final banner = ContentBanner(
      key: _bannerKey,
      ads: services.ads,
      session: services.session,
      hideInFirstSession: true,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: Strings.buyEstimate,
            icon: const Icon(Icons.shopping_basket_outlined),
            onPressed: () =>
                _push(BuyScreen(services: services, store: widget.store)),
          ),
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                _push(SettingsScreen(services: services, store: widget.store)),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final projects = widget.store.projects;
          if (projects.isEmpty) {
            return _Walkthrough(
              onExample: () => _newCheck(exampleProject),
              banner: banner,
            );
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(
              12,
              12,
              12,
              MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                child: Text(
                  Strings.projectsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final p in projects)
                _ProjectCard(
                  project: p,
                  result: widget.store.resultFor(p),
                  onTap: () => _open(p),
                  onDelete: () => _confirmDelete(p),
                ),
              banner,
            ],
          );
        },
      ),
      // Pinned, not floating: nothing may ever sit over the in-content
      // banner, at any scroll position.
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                ContentBanner.actionBarTopPadding,
                16,
                8,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('new-check'),
                  onPressed: _newCheck,
                  icon: const Icon(Icons.scale_outlined),
                  label: const Text(Strings.newCheck),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state: the three-step method, shown with the worked example.
class _Walkthrough extends StatelessWidget {
  const _Walkthrough({required this.onExample, required this.banner});

  final VoidCallback onExample;
  final Widget banner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget step(int n, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.sunflower,
            foregroundColor: AppTheme.charcoal,
            child: Text(
              '$n',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(Strings.emptyTitle, style: text.headlineSmall),
        const SizedBox(height: 8),
        Text(Strings.emptyBody, style: text.bodyLarge),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Strings.howTitle, style: text.titleMedium),
                const SizedBox(height: 8),
                step(1, Strings.how1),
                step(2, Strings.how2),
                step(3, Strings.how3),
                const Divider(height: 24),
                Row(
                  children: [
                    const VerdictChip(verdict: Verdict.tight),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(Strings.howResult, style: text.bodyMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: onExample,
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text(Strings.tryExample),
                  ),
                ),
              ],
            ),
          ),
        ),
        banner,
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.result,
    required this.onTap,
    required this.onDelete,
  });

  final Project project;
  final RunwayResult? result;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final rounds = project.kind == RowKind.round;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    if (r != null) ...[
                      VerdictChip(verdict: r.verdict),
                      const SizedBox(height: 6),
                      Text(
                        Strings.cardSummary(
                          rounds,
                          r.rowsLeft < 0 ? 0 : r.rowsLeft,
                          r.rowsNeeded,
                        ),
                      ),
                    ] else
                      const Text(Strings.cardInvalid),
                    Text(
                      Strings.weighedTimes(project.weighings),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: Strings.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
