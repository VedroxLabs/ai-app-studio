import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../projects/project.dart';
import '../runway/runway.dart';
import '../units/units.dart';
import 'verdict_widgets.dart';

/// Asks for today's weight(s) and returns the updated project, or null.
class ReweighDialog extends StatefulWidget {
  const ReweighDialog({super.key, required this.project, required this.unit});

  final Project project;
  final WeightUnit unit;

  @override
  State<ReweighDialog> createState() => _ReweighDialogState();
}

class _ReweighDialogState extends State<ReweighDialog> {
  late final List<TextEditingController> _weights = [
    for (final _ in widget.project.colours) TextEditingController(),
  ];
  late final _rowsNeeded = TextEditingController(
    text: '${widget.project.rowsNeeded}',
  );
  late final _stitches = TextEditingController(
    text: widget.project.shaping == null
        ? ''
        : '${widget.project.shaping!.stitchesNow}',
  );
  Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [..._weights, _rowsNeeded, _stitches]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final p = widget.project;
    final errors = <String, String>{};
    final remaining = <double>[];
    for (var i = 0; i < _weights.length; i++) {
      final v = parseNumber(_weights[i].text);
      if (v == null) {
        errors['w$i'] = Strings.errRequired;
      } else if (v < 0) {
        errors['w$i'] = Strings.errNotNegative;
      } else {
        remaining.add(toGrams(v, widget.unit));
      }
    }
    final needed = parseWhole(_rowsNeeded.text);
    if (needed == null || needed < 0) {
      errors['rows'] = Strings.errRowsNeeded;
    } else if (needed > maxRowsNeeded) {
      errors['rows'] = Strings.errRowsTooMany;
    }
    int? sts;
    if (p.shaping != null) {
      sts = parseWhole(_stitches.text);
      if (sts == null || sts < 1) errors['sts'] = Strings.errWhole;
    }
    Project? updated;
    if (errors.isEmpty) {
      updated = p.reweigh(
        remaining: remaining,
        rowsNeeded: needed!,
        stitchesNow: sts,
      );
      for (final issue in validateRunway(updated.input())) {
        if (issue.problem == RunwayProblem.shapingRunsOut) {
          errors['sts'] = Strings.errShapingRunsOut;
        } else {
          errors['rows'] = Strings.fixErrors;
        }
      }
    }
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final rounds = p.kind == RowKind.round;
    final unit = weightSymbol(widget.unit);
    return AlertDialog(
      title: const Text(Strings.reweighTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(Strings.reweighHelp),
          const SizedBox(height: 16),
          for (var i = 0; i < _weights.length; i++) ...[
            NumberField(
              key: Key('reweigh-w$i'),
              controller: _weights[i],
              label: Strings.fieldWeighsNow(
                p.isStriped ? p.colours[i].name : '',
              ),
              suffix: unit,
              error: _errors['w$i'],
            ),
            const SizedBox(height: 12),
          ],
          NumberField(
            key: const Key('reweigh-rows'),
            controller: _rowsNeeded,
            label: Strings.fieldRowsNeeded(rounds),
            decimal: false,
            error: _errors['rows'],
          ),
          if (p.shaping != null) ...[
            const SizedBox(height: 12),
            NumberField(
              key: const Key('reweigh-stitches'),
              controller: _stitches,
              label: Strings.fieldStitchesNow,
              decimal: false,
              error: _errors['sts'],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          key: const Key('reweigh-update'),
          onPressed: _submit,
          child: const Text(Strings.update),
        ),
      ],
    );
  }
}
