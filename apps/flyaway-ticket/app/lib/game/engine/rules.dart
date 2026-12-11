import 'tuning.dart';

/// Stars for a catch (spec "Reward economy"): ★ any catch, ★★ with at
/// least 40 % of the river distance left, ★★★ with at least 60 % left.
/// An escape earns none.
int starsFor({required bool caught, required double riverLeftFraction}) {
  if (!caught) return 0;
  if (riverLeftFraction >= Tuning.threeStars) return 3;
  if (riverLeftFraction >= Tuning.twoStars) return 2;
  return 1;
}

/// Score = river distance left (m) x 10. Escapes score 0.
int scoreFor({required bool caught, required double riverLeftMetres}) {
  if (!caught) return 0;
  return (riverLeftMetres.clamp(0, double.infinity) * 10).round();
}

/// reach_hand offset (x, y from the feet) at [t] seconds into a lunge, or
/// null outside the 0.35 s active window.
(double, double)? reachOffset(double t) {
  if (t < 0 || t > Tuning.lungeActive) return null;
  if (t < Tuning.lungeFrame1) return (Tuning.reach0X, Tuning.reach0Y);
  if (t < Tuning.lungeFrame2) return (Tuning.reach1X, Tuning.reach1Y);
  return (Tuning.reach2X, Tuning.reach2Y);
}

/// Whether a ticket at (tx, ty) is inside the reach ring centred on
/// (cx, cy).
bool insideRing(double cx, double cy, double tx, double ty) {
  final dx = tx - cx;
  final dy = ty - cy;
  return dx * dx + dy * dy <= Tuning.reachRadius * Tuning.reachRadius;
}
