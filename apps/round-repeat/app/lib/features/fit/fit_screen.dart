import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../engine/design.dart';
import '../../engine/gauge.dart';
import '../../engine/limits.dart';
import '../../engine/solver.dart';
import '../../strings.dart';
import '../common/app_deps.dart';
import '../common/band_view.dart';
import '../stack/design_controller.dart';

/// Formats a number without a trailing ".0".
String trimNumber(double v, [int digits = 2]) {
  final s = v.toStringAsFixed(digits);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

/// Fit: the common count every band divides into, or one-stitch fixes.
class FitScreen extends StatefulWidget {
  const FitScreen({super.key, required this.deps, required this.controller});

  final AppDeps deps;
  final DesignController controller;

  @override
  State<FitScreen> createState() => _FitScreenState();
}

class _FitScreenState extends State<FitScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'fit-banner');
  late final Design _start = widget.controller.design;
  late final LengthUnit _unit = widget.deps.store.unit;
  late final _target = TextEditingController(text: '${_start.targetSts}');
  late final _circ = TextEditingController(
    text: trimNumber(
      _unit == LengthUnit.cm
          ? _start.circumferenceCm
          : cmToInches(_start.circumferenceCm),
    ),
  );
  late final _sts = TextEditingController(text: trimNumber(_start.stsPer10));
  late final _rows = TextEditingController(text: trimNumber(_start.rowsPer10));
  int? _selected;

  DesignController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    widget.deps.services.analytics.logScreen('fit');
    _c.addListener(_changed);
  }

  @override
  void dispose() {
    _c.removeListener(_changed);
    for (final t in [_target, _circ, _sts, _rows]) {
      t.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  TargetMode get _mode => _c.design.targetMode;

  InputError? get _targetError =>
      _mode == TargetMode.stitches ? checkTarget(_target.text) : null;
  InputError? get _circError => _mode == TargetMode.circumference
      ? checkCircumference(_circ.text, _unit)
      : null;
  InputError? get _stsError => checkSts(_sts.text);
  InputError? get _rowsError => checkRows(_rows.text);

  /// The computed target from a circumference is itself range-checked.
  InputError? get _computedError {
    if (_mode != TargetMode.circumference) return null;
    if (_circError != null || _stsError != null) return null;
    return checkComputedTarget(_c.design.target);
  }

  bool get _valid =>
      _targetError == null &&
      _circError == null &&
      _stsError == null &&
      _rowsError == null &&
      _computedError == null;

  /// Writes valid field values into the design (not recorded for undo).
  void _edit() {
    var d = _c.design;
    if (_mode == TargetMode.stitches && _targetError == null) {
      d = d.copyWith(targetSts: parseDecimal(_target.text)!.round());
    }
    if (_mode == TargetMode.circumference && _circError == null) {
      final v = parseDecimal(_circ.text)!;
      d = d.copyWith(
        circumferenceCm: _unit == LengthUnit.cm ? v : inchesToCm(v),
      );
    }
    if (_stsError == null) d = d.copyWith(stsPer10: parseDecimal(_sts.text));
    if (_rowsError == null) d = d.copyWith(rowsPer10: parseDecimal(_rows.text));
    _selected = null;
    _c.apply(d, record: false);
  }

  void _use(int count) {
    _c.apply(_c.design.copyWith(chosenCount: () => count));
    Navigator.of(context).pop();
  }

  void _applyFix(Fix fix) {
    final d = _c.design;
    final band = d.bands[fix.bandIndex];
    final changed = fix.kind == FixKind.widen
        ? band.withColumnAdded()
        : band.copyWith(filler: true);
    final count = fix.bestCount;
    _selected = null;
    _c.apply(
      d
          .withBand(fix.bandIndex, changed)
          .copyWith(chosenCount: () => isUsableCount(count) ? count : null),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(Strings.fixApplied),
          action: SnackBarAction(label: Strings.undo, onPressed: _c.undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.deps.services;
    final d = _c.design;
    final text = Theme.of(context).textTheme;
    final result = _valid ? d.solveTarget() : null;
    final counts = result?.results ?? const <CountOption>[];
    var selected = _selected;
    if (selected == null || !counts.any((o) => o.count == selected)) {
      final chosen = d.chosenCount;
      selected = counts.any((o) => o.count == chosen)
          ? chosen
          : counts.isEmpty
          ? null
          : counts.first.count;
    }
    final canUse = selected != null && isUsableCount(selected);
    final unitLabel = _unit == LengthUnit.cm ? Strings.cm : Strings.inches;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.fitTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          8,
          0,
          MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ...gutter(16, [
            Text(Strings.targetSection, style: text.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TargetMode>(
              key: const Key('target-mode'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: TargetMode.stitches,
                  label: Text(Strings.modeStitches),
                ),
                ButtonSegment(
                  value: TargetMode.circumference,
                  label: Text(Strings.modeCircumference),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) {
                _selected = null;
                _c.apply(d.copyWith(targetMode: s.first), record: false);
                _edit();
              },
            ),
            const SizedBox(height: 12),
            if (_mode == TargetMode.stitches)
              _NumberField(
                fieldKey: 'field-target',
                controller: _target,
                label: Strings.targetLabel,
                error: Strings.inputError(
                  _targetError,
                  minTarget.toDouble(),
                  maxTarget.toDouble(),
                ),
                decimal: false,
                onChanged: _edit,
              )
            else ...[
              _NumberField(
                fieldKey: 'field-circ',
                controller: _circ,
                label: Strings.circumferenceLabel(unitLabel),
                error: Strings.inputError(
                  _circError,
                  _unit == LengthUnit.cm
                      ? minCircumferenceCm
                      : minCircumferenceIn,
                  _unit == LengthUnit.cm
                      ? maxCircumferenceCm
                      : maxCircumferenceIn,
                ),
                onChanged: _edit,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _computedError != null
                      ? Strings.computedTargetError(d.target)
                      : Strings.computedTarget(d.target),
                  key: const Key('computed-target'),
                  style: _computedError != null
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(Strings.gaugeSection, style: text.titleSmall),
            const SizedBox(height: 8),
            _NumberField(
              fieldKey: 'field-sts',
              controller: _sts,
              label: Strings.stsPer10Label,
              error: Strings.inputError(_stsError, minStsPer10, maxStsPer10),
              onChanged: _edit,
            ),
            _NumberField(
              fieldKey: 'field-rows',
              controller: _rows,
              label: Strings.rowsPer10Label,
              helper: Strings.rowsPer10Help,
              error: Strings.inputError(_rowsError, minRowsPer10, maxRowsPer10),
              onChanged: _edit,
            ),
            if (result != null) ...[
              const SizedBox(height: 8),
              Text(Strings.resultsSection, style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                Strings.repeatEvery(result.lcm, [
                  for (final b in d.bands)
                    if (!b.filler) b.width,
                ]),
                key: const Key('lcm'),
              ),
              const SizedBox(height: 4),
              for (final o in counts)
                _ResultTile(
                  option: o,
                  selected: o.count == selected,
                  onTap: () => setState(() => _selected = o.count),
                ),
              if (selected != null && !isUsableCount(selected))
                Text(
                  Strings.countOutOfRange,
                  key: const Key('count-range-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('use-count'),
                onPressed: canUse ? () => _use(selected!) : null,
                child: const Text(Strings.useThisCount),
              ),
              if (result.fixes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(Strings.fixesSection, style: text.titleSmall),
                const SizedBox(height: 4),
                Text(Strings.fixesHelp(result.target)),
                const SizedBox(height: 4),
                for (var i = 0; i < result.fixes.length; i++)
                  _FixTile(
                    key: Key('fix-$i'),
                    fix: result.fixes[i],
                    bandName: d.bands[result.fixes[i].bandIndex].name,
                    onApply: () => _applyFix(result.fixes[i]),
                  ),
              ],
            ] else if (d.bands.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  Strings.fixInputs,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.error,
    required this.onChanged,
    this.helper,
    this.decimal = true,
  });

  final String fieldKey;
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final bool decimal;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      key: Key(fieldKey),
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      maxLength: 7,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        errorText: error,
        errorMaxLines: 2,
        counterText: '',
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => onChanged(),
    ),
  );
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final CountOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: Key('result-${option.count}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(Strings.stitches(option.count)),
      subtitle: Text(
        option.practical
            ? Strings.practical(option.percent)
            : Strings.notPractical(option.percent),
        style: option.practical ? null : TextStyle(color: scheme.error),
      ),
      onTap: onTap,
    );
  }
}

class _FixTile extends StatelessWidget {
  const _FixTile({
    super.key,
    required this.fix,
    required this.bandName,
    required this.onApply,
  });

  final Fix fix;
  final String bandName;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.fixLabel(fix), style: text.titleSmall),
            const SizedBox(height: 4),
            Text(Strings.fixDetail(fix, bandName)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onApply,
                child: const Text(Strings.apply),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
