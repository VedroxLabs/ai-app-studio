/// Reciprocity correction. Pure Dart.
library;

import 'dart:math' as math;

const double minPowerExponent = 1.0;
const double maxPowerExponent = 2.0;
const int minTablePoints = 3;
const int maxTablePoints = 5;

enum ReciprocityKind { none, power, table }

/// One datasheet point: metered seconds → corrected seconds.
class TablePoint {
  const TablePoint(this.metered, this.corrected);
  final double metered;
  final double corrected;

  Map<String, dynamic> toJson() => {'m': metered, 'c': corrected};
  static TablePoint fromJson(Map<String, dynamic> j) =>
      TablePoint((j['m'] as num).toDouble(), (j['c'] as num).toDouble());
}

enum TableError { count, notPositive, notRising }

/// Why [points] cannot be saved, or null if they can: 3–5 points, all
/// positive, rising in both columns.
TableError? validateTable(List<TablePoint> points) {
  if (points.length < minTablePoints || points.length > maxTablePoints) {
    return TableError.count;
  }
  for (final p in points) {
    if (!(p.metered > 0) || !(p.corrected > 0)) return TableError.notPositive;
  }
  for (var i = 1; i < points.length; i++) {
    if (points[i].metered <= points[i - 1].metered ||
        points[i].corrected <= points[i - 1].corrected) {
      return TableError.notRising;
    }
  }
  return null;
}

class Corrected {
  const Corrected(this.seconds, {this.extrapolated = false});
  final double seconds;
  final bool extrapolated;
}

/// A film's reciprocity model.
class Reciprocity {
  const Reciprocity.none()
    : kind = ReciprocityKind.none,
      exponent = 1,
      points = const [];
  const Reciprocity.power(this.exponent)
    : kind = ReciprocityKind.power,
      points = const [];
  const Reciprocity.table(this.points)
    : kind = ReciprocityKind.table,
      exponent = 1;

  final ReciprocityKind kind;
  final double exponent;
  final List<TablePoint> points;

  Corrected correct(double t) {
    switch (kind) {
      case ReciprocityKind.none:
        return Corrected(t);
      case ReciprocityKind.power:
        return Corrected(t > 1 ? math.pow(t, exponent).toDouble() : t);
      case ReciprocityKind.table:
        return _table(t);
    }
  }

  Corrected _table(double t) {
    final p = points;
    if (p.length < 2 || t < p.first.metered) return Corrected(t);
    double lg(double v) => math.log(v) / math.ln10;
    double interp(TablePoint a, TablePoint b) {
      final slope =
          (lg(b.corrected) - lg(a.corrected)) / (lg(b.metered) - lg(a.metered));
      final y = lg(a.corrected) + slope * (lg(t) - lg(a.metered));
      return math.pow(10, y).toDouble();
    }

    for (var i = 1; i < p.length; i++) {
      if (t <= p[i].metered) return Corrected(interp(p[i - 1], p[i]));
    }
    return Corrected(
      interp(p[p.length - 2], p[p.length - 1]),
      extrapolated: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    if (kind == ReciprocityKind.power) 'p': exponent,
    if (kind == ReciprocityKind.table)
      'points': [for (final pt in points) pt.toJson()],
  };

  static Reciprocity fromJson(Map<String, dynamic> j) {
    switch (j['kind']) {
      case 'power':
        return Reciprocity.power((j['p'] as num).toDouble());
      case 'table':
        return Reciprocity.table([
          for (final e in j['points'] as List)
            TablePoint.fromJson(e as Map<String, dynamic>),
        ]);
      default:
        return const Reciprocity.none();
    }
  }
}
