/// Swatch-weight buy estimate. Pure Dart.
///
/// yarn = swatch weight × (project area ÷ swatch area) × (1 + extra %),
/// balls = yarn ÷ ball size, rounded up.
///
/// Unit-agnostic: lengths in any one unit, weights in any one unit.
library;

const double defaultExtraPercent = 10;
const double maxExtraPercent = 50;

class Piece {
  const Piece({required this.width, required this.height, this.count = 1});

  final double width;
  final double height;
  final int count;

  double get area => width * height * count;
}

class BuyInput {
  const BuyInput({
    required this.swatchWidth,
    required this.swatchHeight,
    required this.swatchWeight,
    required this.pieces,
    required this.ballSize,
    this.extraPercent = defaultExtraPercent,
  });

  final double swatchWidth;
  final double swatchHeight;
  final double swatchWeight;
  final List<Piece> pieces;
  final double ballSize;
  final double extraPercent;
}

enum BuyProblem {
  swatchWidth,
  swatchHeight,
  swatchWeight,
  noPieces,
  pieceWidth,
  pieceHeight,
  pieceCount,
  ballSize,
  extra,
}

class BuyIssue {
  const BuyIssue(this.problem, [this.piece]);

  final BuyProblem problem;
  final int? piece;

  @override
  bool operator ==(Object other) =>
      other is BuyIssue && other.problem == problem && other.piece == piece;

  @override
  int get hashCode => Object.hash(problem, piece);

  @override
  String toString() => 'BuyIssue($problem, $piece)';
}

class BuyException implements Exception {
  const BuyException(this.issues);

  final List<BuyIssue> issues;
}

class BuyResult {
  const BuyResult({
    required this.projectArea,
    required this.weightPerArea,
    required this.baseWeight,
    required this.totalWeight,
    required this.balls,
  });

  final double projectArea;
  final double weightPerArea;

  /// Yarn for the pieces alone.
  final double baseWeight;

  /// [baseWeight] plus the extra percentage.
  final double totalWeight;

  /// Whole balls to buy.
  final int balls;
}

bool _positive(double v) => v > 0 && v.isFinite;

List<BuyIssue> validateBuy(BuyInput input) {
  final issues = <BuyIssue>[];
  if (!_positive(input.swatchWidth)) {
    issues.add(const BuyIssue(BuyProblem.swatchWidth));
  }
  if (!_positive(input.swatchHeight)) {
    issues.add(const BuyIssue(BuyProblem.swatchHeight));
  }
  if (!_positive(input.swatchWeight)) {
    issues.add(const BuyIssue(BuyProblem.swatchWeight));
  }
  if (input.pieces.isEmpty) issues.add(const BuyIssue(BuyProblem.noPieces));
  for (var i = 0; i < input.pieces.length; i++) {
    final p = input.pieces[i];
    if (!_positive(p.width)) issues.add(BuyIssue(BuyProblem.pieceWidth, i));
    if (!_positive(p.height)) issues.add(BuyIssue(BuyProblem.pieceHeight, i));
    if (p.count < 1) issues.add(BuyIssue(BuyProblem.pieceCount, i));
  }
  if (!_positive(input.ballSize)) {
    issues.add(const BuyIssue(BuyProblem.ballSize));
  }
  if (!(input.extraPercent >= 0 && input.extraPercent <= maxExtraPercent)) {
    issues.add(const BuyIssue(BuyProblem.extra));
  }
  return issues;
}

/// Throws [BuyException] when [validateBuy] finds problems.
BuyResult estimateBuy(BuyInput input) {
  final issues = validateBuy(input);
  if (issues.isNotEmpty) throw BuyException(issues);
  final perArea = input.swatchWeight / (input.swatchWidth * input.swatchHeight);
  final area = input.pieces.fold<double>(0, (sum, p) => sum + p.area);
  final base = perArea * area;
  final total = base * (1 + input.extraPercent / 100);
  return BuyResult(
    projectArea: area,
    weightPerArea: perArea,
    baseWeight: base,
    totalWeight: total,
    balls: (total / input.ballSize - 1e-9).ceil(),
  );
}
