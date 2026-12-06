import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/engine.dart';
import '../storage/app_store.dart';
import '../storage/saved_pattern.dart';
import 'diff_text.dart';

/// Converted text with every change tinted and underlined.
///
/// No ads on this screen (never over pattern text). Leaving it is the only
/// interstitial break, after the session's 2nd conversion ([AdBreaks]).
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.scope,
    required this.conversion,
    required this.detection,
    this.savedId,
  });

  final AppScope scope;
  final Conversion conversion;
  final Detection detection;

  /// Set when opened from Patterns.
  final String? savedId;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late String? _savedId = widget.savedId;
  bool _showOriginal = false;
  late final DiffDocument _converted = DiffDocument.converted(
    widget.conversion,
  );
  late final DiffDocument _original = DiffDocument.original(widget.conversion);

  AppScope get scope => widget.scope;
  Conversion get conversion => widget.conversion;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('result');
  }

  void _showChange(Change c) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Strings.changeRow(c),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _LabelValue(
                label: Strings.originalLabel,
                value: c.original,
                valueKey: const Key('sheet-original'),
              ),
              const SizedBox(height: 8),
              _LabelValue(
                label: c.isAmbiguous
                    ? Strings.ambiguousLabel
                    : Strings.ruleLabel,
                value: Strings.rule(c, conversion.from),
                valueKey: const Key('sheet-rule'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChanges() {
    final changes = conversion.changes;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                Strings.changesTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: changes.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(Strings.noChanges),
                    )
                  : ListView.builder(
                      key: const Key('changes-list'),
                      controller: controller,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: changes.length,
                      itemBuilder: (context, i) {
                        final c = changes[i];
                        return ListTile(
                          key: Key('change-row-$i'),
                          minTileHeight: 48,
                          leading: Icon(
                            c.isAmbiguous
                                ? Icons.help_outline
                                : Icons.swap_horiz,
                          ),
                          title: Text(Strings.changeRow(c)),
                          subtitle: Text(Strings.rule(c, conversion.from)),
                          onTap: () => _showChange(c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: conversion.output));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Strings.copied)));
  }

  Future<void> _share() => scope.share.shareText(conversion.output);

  Future<String?> _askTitle(String initial, String heading) {
    return showDialog<String>(
      context: context,
      builder: (context) => _TitleDialog(initial: initial, heading: heading),
    );
  }

  /// At the limit: the user picks one saved pattern to delete.
  Future<bool> _makeRoom() async {
    final store = scope.store;
    final deleted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.limitTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(Strings.limitBody, key: Key('limit-body')),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in store.patterns.reversed)
                      ListTile(
                        key: Key('limit-${p.id}'),
                        minTileHeight: 48,
                        leading: const Icon(Icons.delete_outline),
                        title: Text(
                          p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(Strings.date(p.savedAt)),
                        onTap: () async {
                          await store.delete(p.id);
                          if (context.mounted) Navigator.of(context).pop(true);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
        ],
      ),
    );
    return deleted ?? false;
  }

  Future<void> _save() async {
    final store = scope.store;
    if (store.isFull && !await _makeRoom()) return;
    if (!mounted) return;
    final title = await _askTitle(
      defaultTitle(conversion.source, fallback: Strings.unsavedTitle),
      Strings.saveTitle,
    );
    if (title == null || !mounted) return;
    try {
      final saved = await store.save(
        title: title,
        conversion: conversion,
        detection: widget.detection,
      );
      if (!mounted) return;
      setState(() => _savedId = saved.id);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.savedNote)));
    } on SaveLimitReached {
      // Another save filled the list meanwhile; try again.
      if (mounted) await _save();
    }
  }

  Future<void> _rename() async {
    final id = _savedId;
    if (id == null) return;
    final current = scope.store.patterns.where((p) => p.id == id).firstOrNull;
    final title = await _askTitle(current?.title ?? '', Strings.rename);
    if (title != null) await scope.store.rename(id, title);
  }

  @override
  Widget build(BuildContext context) {
    final doc = _showOriginal ? _original : _converted;
    final saved = _savedId != null;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) scope.adBreaks.leftResult();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(Strings.direction(conversion.from)),
          actions: [
            if (saved)
              IconButton(
                key: const Key('rename'),
                tooltip: Strings.rename,
                icon: const Icon(Icons.edit_outlined),
                onPressed: _rename,
              ),
            IconButton(
              key: const Key('changes'),
              tooltip: Strings.changesButton,
              icon: const Icon(Icons.list_alt),
              onPressed: _showChanges,
            ),
          ],
        ),
        body: ListView.builder(
          key: const Key('result-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: doc.lineCount + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _Header(
                conversion: conversion,
                showOriginal: _showOriginal,
                onToggle: (v) => setState(() => _showOriginal = v),
                onChanges: _showChanges,
              );
            }
            return DiffLine(
              key: ValueKey('${_showOriginal ? 'o' : 'c'}${i - 1}'),
              document: doc,
              line: i - 1,
              onTap: _showChange,
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    _BarButton(
                      key: const Key('save'),
                      icon: saved ? Icons.check : Icons.bookmark_add_outlined,
                      label: saved ? Strings.saved : Strings.save,
                      onPressed: saved ? null : _save,
                    ),
                    _BarButton(
                      key: const Key('copy'),
                      icon: Icons.copy,
                      label: Strings.copy,
                      onPressed: _copy,
                    ),
                    _BarButton(
                      key: const Key('share'),
                      icon: Icons.share_outlined,
                      label: Strings.share,
                      onPressed: _share,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.conversion,
    required this.showOriginal,
    required this.onToggle,
    required this.onChanges,
  });

  final Conversion conversion;
  final bool showOriginal;
  final ValueChanged<bool> onToggle;
  final VoidCallback onChanges;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Strings.summary(conversion.changedCount, conversion.ambiguousCount),
          key: const Key('summary'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SwitchListTile(
          key: const Key('show-original'),
          contentPadding: EdgeInsets.zero,
          value: showOriginal,
          onChanged: onToggle,
          title: const Text(Strings.showOriginal),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('changes-button'),
            onPressed: onChanges,
            icon: const Icon(Icons.list_alt),
            label: const Text(Strings.changesButton),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 56),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelLarge),
        Text(value, key: valueKey, style: text.bodyLarge),
      ],
    );
  }
}

class _TitleDialog extends StatefulWidget {
  const _TitleDialog({required this.initial, required this.heading});

  final String initial;
  final String heading;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool get _valid => _c.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.heading),
      content: TextField(
        key: const Key('title-field'),
        controller: _c,
        autofocus: true,
        maxLength: maxTitleLength,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: Strings.titleLabel,
          errorText: _valid ? null : Strings.errTitleEmpty,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Strings.cancel),
        ),
        TextButton(
          key: const Key('title-save'),
          onPressed: _valid
              ? () => Navigator.of(context).pop(_c.text.trim())
              : null,
          child: const Text(Strings.save),
        ),
      ],
    );
  }
}
