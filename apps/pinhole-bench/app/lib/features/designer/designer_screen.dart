import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../engine/optics.dart';
import '../engine/time_format.dart';
import '../storage/app_store.dart';
import '../storage/models.dart';

/// Entry of the core loop [B2]: design a hole or enter a measured one, see
/// f-number and coverage, save as a camera. Typed values, no sliders.
class DesignerScreen extends StatefulWidget {
  const DesignerScreen({super.key, required this.scope, this.camera});

  final AppScope scope;

  /// Camera being edited, or null for a new one.
  final Camera? camera;

  @override
  State<DesignerScreen> createState() => _DesignerScreenState();
}

class _DesignerScreenState extends State<DesignerScreen> {
  late HoleMode _mode;
  late String _formatId;
  late ConstantKind _constantKind;
  late final TextEditingController _focal;
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _constant;
  late final TextEditingController _measured;
  late final TextEditingController _thickness;
  String? _saveError;

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    final c = widget.camera;
    _mode = c?.mode ?? HoleMode.design;
    _formatId = c?.formatId ?? scope.content.formats.first.id;
    _constantKind = c?.constantKind ?? ConstantKind.rayleigh;
    _focal = TextEditingController(text: formatNumber(c?.focalMm ?? 50, 1));
    final custom = c != null && scope.content.format(c.formatId).isCustom;
    _width = TextEditingController(
      text: custom ? formatNumber(c.widthMm, 1) : '',
    );
    _height = TextEditingController(
      text: custom ? formatNumber(c.heightMm, 1) : '',
    );
    _constant = TextEditingController(
      text: c?.constantKind == ConstantKind.custom
          ? formatNumber(c!.constant)
          : '',
    );
    _measured = TextEditingController(
      text: c?.measuredMm == null ? '' : formatNumber(c!.measuredMm!, 3),
    );
    _thickness = TextEditingController(
      text: formatNumber(c?.thicknessMm ?? defaultThicknessMm, 3),
    );
  }

  @override
  void dispose() {
    for (final c in [
      _focal,
      _width,
      _height,
      _constant,
      _measured,
      _thickness,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  FilmFormat get _format => scope.content.format(_formatId);

  // ---- Validation: null value means invalid; error text is shown inline.
  ({double? value, String? error}) _ranged(
    TextEditingController c,
    double lo,
    double hi,
  ) {
    if (c.text.trim().isEmpty) return (value: null, error: Strings.required);
    final v = parseNumber(c.text);
    if (v == null || v < lo || v > hi) {
      return (
        value: null,
        error: Strings.range(formatNumber(lo), formatNumber(hi), Strings.mm),
      );
    }
    return (value: v, error: null);
  }

  ({double? value, String? error}) get _focalV =>
      _ranged(_focal, minFocalMm, maxFocalMm);
  ({double? value, String? error}) get _widthV =>
      _ranged(_width, minCustomSideMm, maxCustomSideMm);
  ({double? value, String? error}) get _heightV =>
      _ranged(_height, minCustomSideMm, maxCustomSideMm);
  ({double? value, String? error}) get _measuredV =>
      _ranged(_measured, minHoleMm, maxHoleMm);
  ({double? value, String? error}) get _thicknessV =>
      _ranged(_thickness, minThicknessMm, maxThicknessMm);
  ({double? value, String? error}) get _constantV {
    if (_constant.text.trim().isEmpty) {
      return (value: null, error: Strings.required);
    }
    final v = parseNumber(_constant.text);
    if (v == null || v < minConstant || v > maxConstant) {
      return (
        value: null,
        error: Strings.range(
          minConstant.toStringAsFixed(1),
          maxConstant.toStringAsFixed(1),
        ),
      );
    }
    return (value: v, error: null);
  }

  /// Current inputs, or null when any field is invalid.
  DesignInput? get _input {
    final f = _focalV.value;
    final t = _thicknessV.value;
    final double? w;
    final double? h;
    if (_format.isCustom) {
      w = _widthV.value;
      h = _heightV.value;
    } else {
      w = _format.widthMm;
      h = _format.heightMm;
    }
    final c = _constantKind == ConstantKind.custom
        ? _constantV.value
        : _constantKind.fixed;
    final m = _mode == HoleMode.measured ? _measuredV.value : null;
    if (f == null || t == null || w == null || h == null || c == null) {
      return null;
    }
    if (_mode == HoleMode.measured && m == null) return null;
    return DesignInput(
      focalMm: f,
      widthMm: w,
      heightMm: h,
      constant: c,
      mode: _mode,
      measuredMm: m,
      thicknessMm: t,
    );
  }

  void _changed([Object? _]) => setState(() => _saveError = null);

  Future<void> _save() async {
    final input = _input;
    if (input == null) return;
    final name = await _askName();
    if (name == null || !mounted) return;
    final store = scope.store;
    final camera = Camera(
      id: widget.camera?.id ?? store.newId(),
      name: name,
      focalMm: input.focalMm,
      formatId: _formatId,
      widthMm: input.widthMm,
      heightMm: input.heightMm,
      constantKind: _constantKind,
      constant: input.constant,
      mode: _mode,
      measuredMm: input.measuredMm,
      thicknessMm: input.thicknessMm,
    );
    try {
      await store.saveCamera(camera);
    } on LimitReached {
      setState(() => _saveError = Strings.camerasFull);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<String?> _askName() => showDialog<String>(
    context: context,
    builder: (context) => TextPromptDialog(
      title: Strings.saveCameraTitle,
      initial: widget.camera?.name ?? '',
      maxLength: maxNameLength,
      label: Strings.cameraName,
      hint: Strings.cameraNameHint,
      cancel: Strings.cancel,
      save: Strings.save,
      fieldKey: const Key('camera-name'),
      saveKey: const Key('camera-name-save'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final services = scope.services;
    final input = _input;
    final result = input?.compute(scope.content.drillSizes);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.camera == null
              ? Strings.designerTitle
              : Strings.editCameraTitle,
        ),
      ),
      body: ListView(
        key: const Key('designer-list'),
        padding: const EdgeInsets.only(top: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<HoleMode>(
                  key: const Key('mode'),
                  segments: const [
                    ButtonSegment(
                      value: HoleMode.design,
                      label: Text(Strings.modeDesign),
                    ),
                    ButtonSegment(
                      value: HoleMode.measured,
                      label: Text(Strings.modeMeasured),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                gap,
                NumberField(
                  key: const Key('focal'),
                  controller: _focal,
                  label: Strings.focalLabel,
                  suffix: Strings.mm,
                  error: _focalV.error,
                  onChanged: _changed,
                ),
                gap,
                DropdownButtonFormField<String>(
                  key: const Key('format'),
                  initialValue: _formatId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: Strings.formatLabel,
                  ),
                  items: [
                    for (final f in scope.content.formats)
                      DropdownMenuItem(value: f.id, child: Text(f.label)),
                  ],
                  onChanged: (v) => setState(() => _formatId = v ?? _formatId),
                ),
                if (_format.isCustom) ...[
                  gap,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NumberField(
                          key: const Key('width'),
                          controller: _width,
                          label: Strings.widthLabel,
                          suffix: Strings.mm,
                          error: _widthV.error,
                          onChanged: _changed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NumberField(
                          key: const Key('height'),
                          controller: _height,
                          label: Strings.heightLabel,
                          suffix: Strings.mm,
                          error: _heightV.error,
                          onChanged: _changed,
                        ),
                      ),
                    ],
                  ),
                ],
                gap,
                DropdownButtonFormField<ConstantKind>(
                  key: const Key('constant'),
                  initialValue: _constantKind,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: Strings.constantLabel,
                  ),
                  items: [
                    for (final k in ConstantKind.values)
                      DropdownMenuItem(
                        value: k,
                        child: Text(Strings.constantName(k)),
                      ),
                  ],
                  onChanged: (v) =>
                      setState(() => _constantKind = v ?? _constantKind),
                ),
                if (_constantKind == ConstantKind.custom) ...[
                  gap,
                  NumberField(
                    key: const Key('custom-constant'),
                    controller: _constant,
                    label: Strings.customConstantLabel,
                    error: _constantV.error,
                    onChanged: _changed,
                  ),
                ],
                if (_mode == HoleMode.measured) ...[
                  gap,
                  NumberField(
                    key: const Key('measured'),
                    controller: _measured,
                    label: Strings.measuredLabel,
                    suffix: Strings.mm,
                    error: _measuredV.error,
                    onChanged: _changed,
                  ),
                ],
                gap,
                NumberField(
                  key: const Key('thickness'),
                  controller: _thickness,
                  label: Strings.thicknessLabel,
                  suffix: Strings.mm,
                  error: _thicknessV.error,
                  onChanged: _changed,
                ),
                gap,
                _Outputs(result: result, mode: _mode),
              ],
            ),
          ),
          // Below the outputs; hidden in the first session.
          ContentBanner(
            ads: services.ads,
            session: services.session,
            hideInFirstSession: true,
          ),
        ],
      ),
      bottomNavigationBar: PinnedBar(
        message: _saveError,
        child: FilledButton.icon(
          key: const Key('save-camera'),
          onPressed: result == null ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text(Strings.saveCamera),
        ),
      ),
    );
  }
}

class _Outputs extends StatelessWidget {
  const _Outputs({required this.result, required this.mode});

  final DesignResult? result;
  final HoleMode mode;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: r == null
            ? const Text(Strings.fixInputs, key: Key('fix-inputs'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(Strings.outputsHeading, style: t.titleMedium),
                  const SizedBox(height: 8),
                  ValueRow(
                    label: Strings.optimalLabel,
                    value: Strings.mmValue(r.optimalDiameterMm),
                    valueKey: const Key('out-optimal'),
                  ),
                  if (mode == HoleMode.measured)
                    ValueRow(
                      label: Strings.vsOptimalLabel,
                      value: Strings.vsOptimal(r.vsOptimalPercent!),
                      valueKey: const Key('out-vs-optimal'),
                    ),
                  ValueRow(
                    label: Strings.fNumberLabel,
                    value: Strings.fValue(r.fNumber),
                    valueKey: const Key('out-f'),
                    emphasis: true,
                  ),
                  ValueRow(
                    label: Strings.angleLabel,
                    value: Strings.degrees(r.angleOfViewDeg),
                    valueKey: const Key('out-angle'),
                  ),
                  ValueRow(
                    label: Strings.falloffLabel,
                    value: Strings.stops(r.falloffStops),
                    valueKey: const Key('out-falloff'),
                  ),
                  ValueRow(
                    label: Strings.drillLabel,
                    value: Strings.mmValue(r.nearestDrillMm),
                    valueKey: const Key('out-drill'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (r.warnings.isEmpty)
                        const Pill(text: Strings.noWarning)
                      else
                        for (final w in r.warnings)
                          Pill(
                            key: Key('warn-${w.name}'),
                            text: Strings.warning(w),
                            warn: true,
                          ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
