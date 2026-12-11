import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../engine/calculator.dart';
import '../engine/limits.dart';
import '../engine/numbers.dart';

/// Secondary helper [B2]: dilution 1 + n and tank volume → stock and water.
/// Reachable only from the Batches overflow menu.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.services});

  final StudioServices services;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _n = TextEditingController();
  final _volume = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('calculator');
    _n.addListener(() => setState(() {}));
    _volume.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _n.dispose();
    _volume.dispose();
    super.dispose();
  }

  String? _nError() {
    if (_n.text.trim().isEmpty) return null;
    final v = parseScaled(_n.text, 2);
    if (v == null || v > Limits.maxDilutionTenths * 10) {
      return Strings.rangeDecimal(
        '0',
        formatScaled(Limits.maxDilutionTenths, 1),
      );
    }
    return null;
  }

  String? _volumeError() {
    if (_volume.text.trim().isEmpty) return null;
    final v = parseScaled(_volume.text, 1);
    if (v == null || v < 1 || v > Limits.maxTankTenths) {
      return Strings.rangeDecimal('0.1', formatScaled(Limits.maxTankTenths, 1));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final nOk = _n.text.trim().isNotEmpty && _nError() == null;
    final vOk = _volume.text.trim().isNotEmpty && _volumeError() == null;
    final result = nOk && vOk
        ? mixFor(
            volumeMl: parseScaled(_volume.text, 1)! / 10,
            n: parseScaled(_n.text, 2)! / 100,
          )
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.calculatorTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('calculator-list'),
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(Strings.calculatorHelp, style: text.bodyMedium),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('calc-n'),
                    controller: _n,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      prefixText: Strings.dilutionPrefix,
                      labelText: Strings.dilutionLabel,
                      errorText: _nError(),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('calc-volume'),
                    controller: _volume,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: Strings.tankLabel,
                      suffixText: Strings.unitMl,
                      errorText: _volumeError(),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ResultRow(
                    label: Strings.stockLabel,
                    value: result == null ? '–' : formatMl(result.stockMl),
                    valueKey: const Key('calc-stock'),
                  ),
                  _ResultRow(
                    label: Strings.waterLabel,
                    value: result == null ? '–' : formatMl(result.waterMl),
                    valueKey: const Key('calc-water'),
                  ),
                ],
              ),
            ),
            // In-content banner, never pinned under a button; none in the
            // first session.
            ContentBanner(
              ads: widget.services.ads,
              session: widget.services.session,
              hideInFirstSession: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.titleMedium)),
          Text(value, key: valueKey, style: text.headlineSmall),
          const SizedBox(width: 4),
          Text(Strings.unitMl, style: text.titleMedium),
        ],
      ),
    );
  }
}
