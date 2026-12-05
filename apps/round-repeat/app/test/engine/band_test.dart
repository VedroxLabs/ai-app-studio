import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/band.dart';

/// 3 × 2 band:
/// 1 0 0
/// 0 2 0
Band small() => Band(
  id: 'b',
  name: 'Small',
  width: 3,
  rows: 2,
  cells: const [1, 0, 0, 0, 2, 0],
);

void main() {
  test('pencil sets one cell and leaves the original alone', () {
    final b = small();
    final p = b.withCell(2, 1, 1);
    expect(p.cells, [1, 0, 0, 0, 2, 1]);
    expect(b.cells, [1, 0, 0, 0, 2, 0]);
    expect(identical(b.withCell(0, 0, 1), b), isTrue);
    expect(identical(b.withCell(9, 9, 1), b), isTrue);
  });

  test('fill floods one connected area (4-neighbour)', () {
    final f = small().filled(1, 0, 3);
    expect(f.cells, [1, 3, 3, 0, 2, 3]);
    expect(identical(small().filled(0, 0, 1), small()), isFalse);
    expect(small().filled(0, 0, 1).cells, small().cells);
  });

  test('mirror swaps left and right', () {
    expect(small().mirrored().cells, [0, 0, 1, 0, 2, 0]);
    expect(small().mirrored().mirrored(), small());
  });

  test('flip swaps top and bottom', () {
    expect(small().flipped().cells, [0, 2, 0, 1, 0, 0]);
    expect(small().flipped().flipped(), small());
  });

  test('shift wraps around', () {
    expect(small().shifted(1).cells, [0, 1, 0, 0, 0, 2]);
    expect(small().shifted(-1).cells, [0, 0, 1, 2, 0, 0]);
    expect(small().shifted(3), small());
  });

  test('add column puts background at the right edge', () {
    final b = small().withColumnAdded();
    expect(b.width, 4);
    expect(b.cells, [1, 0, 0, 0, 0, 2, 0, 0]);
    expect(b.withColumnRemoved(), small());
  });

  test('add and remove row at the bottom', () {
    final b = small().withRowAdded();
    expect(b.rows, 3);
    expect(b.cells.sublist(6), [0, 0, 0]);
    expect(b.withRowRemoved(), small());
  });

  test('size limits: 2–24 sts, 1–20 rows', () {
    final narrow = Band.blank(id: 'n', name: 'n', width: 2, rows: 1);
    expect(identical(narrow.withColumnRemoved(), narrow), isTrue);
    expect(identical(narrow.withRowRemoved(), narrow), isTrue);
    final wide = Band.blank(id: 'w', name: 'w', width: 24, rows: 20);
    expect(identical(wide.withColumnAdded(), wide), isTrue);
    expect(identical(wide.withRowAdded(), wide), isTrue);
  });

  test('removing a palette colour re-indexes the cells', () {
    expect(small().withColourRemoved(1).cells, [0, 0, 0, 0, 1, 0]);
    expect(small().clampColours(2, replacement: 1).cells, [1, 0, 0, 0, 1, 0]);
  });

  test('undo is restoring the previous immutable band', () {
    final history = <Band>[];
    var b = small();
    for (final op in <Band Function(Band)>[
      (b) => b.withCell(2, 0, 1),
      (b) => b.filled(1, 0, 2),
      (b) => b.mirrored(),
      (b) => b.flipped(),
      (b) => b.shifted(1),
      (b) => b.withColumnAdded(),
      (b) => b.withRowAdded(),
      (b) => b.withColumnRemoved(),
      (b) => b.withRowRemoved(),
    ]) {
      history.add(b);
      b = op(b);
    }
    while (history.isNotEmpty) {
      b = history.removeLast();
    }
    expect(b, small());
  });

  test('json round trip and rejection of bad data', () {
    final b = small().copyWith(filler: true);
    expect(Band.tryFromJson(b.toJson()), b);
    expect(Band.tryFromJson({...b.toJson(), 'width': 30}), isNull);
    expect(
      Band.tryFromJson({
        ...b.toJson(),
        'cells': [1, 2],
      }),
      isNull,
    );
    expect(
      Band.tryFromJson({
        ...b.toJson(),
        'cells': [9, 0, 0, 0, 0, 0],
      }),
      isNull,
    );
    expect(Band.tryFromJson('nope'), isNull);
  });
}
