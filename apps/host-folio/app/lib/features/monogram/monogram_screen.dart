import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../cards/card_ops.dart';
import '../cards/card_painter.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';
import '../edition/edition_code.dart';

/// Screen 9: monogram editor and the optional edition code.
class MonogramScreen extends StatefulWidget {
  const MonogramScreen({super.key});

  @override
  State<MonogramScreen> createState() => _MonogramScreenState();
}

class _MonogramScreenState extends State<MonogramScreen> {
  late final TextEditingController _initials;
  final _code = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _initials = TextEditingController(text: FolioScope.read(context).initials);
  }

  @override
  void dispose() {
    _initials.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _enter(FolioController c) async {
    setState(() {
      _checking = true;
      _error = null;
    });
    final ok = await c.enterCode(_code.text);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _error = ok ? null : Strings.invalidCode;
    });
    if (ok) {
      HapticFeedback.lightImpact();
      _code.clear();
      showMessage(context, Strings.codeAdded);
    }
  }

  Future<void> _remove(FolioController c) async {
    final ok = await confirm(
      context,
      message: Strings.removeCodeConfirm,
      action: Strings.removeCodeLabel,
    );
    if (ok) await c.removeCode();
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final text = Theme.of(context).textTheme;
    final holding = c.edition;
    final initials = c.initials.isEmpty ? 'H' : c.initials;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.monogramTitle)),
      body: ListView(
        padding: const EdgeInsets.all(HfSpace.m),
        children: [
          const SectionLabel(Strings.monogramSection),
          Center(
            child: MonogramView(initials: initials, crest: c.crest, size: 140),
          ),
          const SizedBox(height: HfSpace.m),
          TextField(
            controller: _initials,
            maxLength: 3,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-zÀ-ɏ]')),
            ],
            decoration: const InputDecoration(
              labelText: Strings.initialsLabel,
              helperText: Strings.initialsHelper,
            ),
            onChanged: (v) {
              final clean = FolioController.cleanInitials(v);
              if (clean.isNotEmpty) c.setMonogram(clean, c.crest);
            },
          ),
          const SectionLabel(Strings.crestStyleLabel),
          CrestPicker(
            initials: initials,
            selected: c.crest,
            onSelected: (s) => c.setMonogram(initials, s),
          ),
          const SectionLabel(Strings.editionSection),
          Text(Strings.editionLine, style: text.bodyLarge),
          const SizedBox(height: HfSpace.m),
          if (holding != null) ...[
            Text(Strings.sealPreview, style: text.titleMedium),
            const SizedBox(height: HfSpace.s),
            Center(
              child: SizedBox(
                width: 140,
                height: 140,
                child: Semantics(
                  label: holding.sealText,
                  child: CardFaceView(
                    paper: false,
                    face: CardFace(
                      60,
                      60,
                      sealOps(holding.owned, const Rect.fromLTWH(0, 0, 60, 60)),
                      label: holding.sealText,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: HfSpace.s),
            Text(
              holding.sealText,
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
            const SizedBox(height: HfSpace.s),
            Text(Strings.exclusiveLayouts, style: text.bodyMedium),
            if (holding.owned.type == EditionType.founding)
              for (final g in holding.guestCodes)
                Padding(
                  padding: const EdgeInsets.only(top: HfSpace.s),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.share_outlined),
                    label: Text(Strings.passOnGuest(g.guestIndex)),
                    onPressed: () =>
                        FolioScope.filesOf(context)
                            .shareText(Strings.guestCodeShareText(g.text)),
                  ),
                ),
            const SizedBox(height: HfSpace.s),
            TextButton(
              onPressed: () => _remove(c),
              child: const Text(Strings.removeCodeLabel),
            ),
          ] else if (c.verifier == null)
            Text(
              Strings.codesInactive,
              style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            )
          else ...[
            Text(Strings.enterCode, style: text.titleMedium),
            const SizedBox(height: HfSpace.s),
            TextField(
              controller: _code,
              minLines: 1,
              maxLines: 4,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: Strings.codeFieldLabel,
                errorText: _error,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: HfSpace.s),
            FilledButton(
              onPressed: _checking ? null : () => _enter(c),
              child: const Text(Strings.addCode),
            ),
          ],
        ],
      ),
    );
  }
}
