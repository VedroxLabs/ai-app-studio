/// Integer helpers for the repeat solver. Pure Dart.
library;

/// Greatest common divisor of [a] and [b] (non-negative).
int gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}

/// Least common multiple of two positive integers.
int lcm(int a, int b) => a ~/ gcd(a, b) * b;

/// Least common multiple of [values]. 1 for an empty list.
int lcmAll(Iterable<int> values) => values.fold(1, lcm);
