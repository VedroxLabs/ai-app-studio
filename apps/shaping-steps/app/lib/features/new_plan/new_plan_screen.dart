import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../plan/plan_models.dart';
import '../plan/plan_text.dart';
import '../result/plan_result_screen.dart';
import '../storage/app_store.dart';

class NewPlanScreen extends StatefulWidget {
  const NewPlanScreen({
    super.key,
    required this.services,
    required this.store,
    this.initial,
  });

  final StudioServices services;
  final AppStore store;
  final PlanSpec? initial;

  @override
  State<NewPlanScreen> createState() => _NewPlanScreenState();
}

class _NewPlanScreenState extends State<NewPlanScreen> {
  late PlanKind _kind;
  late Craft _craft;
  late Fabric _fabric;
  late Placement _placement;
  final _name = TextEditingController();
  final _start = TextEditingController();
  final _target = TextEditingController();
  final _rows = TextEditingController();
  final _perRow = TextEditingController();
  final _holes = TextEditingController();
  final _holeSts = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('new_plan');
    final s = widget.initial ?? const PlanSpec(kind: PlanKind.overRows);
    _kind = s.kind;
    _craft = s.craft;
    _fabric = s.fabric;
    _placement = s.placement;
    String v(int n) => n > 0 ? '$n' : '';
    _start.text = v(s.start);
    _target.text = v(s.target);
    _rows.text = v(s.rows);
    _perRow.text = v(s.placement == Placement.evenly ? s.perRow : 0);
    _holes.text = v(s.holes);
    _holeSts.text = v(s.holeSts);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _start,
      _target,
      _rows,
      _perRow,
      _holes,
      _holeSts,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  void _calculate() {
    FocusScope.of(context).unfocus();
    final start = _int(_start);
    final target = _int(_target);
    final rows = _int(_rows);
    final perRow = _int(_perRow);
    final holes = _int(_holes);
    final holeSts = _int(_holeSts);
    final missing = switch (_kind) {
      PlanKind.inRow => start == null || target == null,
      PlanKind.overRows =>
        start == null ||
            target == null ||
            rows == null ||
            (_placement == Placement.evenly && perRow == null),
      PlanKind.buttonholes => start == null || holes == null || holeSts == null,
    };
    if (missing) {
      setState(() => _error = Strings.fieldRequired);
      return;
    }
    final spec = PlanSpec(
      kind: _kind,
      craft: _craft,
      fabric: _kind == PlanKind.buttonholes ? Fabric.flat : _fabric,
      start: start!,
      target: target ?? 0,
      rows: rows ?? 0,
      placement: _placement,
      perRow: perRow ?? 2,
      holes: holes ?? 0,
      holeSts: holeSts ?? 2,
    );
    try {
      computePlan(spec, terminology: widget.store.terminology);
    } on PlanException catch (e) {
      setState(() => _error = errorMessage(e));
      return;
    } on StitchCountError {
      setState(() => _error = Strings.errInternal);
      return;
    }
    setState(() => _error = null);
    final name = _name.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlanResultScreen(
          services: widget.services,
          store: widget.store,
          spec: spec,
          name: name.isEmpty ? defaultPlanName(spec) : name,
        ),
      ),
    );
  }

  Widget _chips<T>(List<(T, String)> options, T value, ValueChanged<T> set) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (option, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: option == value,
            onSelected: (_) => setState(() {
              set(option);
              _error = null;
            }),
          ),
      ],
    );
  }

  Widget _number(TextEditingController c, String label, {Key? key}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: key,
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        textInputAction: TextInputAction.next,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rowsLabel = _fabric == Fabric.round
        ? Strings.fieldRounds
        : Strings.fieldRows;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.newPlanTitle)),
      body: SingleChildScrollView(
        // Bottom padding keeps Make plan >= 32 dp from the banner (C24).
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _chips(
              const [
                (PlanKind.inRow, Strings.modeInRow),
                (PlanKind.overRows, Strings.modeOverRows),
                (PlanKind.buttonholes, Strings.modeButtonholes),
              ],
              _kind,
              (v) => _kind = v,
            ),
            const SizedBox(height: 8),
            _chips(
              const [
                (Craft.knit, Strings.craftKnit),
                (Craft.crochet, Strings.craftCrochet),
              ],
              _craft,
              (v) => _craft = v,
            ),
            if (_kind != PlanKind.buttonholes) ...[
              const SizedBox(height: 8),
              _chips(
                const [
                  (Fabric.flat, Strings.fabricFlat),
                  (Fabric.round, Strings.fabricRound),
                ],
                _fabric,
                (v) => _fabric = v,
              ),
            ],
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: Strings.fieldName,
                  border: OutlineInputBorder(),
                ),
                maxLength: 40,
                textInputAction: TextInputAction.next,
              ),
            ),
            if (_kind == PlanKind.buttonholes) ...[
              _number(_start, Strings.fieldBand, key: const Key('field-band')),
              _number(
                _holes,
                Strings.fieldHoles,
                key: const Key('field-holes'),
              ),
              _number(
                _holeSts,
                Strings.fieldHoleSts,
                key: const Key('field-hole-sts'),
              ),
            ] else ...[
              _number(
                _start,
                Strings.fieldStart,
                key: const Key('field-start'),
              ),
              _number(
                _target,
                Strings.fieldTarget,
                key: const Key('field-target'),
              ),
            ],
            if (_kind == PlanKind.overRows) ...[
              _number(_rows, rowsLabel, key: const Key('field-rows')),
              Text(
                Strings.shapeAt,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              _chips(
                const [
                  (Placement.eachEnd, Strings.placeEachEnd),
                  (Placement.evenly, Strings.placeEvenly),
                  (Placement.oneEdge, Strings.placeOneEdge),
                ],
                _placement,
                (v) => _placement = v,
              ),
              const SizedBox(height: 12),
              if (_placement == Placement.evenly)
                _number(
                  _perRow,
                  Strings.fieldPerRow,
                  key: const Key('field-per-row'),
                ),
            ],
            if (_error != null)
              Card(
                key: const Key('plan-error'),
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, color: scheme.onErrorContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.calculate_outlined),
              label: const Text(Strings.calculate),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BannerArea(ads: widget.services.ads),
    );
  }
}

class _BannerArea extends StatelessWidget {
  const _BannerArea({required this.ads});

  final AdsService ads;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('banner-area'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        BannerSlot(ads: ads),
      ],
    );
  }
}
