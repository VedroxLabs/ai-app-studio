import 'package:float_rule/game/logic/row_rules.dart';
import 'package:flutter_test/flutter_test.dart';

const int M = mainStitch;
const int C = contrastStitch;
const int u = unknownStitch;

RowSpec spec(int width, int contrast, int limit, {bool round = false}) =>
    RowSpec(width: width, contrast: contrast, floatLimit: limit, round: round);

void main() {
  group('rule 2: contrast count', () {
    test('a full row with the right count is valid', () {
      expect(checkRow([M, C, C, M, C, M], spec(6, 3, 3)), RowState.valid);
    });
    test('too many contrast stitches breaks the row', () {
      expect(checkRow([C, C, M, C, u, u], spec(6, 2, 3)), RowState.broken);
    });
    test('too many main stitches breaks the row', () {
      expect(checkRow([M, M, C, M, M, u], spec(6, 3, 3)), RowState.broken);
    });
    test('a partial row within the count stays open', () {
      expect(checkRow([C, u, M, u, u, u], spec(6, 3, 3)), RowState.open);
    });
  });

  group('rule 3: float limit', () {
    test('a run of exactly N is fine', () {
      expect(checkRow([M, M, M, C, C, C], spec(6, 3, 3)), RowState.valid);
    });
    test('a main run longer than N breaks the row', () {
      expect(checkRow([M, M, M, M, C, C], spec(6, 2, 3)), RowState.broken);
    });
    test('a contrast run longer than N breaks the row', () {
      expect(checkRow([C, C, C, M, M, C], spec(6, 4, 2)), RowState.broken);
    });
    test('a long run is caught before the row is full', () {
      expect(checkRow([C, C, C, u, u, u], spec(6, 3, 2)), RowState.broken);
    });
    test('runs are not joined across empty stitches', () {
      expect(checkRow([M, M, u, M, M, u], spec(6, 2, 2)), RowState.open);
    });
  });

  group('rule 5: in the round', () {
    test('runs wrap from the last stitch to the first', () {
      // Flat: runs of 2 and 2. Round: one run of 4.
      final row = [M, M, C, C, M, M];
      expect(checkRow(row, spec(6, 2, 3)), RowState.valid);
      expect(checkRow(row, spec(6, 2, 3, round: true)), RowState.broken);
    });
    test('a wrapped run of exactly N is fine', () {
      expect(
        checkRow([M, C, C, M, C, M], spec(6, 3, 2, round: true)),
        RowState.valid,
      );
    });
    test('runThrough counts across the edge only in the round', () {
      final row = [C, M, M, M, C, C];
      expect(runThrough(row, 5, C, spec(6, 3, 3)), 2);
      expect(runThrough(row, 5, C, spec(6, 3, 3, round: true)), 3);
    });
    test('a ring of one colour is capped at the width', () {
      expect(runThrough([C, C, C, C], 0, C, spec(4, 4, 3, round: true)), 4);
    });
  });
}
