/// Small deterministic PRNG (xorshift32 with a seed mix).
///
/// `dart:math` Random does not promise the same sequence across SDK
/// versions, and the daily roll and campaign must stay identical forever,
/// so the generator uses this instead.
class Rng {
  Rng(int seed) : _s = _mix(seed);

  static const int _mask = 0xFFFFFFFF;
  int _s;

  static int _mix(int seed) {
    var x = (seed ^ 0x9E3779B9) & _mask;
    x = ((x ^ (x >> 16)) * 0x45d9f3b) & _mask;
    x = ((x ^ (x >> 16)) * 0x45d9f3b) & _mask;
    x = x ^ (x >> 16);
    return x == 0 ? 0x1234567 : x;
  }

  int nextU32() {
    var x = _s;
    x ^= (x << 13) & _mask;
    x ^= x >> 17;
    x ^= (x << 5) & _mask;
    _s = x & _mask;
    return _s;
  }

  /// 0 <= value < [n].
  int nextInt(int n) => nextU32() % n;

  /// 0 <= value < 1.
  double nextDouble() => nextU32() / 4294967296.0;

  /// [min] <= value < [max].
  double range(double min, double max) => min + (max - min) * nextDouble();
}
