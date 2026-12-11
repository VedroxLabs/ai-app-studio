import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/engine.dart';
import '../result/result_screen.dart';
import 'verdict_card.dart';

/// Intake and verdict. No ads on this screen.
class DetectScreen extends StatefulWidget {
  const DetectScreen({super.key, required this.scope, this.initialText = ''});

  final AppScope scope;
  final String initialText;

  @override
  State<DetectScreen> createState() => _DetectScreenState();
}

class _DetectScreenState extends State<DetectScreen> {
  static const _debounce = Duration(milliseconds: 250);

  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );
  Timer? _timer;
  Detection? _detection;
  bool _checking = false;
  bool _converting = false;
  int _run = 0;

  /// The user's own pick. Cleared when the verdict changes.
  Dialect? _choice;

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('detect');
    _checking = !_empty && !_tooLong;
    scheduleMicrotask(_detect);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  String get _value => _text.text;
  bool get _tooLong => _value.length > Engine.maxChars;
  bool get _empty => _value.trim().isEmpty;

  Dialect? get _selected => _choice ?? _detection?.preselect;

  void _onChanged(String _) {
    _timer?.cancel();
    setState(() => _checking = !_empty && !_tooLong);
    _timer = Timer(_debounce, _detect);
  }

  Future<void> _detect() async {
    final run = ++_run;
    if (_empty || _tooLong) {
      setState(() {
        _detection = null;
        _choice = null;
        _checking = false;
      });
      return;
    }
    setState(() => _checking = true);
    final d = await scope.engine.detectAsync(_value);
    if (!mounted || run != _run) return;
    setState(() {
      if (d.kind != _detection?.kind) _choice = null;
      _detection = d;
      _checking = false;
    });
  }

  Future<void> _paste() async {
    String? text;
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } catch (_) {
      text = null;
    }
    if (text == null || !mounted) return;
    _text.text = text;
    _choice = null;
    _timer?.cancel();
    await _detect();
  }

  void _clear() {
    _text.clear();
    _choice = null;
    _timer?.cancel();
    _detect();
  }

  Future<void> _pick(Dialect d) async {
    final detection = _detection;
    final verdict = detection?.preselect;
    if (detection != null && verdict != null && verdict != d) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(Strings.confirmTitle(d)),
          content: Text(Strings.confirmBody(detection.kind, d)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(Strings.cancel),
            ),
            TextButton(
              key: const Key('confirm-against'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(Strings.confirmYes(d)),
            ),
          ],
        ),
      );
      if (!(ok ?? false) || !mounted) return;
    }
    setState(() => _choice = d);
  }

  bool get _canConvert =>
      !_empty &&
      !_tooLong &&
      !_checking &&
      !_converting &&
      _detection != null &&
      _selected != null;

  Future<void> _convert() async {
    final from = _selected;
    final detection = _detection;
    if (from == null || detection == null) return;
    setState(() => _converting = true);
    final conversion = await scope.engine.convertAsync(_value, from);
    if (!mounted) return;
    setState(() => _converting = false);
    scope.adBreaks.recordConversion();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          scope: scope,
          conversion: conversion,
          detection: detection,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detection = _detection;
    final selected = _selected;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.detectTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          TextField(
            key: const Key('pattern-field'),
            controller: _text,
            onChanged: _onChanged,
            minLines: 4,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: Strings.fieldLabel,
              hintText: Strings.fieldHint,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
              errorText: _tooLong ? Strings.errTooLong : null,
              helperText: _tooLong ? null : Strings.charCount(_value.length),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: const Key('paste-clipboard'),
                onPressed: _paste,
                icon: const Icon(Icons.content_paste),
                label: const Text(Strings.pasteClipboard),
              ),
              TextButton.icon(
                key: const Key('clear-text'),
                onPressed: _empty ? null : _clear,
                icon: const Icon(Icons.clear),
                label: const Text(Strings.clearText),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_tooLong)
            const SizedBox.shrink()
          else if (_empty)
            Text(Strings.emptyInput, style: text.bodyMedium)
          else if (detection == null || _checking)
            Text(Strings.checking, style: text.bodyMedium)
          else ...[
            VerdictCard(detection: detection),
            const SizedBox(height: 16),
            Text(Strings.writtenIn, style: text.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<Dialect>(
              key: const Key('written-in'),
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: Dialect.us,
                  label: Text('US', key: Key('pick-us')),
                ),
                ButtonSegment(
                  value: Dialect.uk,
                  label: Text('UK', key: Key('pick-uk')),
                ),
              ],
              selected: {?selected},
              onSelectionChanged: (s) {
                if (s.isNotEmpty) _pick(s.first);
              },
            ),
            if (selected == null) ...[
              const SizedBox(height: 8),
              Text(Strings.chooseDialect, style: text.bodyMedium),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('convert'),
                  onPressed: _canConvert ? _convert : null,
                  icon: _converting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.swap_horiz),
                  label: Text(
                    selected == null
                        ? Strings.convert
                        : Strings.convertTo(selected.other),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
