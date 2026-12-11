import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../data/motifs.dart';
import '../../engine/band.dart';
import '../../engine/design.dart';
import '../../engine/limits.dart';
import '../../engine/palette.dart';
import '../../strings.dart';
import '../ads/ad_breaks.dart';
import '../common/app_deps.dart';
import '../common/band_view.dart';
import '../common/name_dialog.dart';
import '../editor/band_editor_screen.dart';
import '../fit/fit_screen.dart';
import '../library/library_screen.dart';
import '../seam/seam_screen.dart';
import '../storage/app_store.dart';
import 'design_controller.dart';

/// A band made from a library motif, fitted to a palette of [colours].
Band bandFromMotif(Motif m, int colours) => Band(
  id: newId(),
  name: Strings.motifName(m.family.name, m.width),
  width: m.width,
  rows: m.rows,
  cells: m.cells,
).clampColours(colours, replacement: 1);

/// The count chip text for [d].
String countChipText(Design d) {
  final chosen = d.chosenCount;
  if (chosen != null) {
    final breaking = d.breakingBands(chosen).length;
    return breaking == 0
        ? Strings.everyBandFits(chosen)
        : Strings.bandsBreak(chosen, breaking);
  }
  final r = d.solveTarget();
  if (r == null) return Strings.setTarget;
  return r.hasPractical
      ? Strings.everyBandFits(r.best.count)
      : Strings.noFitNear(r.target);
}

enum _BandAction { edit, rename, duplicate, filler, delete }

/// Band stack: the design itself.
class BandStackScreen extends StatefulWidget {
  const BandStackScreen({
    super.key,
    required this.deps,
    required this.controller,
  });

  final AppDeps deps;
  final DesignController controller;

  @override
  State<BandStackScreen> createState() => _BandStackScreenState();
}

class _BandStackScreenState extends State<BandStackScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'stack-banner');

  DesignController get _c => widget.controller;
  Design get _d => _c.design;

  @override
  void initState() {
    super.initState();
    widget.deps.services.analytics.logScreen('band_stack');
  }

  Future<T?> _push<T>(Widget screen) =>
      Navigator.of(context)
          .push<T>(MaterialPageRoute<T>(builder: (_) => screen));

  Future<void> _edit(int index) async {
    final before = _c.beginBatch();
    await _push<void>(
      BandEditorScreen(
        band: _d.bands[index],
        colours: paletteColours(_d.palette),
        onChanged: (b) {
          final i = _c.design.bands.indexWhere((x) => x.id == b.id);
          if (i >= 0) _c.apply(_c.design.withBand(i, b), record: false);
        },
      ),
    );
    _c.endBatch(before);
  }

  void _addBlank() {
    if (_d.bands.length >= maxBands) return;
    _c.apply(
      _d.copyWith(
        bands: [
          ..._d.bands,
          Band.blank(id: newId(), name: Strings.bandName(_d.bands.length + 1)),
        ],
      ),
    );
  }

  Future<void> _addFromLibrary() async {
    if (_d.bands.length >= maxBands) return;
    final m = await _push<Motif>(
      LibraryScreen(deps: widget.deps, colours: paletteColours(_d.palette)),
    );
    if (m == null || _d.bands.length >= maxBands) return;
    _c.apply(
      _d.copyWith(bands: [..._d.bands, bandFromMotif(m, _d.palette.length)]),
    );
  }

  Future<void> _bandAction(int i, _BandAction action) async {
    final b = _d.bands[i];
    switch (action) {
      case _BandAction.edit:
        await _edit(i);
      case _BandAction.rename:
        final name = await askName(
          context,
          title: Strings.renameBand,
          initial: b.name,
        );
        if (name != null) _c.apply(_d.withBand(i, b.copyWith(name: name)));
      case _BandAction.duplicate:
        if (_d.bands.length >= maxBands) return;
        _c.apply(
          _d.copyWith(
            bands: [..._d.bands]
              ..insert(
                i + 1,
                b.copyWith(id: newId(), name: Strings.copyOf(b.name)),
              ),
          ),
        );
      case _BandAction.filler:
        _c.apply(_d.withBand(i, b.copyWith(filler: !b.filler)));
      case _BandAction.delete:
        if (_d.bands.length <= minBands) return;
        _c.apply(_d.copyWith(bands: [..._d.bands]..removeAt(i)));
    }
  }

  /// [to] is already adjusted for the removed item (onReorderItem).
  void _reorder(int from, int to) {
    if (from == to) return;
    final bands = [..._d.bands];
    final b = bands.removeAt(from);
    bands.insert(to, b);
    _c.apply(_d.copyWith(bands: bands));
  }

  Future<void> _rename() async {
    final name = await askName(
      context,
      title: Strings.renameDesign,
      initial: _d.name,
    );
    if (name != null) _c.apply(_d.copyWith(name: name));
  }

  Future<void> _editColour(int index) async {
    final result = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _SwatchSheet(
        current: index < _d.palette.length ? _d.palette[index] : null,
        canRemove: index > 0 && _d.palette.length > minPaletteColours,
      ),
    );
    if (result == null) return;
    if (result == _SwatchSheet.remove) {
      _c.apply(
        _d.copyWith(
          palette: [..._d.palette]..removeAt(index),
          bands: [for (final b in _d.bands) b.withColourRemoved(index)],
        ),
      );
    } else if (index < _d.palette.length) {
      _c.apply(_d.copyWith(palette: [..._d.palette]..[index] = result));
    } else {
      _c.apply(_d.copyWith(palette: [..._d.palette, result]));
    }
  }

  void _openFit() => _push<void>(FitScreen(deps: widget.deps, controller: _c));

  Future<void> _openSeam() async {
    final visit = SeamVisit();
    await _push<void>(
      SeamScreen(deps: widget.deps, controller: _c, visit: visit),
    );
    await leftSeamView(widget.deps.services, exported: visit.exported);
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.deps.services;
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final d = _d;
        final colours = paletteColours(d.palette);
        final full = d.bands.length >= maxBands;
        final text = Theme.of(context).textTheme;
        return Scaffold(
          appBar: AppBar(
            title: Text(d.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                key: const Key('stack-undo'),
                tooltip: Strings.undo,
                icon: const Icon(Icons.undo),
                onPressed: _c.canUndo ? _c.undo : null,
              ),
              IconButton(
                tooltip: Strings.renameDesign,
                icon: const Icon(Icons.drive_file_rename_outline),
                onPressed: _rename,
              ),
            ],
          ),
          body: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            padding: EdgeInsets.fromLTRB(
              0,
              8,
              0,
              MediaQuery.paddingOf(context).bottom,
            ),
            header: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ActionChip(
                    key: const Key('count-chip'),
                    avatar: const Icon(Icons.calculate_outlined, size: 18),
                    label: Text(countChipText(d)),
                    onPressed: _openFit,
                  ),
                  const SizedBox(height: 12),
                  Text(Strings.paletteSection, style: text.titleSmall),
                  Wrap(
                    children: [
                      for (var i = 0; i < d.palette.length; i++)
                        _PaletteButton(
                          key: Key('palette-$i'),
                          colour: colours[i],
                          label: Strings.colourLabel(i),
                          onTap: () => _editColour(i),
                        ),
                      if (d.palette.length < maxPaletteColours)
                        IconButton(
                          key: const Key('palette-add'),
                          tooltip: Strings.addColour,
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _editColour(d.palette.length),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Strings.bandsSection(d.bands.length),
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...gutter(12, [
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('add-blank'),
                        onPressed: full ? null : _addBlank,
                        icon: const Icon(Icons.add),
                        label: const Text(Strings.addBlank),
                      ),
                      OutlinedButton.icon(
                        key: const Key('add-library'),
                        onPressed: full ? null : _addFromLibrary,
                        icon: const Icon(Icons.grid_view),
                        label: const Text(Strings.addFromLibrary),
                      ),
                    ],
                  ),
                  if (full)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        Strings.bandLimit,
                        key: const Key('band-limit'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ]),
                ContentBanner(
                  key: _bannerKey,
                  ads: services.ads,
                  session: services.session,
                  hideInFirstSession: true,
                ),
              ],
            ),
            itemCount: d.bands.length,
            onReorderItem: _reorder,
            itemBuilder: (context, i) {
              final b = d.bands[i];
              return Card(
                key: ValueKey(b.id),
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                child: ListTile(
                  key: Key('band-$i'),
                  contentPadding: const EdgeInsets.only(left: 12),
                  onTap: () => _edit(i),
                  leading: BandThumbnail(
                    width: b.width,
                    rows: b.rows,
                    cells: b.cells,
                    colours: colours,
                  ),
                  title: Text(b.name, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    b.filler
                        ? Strings.bandSizeFiller(b.width, b.rows)
                        : Strings.bandSize(b.width, b.rows),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<_BandAction>(
                        key: Key('band-menu-$i'),
                        tooltip: Strings.bandMenu,
                        onSelected: (a) => _bandAction(i, a),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: _BandAction.edit,
                            child: Text(Strings.edit),
                          ),
                          const PopupMenuItem(
                            value: _BandAction.rename,
                            child: Text(Strings.rename),
                          ),
                          PopupMenuItem(
                            value: _BandAction.duplicate,
                            enabled: !full,
                            child: const Text(Strings.duplicate),
                          ),
                          PopupMenuItem(
                            value: _BandAction.filler,
                            child: Text(
                              b.filler ? Strings.fillerOff : Strings.fillerOn,
                            ),
                          ),
                          PopupMenuItem(
                            value: _BandAction.delete,
                            enabled: d.bands.length > minBands,
                            child: const Text(Strings.delete),
                          ),
                        ],
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Pinned, not floating: nothing ever sits over the in-content
          // banner, and the bar ends above the navigation bar.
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
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('open-fit'),
                          onPressed: _openFit,
                          icon: const Icon(Icons.calculate_outlined),
                          label: const Text(Strings.fitButton),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('open-seam'),
                          onPressed: d.seamCount == null ? null : _openSeam,
                          icon: const Icon(Icons.panorama_horizontal),
                          label: const Text(Strings.seamButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PaletteButton extends StatelessWidget {
  const _PaletteButton({
    super.key,
    required this.colour,
    required this.label,
    required this.onTap,
  });

  final Color colour;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkResponse(
      onTap: onTap,
      radius: 28,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colour,
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Picks one of the 16 fixed swatches, or removes the colour.
class _SwatchSheet extends StatelessWidget {
  const _SwatchSheet({required this.current, required this.canRemove});

  /// Returned instead of a swatch index to remove the colour.
  static const int remove = -1;

  final int? current;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Strings.pickColour,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var s = 0; s < swatchArgb.length; s++)
                  Semantics(
                    button: true,
                    selected: s == current,
                    label: Strings.swatchNames[s],
                    child: InkResponse(
                      key: Key('swatch-$s'),
                      onTap: () => Navigator.of(context).pop(s),
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: swatch(s),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: s == current
                                    ? scheme.primary
                                    : scheme.outline,
                                width: s == current ? 4 : 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (canRemove) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                key: const Key('remove-colour'),
                onPressed: () => Navigator.of(context).pop(remove),
                icon: const Icon(Icons.delete_outline),
                label: const Text(Strings.removeColour),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
