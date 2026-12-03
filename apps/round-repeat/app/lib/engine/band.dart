/// One motif band: a width × rows grid of palette indexes. Immutable; every
/// edit returns a new band, so undo is a stack of bands. Pure Dart.
library;

import 'limits.dart';

class Band {
  Band({
    required this.id,
    required this.name,
    required this.width,
    required this.rows,
    required List<int> cells,
    this.filler = false,
  }) : assert(cells.length == width * rows),
       cells = List.unmodifiable(cells);

  /// A band filled with the background colour (index 0).
  factory Band.blank({
    required String id,
    required String name,
    int width = 6,
    int rows = 5,
  }) => Band(
    id: id,
    name: name,
    width: width,
    rows: rows,
    cells: List.filled(width * rows, 0),
  );

  final String id;
  final String name;
  final int width;
  final int rows;

  /// Row-major, row 0 at the top. Values are palette indexes (0 = background).
  final List<int> cells;

  /// Seam filler: keeps its width; C mod width background stitches sit just
  /// before the start of round.
  final bool filler;

  int cell(int x, int y) => cells[y * width + x];

  bool inBounds(int x, int y) => x >= 0 && y >= 0 && x < width && y < rows;

  Band copyWith({
    String? id,
    String? name,
    int? width,
    int? rows,
    List<int>? cells,
    bool? filler,
  }) => Band(
    id: id ?? this.id,
    name: name ?? this.name,
    width: width ?? this.width,
    rows: rows ?? this.rows,
    cells: cells ?? this.cells,
    filler: filler ?? this.filler,
  );

  /// Pencil.
  Band withCell(int x, int y, int colour) {
    if (!inBounds(x, y) || cell(x, y) == colour) return this;
    final next = List<int>.of(cells);
    next[y * width + x] = colour;
    return copyWith(cells: next);
  }

  /// Flood fill (4-neighbour) from (x, y).
  Band filled(int x, int y, int colour) {
    if (!inBounds(x, y)) return this;
    final from = cell(x, y);
    if (from == colour) return this;
    final next = List<int>.of(cells);
    final stack = <int>[y * width + x];
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      if (next[i] != from) continue;
      next[i] = colour;
      final cx = i % width;
      final cy = i ~/ width;
      if (cx > 0) stack.add(i - 1);
      if (cx < width - 1) stack.add(i + 1);
      if (cy > 0) stack.add(i - width);
      if (cy < rows - 1) stack.add(i + width);
    }
    return copyWith(cells: next);
  }

  /// Mirror left ↔ right.
  Band mirrored() => copyWith(
    cells: [
      for (var y = 0; y < rows; y++)
        for (var x = 0; x < width; x++) cell(width - 1 - x, y),
    ],
  );

  /// Flip top ↔ bottom.
  Band flipped() => copyWith(
    cells: [
      for (var y = 0; y < rows; y++)
        for (var x = 0; x < width; x++) cell(x, rows - 1 - y),
    ],
  );

  /// Shift by [dx] columns (positive = right). Wraps around.
  Band shifted(int dx) => copyWith(
    cells: [
      for (var y = 0; y < rows; y++)
        for (var x = 0; x < width; x++) cell((x - dx) % width, y),
    ],
  );

  bool get canAddColumn => width < maxBandWidth;
  bool get canRemoveColumn => width > minBandWidth;
  bool get canAddRow => rows < maxBandRows;
  bool get canRemoveRow => rows > minBandRows;

  /// Adds a background column at the right edge (also the "widen" fix).
  Band withColumnAdded() {
    if (!canAddColumn) return this;
    return copyWith(
      width: width + 1,
      cells: [
        for (var y = 0; y < rows; y++) ...[
          for (var x = 0; x < width; x++) cell(x, y),
          0,
        ],
      ],
    );
  }

  /// Removes the right-most column.
  Band withColumnRemoved() {
    if (!canRemoveColumn) return this;
    return copyWith(
      width: width - 1,
      cells: [
        for (var y = 0; y < rows; y++)
          for (var x = 0; x < width - 1; x++) cell(x, y),
      ],
    );
  }

  /// Adds a background row at the bottom.
  Band withRowAdded() {
    if (!canAddRow) return this;
    return copyWith(
      rows: rows + 1,
      cells: [...cells, ...List.filled(width, 0)],
    );
  }

  /// Removes the bottom row.
  Band withRowRemoved() {
    if (!canRemoveRow) return this;
    return copyWith(
      rows: rows - 1,
      cells: cells.sublist(0, width * (rows - 1)),
    );
  }

  /// Colours ≥ [colours] become [replacement]. Used when the palette shrinks.
  Band clampColours(int colours, {int replacement = 0}) {
    if (cells.every((c) => c < colours)) return this;
    return copyWith(
      cells: [for (final c in cells) c < colours ? c : replacement],
    );
  }

  /// Palette colour [index] removed: its cells become background and higher
  /// indexes move down by one.
  Band withColourRemoved(int index) => copyWith(
    cells: [
      for (final c in cells)
        c == index
            ? 0
            : c > index
            ? c - 1
            : c,
    ],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'width': width,
    'rows': rows,
    'cells': cells,
    'filler': filler,
  };

  /// Null for malformed or out-of-limit data.
  static Band? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final width = json['width'];
    final rows = json['rows'];
    final cells = json['cells'];
    final filler = json['filler'];
    if (id is! String || name is! String || width is! int || rows is! int) {
      return null;
    }
    if (width < minBandWidth || width > maxBandWidth) return null;
    if (rows < minBandRows || rows > maxBandRows) return null;
    if (cells is! List || cells.length != width * rows) return null;
    final parsed = <int>[];
    for (final c in cells) {
      if (c is! int || c < 0 || c >= maxPaletteColours) return null;
      parsed.add(c);
    }
    return Band(
      id: id,
      name: name,
      width: width,
      rows: rows,
      cells: parsed,
      filler: filler == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Band &&
      other.id == id &&
      other.name == name &&
      other.width == width &&
      other.rows == rows &&
      other.filler == filler &&
      _listEquals(other.cells, cells);

  @override
  int get hashCode =>
      Object.hash(id, name, width, rows, filler, Object.hashAll(cells));
}

bool _listEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
