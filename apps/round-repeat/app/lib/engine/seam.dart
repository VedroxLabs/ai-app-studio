/// Seam view layout and the unrolled-round pixel grid. Pure Dart.
library;

import 'design.dart';

/// One band in the unrolled round.
class SeamBand {
  const SeamBand({
    required this.index,
    required this.name,
    required this.width,
    required this.rowStart,
    required this.rows,
    required this.count,
    required this.filler,
  });

  final int index;
  final String name;
  final int width;

  /// First cell row of this band in the round (row 0 at the top).
  final int rowStart;
  final int rows;
  final int count;
  final bool filler;

  int get repeats => count ~/ width;
  int get leftover => count % width;

  /// The band does not divide the count and is not a seam filler: outlined.
  bool get breaks => leftover != 0 && !filler;
}

class SeamLayout {
  SeamLayout(Design design, this.count)
    : aspect = design.aspect,
      bands = _bands(design, count),
      totalRows = design.totalRows;

  final int count;
  final int totalRows;

  /// Cell width ÷ height.
  final double aspect;
  final List<SeamBand> bands;

  List<SeamBand> get breaking => [
    for (final b in bands)
      if (b.breaks) b,
  ];

  static List<SeamBand> _bands(Design d, int count) {
    final out = <SeamBand>[];
    var row = 0;
    for (var i = 0; i < d.bands.length; i++) {
      final b = d.bands[i];
      out.add(
        SeamBand(
          index: i,
          name: b.name,
          width: b.width,
          rowStart: row,
          rows: b.rows,
          count: count,
          filler: b.filler,
        ),
      );
      row += b.rows;
    }
    return out;
  }
}

/// Palette index of every cell of the unrolled round, row-major, [count]
/// cells per row. Seam filler bands put their leftover background stitches
/// at the end of the round, just before the start-of-round marker.
List<int> seamCells(Design d, int count) {
  final out = List<int>.filled(count * d.totalRows, 0);
  var row = 0;
  for (final b in d.bands) {
    final fillFrom = b.filler ? count - count % b.width : count;
    for (var y = 0; y < b.rows; y++) {
      final base = (row + y) * count;
      final src = y * b.width;
      var x = 0;
      var bx = 0;
      for (; x < fillFrom; x++) {
        out[base + x] = b.cells[src + bx];
        if (++bx == b.width) bx = 0;
      }
      // The rest stays 0 (background).
    }
    row += b.rows;
  }
  return out;
}
