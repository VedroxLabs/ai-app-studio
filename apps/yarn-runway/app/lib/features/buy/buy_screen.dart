import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../ads/content_banner.dart';
import '../storage/app_store.dart';
import '../units/units.dart';
import '../verdict/verdict_widgets.dart';
import 'buy_estimate.dart';

class _PieceFields {
  final width = TextEditingController();
  final height = TextEditingController();
  final count = TextEditingController(text: '1');

  void dispose() {
    width.dispose();
    height.dispose();
    count.dispose();
  }
}

/// Swatch-weight project estimate. Recalculates as you type.
class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key, required this.services, required this.store});

  final StudioServices services;
  final AppStore store;

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  final _swatchW = TextEditingController();
  final _swatchH = TextEditingController();
  final _swatchWeight = TextEditingController();
  final _ballSize = TextEditingController();
  final List<_PieceFields> _pieces = [_PieceFields()];
  double _extra = defaultExtraPercent;

  WeightUnit get _wu => widget.store.weightUnit;
  LengthUnit get _lu => widget.store.lengthUnit;

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logScreen('buy_estimate');
    _ballSize.text = _wu == WeightUnit.grams ? '50' : '1.75';
  }

  @override
  void dispose() {
    for (final c in [_swatchW, _swatchH, _swatchWeight, _ballSize]) {
      c.dispose();
    }
    for (final p in _pieces) {
      p.dispose();
    }
    super.dispose();
  }

  /// Null until every field holds a usable number.
  BuyResult? _estimate() {
    double n(TextEditingController c) => parseNumber(c.text) ?? double.nan;
    final input = BuyInput(
      swatchWidth: n(_swatchW),
      swatchHeight: n(_swatchH),
      swatchWeight: n(_swatchWeight),
      ballSize: n(_ballSize),
      extraPercent: _extra,
      pieces: [
        for (final p in _pieces)
          Piece(
            width: n(p.width),
            height: n(p.height),
            count: parseWhole(p.count.text) ?? 0,
          ),
      ],
    );
    if (validateBuy(input).isNotEmpty) return null;
    return estimateBuy(input);
  }

  void _changed(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final w = weightSymbol(_wu);
    final l = lengthSymbol(_lu);
    final text = Theme.of(context).textTheme;
    final result = _estimate();
    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.buyTitle)),
      body: Column(
        children: [
          // The answer stays pinned while the inputs scroll underneath.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _ResultCard(
              result: result,
              weightUnit: _wu,
              ballText: _ballSize.text,
            ),
          ),
          Expanded(
            child: ListView(
              // Edge-to-edge: keep the end of the list above the system
              // navigation bar (no bottom bar on this screen consumes it).
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.paddingOf(context).bottom + 16,
              ),
              children: [
                Text(Strings.buyIntro, style: text.bodyLarge),
                const SizedBox(height: 16),
                Text(Strings.swatchTitle, style: text.titleMedium),
                const SizedBox(height: 8),
                pair(
                  NumberField(
                    key: const Key('buy-swatch-w'),
                    controller: _swatchW,
                    label: Strings.fieldWidth,
                    suffix: l,
                    onChanged: _changed,
                  ),
                  NumberField(
                    key: const Key('buy-swatch-h'),
                    controller: _swatchH,
                    label: Strings.fieldHeight,
                    suffix: l,
                    onChanged: _changed,
                  ),
                ),
                const SizedBox(height: 12),
                NumberField(
                  key: const Key('buy-swatch-weight'),
                  controller: _swatchWeight,
                  label: Strings.fieldSwatchWeight,
                  suffix: w,
                  onChanged: _changed,
                ),
                const SizedBox(height: 20),
                Text(Strings.piecesTitle, style: text.titleMedium),
                for (var i = 0; i < _pieces.length; i++) ...[
                  SizedBox(height: i == 0 ? 0 : 12),
                  // A fixed-height header with clear space below, so the
                  // piece name never crowds the Width field's label.
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            Strings.pieceName(i),
                            style: text.titleSmall,
                          ),
                        ),
                        if (_pieces.length > 1)
                          IconButton(
                            tooltip: Strings.removePiece,
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () =>
                                setState(() => _pieces.removeAt(i).dispose()),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  pair(
                    NumberField(
                      key: Key('buy-p$i-w'),
                      controller: _pieces[i].width,
                      label: Strings.fieldWidth,
                      suffix: l,
                      onChanged: _changed,
                    ),
                    NumberField(
                      key: Key('buy-p$i-h'),
                      controller: _pieces[i].height,
                      label: Strings.fieldHeight,
                      suffix: l,
                      onChanged: _changed,
                    ),
                  ),
                  const SizedBox(height: 12),
                  NumberField(
                    key: Key('buy-p$i-count'),
                    controller: _pieces[i].count,
                    label: Strings.fieldCount,
                    decimal: false,
                    onChanged: _changed,
                  ),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _pieces.add(_PieceFields())),
                    icon: const Icon(Icons.add),
                    label: const Text(Strings.addPiece),
                  ),
                ),
                const SizedBox(height: 12),
                Text(Strings.ballTitle, style: text.titleMedium),
                const SizedBox(height: 8),
                NumberField(
                  key: const Key('buy-ball'),
                  controller: _ballSize,
                  label: Strings.fieldBallSize,
                  suffix: w,
                  onChanged: _changed,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final size
                        in _wu == WeightUnit.grams
                            ? const ['25', '50', '100', '200']
                            : const ['0.88', '1.75', '3.5', '7'])
                      ActionChip(
                        label: Text('$size $w'),
                        onPressed: () => setState(() => _ballSize.text = size),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(Strings.extraValue(_extra.round())),
                Slider(
                  value: _extra,
                  max: 30,
                  divisions: 6,
                  label: '${_extra.round()} %',
                  onChanged: (v) => setState(() => _extra = v),
                ),
                ContentBanner(services: widget.services),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.weightUnit,
    required this.ballText,
  });

  final BuyResult? result;
  final WeightUnit weightUnit;
  final String ballText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = result;
    return Container(
      key: const Key('buy-result'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r == null
            ? AppTheme.sky.withValues(alpha: 0.35)
            : AppTheme.sunflower,
        borderRadius: BorderRadius.circular(20),
      ),
      child: r == null
          ? const Text(Strings.buyIncomplete)
          : DefaultTextStyle.merge(
              style: const TextStyle(color: AppTheme.charcoal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(Strings.buyResultTitle),
                  const SizedBox(height: 4),
                  Text(
                    _weightLine(r.totalWeight),
                    key: const Key('buy-weight'),
                    style: text.headlineSmall?.copyWith(
                      color: AppTheme.charcoal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Strings.balls(
                      r.balls,
                      '${trimNumber(parseNumber(ballText) ?? 0, 2)} '
                      '${weightSymbol(weightUnit)}',
                    ),
                    key: const Key('buy-balls'),
                    style: text.titleMedium?.copyWith(color: AppTheme.charcoal),
                  ),
                ],
              ),
            ),
    );
  }

  /// The engine works in the user's unit; show grams too when in ounces.
  String _weightLine(double value) {
    final grams = toGrams(value, weightUnit);
    final main = '~${formatWeight(grams, weightUnit)}';
    return weightUnit == WeightUnit.grams
        ? main
        : '$main ${Strings.alsoGrams(formatWeight(grams, WeightUnit.grams))}';
  }
}
