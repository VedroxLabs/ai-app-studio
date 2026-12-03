import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/engine.dart';

/// UK and US terms side by side, with search and category filters.
/// One in-content banner at the end of the list (never in the first
/// session).
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key, required this.scope});

  final AppScope scope;

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'glossary-banner');
  final _search = TextEditingController();
  late final List<GlossaryRow> _rows = widget.scope.engine.table.glossary;

  @override
  void initState() {
    super.initState();
    widget.scope.services.analytics.logScreen('glossary');
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    final banner = ContentBanner(
      key: _bannerKey,
      ads: scope.services.ads,
      session: scope.services.session,
      hideInFirstSession: true,
    );
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.glossaryTitle)),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final filter = scope.store.glossaryFilter;
          final rows = [
            for (final r in _rows)
              if ((filter == null || r.category == filter) &&
                  r.matches(_search.text))
                r,
          ];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  key: const Key('glossary-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: Strings.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: Strings.clearText,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final c in TermCategory.values)
                      FilterChip(
                        key: Key('filter-${c.name}'),
                        label: Text(Strings.category(c)),
                        selected: filter == c,
                        onSelected: (on) =>
                            scope.store.setGlossaryFilter(on ? c : null),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  key: const Key('glossary-list'),
                  // Full width: the banner needs 320 dp on a 320 dp phone.
                  padding: EdgeInsets.fromLTRB(
                    0,
                    8,
                    0,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: rows.length + 2,
                  itemBuilder: (context, i) {
                    if (i == 0) return const _HeaderRow();
                    if (i == rows.length + 1) {
                      return Column(
                        children: [
                          if (rows.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(Strings.glossaryEmpty),
                            ),
                          banner,
                        ],
                      );
                    }
                    return _GlossaryTile(row: rows[i - 1]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 4),
      child: Row(
        children: [
          Expanded(child: Text(Strings.ukColumn, style: style)),
          const SizedBox(width: 12),
          Expanded(child: Text(Strings.usColumn, style: style)),
        ],
      ),
    );
  }
}

class _GlossaryTile extends StatelessWidget {
  const _GlossaryTile({required this.row});

  final GlossaryRow row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: Key('glossary-${row.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(row.uk, style: text.titleMedium)),
                const SizedBox(width: 12),
                Expanded(child: Text(row.us, style: text.titleMedium)),
              ],
            ),
            if (row.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(row.note, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
