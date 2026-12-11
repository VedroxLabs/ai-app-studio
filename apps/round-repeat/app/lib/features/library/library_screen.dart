import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../data/motifs.dart';
import '../../strings.dart';
import '../common/app_deps.dart';
import '../common/band_view.dart';

/// The motif library. Tapping a motif returns it to the caller.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.deps, required this.colours});

  final AppDeps deps;

  /// Colours to draw the thumbnails with (the current design's palette).
  final List<Color> colours;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'library-banner');
  int? _width;

  @override
  void initState() {
    super.initState();
    widget.deps.services.analytics.logScreen('library');
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.deps.services;
    final shown = [
      for (final m in motifLibrary)
        if (_width == null || m.width == _width) m,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.libraryTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          8,
          0,
          MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ...gutter(12, [
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(Strings.libraryHelp),
            ),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  key: const Key('width-all'),
                  label: const Text(Strings.allWidths),
                  selected: _width == null,
                  onSelected: (_) => setState(() => _width = null),
                ),
                for (final w in motifWidths)
                  ChoiceChip(
                    key: Key('width-$w'),
                    label: Text(Strings.widthChip(w)),
                    selected: _width == w,
                    onSelected: (_) => setState(() => _width = w),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final m in shown)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  key: Key('motif-${m.id}'),
                  leading: BandThumbnail(
                    width: m.width,
                    rows: m.rows,
                    cells: m.cells,
                    colours: widget.colours,
                  ),
                  title: Text(Strings.motifName(m.family.name, m.width)),
                  subtitle: Text(Strings.bandSize(m.width, m.rows)),
                  onTap: () => Navigator.of(context).pop(m),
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
    );
  }
}
