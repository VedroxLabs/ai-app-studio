import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../engine/exposure.dart' show parseSeconds;
import '../engine/reciprocity.dart';
import '../engine/time_format.dart';
import '../storage/app_store.dart';
import '../storage/models.dart';
import 'curve_preview.dart';

/// Film editor: name, ISO and reciprocity model typed by the user. No ads.
class FilmEditorScreen extends StatefulWidget {
  const FilmEditorScreen({super.key, required this.scope, this.film});

  final AppScope scope;
  final Film? film;

  @override
  State<FilmEditorScreen> createState() => _FilmEditorScreenState();
}

class _Row {
  _Row([String m = '', String c = ''])
    : metered = TextEditingController(text: m),
      corrected = TextEditingController(text: c);
  final TextEditingController metered;
  final TextEditingController corrected;
  void dispose() {
    metered.dispose();
    corrected.dispose();
  }
}

class _FilmEditorScreenState extends State<FilmEditorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _iso;
  late final TextEditingController _exponent;
  late ReciprocityKind _kind;
  late final List<_Row> _rows;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final f = widget.film;
    _name = TextEditingController(text: f?.name ?? '');
    _iso = TextEditingController(text: f == null ? '' : '${f.iso}');
    _kind = f?.reciprocity.kind ?? ReciprocityKind.none;
    _exponent = TextEditingController(
      text: f?.reciprocity.kind == ReciprocityKind.power
          ? formatNumber(f!.reciprocity.exponent)
          : '',
    );
    final pts = f?.reciprocity.points ?? const <TablePoint>[];
    _rows = pts.isEmpty
        ? [for (var i = 0; i < minTablePoints; i++) _Row()]
        : [
            for (final p in pts)
              _Row(formatNumber(p.metered, 3), formatNumber(p.corrected, 3)),
          ];
  }

  @override
  void dispose() {
    _name.dispose();
    _iso.dispose();
    _exponent.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  String? get _nameError => _name.text.trim().isEmpty ? Strings.required : null;

  int? get _isoValue {
    final v = int.tryParse(_iso.text.trim());
    return v == null || v < minIso || v > maxIso ? null : v;
  }

  double? get _exponentValue {
    final v = parseNumber(_exponent.text);
    return v == null || v < minPowerExponent || v > maxPowerExponent ? null : v;
  }

  List<TablePoint>? get _points {
    final out = <TablePoint>[];
    for (final r in _rows) {
      final m = parseSeconds(r.metered.text);
      final c = parseSeconds(r.corrected.text);
      if (m == null || c == null) return null;
      out.add(TablePoint(m, c));
    }
    return out;
  }

  /// Why the table cannot be saved (null when it can).
  String? get _tableError {
    final anyText = _rows.any(
      (r) =>
          r.metered.text.trim().isNotEmpty ||
          r.corrected.text.trim().isNotEmpty,
    );
    final pts = _points;
    if (pts == null) {
      return anyText ? Strings.tableError(TableError.notPositive) : null;
    }
    final e = validateTable(pts);
    return e == null ? null : Strings.tableError(e);
  }

  /// The model, or null when it is not valid.
  Reciprocity? get _model {
    switch (_kind) {
      case ReciprocityKind.none:
        return const Reciprocity.none();
      case ReciprocityKind.power:
        final p = _exponentValue;
        return p == null ? null : Reciprocity.power(p);
      case ReciprocityKind.table:
        final pts = _points;
        if (pts == null || validateTable(pts) != null) return null;
        return Reciprocity.table(pts);
    }
  }

  bool get _canSave =>
      _nameError == null && _isoValue != null && _model != null;

  void _changed([Object? _]) => setState(() => _saveError = null);

  Future<void> _save() async {
    final model = _model;
    final iso = _isoValue;
    if (!_canSave || model == null || iso == null) return;
    final store = widget.scope.store;
    final name = _name.text.trim();
    try {
      await store.saveFilm(
        Film(
          id: widget.film?.id ?? store.newId(),
          name: name,
          iso: iso,
          reciprocity: model,
        ),
      );
    } on LimitReached {
      setState(() => _saveError = Strings.filmsFull);
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(
      context,
      title: Strings.deleteFilmTitle,
      body: Strings.deleteFilmBody,
      cancel: Strings.cancel,
      delete: Strings.delete,
    );
    if (!ok) return;
    await widget.scope.store.deleteFilm(widget.film!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final model = _model;
    const gap = SizedBox(height: 16);
    final showIsoError = _iso.text.trim().isNotEmpty && _isoValue == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.film == null ? Strings.newFilmTitle : Strings.editFilmTitle,
        ),
        actions: [
          if (widget.film != null)
            IconButton(
              key: const Key('delete-film'),
              tooltip: Strings.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        key: const Key('film-editor-list'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          TextField(
            key: const Key('film-name'),
            controller: _name,
            maxLength: maxNameLength,
            onChanged: _changed,
            decoration: InputDecoration(
              labelText: Strings.filmName,
              errorText: _name.text.isEmpty ? null : _nameError,
            ),
          ),
          gap,
          TextField(
            key: const Key('film-iso'),
            controller: _iso,
            keyboardType: TextInputType.number,
            onChanged: _changed,
            decoration: InputDecoration(
              labelText: Strings.isoLabel,
              errorText: showIsoError ? Strings.range(minIso, maxIso) : null,
            ),
          ),
          gap,
          Text(Strings.modelLabel, style: t.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<ReciprocityKind>(
            key: const Key('model'),
            segments: [
              for (final k in ReciprocityKind.values)
                ButtonSegment(value: k, label: Text(Strings.model(k))),
            ],
            selected: {_kind},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          gap,
          if (_kind == ReciprocityKind.power) ...[
            Text(Strings.powerHelp, style: t.bodySmall),
            const SizedBox(height: 8),
            NumberField(
              key: const Key('exponent'),
              controller: _exponent,
              label: Strings.exponentLabel,
              onChanged: _changed,
              error: _exponent.text.trim().isNotEmpty && _exponentValue == null
                  ? Strings.range(
                      minPowerExponent.toStringAsFixed(1),
                      maxPowerExponent.toStringAsFixed(1),
                    )
                  : null,
            ),
          ],
          if (_kind == ReciprocityKind.table) ...[
            Text(Strings.tableHelp, style: t.bodySmall),
            const SizedBox(height: 8),
            for (var i = 0; i < _rows.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: Key('metered-$i'),
                        controller: _rows[i].metered,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: _changed,
                        decoration: const InputDecoration(
                          labelText: Strings.meteredColumn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: Key('corrected-$i'),
                        controller: _rows[i].corrected,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: _changed,
                        decoration: const InputDecoration(
                          labelText: Strings.correctedColumn,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key('remove-point-$i'),
                      tooltip: Strings.removePoint,
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _rows.length <= minTablePoints
                          ? null
                          : () => setState(() => _rows.removeAt(i).dispose()),
                    ),
                  ],
                ),
              ),
            if (_tableError != null)
              Text(
                _tableError!,
                key: const Key('table-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('add-point'),
                onPressed: _rows.length >= maxTablePoints
                    ? null
                    : () => setState(() => _rows.add(_Row())),
                icon: const Icon(Icons.add),
                label: const Text(Strings.addPoint),
              ),
            ),
          ],
          if (model != null && _kind != ReciprocityKind.none) ...[
            gap,
            Text(Strings.curveLabel, style: t.titleSmall),
            const SizedBox(height: 8),
            CurvePreview(key: const Key('curve'), model: model),
          ],
        ],
      ),
      bottomNavigationBar: PinnedBar(
        message: _saveError,
        child: FilledButton(
          key: const Key('save-film'),
          onPressed: _canSave ? _save : null,
          child: const Text(Strings.save),
        ),
      ),
    );
  }
}
