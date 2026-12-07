import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';
import '../data/models.dart';
import 'card_export.dart';
import 'card_layouts.dart';
import 'card_painter.dart';

/// Screen 6: menu, place cards and thank-you notes with the host's monogram.
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key, required this.dinnerId});

  final String dinnerId;

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  CardType _type = CardType.menu;
  final _layout = <CardType, String>{};
  PaperSize? _paper;
  String? _guest;
  TextEditingController? _thanks;

  @override
  void dispose() {
    _thanks?.dispose();
    super.dispose();
  }

  String _fileBase(Dinner d) {
    final occ = d.occasion.trim().isEmpty ? 'dinner' : d.occasion.trim();
    final slug = occ
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final type = switch (_type) {
      CardType.menu => 'menu',
      CardType.place => 'place-cards',
      CardType.thanks => 'thank-you',
    };
    return '${slug.isEmpty ? 'dinner' : slug}-${d.date.iso}-$type';
  }

  Future<void> _export(
    FolioController c,
    Dinner d,
    CardLayout layout, {
    required bool pdf,
  }) async {
    final destination = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text(Strings.shareFile),
              onTap: () => Navigator.pop(context, 'share'),
            ),
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: const Text(Strings.saveToDevice),
              onTap: () => Navigator.pop(context, 'save'),
            ),
          ],
        ),
      ),
    );
    if (destination == null || !mounted) return;
    final files = FolioScope.filesOf(context);
    final paper = _paper ?? c.paper;
    final Uint8List bytes;
    final String name;
    final String mime;
    if (pdf) {
      bytes = await withProgress(
        context,
        Strings.preparing,
        (_) => exportCardsPdf(c, d, layout, paper),
      );
      name = '${_fileBase(d)}.pdf';
      mime = 'application/pdf';
    } else {
      final guest = _currentGuest(c, d);
      final content = cardContent(c, d, layout, guestId: guest);
      bytes = await withProgress(
        context,
        Strings.preparing,
        (_) => renderFacePng(buildFace(layout, content)),
      );
      final who = guest == null
          ? ''
          : '-${(c.folio.guests[guest]?.shortName ?? '').toLowerCase()}';
      name = '${_fileBase(d)}$who.png';
      mime = 'image/png';
    }
    if (!mounted) return;
    try {
      if (destination == 'share') {
        await files.shareFile(name, mime, bytes);
      } else {
        final ok = await files.saveDocument(name, mime, bytes);
        if (mounted) {
          showMessage(context, ok ? Strings.saved : Strings.notSaved);
        }
      }
    } on Object {
      // Platform channel or share sheet failure (busy, io).
      if (mounted) showMessage(context, Strings.notSaved);
    }
  }

  String? _currentGuest(FolioController c, Dinner d) {
    if (_type == CardType.menu) return null;
    final guests = cardGuests(c, d);
    if (guests.isEmpty) return null;
    return guests.contains(_guest) ? _guest : guests.first;
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final d = c.folio.dinners[widget.dinnerId];
    if (d == null) return const Scaffold();
    _thanks ??= TextEditingController(text: d.thanksNote);
    final layouts = layoutsFor(_type, hasCode: c.edition != null);
    final layout = layouts.firstWhere(
      (l) => l.id == _layout[_type],
      orElse: () => layouts.first,
    );
    final guests = cardGuests(c, d);
    final guest = _currentGuest(c, d);
    final needsGuest = _type != CardType.menu;
    final face = buildFace(layout, cardContent(c, d, layout, guestId: guest));
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.cardsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(HfSpace.m),
        children: [
          SegmentedButton<CardType>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: CardType.menu,
                label: Text(Strings.typeMenu),
              ),
              ButtonSegment(
                value: CardType.place,
                label: Text(Strings.typePlace),
              ),
              ButtonSegment(
                value: CardType.thanks,
                label: Text(Strings.typeThanks),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SectionLabel(Strings.layoutLabel),
          Wrap(
            spacing: HfSpace.s,
            runSpacing: HfSpace.xs,
            children: [
              for (final l in layouts)
                ChoiceChip(
                  label: Text(Strings.layoutName(l.id)),
                  avatar: l.foundingOnly ? const Glyph('seal', size: 18) : null,
                  selected: l.id == layout.id,
                  onSelected: (_) => setState(() => _layout[_type] = l.id),
                ),
            ],
          ),
          if (needsGuest && guests.length > 1) ...[
            const SectionLabel(Strings.previewFor),
            DropdownButton<String>(
              isExpanded: true,
              value: guest,
              items: [
                for (final g in guests)
                  DropdownMenuItem(
                    value: g,
                    child: Text(c.folio.guests[g]!.name),
                  ),
              ],
              onChanged: (g) => setState(() => _guest = g),
            ),
          ],
          const SizedBox(height: HfSpace.m),
          if (needsGuest && guests.isEmpty)
            const EmptyState(glyph: 'cards', text: Strings.noGuestsForCards)
          else
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AnimatedSwitcher(
                  duration: HfMotion.medium,
                  child: DecoratedBox(
                    key: ValueKey('${layout.id}|$guest|${c.initials}'),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CardFaceView(face: face),
                  ),
                ),
              ),
            ),
          if (_type == CardType.thanks) ...[
            const SizedBox(height: HfSpace.m),
            TextField(
              controller: _thanks,
              maxLines: 3,
              minLines: 2,
              maxLength: 220,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: Strings.thanksMessageLabel,
                hintText: Strings.thanksDefault,
              ),
              onChanged: (v) {
                final current = c.folio.dinners[d.id];
                if (current != null) {
                  c.saveDinner(current.copyWith(thanksNote: v));
                }
              },
            ),
          ],
          if (c.edition != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(Strings.showSealLabel),
              value: c.showSeal,
              onChanged: c.setShowSeal,
            ),
          const SectionLabel(Strings.paperLabel),
          SegmentedButton<PaperSize>(
            showSelectedIcon: false,
            segments: [
              for (final p in PaperSize.values)
                ButtonSegment(value: p, label: Text(Strings.paperName(p.name))),
            ],
            selected: {_paper ?? c.paper},
            onSelectionChanged: (s) => setState(() => _paper = s.first),
          ),
          const SizedBox(height: HfSpace.l),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text(Strings.exportPdf),
                  onPressed: needsGuest && guests.isEmpty
                      ? null
                      : () => _export(c, d, layout, pdf: true),
                ),
              ),
              const SizedBox(width: HfSpace.m),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: const Text(Strings.exportPng),
                  onPressed: needsGuest && guests.isEmpty
                      ? null
                      : () => _export(c, d, layout, pdf: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: HfSpace.s),
          Text(
            Strings.paperName((_paper ?? c.paper).name),
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
