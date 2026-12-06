import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../data/motifs.dart';
import '../../engine/band.dart';
import '../../engine/design.dart';
import '../../engine/palette.dart';
import '../../strings.dart';
import '../common/app_deps.dart';
import '../common/band_view.dart';
import '../common/name_dialog.dart';
import '../library/library_screen.dart';
import '../settings/settings_screen.dart';
import '../stack/band_stack_screen.dart';
import '../stack/design_controller.dart';
import '../storage/app_store.dart';

enum _DesignAction { rename, duplicate, delete }

/// Home: saved designs.
class DesignsScreen extends StatefulWidget {
  const DesignsScreen({super.key, required this.deps});

  final AppDeps deps;

  @override
  State<DesignsScreen> createState() => _DesignsScreenState();
}

class _DesignsScreenState extends State<DesignsScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'designs-banner');

  AppStore get _store => widget.deps.store;

  @override
  void initState() {
    super.initState();
    widget.deps.services.analytics.logScreen('designs');
  }

  Future<T?> _push<T>(Widget screen) =>
      Navigator.of(context)
          .push<T>(MaterialPageRoute<T>(builder: (_) => screen));

  Future<void> _open(Design d) => _push<void>(
    BandStackScreen(deps: widget.deps, controller: DesignController(_store, d)),
  );

  Design _newDesign(Band Function() band) => Design(
    id: newId(),
    name: Strings.designName(_store.designs.length + 1),
    bands: [band()],
  );

  Future<void> _create(Design d) async {
    if (!await _store.add(d)) return;
    final saved = _store.byId(d.id);
    if (saved != null && mounted) await _open(saved);
  }

  Future<void> _newBlank() => _create(
    _newDesign(() => Band.blank(id: newId(), name: Strings.bandName(1))),
  );

  Future<void> _startFromLibrary() async {
    final m = await _push<Motif>(
      LibraryScreen(deps: widget.deps, colours: paletteColours(defaultPalette)),
    );
    if (m == null || _store.isFull) return;
    await _create(_newDesign(() => bandFromMotif(m, defaultPalette.length)));
  }

  Future<void> _action(Design d, _DesignAction a) async {
    switch (a) {
      case _DesignAction.rename:
        final name = await askName(
          context,
          title: Strings.renameDesign,
          initial: d.name,
        );
        if (name != null) await _store.update(d.copyWith(name: name));
      case _DesignAction.duplicate:
        await _store.add(d.copyWith(id: newId(), name: Strings.copyOf(d.name)));
      case _DesignAction.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(Strings.deleteDesignTitle),
            content: Text(Strings.deleteDesignBody(d.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(Strings.cancel),
              ),
              TextButton(
                key: const Key('confirm-delete'),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(Strings.delete),
              ),
            ],
          ),
        );
        if (ok ?? false) await _store.delete(d.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.deps.services;
    // Policy: no ads in the first session. This screen is built before
    // StudioBootstrap finishes, so the slot waits for ads readiness and reads
    // the session lazily. It sits at the end of the content, never pinned
    // under the New design button. The global key keeps one slot (and one
    // banner) across the empty state and the list.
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
            key: const Key('open-library'),
            tooltip: Strings.libraryTitle,
            icon: const Icon(Icons.grid_view),
            onPressed: _startFromLibrary,
          ),
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                _push<void>(SettingsScreen(services: services, store: _store)),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final designs = _store.designs;
          final text = Theme.of(context).textTheme;
          return ListView(
            padding: EdgeInsets.fromLTRB(
              0,
              12,
              0,
              MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              ...gutter(12, [
                if (designs.isEmpty) ...[
                  Text(Strings.emptyTitle, style: text.headlineSmall),
                  const SizedBox(height: 8),
                  Text(Strings.emptyBody, style: text.bodyLarge),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const Key('start-library'),
                      onPressed: _startFromLibrary,
                      icon: const Icon(Icons.grid_view),
                      label: const Text(Strings.startFromLibrary),
                    ),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(
                      Strings.designsHeader(designs.length),
                      style: text.titleMedium,
                    ),
                  ),
                  for (final d in designs)
                    _DesignCard(
                      design: d,
                      onTap: () => _open(d),
                      onAction: (a) => _action(d, a),
                      canDuplicate: !_store.isFull,
                    ),
                ],
              ]),
              banner,
            ],
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _store,
        builder: (context, _) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1),
              if (_store.isFull)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    Strings.designLimit,
                    key: const Key('design-limit'),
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
                    key: const Key('new-design'),
                    onPressed: _store.isFull ? null : _newBlank,
                    icon: const Icon(Icons.add),
                    label: const Text(Strings.newDesign),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesignCard extends StatelessWidget {
  const _DesignCard({
    required this.design,
    required this.onTap,
    required this.onAction,
    required this.canDuplicate,
  });

  final Design design;
  final VoidCallback onTap;
  final ValueChanged<_DesignAction> onAction;
  final bool canDuplicate;

  @override
  Widget build(BuildContext context) {
    final colours = paletteColours(design.palette);
    final text = Theme.of(context).textTheme;
    final count = design.chosenCount;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      design.name,
                      style: text.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, box) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final b in design.bands.take(4))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: BandThumbnail(
                                width: b.width,
                                rows: b.rows,
                                cells: b.cells,
                                colours: colours,
                                size: Size(box.maxWidth, 14),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (design.bands.length > 4)
                      Text(
                        Strings.moreBands(design.bands.length - 4),
                        style: text.bodySmall,
                      ),
                    const SizedBox(height: 6),
                    Text(
                      count == null
                          ? Strings.noCountYet(design.bands.length)
                          : Strings.cardCount(count, design.bands.length),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_DesignAction>(
                tooltip: Strings.designMenu,
                onSelected: onAction,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _DesignAction.rename,
                    child: Text(Strings.rename),
                  ),
                  PopupMenuItem(
                    value: _DesignAction.duplicate,
                    enabled: canDuplicate,
                    child: const Text(Strings.duplicate),
                  ),
                  const PopupMenuItem(
                    value: _DesignAction.delete,
                    child: Text(Strings.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
