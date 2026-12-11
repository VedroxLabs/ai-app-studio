import 'dart:math' as math;

import 'span.dart';
import 'tuning.dart';

/// The content rules every span must pass (spec "Span rules [C3]" and
/// AC 3). Used by the content test, the span authoring tool and the Long
/// Span generator.
abstract final class SpanRules {
  /// Spacing between consecutive hangers must vary at least this much.
  static const double minSpacingCv = 0.15;

  /// Two lengths / spacings count as "equal" within this many pixels.
  static const double sameTolerance = 2;

  /// A gap counts as reachable when at least this many release angles
  /// (0.04 rad apart) make it, so no catch needs a pixel-perfect release.
  static const int minReleaseWindow = 3;

  static List<double> spacings(List<Cable> cables, [int from = 0, int? to]) {
    final end = to ?? cables.length;
    return [for (var i = from + 1; i < end; i++) cables[i].x - cables[i - 1].x];
  }

  static double coefficientOfVariation(List<double> xs) {
    if (xs.length < 2) return 0;
    final mean = xs.reduce((a, b) => a + b) / xs.length;
    var v = 0.0;
    for (final x in xs) {
      v += (x - mean) * (x - mean);
    }
    return math.sqrt(v / xs.length) / mean;
  }

  /// Every rule violation in [span] (empty = passes). [upTo] limits the
  /// check to the first cables (Long Span).
  static List<String> violations(Span span, {int? upTo}) {
    final out = <String>[];
    final cables = span.cables;
    final n = math.min(upTo ?? cables.length, cables.length);
    if (n < 2) return ['fewer than 2 cables'];
    for (var i = 1; i < n; i++) {
      if (cables[i].x <= cables[i - 1].x) {
        out.add('cable $i not after ${i - 1}');
      }
    }
    final sp = spacings(cables, 0, n);
    final cv = coefficientOfVariation(sp);
    if (cv < minSpacingCv) {
      out.add('spacing CV ${cv.toStringAsFixed(3)} < $minSpacingCv');
    }
    for (var i = 0; i + 2 < n; i++) {
      final a = cables[i], b = cables[i + 1], c = cables[i + 2];
      final sameLen =
          (a.len - b.len).abs() <= sameTolerance &&
          (b.len - c.len).abs() <= sameTolerance &&
          (a.len - c.len).abs() <= sameTolerance;
      final sameGap = (sp[i] - sp[i + 1]).abs() <= sameTolerance;
      if (sameLen && sameGap) out.add('cables $i..${i + 2} repeat (bar row)');
    }
    for (var i = 0; i < n; i++) {
      final c = cables[i];
      final bay = span.bays[c.bay];
      if (c.len < Tuning.minLen || c.len > Tuning.maxLen) {
        out.add('cable $i length ${c.len} out of range');
      }
      if (c.foot > Tuning.maxFootY) out.add('cable $i foot ${c.foot} too low');
      final exp = Span.expectedLen(bay, c.x);
      if ((c.len - exp).abs() > Tuning.lenSlack + 1e-6) {
        out.add('cable $i length ${c.len} off the main-cable curve ($exp)');
      }
      if (c.x <= bay.xL + 8 || c.x >= bay.xR - 8) {
        out.add('cable $i too close to a support');
      }
    }
    if (!reachableFromLadder(span)) {
      out.add('cable 0 not reachable from ladder');
    }
    for (var i = 0; i + 1 < n; i++) {
      if (!reachable(span, i, i + 1)) out.add('cable ${i + 1} not reachable');
    }
    if (upTo == null && span.end != SpanEnd.none) {
      if (!reachesFinish(span, cables.length - 1)) {
        out.add('end not reachable from the last cable');
      }
    }
    return out;
  }

  // ---------------------------------------------------------- reachability

  /// Launch from the ladder (holding) catches cable 0.
  static bool reachableFromLadder(Span span) {
    return flies(
      span,
      span.ladderX,
      Tuning.ladderY,
      Tuning.launchVx,
      Tuning.launchVy,
      target: 0,
    );
  }

  /// Cable [to] is reachable from a full (pumped) swing on cable [from],
  /// gripped where the gloves settle, by at least [minReleaseWindow]
  /// release angles. Wind and cradles are left out: gusts are telegraphed
  /// and cradles move, so the player can wait.
  static bool reachable(Span span, int from, int to) =>
      releaseWindow(span, from, target: to) >= minReleaseWindow;

  static bool reachesFinish(Span span, int from) =>
      releaseWindow(span, from, target: -2) >= minReleaseWindow;

  /// How many release angles from cable [from] reach [target] (a cable
  /// index, or -2 for the end support).
  static int releaseWindow(Span span, int from, {required int target}) {
    final c = span.cables[from];
    final r = math.max(Tuning.minRadius, c.len * Tuning.slideTo);
    const a = Tuning.pumpAmplitude;
    final g = Tuning.gravity;
    var ok = 0;
    for (var th = -0.3; th < a - 0.02; th += 0.04) {
      final w = math.sqrt(
        math.max(0.0, 2 * g / r * (math.cos(th) - math.cos(a))),
      );
      final x = c.x + r * math.sin(th);
      final y = c.top + r * math.cos(th);
      final vx = r * w * math.cos(th);
      final vy = -r * w * math.sin(th);
      if (flies(span, x, y, vx, vy, target: target, skip: from)) ok++;
    }
    return ok;
  }

  /// Flies from (x, y) with (vx, vy), holding: true if the first cable
  /// caught is [target] or beyond it (-2: the end support is reached)
  /// before the hands drop past the fall line. [push] is a steady wind.
  static bool flies(
    Span span,
    double x,
    double y,
    double vx,
    double vy, {
    required int target,
    int skip = -1,
    double push = 0,
    double? t0,
    double margin = 0,
  }) {
    const dt = 1 / 240;
    final cables = span.cables;
    for (var t = 0.0; t < 3; t += dt) {
      vy += Tuning.gravity * dt;
      vx += push * dt;
      x += vx * dt;
      y += vy * dt;
      if (y < Tuning.hudStaffHeight) {
        y = Tuning.hudStaffHeight;
        if (vy < 0) vy = 0;
      }
      if (y > Tuning.fallLine) return false;
      if (t0 != null) {
        // With a clock, moving cradles count: a knock is a miss.
        for (final c in span.cradles) {
          final cx = c.xAt(t0 + t);
          final top = span.mainY(cx);
          if ((x - cx).abs() <= Tuning.cradleHalfW &&
              y >= top - 4 &&
              y <= top + Tuning.cradleH + 4) {
            return false;
          }
        }
      }
      if (target == -2) {
        if (x >= span.finishX) return true;
        continue;
      }
      // Holding through the flight: the first cable in reach is caught.
      final lo = math.max(0, math.min(skip, target) - 1);
      final hi = math.min(cables.length, target + 4);
      for (var i = lo; i < hi; i++) {
        if (i == skip && t < Tuning.regrabDelay) continue;
        final c = cables[i];
        if ((c.x - x).abs() > span.reach + 1) continue;
        if (_dist(c, x, y) <= span.reach - margin) {
          return i == target || i > target;
        }
      }
    }
    return false;
  }

  static double _dist(Cable c, double x, double y) {
    final dy = c.foot - c.top;
    var u = dy == 0 ? 0.0 : (y - c.top) / dy;
    if (u < 0) u = 0;
    if (u > 1) u = 1;
    final gx = c.x;
    final gy = c.top + u * dy;
    return math.sqrt((x - gx) * (x - gx) + (y - gy) * (y - gy));
  }
}
