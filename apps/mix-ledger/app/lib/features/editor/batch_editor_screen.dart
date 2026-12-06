import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../engine/batch.dart';
import '../engine/limits.dart';
import '../engine/numbers.dart';
import '../engine/rules.dart';
import '../storage/ledger_store.dart';

/// Create or edit a batch. Every numeric field starts empty [B3]; no kit,
/// brand or rule numbers are ever suggested. No ads on this screen.
class BatchEditorScreen extends StatefulWidget {
  const BatchEditorScreen({super.key, required this.scope, this.batch});

  final AppScope scope;

  /// Null for a new batch.
  final Batch? batch;

  @override
  State<BatchEditorScreen> createState() => _BatchEditorScreenState();
}

class _BatchEditorScreenState extends State<BatchEditorScreen> {
  late BathType _type;
  late DateTime _mixed;
  late bool _oneShot;
  RuleShape? _shape;
  late bool _reminder;
  String? _reminderMessage;
  bool _attempted = false;
  bool _saving = false;

  final _label = TextEditingController();
  final _volume = TextEditingController();
  final _capacity = TextEditingController();
  final _shelf = TextEditingController();
  final _base = TextEditingController();
  final _x = TextEditingController();
  final _y = TextEditingController();
  final _n = TextEditingController();
  final _z = TextEditingController();
  final _temp = TextEditingController();

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('editor');
    final b = widget.batch;
    _type = b?.type ?? BathType.developer;
    _mixed = b?.mixed ?? scope.today;
    _oneShot = b?.oneShot ?? false;
    _reminder = b?.reminder ?? false;
    if (b != null) {
      _label.text = b.label;
      if (b.volumeMl != null) _volume.text = '${b.volumeMl}';
      if (b.capacityCenti != null) {
        _capacity.text = formatScaled(b.capacityCenti!, 2);
      }
      if (b.shelfDays != null) _shelf.text = '${b.shelfDays}';
      if (b.baseSec != null) _base.text = formatSeconds(b.baseSec!);
      final r = b.rule;
      if (r != null) {
        _shape = r.shape;
        if (r.xTenths != null) _x.text = formatScaled(r.xTenths!, 1);
        if (r.y != null) _y.text = '${r.y}';
        if (r.n != null) _n.text = '${r.n}';
        if (r.z != null) _z.text = '${r.z}';
      }
      _temp.text = b.tempNote;
    }
    for (final c in _controllers) {
      c.addListener(_onEdit);
    }
  }

  List<TextEditingController> get _controllers => [
    _label,
    _volume,
    _capacity,
    _shelf,
    _base,
    _x,
    _y,
    _n,
    _z,
    _temp,
  ];

  // Errors show after the first Save; the reminder switch follows the
  // shelf-life field at once.
  void _onEdit() => setState(() {});

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isDeveloper => _type == BathType.developer;
  bool get _hasRule => _isDeveloper && !_oneShot;

  // Validation: each returns an error string or null.
  String? _labelError() {
    final t = _label.text.trim();
    if (t.isEmpty) return Strings.required;
    if (t.length > Limits.maxLabel) return Strings.tooLong(Limits.maxLabel);
    return null;
  }

  static String? _wholeError(
    String text,
    int min,
    int max, {
    bool optional = false,
  }) {
    if (text.trim().isEmpty) return optional ? null : Strings.required;
    final v = parseWhole(text);
    if (v == null || v < min || v > max) return Strings.rangeWhole(min, max);
    return null;
  }

  static String? _scaledError(
    String text,
    int decimals,
    int min,
    int max, {
    bool optional = false,
  }) {
    if (text.trim().isEmpty) return optional ? null : Strings.required;
    final v = parseScaled(text, decimals);
    if (v == null || v < min || v > max) {
      return Strings.rangeDecimal(
        formatScaled(min, decimals),
        formatScaled(max, decimals),
      );
    }
    return null;
  }

  String? _volumeError() => _wholeError(
    _volume.text,
    Limits.minVolume,
    Limits.maxVolume,
    optional: true,
  );
  String? _capacityError() => _oneShot
      ? null
      : _scaledError(
          _capacity.text,
          2,
          Limits.minCapacityCenti,
          Limits.maxCapacityCenti,
          optional: true,
        );
  String? _shelfError() => _wholeError(
    _shelf.text,
    Limits.minShelfDays,
    Limits.maxShelfDays,
    optional: true,
  );
  String? _baseError() {
    if (!_isDeveloper) return null;
    if (_base.text.trim().isEmpty) return Strings.required;
    final v = parseMinSec(_base.text);
    if (v == null || v < Limits.minBaseSec || v > Limits.maxBaseSec) {
      return Strings.rangeTime(Limits.minBaseSec, Limits.maxBaseSec);
    }
    return null;
  }

  String? _shapeError() =>
      _hasRule && _shape == null ? Strings.chooseRule : null;
  String? _xError() => _hasRule && _shape == RuleShape.percentPerRoll
      ? _scaledError(_x.text, 1, Limits.minXTenths, Limits.maxXTenths)
      : null;
  String? _yError() => _hasRule && _shape == RuleShape.secondsPerRoll
      ? _wholeError(_y.text, Limits.minY, Limits.maxY)
      : null;
  String? _nError() =>
      _hasRule &&
          (_shape == RuleShape.percentPerRoll ||
              _shape == RuleShape.secondsPerRoll)
      ? _wholeError(_n.text, Limits.minN, Limits.maxN)
      : null;
  String? _zError() => _hasRule && _shape == RuleShape.replenish
      ? _wholeError(_z.text, Limits.minZ, Limits.maxZ)
      : null;
  String? _tempError() => _temp.text.length > Limits.maxNote
      ? Strings.tooLong(Limits.maxNote)
      : null;

  bool get _valid => [
    _labelError(),
    _volumeError(),
    _capacityError(),
    _shelfError(),
    _baseError(),
    _shapeError(),
    _xError(),
    _yError(),
    _nError(),
    _zError(),
    _tempError(),
  ].every((e) => e == null);

  bool get _shelfSet => _shelfError() == null && _shelf.text.trim().isNotEmpty;

  ReuseRule? _rule() {
    if (!_hasRule) return null;
    return switch (_shape!) {
      RuleShape.percentPerRoll => ReuseRule.percent(
        xTenths: parseScaled(_x.text, 1)!,
        n: parseWhole(_n.text)!,
      ),
      RuleShape.secondsPerRoll => ReuseRule.seconds(
        y: parseWhole(_y.text)!,
        n: parseWhole(_n.text)!,
      ),
      RuleShape.fixed => const ReuseRule.fixed(),
      RuleShape.replenish => ReuseRule.replenish(z: parseWhole(_z.text)!),
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _attempted = true);
    if (!_valid) return;
    final store = scope.store;
    final existing = widget.batch;
    final b =
        existing ??
        Batch(id: store.newId(), type: _type, label: '', mixed: _mixed);
    b
      ..type = _type
      ..label = _label.text.trim()
      ..mixed = _mixed
      ..volumeMl = _volume.text.trim().isEmpty ? null : parseWhole(_volume.text)
      ..oneShot = _oneShot
      ..capacityCenti = _oneShot || _capacity.text.trim().isEmpty
          ? null
          : parseScaled(_capacity.text, 2)
      ..shelfDays = _shelf.text.trim().isEmpty ? null : parseWhole(_shelf.text)
      ..baseSec = _isDeveloper ? parseMinSec(_base.text) : null
      ..rule = _rule()
      ..tempNote = _temp.text.trim()
      ..reminder = _reminder && _shelfSet && scope.reminders != null;
    _saving = true;
    try {
      if (existing == null) {
        await store.add(b);
      } else {
        await store.update(b);
      }
    } on BatchLimitReached {
      _saving = false;
      if (mounted) setState(() {});
      return;
    }
    await scope.reminders?.sync(b);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _pickDate() async {
    final today = scope.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _mixed.isAfter(today) ? today : _mixed,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _mixed = picked);
  }

  Future<void> _toggleReminder(bool on) async {
    final reminders = scope.reminders;
    if (reminders == null) return;
    if (!on) {
      setState(() {
        _reminder = false;
        _reminderMessage = null;
      });
      return;
    }
    final ok = await reminders.enable();
    if (!mounted) return;
    setState(() {
      _reminder = ok;
      _reminderMessage = ok ? null : Strings.reminderDenied;
    });
  }

  Widget _field({
    required String key,
    required TextEditingController controller,
    required String label,
    String? hint,
    String? suffix,
    String? error,
    bool numeric = true,
    bool decimal = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        key: Key(key),
        controller: controller,
        maxLines: maxLines,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: decimal)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          errorText: _attempted ? error : null,
          errorMaxLines: 3,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final shapeError = _attempted ? _shapeError() : null;
    final limitReached = widget.batch == null && scope.store.isFull;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.batch == null ? Strings.newBatchTitle : Strings.editBatchTitle,
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('editor-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(Strings.typeLabel, style: text.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final t in BathType.values)
                  ChoiceChip(
                    key: Key('type-${t.name}'),
                    label: Text(Strings.type(t)),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _field(
              key: 'field-label',
              controller: _label,
              label: Strings.labelLabel,
              hint: Strings.labelHint,
              numeric: false,
              error: _labelError(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: OutlinedButton.icon(
                key: const Key('mixed-date'),
                onPressed: _pickDate,
                icon: const Icon(Icons.event),
                label: Text('${Strings.mixedLabel} ${Strings.date(_mixed)}'),
              ),
            ),
            _field(
              key: 'field-volume',
              controller: _volume,
              label: Strings.volumeLabel,
              suffix: Strings.unitMl,
              error: _volumeError(),
            ),
            const SizedBox(height: 6),
            SegmentedButton<bool>(
              key: const Key('mode'),
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text(Strings.reusable, key: Key('mode-reusable')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(Strings.oneShot, key: Key('mode-oneshot')),
                ),
              ],
              selected: {_oneShot},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _oneShot = s.first),
            ),
            const SizedBox(height: 6),
            if (!_oneShot)
              _field(
                key: 'field-capacity',
                controller: _capacity,
                label: Strings.capacityLabel,
                suffix: Strings.unitRolls,
                decimal: true,
                error: _capacityError(),
              ),
            _field(
              key: 'field-shelf',
              controller: _shelf,
              label: Strings.shelfLabel,
              suffix: Strings.unitDays,
              error: _shelfError(),
            ),
            if (_isDeveloper)
              _field(
                key: 'field-base',
                controller: _base,
                label: Strings.baseTimeLabel,
                hint: Strings.baseTimeHint,
                error: _baseError(),
                numeric: false,
              ),
            if (_hasRule) ...[
              const SizedBox(height: 8),
              Text(Strings.ruleLabel, style: text.labelLarge),
              for (final s in RuleShape.values)
                ListTile(
                  key: Key('rule-${s.name}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _shape == s
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: scheme.primary,
                  ),
                  title: Text(Strings.ruleShape(s)),
                  selected: _shape == s,
                  onTap: () => setState(() => _shape = s),
                ),
              if (shapeError != null)
                Text(
                  shapeError,
                  key: const Key('rule-error'),
                  style: TextStyle(color: scheme.error),
                ),
              if (_shape == RuleShape.percentPerRoll)
                _field(
                  key: 'field-x',
                  controller: _x,
                  label: Strings.xLabel,
                  suffix: Strings.unitPercent,
                  decimal: true,
                  error: _xError(),
                ),
              if (_shape == RuleShape.secondsPerRoll)
                _field(
                  key: 'field-y',
                  controller: _y,
                  label: Strings.yLabel,
                  suffix: Strings.unitSeconds,
                  error: _yError(),
                ),
              if (_shape == RuleShape.percentPerRoll ||
                  _shape == RuleShape.secondsPerRoll)
                _field(
                  key: 'field-n',
                  controller: _n,
                  label: Strings.nLabel,
                  error: _nError(),
                ),
              if (_shape == RuleShape.replenish)
                _field(
                  key: 'field-z',
                  controller: _z,
                  label: Strings.zLabel,
                  suffix: Strings.unitMl,
                  error: _zError(),
                ),
            ],
            _field(
              key: 'field-temp',
              controller: _temp,
              label: Strings.tempLabel,
              numeric: false,
              maxLines: 2,
              error: _tempError(),
            ),
            if (scope.reminders != null) ...[
              SwitchListTile(
                key: const Key('reminder-toggle'),
                contentPadding: EdgeInsets.zero,
                title: const Text(Strings.reminderLabel),
                subtitle: Text(
                  _reminderMessage ??
                      (_shelfSet
                          ? Strings.reminderHelp
                          : Strings.reminderNeedsShelf),
                ),
                value: _reminder && _shelfSet,
                onChanged: _shelfSet ? _toggleReminder : null,
              ),
            ],
            if (limitReached)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  Strings.batchLimit,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('save-batch'),
              onPressed: limitReached ? null : _save,
              child: const Text(Strings.save),
            ),
          ],
        ),
      ),
    );
  }
}
