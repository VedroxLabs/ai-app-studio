/// Small deterministic PRNG (mulberry32). The same seed gives the same wind
/// on every device, which is what makes chases replayable and testable.
class Rng {
  Rng(int seed) : _s = seed & 0xFFFFFFFF;

  int _s;

  int nextU32() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _s;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & 0xFFFFFFFF;
    return (t ^ (t >>> 14)) & 0xFFFFFFFF;
  }

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;

  /// Uniform in [0, 1).
  double next() => nextU32() / 4294967296.0;

  double range(double lo, double hi) => lo + (hi - lo) * next();

  int intRange(int lo, int hiInclusive) =>
      lo + (nextU32() % (hiInclusive - lo + 1));

  bool chance(double p) => next() < p;
}
