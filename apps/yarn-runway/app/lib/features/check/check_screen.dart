import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../ads/content_banner.dart';
import '../projects/project.dart';
import '../runway/runway.dart';
import '../storage/app_store.dart';
import '../units/units.dart';
import '../verdict/verdict_screen.dart';
import '../verdict/verdict_widgets.dart';

/// Input fields for one stripe colour.
class _ColourFields {
  _ColourFields({
    String name = '',
    String rows = '',
    String before = '',
    String after = '',
  }) : name = TextEditingController(text: name),
       rows = TextEditingController(text: rows),
       before = TextEditingController(text: before),
       after = TextEditingController(text: after);

  final TextEditingController name;
  final TextEditingController rows;
  final TextEditingController before;
  final TextEditingController after;

  void dispose() {
    name.dispose();
    rows.dispose();
    before.dispose();
    after.dispose();
  }
}

/// Runway check: weigh, work a row, weigh again.
class CheckScreen extends StatefulWidget {
  const CheckScreen({
    super.key,
    required this.services,
    required this.store,
    this.initial,
  });

  final StudioServices services;
  final AppStore store;

  /// Prefills the form (the empty state's worked example).
  final Project? initial;

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final _name = TextEditingController();
  final _before = TextEditingController();
  final _sampleRows = TextEditingController(text: '1');
  final _after = TextEditingController();
  final _rowsNeeded = TextEditingController();
  final _rowsDone = TextEditingController();
  final _stitches = TextEditingController();
  final _change = TextEditingController();
  final _every = TextEditingController();
  final List<_ColourFields> _colours = [];

  bool _stripes = false;
  RowKind _kind = RowKind.row;
  bool _shaping = false;
  double _margin = 0;
  bool _busy = false;
  Map<String, String> _errors = {};

  WeightUnit get _unit => widget.store.weightUnit;
  bool get _rounds => _kind == RowKind.round;

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('runway_check');
    _resetColours();
    final p = widget.initial;
    if (p != null) {
      _name.text = p.name;
      _kind = p.kind;
      _rowsNeeded.text = '${p.rowsNeeded}';
      _margin = p.marginPercent;
      final y = p.colours.first;
      _before.text = weightFieldText(y.before, _unit);
      _after.text = weightFieldText(y.after, _unit);
      _sampleRows.text = '${y.sampleRows}';
    }
  }

  void _resetColours() {
    for (final c in _colours) {
      c.dispose();
    }
    _colours
      ..clear()
      ..addAll([
        _ColourFields(name: Strings.colourName(0)),
        _ColourFields(name: Strings.colourName(1)),
      ]);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _before,
      _sampleRows,
      _after,
      _rowsNeeded,
      _rowsDone,
      _stitches,
      _change,
      _every,
    ]) {
      c.dispose();
    }
    for (final c in _colours) {
      c.dispose();
    }
    super.dispose();
  }

  /// Reads the form. Returns null and fills [_errors] if anything is wrong.
  Project? _read() {
    final errors = <String, String>{};
    double? weight(TextEditingController c, String key) {
      final v = parseNumber(c.text);
      if (v == null) {
        errors[key] = Strings.errRequired;
        return null;
      }
      if (v <= 0) {
        errors[key] = Strings.errPositive;
        return null;
      }
      return toGrams(v, _unit);
    }

    int? whole(TextEditingController c, String key, {int min = 1}) {
      final v = parseWhole(c.text);
      if (v == null || v < min) {
        errors[key] = min == 0 ? Strings.errRowsNeeded : Strings.errWhole;
        return null;
      }
      return v;
    }

    final colours = <YarnColour>[];
    if (_stripes) {
      for (var i = 0; i < _colours.length; i++) {
        final f = _colours[i];
        final rows = whole(f.rows, 'c$i.rows');
        final b = weight(f.before, 'c$i.before');
        final a = weight(f.after, 'c$i.after');
        if (rows != null && b != null && a != null) {
          final name = f.name.text.trim();
          colours.add(
            YarnColour(
              name: name.isEmpty ? Strings.colourName(i) : name,
              before: b,
              after: a,
              sampleRows: rows,
              stripeRows: rows,
            ),
          );
        }
      }
    } else {
      final b = weight(_before, 'before');
      final rows = whole(_sampleRows, 'sampleRows');
      final a = weight(_after, 'after');
      if (b != null && rows != null && a != null) {
        colours.add(YarnColour(before: b, after: a, sampleRows: rows));
      }
    }

    final needed = whole(_rowsNeeded, 'rowsNeeded', min: 0);
    int? done;
    if (_rowsDone.text.trim().isNotEmpty) {
      done = whole(_rowsDone, 'rowsDone', min: 0);
    }
    Shaping? shaping;
    if (_shaping) {
      final sts = whole(_stitches, 'stitches');
      final every = whole(_every, 'every');
      final change = parseWhole(_change.text);
      if (change == null) errors['change'] = Strings.errChange;
      if (sts != null && every != null && change != null) {
        shaping = Shaping(sampleStitches: sts, change: change, every: every);
      }
    }

    final expected = _stripes ? _colours.length : 1;
    if (errors.isEmpty && needed != null && colours.length == expected) {
      final input = RunwayInput(
        colours: colours,
        rowsNeeded: needed,
        shaping: shaping,
        marginPercent: _margin,
        bindOffRows: widget.store.bindOffRows,
      );
      for (final issue in validateRunway(input)) {
        final prefix = _stripes ? 'c${issue.colour}.' : '';
        switch (issue.problem) {
          case RunwayProblem.afterNotLess:
            errors['${prefix}after'] = Strings.errAfterNotLess;
          case RunwayProblem.rowsNeededTooMany:
            errors['rowsNeeded'] = Strings.errRowsTooMany;
          case RunwayProblem.shapingRunsOut:
            errors['change'] = Strings.errShapingRunsOut;
          default:
            errors['form'] = Strings.fixErrors;
        }
      }
    }
    setState(() => _errors = errors);
    if (errors.isNotEmpty || needed == null) return null;
    final name = _name.text.trim();
    return Project(
      id: '',
      name: name.isEmpty ? Strings.defaultProjectName : name,
      kind: _kind,
      colours: colours,
      rowsNeeded: needed,
      rowsDone: done,
      shaping: shaping,
      marginPercent: _margin,
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final project = _read();
    if (project == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(Strings.fixErrors)));
      return;
    }
    _busy = true;
    final navigator = Navigator.of(context);
    final saved = await widget.store.add(project);
    await navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => VerdictScreen(
          services: widget.services,
          store: widget.store,
          projectId: saved.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = weightSymbol(_unit);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.checkTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          TextField(
            key: const Key('field-name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: Strings.fieldName),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text(Strings.modeOneBall)),
                  ButtonSegment(value: true, label: Text(Strings.modeStripes)),
                ],
                selected: {_stripes},
                onSelectionChanged: (s) => setState(() {
                  _stripes = s.first;
                  _errors = {};
                }),
              ),
              SegmentedButton<RowKind>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: RowKind.row,
                    label: Text(Strings.kindRows),
                  ),
                  ButtonSegment(
                    value: RowKind.round,
                    label: Text(Strings.kindRounds),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => setState(() => _kind = s.first),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_stripes) ..._stripeFields(unit) else ..._oneBallFields(unit),
          const SizedBox(height: 8),
          _Section(
            icon: Icons.flag_outlined,
            title: Strings.finishTitle,
            children: [
              NumberField(
                key: const Key('field-rows-needed'),
                controller: _rowsNeeded,
                label: Strings.fieldRowsNeeded(_rounds),
                helper: Strings.rowsNeededHelp,
                decimal: false,
                error: _errors['rowsNeeded'],
              ),
              const SizedBox(height: 12),
              NumberField(
                key: const Key('field-rows-done'),
                controller: _rowsDone,
                label: Strings.fieldRowsDone(_rounds),
                helper: Strings.rowsDoneHelp,
                decimal: false,
                error: _errors['rowsDone'],
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                key: const Key('switch-shaping'),
                contentPadding: EdgeInsets.zero,
                title: Text(Strings.shapingSwitch(_rounds)),
                subtitle: const Text(Strings.shapingHelp),
                value: _shaping,
                onChanged: (v) => setState(() => _shaping = v),
              ),
              if (_shaping) ...[
                NumberField(
                  key: const Key('field-stitches'),
                  controller: _stitches,
                  label: Strings.fieldStitches(_rounds),
                  decimal: false,
                  error: _errors['stitches'],
                ),
                const SizedBox(height: 12),
                NumberField(
                  key: const Key('field-change'),
                  controller: _change,
                  label: Strings.fieldChange,
                  decimal: false,
                  signed: true,
                  error: _errors['change'],
                ),
                const SizedBox(height: 12),
                NumberField(
                  key: const Key('field-every'),
                  controller: _every,
                  label: Strings.fieldEvery(_rounds),
                  decimal: false,
                  error: _errors['every'],
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          _Section(
            icon: Icons.shield_outlined,
            title: Strings.marginTitle,
            children: [
              Text(
                Strings.marginValue(_margin.round()),
                style: text.bodyMedium,
              ),
              Slider(
                key: const Key('margin-slider'),
                value: _margin,
                max: maxMarginPercent,
                divisions: maxMarginPercent.round(),
                label: '${_margin.round()} %',
                onChanged: (v) => setState(() => _margin = v),
              ),
            ],
          ),
          if (_errors['form'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _errors['form']!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ContentBanner(services: widget.services),
        ],
      ),
      // The action stays on screen however long the form gets.
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                actionBarTopPadding,
                16,
                8,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('see-verdict'),
                  onPressed: _submit,
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text(Strings.seeVerdict),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _oneBallFields(String unit) => [
    _StepCard(
      number: 1,
      title: Strings.step1Title,
      help: Strings.step1Help(unit),
      child: NumberField(
        key: const Key('field-before'),
        controller: _before,
        label: Strings.fieldBefore,
        suffix: unit,
        error: _errors['before'],
      ),
    ),
    _StepCard(
      number: 2,
      title: Strings.step2Title(_rounds),
      help: Strings.step2Help,
      child: NumberField(
        key: const Key('field-sample-rows'),
        controller: _sampleRows,
        label: Strings.fieldSampleRows(_rounds),
        decimal: false,
        error: _errors['sampleRows'],
      ),
    ),
    _StepCard(
      number: 3,
      title: Strings.step3Title,
      help: Strings.step3Help,
      child: NumberField(
        key: const Key('field-after'),
        controller: _after,
        label: Strings.fieldAfter,
        suffix: unit,
        error: _errors['after'],
      ),
    ),
  ];

  List<Widget> _stripeFields(String unit) => [
    const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(Strings.stripesHelp),
    ),
    for (var i = 0; i < _colours.length; i++)
      Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: Key('field-c$i-name'),
                      controller: _colours[i].name,
                      decoration: const InputDecoration(
                        labelText: Strings.fieldColourName,
                      ),
                    ),
                  ),
                  if (_colours.length > 2)
                    IconButton(
                      tooltip: Strings.removeColour,
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setState(() {
                        _colours.removeAt(i).dispose();
                        _errors = {};
                      }),
                    )
                  else
                    const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  children: [
                    NumberField(
                      key: Key('field-c$i-rows'),
                      controller: _colours[i].rows,
                      label: Strings.fieldStripeRows(_rounds),
                      decimal: false,
                      error: _errors['c$i.rows'],
                    ),
                    const SizedBox(height: 12),
                    NumberField(
                      key: Key('field-c$i-before'),
                      controller: _colours[i].before,
                      label: Strings.fieldStripeBefore,
                      suffix: unit,
                      error: _errors['c$i.before'],
                    ),
                    const SizedBox(height: 12),
                    NumberField(
                      key: Key('field-c$i-after'),
                      controller: _colours[i].after,
                      label: Strings.fieldStripeAfter,
                      suffix: unit,
                      error: _errors['c$i.after'],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    if (_colours.length < 6)
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(
            () => _colours.add(
              _ColourFields(name: Strings.colourName(_colours.length)),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text(Strings.addColour),
        ),
      ),
  ];
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.title,
    required this.help,
    required this.child,
  });

  final int number;
  final String title;
  final String help;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.sky,
              foregroundColor: AppTheme.charcoal,
              child: Text(
                '$number',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(help, style: text.bodySmall),
                  const SizedBox(height: 12),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
