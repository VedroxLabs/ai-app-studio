/// Mix calculator (spec.md "Rules" → Calculator): dilution 1 + n.
class MixResult {
  const MixResult(this.stockMl, this.waterMl);
  final double stockMl;
  final double waterMl;
}

MixResult mixFor({required double volumeMl, required double n}) {
  final stock = volumeMl / (1 + n);
  return MixResult(stock, volumeMl - stock);
}

/// One decimal, as shown on screen.
String formatMl(double ml) => ml.toStringAsFixed(1);
