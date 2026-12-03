/// The starter motif library: original, simple geometric shapes generated
/// by formula (dots, crosses, checks, zigzags, steps, diamonds, peaks).
/// Nothing is copied from a book or a named designer. Each motif is listed in
/// apps/round-repeat/ASSETS.md. Display names live in lib/strings.dart.
///
/// Cells: 0 = background, 1 = first contrast colour, 2 = second contrast
/// colour (shown as 1 when the palette has only two colours).
library;

enum MotifFamily {
  dots,
  crosses,
  checks,
  zigzag,
  steps,
  diamond,
  solidDiamond,
  peaks,
}

class Motif {
  Motif._(this.family, this.width, this.rows, this.cells)
    : assert(cells.length == width * rows);

  factory Motif._build(
    MotifFamily family,
    int width,
    int rows,
    int Function(int x, int y) cell,
  ) => Motif._(family, width, rows, [
    for (var y = 0; y < rows; y++)
      for (var x = 0; x < width; x++) cell(x, y),
  ]);

  final MotifFamily family;
  final int width;
  final int rows;
  final List<int> cells;

  String get id => '${family.name}-$width';
}

Motif _dots(int w) => Motif._build(MotifFamily.dots, w, 4, (x, y) {
  final a = w ~/ 4;
  if (y == 1 && x == a) return 1;
  if (y == 3 && x == a + w ~/ 2) return 2;
  return 0;
});

Motif _cross(int w) {
  final c = w ~/ 2;
  final arm = c - 1;
  return Motif._build(MotifFamily.crosses, w, w, (x, y) {
    if (x == c && y == c) return 2;
    if (x == c && (y - c).abs() <= arm) return 1;
    if (y == c && (x - c).abs() <= arm) return 1;
    return 0;
  });
}

Motif _checks(int w) {
  final b = w ~/ 2;
  return Motif._build(
    MotifFamily.checks,
    w,
    b * 2,
    (x, y) => (x ~/ b + y ~/ b).isEven ? 1 : 0,
  );
}

Motif _zigzag(int w) {
  final h = w ~/ 2;
  return Motif._build(MotifFamily.zigzag, w, h + 1, (x, y) {
    final line = (x - h).abs();
    if (y == line) return 1;
    if (w >= 12 && y == line + 1) return 2;
    return 0;
  });
}

Motif _steps(int w) {
  final rows = w ~/ 2;
  return Motif._build(
    MotifFamily.steps,
    w,
    rows,
    (x, y) => y >= rows - 1 - x ~/ 2 ? 1 : 0,
  );
}

Motif _diamond(int w) {
  final c = w ~/ 2;
  return Motif._build(MotifFamily.diamond, w, w, (x, y) {
    final d = (x - c).abs() + (y - c).abs();
    if (d == c) return 1;
    if (c >= 2 && d == 0) return 2;
    return 0;
  });
}

Motif _solidDiamond(int w) {
  final c = w ~/ 2;
  return Motif._build(MotifFamily.solidDiamond, w, w, (x, y) {
    final d = (x - c).abs() + (y - c).abs();
    if (d <= c ~/ 2) return 2;
    if (d <= c) return 1;
    return 0;
  });
}

Motif _peaks(int w) {
  final h = w ~/ 2;
  return Motif._build(
    MotifFamily.peaks,
    w,
    h,
    (x, y) => y >= (x - h).abs() ? 1 : 0,
  );
}

/// The library, ordered by width then family.
final List<Motif> motifLibrary = () {
  final all = <Motif>[
    for (final w in [4, 6, 8, 12]) _dots(w),
    for (final w in [5, 7, 9]) _cross(w),
    for (final w in [4, 6, 8, 16]) _checks(w),
    for (final w in [6, 8, 10, 12, 16, 20, 24]) _zigzag(w),
    for (final w in [6, 8, 10, 12, 16]) _steps(w),
    for (final w in [5, 7, 9, 11, 13, 15, 17, 19]) _diamond(w),
    for (final w in [7, 9, 11]) _solidDiamond(w),
    for (final w in [14, 18, 22]) _peaks(w),
  ];
  all.sort((a, b) {
    final d = a.width.compareTo(b.width);
    return d != 0 ? d : a.family.index.compareTo(b.family.index);
  });
  return List<Motif>.unmodifiable(all);
}();

/// Distinct widths in the library, ascending (the filter chips).
List<int> get motifWidths =>
    {for (final m in motifLibrary) m.width}.toList()..sort();
