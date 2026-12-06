import 'numbers.dart';

/// The four reuse-rule shapes (spec.md "Rules"). Numbers always come from
/// the user; nothing is preset.
enum RuleShape {
  /// A: +x % per roll after roll n (linear).
  percentPerRoll,

  /// B: +y s per roll after roll n.
  secondsPerRoll,

  /// C: fixed time until capacity.
  fixed,

  /// D: replenish z ml per roll.
  replenish,
}

class ReuseRule {
  const ReuseRule.percent({required int xTenths, required int n})
    : this._(RuleShape.percentPerRoll, xTenths: xTenths, n: n);
  const ReuseRule.seconds({required int y, required int n})
    : this._(RuleShape.secondsPerRoll, y: y, n: n);
  const ReuseRule.fixed() : this._(RuleShape.fixed);
  const ReuseRule.replenish({required int z})
    : this._(RuleShape.replenish, z: z);

  const ReuseRule._(this.shape, {this.xTenths, this.y, this.n, this.z});

  final RuleShape shape;

  /// x in tenths of a percent (2 % → 20).
  final int? xTenths;

  /// y in seconds.
  final int? y;

  /// The roll after which the rule starts.
  final int? n;

  /// z in ml per roll.
  final int? z;

  /// The roll this run starts on: `r = floor(u) + 1`.
  static int rollNumber(int usedCenti) => usedCenti ~/ 100 + 1;

  /// Time for the next run, in seconds, given the base time and the roll
  /// equivalents already through the batch (hundredths).
  int timeFor(int baseSec, int usedCenti) {
    final r = rollNumber(usedCenti);
    switch (shape) {
      case RuleShape.percentPerRoll:
        final extra = r - n! > 0 ? r - n! : 0;
        // base × (1 + x/100 × extra), x in tenths → / 1000.
        return divRound(baseSec * (1000 + xTenths! * extra), 1000);
      case RuleShape.secondsPerRoll:
        final extra = r - n! > 0 ? r - n! : 0;
        return baseSec + y! * extra;
      case RuleShape.fixed:
      case RuleShape.replenish:
        return baseSec;
    }
  }

  /// Replenishment for a run of [runCenti] roll equivalents, in hundredths
  /// of a ml (rule D only, else 0): 10 ml × 3.0 rolls → 3000.
  int replenishCentiMl(int runCenti) =>
      shape == RuleShape.replenish ? z! * runCenti : 0;

  Map<String, Object> toJson() => {
    'shape': shape.name,
    'x': ?xTenths,
    'y': ?y,
    'n': ?n,
    'z': ?z,
  };

  static ReuseRule? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final shape = RuleShape.values
        .where((s) => s.name == json['shape'])
        .firstOrNull;
    int? i(String k) => json[k] is int ? json[k] as int : null;
    switch (shape) {
      case RuleShape.percentPerRoll:
        final x = i('x'), n = i('n');
        return x == null || n == null
            ? null
            : ReuseRule.percent(xTenths: x, n: n);
      case RuleShape.secondsPerRoll:
        final y = i('y'), n = i('n');
        return y == null || n == null ? null : ReuseRule.seconds(y: y, n: n);
      case RuleShape.fixed:
        return const ReuseRule.fixed();
      case RuleShape.replenish:
        final z = i('z');
        return z == null ? null : ReuseRule.replenish(z: z);
      case null:
        return null;
    }
  }
}
