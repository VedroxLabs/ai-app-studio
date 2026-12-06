import 'package:flutter_test/flutter_test.dart';
import 'package:yarn_runway/features/buy/buy_estimate.dart';
import 'package:yarn_runway/features/units/units.dart';

BuyResult est({
  double sw = 10,
  double sh = 10,
  double weight = 5,
  List<Piece> pieces = const [Piece(width: 50, height: 60)],
  double ball = 50,
  double extra = 0,
}) => estimateBuy(
  BuyInput(
    swatchWidth: sw,
    swatchHeight: sh,
    swatchWeight: weight,
    pieces: pieces,
    ballSize: ball,
    extraPercent: extra,
  ),
);

List<BuyIssue> issues({
  double sw = 10,
  double sh = 10,
  double weight = 5,
  List<Piece> pieces = const [Piece(width: 50, height: 60)],
  double ball = 50,
  double extra = 0,
}) => validateBuy(
  BuyInput(
    swatchWidth: sw,
    swatchHeight: sh,
    swatchWeight: weight,
    pieces: pieces,
    ballSize: ball,
    extraPercent: extra,
  ),
);

void main() {
  test('10 × 10 swatch of 5 g, 50 × 60 piece → 150 g, 3 balls of 50 g', () {
    final r = est();
    expect(r.projectArea, 3000);
    expect(r.weightPerArea, closeTo(0.05, 1e-12));
    expect(r.totalWeight, closeTo(150, 1e-9));
    expect(r.balls, 3);
  });

  test('extra percentage is added before counting balls', () {
    final r = est(extra: 10);
    expect(r.baseWeight, closeTo(150, 1e-9));
    expect(r.totalWeight, closeTo(165, 1e-9));
    expect(r.balls, 4);
  });

  test('several pieces with counts add up', () {
    final r = est(
      pieces: const [
        Piece(width: 50, height: 60, count: 2),
        Piece(width: 40, height: 50, count: 2),
      ],
    );
    expect(r.projectArea, 10000);
    expect(r.totalWeight, closeTo(500, 1e-9));
    expect(r.balls, 10);
  });

  test('a little over a ball means one more ball', () {
    expect(est(weight: 5.1).balls, 4); // 153 g
    expect(est(ball: 100).balls, 2);
    expect(est(ball: 25).balls, 6);
  });

  test('floating-point noise does not add a ball', () {
    // 0.1 × 3 = 0.30000000000000004 → still exactly 3 balls of 0.1.
    final r = est(
      sw: 1,
      sh: 1,
      weight: 0.1,
      ball: 0.1,
      pieces: const [Piece(width: 3, height: 1)],
    );
    expect(r.balls, 3);
  });

  test('cm ↔ in gives the same weight and balls', () {
    final cm = est(extra: 10);
    final inch = est(
      sw: fromCm(10, LengthUnit.inches),
      sh: fromCm(10, LengthUnit.inches),
      pieces: [
        Piece(
          width: fromCm(50, LengthUnit.inches),
          height: fromCm(60, LengthUnit.inches),
        ),
      ],
      extra: 10,
    );
    expect(inch.totalWeight, closeTo(cm.totalWeight, 1e-9));
    expect(inch.balls, cm.balls);
  });

  test('g ↔ oz gives the same balls', () {
    final g = est(extra: 10, weight: 7.3);
    final oz = est(
      extra: 10,
      weight: fromGrams(7.3, WeightUnit.ounces),
      ball: fromGrams(50, WeightUnit.ounces),
    );
    expect(
      toGrams(oz.totalWeight, WeightUnit.ounces),
      closeTo(g.totalWeight, 1e-9),
    );
    expect(oz.balls, g.balls);
  });

  test('swatch must have a size and a weight', () {
    expect(issues(sw: 0, sh: -1, weight: 0), const [
      BuyIssue(BuyProblem.swatchWidth),
      BuyIssue(BuyProblem.swatchHeight),
      BuyIssue(BuyProblem.swatchWeight),
    ]);
    expect(issues(sw: double.nan), const [BuyIssue(BuyProblem.swatchWidth)]);
  });

  test('at least one piece is needed', () {
    expect(issues(pieces: const []), const [BuyIssue(BuyProblem.noPieces)]);
  });

  test('bad pieces are reported by index', () {
    expect(
      issues(
        pieces: const [
          Piece(width: 10, height: 10),
          Piece(width: 0, height: 10, count: 0),
        ],
      ),
      const [
        BuyIssue(BuyProblem.pieceWidth, 1),
        BuyIssue(BuyProblem.pieceCount, 1),
      ],
    );
  });

  test('ball size and extra must be sensible', () {
    expect(issues(ball: 0), const [BuyIssue(BuyProblem.ballSize)]);
    expect(issues(extra: -1), const [BuyIssue(BuyProblem.extra)]);
    expect(issues(extra: 51), const [BuyIssue(BuyProblem.extra)]);
  });

  test('estimateBuy throws on invalid input', () {
    expect(() => est(ball: 0), throwsA(isA<BuyException>()));
  });
}
