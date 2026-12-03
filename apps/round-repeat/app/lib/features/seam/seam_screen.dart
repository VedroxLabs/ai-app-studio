import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../engine/design.dart';
import '../../engine/seam.dart';
import '../../strings.dart';
import '../common/app_deps.dart';
import '../stack/design_controller.dart';
import 'seam_raster.dart';

/// Tracks one visit to the Seam view, so leaving after an export can be a
/// natural break (the only interstitial placement).
class SeamVisit {
  bool exported = false;
}

/// Base cell height in dp before zoom.
const double seamCellHeight = 12;

/// The unrolled round at true gauge. No ads on this screen.
class SeamScreen extends StatefulWidget {
  const SeamScreen({
    super.key,
    required this.deps,
    required this.controller,
    required this.visit,
  });

  final AppDeps deps;
  final DesignController controller;
  final SeamVisit visit;

  @override
  State<SeamScreen> createState() => _SeamScreenState();
}

class _SeamScreenState extends State<SeamScreen> {
  ui.Image? _image;
  Design? _drawn;
  int? _count;
  SeamLayout? _layout;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    widget.deps.services.analytics.logScreen('seam');
    widget.controller.addListener(_onDesign);
    _redraw();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onDesign);
    _image?.dispose();
    super.dispose();
  }

  /// Rasterised once per change of the design; pan and zoom never redo it.
  void _redraw() {
    final d = widget.controller.design;
    if (identical(d, _drawn)) return;
    final count = d.seamCount;
    _image?.dispose();
    _drawn = d;
    _count = count;
    _layout = count == null ? null : SeamLayout(d, count);
    _image = count == null ? null : rasteriseSeam(d, count);
  }

  void _onDesign() => setState(_redraw);

  Future<void> _export() async {
    final full = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  Strings.exportTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                key: const Key('export-full'),
                leading: const Icon(Icons.panorama_horizontal),
                title: const Text(Strings.exportFull),
                subtitle: const Text(Strings.exportFullHelp),
                onTap: () => Navigator.of(context).pop(true),
              ),
              ListTile(
                key: const Key('export-repeats'),
                leading: const Icon(Icons.view_agenda_outlined),
                title: const Text(Strings.exportRepeats),
                subtitle: const Text(Strings.exportRepeatsHelp),
                onTap: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (full == null || !mounted) return;
    final d = widget.controller.design;
    final count = _count;
    if (count == null) return;
    setState(() => _exporting = true);
    try {
      final png = full
          ? await exportFullRound(d, count)
          : await exportRepeats(d);
      await widget.deps.share(
        png.bytes,
        full ? Strings.fileFull(d.name, count) : Strings.fileRepeats(d.name),
      );
      widget.visit.exported = true;
      widget.deps.services.analytics.logEvent('export', {
        'mode': full ? 'full' : 'repeats',
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(Strings.exportFailed)));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.controller.design;
    final count = _count;
    final image = _image;
    final layout = _layout;
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.seamTitle),
        actions: [
          IconButton(
            key: const Key('export'),
            tooltip: Strings.exportTooltip,
            icon: _exporting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
            onPressed: count == null || _exporting ? null : _export,
          ),
        ],
      ),
      body: count == null || image == null || layout == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(Strings.seamNoCount, textAlign: TextAlign.center),
              ),
            )
          : SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        Strings.seamSummary(count, d.stsPer10, d.rowsPer10),
                        key: const Key('seam-summary'),
                      ),
                    ),
                    Expanded(
                      child: _Round(image: image, layout: layout),
                    ),
                    const Divider(height: 1),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: box.maxHeight * 0.4,
                      ),
                      child: _Legend(layout: layout),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.image, required this.layout});

  final ui.Image image;
  final SeamLayout layout;

  @override
  Widget build(BuildContext context) {
    final size = Size(
      layout.count * seamCellHeight * layout.aspect,
      layout.totalRows * seamCellHeight,
    );
    return ClipRect(
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: InteractiveViewer(
          key: const Key('seam-viewer'),
          constrained: false,
          minScale: 0.05,
          maxScale: 10,
          boundaryMargin: const EdgeInsets.all(48),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(
              child: CustomPaint(
                key: const Key('seam-canvas'),
                size: size,
                painter: SeamPainter(image, layout),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.layout});

  final SeamLayout layout;

  @override
  Widget build(BuildContext context) {
    final breaking = layout.breaking;
    final fillers = [
      for (final b in layout.bands)
        if (b.filler && b.leftover > 0) b,
    ];
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      children: [
        _LegendRow(
          mark: Container(width: 4, height: 20, color: AppTheme.coral),
          text: Strings.startMarker,
        ),
        if (breaking.isEmpty)
          const _LegendRow(
            mark: Icon(Icons.check_circle_outline, size: 20),
            text: Strings.seamAllFit,
          ),
        for (final b in breaking)
          _LegendRow(
            key: Key('break-${b.index}'),
            mark: const _DashMark(),
            text: Strings.leftOver(b.name, b.leftover),
          ),
        for (final b in fillers)
          _LegendRow(
            key: Key('filler-${b.index}'),
            mark: const Icon(Icons.space_bar, size: 20),
            text: Strings.fillerNote(b.name, b.leftover),
          ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({super.key, required this.mark, required this.text});

  final Widget mark;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(width: 24, child: Center(child: mark)),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _DashMark extends StatelessWidget {
  const _DashMark();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Container(
          width: 5,
          height: 3,
          margin: const EdgeInsets.only(right: 2),
          color: AppTheme.coral,
        ),
    ],
  );
}
