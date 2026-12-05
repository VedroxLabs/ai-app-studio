import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/clip.dart';
import '../engine/formats.dart';
import '../engine/limits.dart';
import '../engine/numbers.dart';

/// Settings: format equivalence table, default clip multiplier, studio
/// tiles (privacy policy, privacy options, licences) and credits. No ads.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.scope});

  final AppScope scope;

  Future<void> _editFormat(BuildContext context, FilmFormat f) async {
    final result = await showDialog<_FormatEdit>(
      context: context,
      builder: (_) => _FormatDialog(format: f),
    );
    if (result == null) return;
    final s = scope.settings;
    if (result.delete) {
      await s.setFormats(s.formats.without(f.id));
    } else {
      await s.setFormats(s.formats.withEquivalent(f.id, result.eqCenti!));
    }
  }

  Future<void> _addFormat(BuildContext context) async {
    final result = await showDialog<_FormatEdit>(
      context: context,
      builder: (_) => const _FormatDialog(),
    );
    if (result == null) return;
    final s = scope.settings;
    await s.setFormats(
      s.formats.withCustom(
        FilmFormat(
          id: 'c${scope.clock().microsecondsSinceEpoch}',
          label: result.label!,
          eqCenti: result.eqCenti!,
          custom: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = scope.settings;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) {
            final canAdd = s.formats.customCount < Limits.maxCustomFormats;
            return ListView(
              key: const Key('settings-list'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(Strings.formatsTitle, style: text.titleSmall),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Text(Strings.formatsHelp, style: text.bodySmall),
                ),
                for (final f in s.formats.formats)
                  ListTile(
                    key: Key('format-${f.id}'),
                    title: Text(f.label),
                    trailing: Text(
                      '${formatScaled(f.eqCenti, 2)} ${Strings.unitRolls}',
                      style: text.bodyLarge,
                    ),
                    onTap: () => _editFormat(context, f),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        key: const Key('add-format'),
                        onPressed: canAdd ? () => _addFormat(context) : null,
                        icon: const Icon(Icons.add),
                        label: const Text(Strings.addFormat),
                      ),
                      TextButton(
                        key: const Key('reset-formats'),
                        onPressed: () => s.setFormats(s.defaultFormats),
                        child: const Text(Strings.resetFormats),
                      ),
                    ],
                  ),
                ),
                if (!canAdd)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      Strings.formatLimit(Limits.maxCustomFormats),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    Strings.defaultMultiplierLabel,
                    style: text.titleSmall,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<int>(
                    key: const Key('default-mult'),
                    segments: [
                      for (final m in ClipRule.multipliers)
                        ButtonSegment(
                          value: m,
                          label: Text(Strings.multiplier(m)),
                        ),
                    ],
                    selected: {s.clipMultiplier},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => s.setClipMultiplier(v.first),
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(),
                StudioSettingsTiles(
                  services: scope.services,
                  appName: AppConfig.appName,
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_outline),
                  title: const Text(Strings.credits),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text(Strings.credits),
                      content: const SingleChildScrollView(
                        child: Text(Strings.creditsBody),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(Strings.close),
                        ),
                      ],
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
}

class _FormatEdit {
  const _FormatEdit({this.label, this.eqCenti, this.delete = false});
  final String? label;
  final int? eqCenti;
  final bool delete;
}

/// Edits one format's equivalent, or adds a custom format (no [format]).
class _FormatDialog extends StatefulWidget {
  const _FormatDialog({this.format});

  final FilmFormat? format;

  @override
  State<_FormatDialog> createState() => _FormatDialogState();
}

class _FormatDialogState extends State<_FormatDialog> {
  late final _label = TextEditingController(text: widget.format?.label);
  late final _eq = TextEditingController(
    text: widget.format == null ? '' : formatScaled(widget.format!.eqCenti, 2),
  );
  bool _attempted = false;

  @override
  void dispose() {
    _label.dispose();
    _eq.dispose();
    super.dispose();
  }

  String? _labelError() {
    if (widget.format != null) return null;
    final t = _label.text.trim();
    if (t.isEmpty) return Strings.required;
    if (t.length > Limits.maxFormatLabel) {
      return Strings.tooLong(Limits.maxFormatLabel);
    }
    return null;
  }

  String? _eqError() {
    final v = parseScaled(_eq.text, 2);
    if (v == null || v < Limits.minEqCenti || v > Limits.maxEqCenti) {
      return Strings.rangeDecimal(
        formatScaled(Limits.minEqCenti, 2),
        formatScaled(Limits.maxEqCenti, 2),
      );
    }
    return null;
  }

  void _save() {
    setState(() => _attempted = true);
    if (_labelError() != null || _eqError() != null) return;
    Navigator.of(context).pop(
      _FormatEdit(label: _label.text.trim(), eqCenti: parseScaled(_eq.text, 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.format;
    return AlertDialog(
      title: Text(f?.label ?? Strings.addFormat),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (f == null)
              TextField(
                key: const Key('format-name'),
                controller: _label,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: Strings.formatNameLabel,
                  errorText: _attempted ? _labelError() : null,
                ),
              ),
            TextField(
              key: const Key('format-eq'),
              controller: _eq,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: Strings.equivalentLabel,
                suffixText: Strings.unitRolls,
                errorText: _attempted ? _eqError() : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (f != null && f.custom)
          TextButton(
            key: const Key('format-delete'),
            onPressed: () =>
                Navigator.of(context).pop(const _FormatEdit(delete: true)),
            child: const Text(Strings.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Strings.cancel),
        ),
        TextButton(
          key: const Key('format-save'),
          onPressed: _save,
          child: const Text(Strings.save),
        ),
      ],
    );
  }
}
