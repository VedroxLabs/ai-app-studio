import 'numbers.dart';

/// Fixer clip tests (spec.md "Rules" → Clip test). Clearing times are in
/// tenths of a second, multipliers in tenths (2× → 20).
class ClipRule {
  /// Multipliers offered on the Clip test screen (2×–3×).
  static const List<int> multipliers = [20, 25, 30];
  static const int defaultMultiplier = 20;

  /// Fixing time in whole seconds: multiplier × clearing time.
  static int fixSeconds(int clearTenths, int multiplierTenths) =>
      divRound(clearTenths * multiplierTenths, 100);

  /// `clear / fresh` to one decimal, e.g. 55 s vs 30 s → `1.8`.
  static String ratio(int clearTenths, int freshTenths) {
    final tenths = divRound(clearTenths * 10, freshTenths);
    return '${tenths ~/ 10}.${tenths % 10}';
  }

  /// Exhausted when a clearing time is at least twice the fresh one.
  static bool exhausted(int clearTenths, int freshTenths) =>
      clearTenths >= 2 * freshTenths;
}
