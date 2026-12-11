import 'package:flutter_test/flutter_test.dart';
import 'package:yarn_runway/features/runway/runway.dart';
import 'package:yarn_runway/features/units/units.dart';

// A: 2-row stripes, 1 g a row, 18 g left. B: 2-row stripes, 2 g a row, 26 g.
const a = YarnColour(
  name: 'A',
  before: 20,
  after: 18,
  sampleRows: 2,
  stripeRows: 2,
);
const b = YarnColour(
  name: 'B',
  before: 30,
  after: 26,
  sampleRows: 2,
  stripeRows: 2,
);

RunwayResult stripes(
  List<YarnColour> colours,
  int needed, {
  Shaping? shaping,
  double margin = 0,
}) => computeRunway(
  RunwayInput(
    colours: colours,
    rowsNeeded: needed,
    shaping: shaping,
    marginPercent: margin,
  ),
);

void main() {
  test('rows follow the stripe sequence', () {
    const colours = [
      YarnColour(before: 2, after: 1, stripeRows: 2),
      YarnColour(before: 2, after: 1, stripeRows: 3),
    ];
    expect(
      [for (var i = 1; i <= 7; i++) colourOnRow(colours, i)],
      [0, 0, 1, 1, 1, 0, 0],
    );
  });

  test('three colours repeat in order', () {
    const colours = [
      YarnColour(before: 2, after: 1),
      YarnColour(before: 2, after: 1, stripeRows: 2),
      YarnColour(before: 2, after: 1),
    ];
    expect(
      [for (var i = 1; i <= 9; i++) colourOnRow(colours, i)],
      [0, 1, 1, 2, 0, 1, 1, 2, 0],
    );
  });

  test('hand-worked case: B runs out first after 23 rows', () {
    final r = stripes([a, b], 8);
    // Bind-off on row 8 (B): 1.5 × 2 g = 3 g. B has 23 g for rows,
    // 4 g per repeat → 5 repeats (20 rows), then A A B.
    expect(r.bindOffColour, 1);
    expect(r.bindOffGrams, closeTo(3, 1e-9));
    expect(r.rowsLeft, 23);
    expect(r.limitingColour, 1);
    expect(r.verdict, Verdict.makesIt);
  });

  test('per-colour needs to the finish line', () {
    final r = stripes([a, b], 8);
    expect(r.colours[0].rowsInPiece, 4);
    expect(r.colours[1].rowsInPiece, 4);
    expect(r.colours[0].needed, closeTo(4, 1e-9));
    expect(r.colours[1].needed, closeTo(11, 1e-9));
    expect(r.colours[1].isBindOff, isTrue);
    expect(r.colours[0].nextRowCost, closeTo(1, 1e-9));
    expect(r.colours[1].nextRowCost, closeTo(2, 1e-9));
  });

  test('one short colour makes the whole piece Short', () {
    final r = stripes([a, b.copyWith(remaining: 6)], 8);
    // B: 3 g reserve, 3 g for rows → rows 1,2 (A) and 3 (B), then row 4 fails.
    expect(r.rowsLeft, 3);
    expect(r.verdict, Verdict.short);
    expect(r.colours[0].shortfall, 0);
    expect(r.colours[1].shortfall, closeTo(5, 1e-9));
    expect(r.shortfall, closeTo(5, 1e-9));
  });

  test('bind-off colour is the colour of the last row to work', () {
    expect(stripes([a, b], 6).bindOffColour, 0);
    expect(stripes([a, b], 7).bindOffColour, 1);
    expect(stripes([a, b], 0).bindOffColour, 0);
  });

  test('plenty of one colour: the other one limits', () {
    final r = stripes([
      a.copyWith(remaining: 5),
      b.copyWith(remaining: 1000),
    ], 8);
    // A has 5 g at 1 g a row: A rows 1, 2, 5, 6, 9; the next A row (10)
    // does not fit.
    expect(r.limitingColour, 0);
    expect(r.rowsLeft, 9);
  });

  test('not enough of the bind-off colour for the bind-off → negative', () {
    final r = stripes([a, b.copyWith(remaining: 1)], 8);
    expect(r.rowsLeft, floorEps((1 - 3) / 2));
    expect(r.limitingColour, 1);
    expect(r.verdict, Verdict.short);
  });

  test('stripe rows must be at least 1, reported per colour', () {
    final issues = validateRunway(
      const RunwayInput(
        colours: [
          YarnColour(before: 5, after: 4),
          YarnColour(before: 5, after: 6, stripeRows: 0),
        ],
        rowsNeeded: 4,
      ),
    );
    expect(
      issues,
      containsAll(const [
        RunwayIssue(RunwayProblem.stripeRowsTooFew, 1),
        RunwayIssue(RunwayProblem.afterNotLess, 1),
      ]),
    );
  });

  test('g ↔ oz gives the same striped verdict', () {
    YarnColour oz(YarnColour y) => YarnColour(
      before: fromGrams(y.before, WeightUnit.ounces),
      after: fromGrams(y.after, WeightUnit.ounces),
      sampleRows: y.sampleRows,
      stripeRows: y.stripeRows,
    );
    for (final needed in [0, 5, 8, 23, 24, 30]) {
      final g = stripes([a, b], needed);
      final o = stripes([oz(a), oz(b)], needed);
      expect(o.rowsLeft, g.rowsLeft);
      expect(o.verdict, g.verdict);
    }
  });

  test('stripes with shaping and margin cost more', () {
    final plain = stripes([a, b], 8);
    final harder = stripes(
      [a, b],
      8,
      shaping: const Shaping(sampleStitches: 50, change: 2, every: 2),
      margin: 10,
    );
    expect(harder.rowsLeft, lessThan(plain.rowsLeft));
    expect(harder.colours[1].needed, greaterThan(plain.colours[1].needed));
  });

  test('stripes in one colour each row (1-row stripes)', () {
    const x = YarnColour(before: 10, after: 9, remaining: 10);
    const y = YarnColour(before: 10, after: 8, remaining: 10);
    final r = stripes([x, y], 2);
    // Bind-off row 2 is y: reserve 3 g → y has 7 g = 3 rows (y rows 2, 4, 6).
    expect(r.rowsLeft, 7);
    expect(r.limitingColour, 1);
  });
}
