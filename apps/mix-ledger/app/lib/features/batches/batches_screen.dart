import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../calculator/calculator_screen.dart';
import '../detail/batch_detail_screen.dart';
import '../editor/batch_editor_screen.dart';
import '../engine/batch.dart';
import '../settings/settings_screen.dart';
import 'batch_card.dart';

/// Home: the ledger [B2]. Calculator and Settings sit in the overflow menu
/// only.
class BatchesScreen extends StatefulWidget {
  const BatchesScreen({super.key, required this.scope});

  final AppScope scope;

  @override
  State<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends State<BatchesScreen> {
  final _bannerKey = GlobalKey();
  bool _showDumped = false;

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('batches');
  }

  Future<void> _mix() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BatchEditorScreen(scope: scope)),
    );
  }

  Future<void> _open(Batch b) async {
    final visit = DetailVisit();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BatchDetailScreen(scope: scope, batchId: b.id, visit: visit),
      ),
    );
    await scope.adBreaks.leftDetail(savedSomething: visit.saved);
  }

  void _menu(String value) {
    final Widget screen = switch (value) {
      'calculator' => CalculatorScreen(services: scope.services),
      _ => SettingsScreen(scope: scope),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final services = scope.services;
    // No ads in the first session. Batches is built before StudioBootstrap
    // finishes, so the slot waits for readiness and reads the session
    // lazily. Global key: one slot across empty state and list.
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
          PopupMenuButton<String>(
            key: const Key('overflow'),
            tooltip: Strings.more,
            onSelected: _menu,
            itemBuilder: (_) => const [
              PopupMenuItem(
                key: Key('menu-calculator'),
                value: 'calculator',
                child: Text(Strings.calculatorTitle),
              ),
              PopupMenuItem(
                key: Key('menu-settings'),
                value: 'settings',
                child: Text(Strings.settingsTitle),
              ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) => _body(context, banner),
      ),
      // Pinned, not floating: nothing may ever sit over the banner.
      bottomNavigationBar: SafeArea(
        child: ListenableBuilder(
          listenable: scope.store,
          builder: (context, _) {
            final full = scope.store.isFull;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1),
                if (full)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      Strings.batchLimit,
                      key: const Key('batch-limit'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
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
                      key: const Key('mix-batch'),
                      onPressed: full ? null : _mix,
                      icon: const Icon(Icons.add),
                      label: const Text(Strings.mixBatch),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Widget banner) {
    final text = Theme.of(context).textTheme;
    final today = scope.today;
    final all = scope.store.batches;
    final active = [
      for (final b in all.reversed)
        if (!b.isDumped) b,
    ];
    final dumped = [
      for (final b in all.reversed)
        if (b.isDumped) b,
    ]..sort((a, b) => b.dumpedOn!.compareTo(a.dumpedOn!));

    if (all.isEmpty) {
      return ListView(
        key: const Key('batches-list'),
        padding: const EdgeInsets.only(top: 48),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Icon(Icons.science_outlined, size: 48),
                const SizedBox(height: 12),
                Text(
                  Strings.emptyTitle,
                  key: const Key('empty-title'),
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  Strings.emptyBody,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          banner,
        ],
      );
    }

    // Rows: header, active cards, dumped toggle, dumped cards, banner.
    final rows = <Widget Function()>[
      () => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(Strings.activeSection, style: text.titleSmall),
      ),
      for (final b in active)
        () => BatchCard(
          key: ValueKey('batch-${b.id}'),
          batch: b,
          today: today,
          onTap: () => _open(b),
        ),
      if (dumped.isNotEmpty)
        () => InkWell(
          key: const Key('dumped-toggle'),
          onTap: () => setState(() => _showDumped = !_showDumped),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Strings.dumpedSection(dumped.length),
                      style: text.titleSmall,
                    ),
                  ),
                  Icon(_showDumped ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
        ),
      if (_showDumped)
        for (final b in dumped)
          () => BatchCard(
            key: ValueKey('batch-${b.id}'),
            batch: b,
            today: today,
            onTap: () => _open(b),
          ),
      () => banner,
    ];
    // Lazy: 200 batches stay smooth. No horizontal padding: the banner
    // needs the full 320 dp on a 320 dp phone.
    return ListView.builder(
      key: const Key('batches-list'),
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: rows.length,
      itemBuilder: (context, i) => rows[i](),
    );
  }
}
