import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/seam.dart';

import '../helpers.dart';

void main() {
  test('AC4: at 96 sts the 7-st band breaks with 5 left over', () {
    final layout = SeamLayout(testDesign([8, 7, 6]), 96);
    expect(layout.breaking.map((b) => b.width), [7]);
    expect(layout.breaking.single.leftover, 5);
    expect(layout.breaking.single.repeats, 13);
  });

  test('AC4: a count every band divides has no break', () {
    expect(SeamLayout(testDesign([8, 6]), 96).breaking, isEmpty);
  });

  test('a seam filler band is not outlined', () {
    final d = testDesign([8, 7]);
    final f = d.withBand(1, d.bands[1].copyWith(filler: true));
    final layout = SeamLayout(f, 96);
    expect(layout.breaking, isEmpty);
    expect(layout.bands[1].leftover, 5);
  });

  test('rows are stacked in band order', () {
    final layout = SeamLayout(testDesign([8, 7], bandRows: 4), 96);
    expect(layout.totalRows, 8);
    expect(layout.bands[1].rowStart, 4);
  });

  test('cells repeat the motif across the round', () {
    final d = testDesign([4]);
    final cells = seamCells(d, 8);
    expect(cells.sublist(0, 8), [1, 0, 0, 0, 1, 0, 0, 0]);
  });

  test('a breaking band is cut off at the end of the round', () {
    final d = testDesign([3], bandRows: 1);
    expect(seamCells(d, 7), [1, 0, 0, 1, 0, 0, 1]);
  });

  test('seam filler: leftover background sits before the start', () {
    final d = testDesign([3], bandRows: 1);
    final f = d.withBand(0, d.bands[0].copyWith(filler: true));
    expect(seamCells(f, 7), [1, 0, 0, 1, 0, 0, 0]);
  });

  test('AC3: cell aspect comes from the gauge', () {
    final layout = SeamLayout(testDesign([8], sts: 22, rows: 28), 96);
    expect(layout.aspect, closeTo(28 / 22, 28 / 22 * 0.01));
  });
}
