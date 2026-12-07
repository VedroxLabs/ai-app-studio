import 'dart:math' as math;
import 'dart:typed_data';

import 'chase.dart';
import 'rng.dart';
import 'tuning.dart';

/// One gust: a smooth push ([ax], px/s along the street; [ay], px/s, < 0
/// lifts) over [t0, t0 + dur]. Its tell starts [lead] seconds earlier at
/// world x [tellX].
class Gust {
  Gust({
    required this.t0,
    required this.dur,
    required this.ax,
    required this.ay,
    required this.kind,
    required this.lead,
  });

  final double t0;
  final double dur;
  final double ax;
  final double ay;
  final TellKind kind;
  final double lead;

  /// Where the tell prop stands (set once the path is known).
  double tellX = 0;

  double get tellStart => t0 - lead;
  double get end => t0 + dur;

  /// 0..1 envelope (sin^2), 0 outside the gust.
  double envelope(double t) {
    if (t < t0 || t > t0 + dur) return 0;
    final s = math.sin(math.pi * (t - t0) / dur);
    return s * s;
  }
}

/// The seeded wind for one chase: gusts, updrafts, eddies, still air and
/// crosswind. Everything is a function of (x, y, t) and the seed only. It
/// never reads Tove's state: no rubber-banding (spec "Wind field").
class WindPlan {
  WindPlan(this.chase, this.gusts, this.phase);

  factory WindPlan.forChase(Chase chase) {
    final rng = Rng(chase.seed);
    final phase = rng.range(0, math.pi * 2);
    final authored = chase.authoredGusts;
    if (authored != null) {
      return WindPlan(chase, [
        for (final g in authored)
          Gust(
            t0: g.t0,
            dur: g.dur,
            ax: g.ax,
            ay: g.ay,
            kind: g.kind,
            lead: g.lead,
          ),
      ], phase);
    }
    final gusts = <Gust>[];
    double lead() => rng.range(chase.leadMin, chase.leadMax);
    TellKind kind() => chase.tellKinds[rng.nextU32() % chase.tellKinds.length];
    var t = Tuning.introSeconds + chase.leadMax + rng.range(1, 3);
    while (t < Tuning.maxSeconds - 4) {
      final dur = rng.range(chase.durMin, chase.durMax);
      gusts.add(
        Gust(
          t0: t,
          dur: dur,
          ax: rng.range(chase.axMin, chase.axMax),
          ay: -rng.range(chase.ayMin, chase.ayMax),
          kind: kind(),
          lead: lead(),
        ),
      );
      var next = t + dur;
      if (chase.doubleGust > 0 && rng.chance(chase.doubleGust)) {
        // Double gust: a second push right after the first, with its own tell.
        final t2 = next + rng.range(0.6, 1.4);
        final dur2 = rng.range(chase.durMin, chase.durMax) * 0.8;
        gusts.add(
          Gust(
            t0: t2,
            dur: dur2,
            ax: rng.range(chase.axMin, chase.axMax),
            ay: -rng.range(chase.ayMin, chase.ayMax) * 0.8,
            kind: kind(),
            lead: lead(),
          ),
        );
        next = t2 + dur2;
      }
      t = next + rng.range(chase.gapMin, chase.gapMax);
    }
    return WindPlan(chase, gusts, phase);
  }

  final Chase chase;
  final List<Gust> gusts;
  final double phase;

  /// Wind at (x, y, t) along the street (+x = towards the river).
  double windX(double x, double y, double t) {
    final c = chase;
    var w = c.baseWind * (1 + 0.15 * math.sin(t * 0.7 + phase));
    for (var i = 0; i < gusts.length; i++) {
      final g = gusts[i];
      if (t < g.t0) break;
      w += g.ax * g.envelope(t);
    }
    for (var i = 0; i < c.eddies.length; i++) {
      if (c.eddies[i].contains(x)) w *= 0.5;
    }
    if (y > Tuning.laneFeet[Tuning.roof] && c.inGallery(x)) w *= 0.6;
    return w;
  }

  /// Vertical wind at (x, y, t); negative lifts.
  double windY(double x, double y, double t) {
    final c = chase;
    var w = 0.0;
    // The flip out of Tove's hand (intro, not a gust).
    if (t < Tuning.introSeconds) {
      w -= 70 * (1 - t / Tuning.introSeconds);
    }
    for (var i = 0; i < gusts.length; i++) {
      final g = gusts[i];
      if (t < g.t0) break;
      w += g.ay * g.envelope(t);
    }
    final roofY = Tuning.laneFeet[Tuning.roof];
    if (y < roofY + 8) {
      for (var i = 0; i < c.chimneys.length; i++) {
        final d = (x - c.chimneys[i]).abs();
        if (d < Tuning.updraftHalfWidth) {
          w -= Tuning.updraftLift * (1 - d / Tuning.updraftHalfWidth);
        }
      }
    }
    for (var i = 0; i < c.eddies.length; i++) {
      final e = c.eddies[i];
      if (e.contains(x)) w -= 22 * math.sin(t * 2.2 + e.x0 * 0.01);
    }
    if (c.crosswind > 0) {
      w += c.crosswind * math.sin(2 * math.pi * t / 5.0 + phase);
    }
    if (y > roofY && c.inGallery(x)) w *= 0.2;
    final hover = c.hoverAt(t);
    if (hover != null) w += 1.6 * (hover - y) - c.sink;
    return w;
  }

  /// Wind strength, quantised to -2..+2, for Tove's tote and hem row
  /// (relative to her facing, which is always towards the river).
  int windLevel(double x, double y, double t) {
    final w = windX(x, y, t) - chase.baseWind * 0.5;
    final l = (w / 18).round();
    return l < -2 ? -2 : (l > 2 ? 2 : l);
  }

  /// The gust active or telegraphed at [t] (tell window or the gust).
  Gust? tellingAt(double t) {
    for (var i = 0; i < gusts.length; i++) {
      final g = gusts[i];
      if (t >= g.tellStart && t <= g.end) return g;
    }
    return null;
  }
}

/// The ticket's whole flight, integrated once at load at the fixed step.
/// It depends on the seed and time only; Tove's inputs cannot change it.
class TicketPath {
  TicketPath._(this.xs, this.ys, this.count, this.escapeTime);

  factory TicketPath.compute(WindPlan plan) {
    final n = (Tuning.maxSeconds * Tuning.stepsPerSecond).round() + 1;
    final xs = Float32List(n);
    final ys = Float32List(n);
    final c = plan.chase;
    var x = Tuning.startX + 8;
    var y = Tuning.laneFeet[Tuning.street] - 18;
    final flutterPhase = plan.phase * 1.7;
    double? escape;
    var count = n;
    for (var i = 0; i < n; i++) {
      xs[i] = x;
      ys[i] = y;
      final t = i * Tuning.step;
      if (escape == null && x >= c.riverX) {
        escape = t;
      }
      if (escape != null && t > escape + 2) {
        count = i + 1;
        break;
      }
      var vx = plan.windX(x, y, t);
      final vy =
          plan.windY(x, y, t) + c.sink + 6 * math.sin(t * 3.1 + flutterPhase);
      if (y >= Tuning.ticketFloorY - 0.01) vx *= Tuning.floorDrag;
      if (vx < -20) vx = -20;
      x += vx * Tuning.step;
      y += vy * Tuning.step;
      if (y < Tuning.ticketMinY) y = Tuning.ticketMinY;
      if (y > Tuning.ticketFloorY) y = Tuning.ticketFloorY;
    }
    return TicketPath._(xs, ys, count, escape ?? Tuning.maxSeconds);
  }

  final Float32List xs;
  final Float32List ys;
  final int count;

  /// When the ticket crosses the river line (if nobody catches it).
  final double escapeTime;

  double _sample(Float32List a, double t) {
    final f = t * Tuning.stepsPerSecond;
    if (f <= 0) return a[0];
    final i = f.floor();
    if (i >= count - 1) return a[count - 1];
    final r = f - i;
    return a[i] + (a[i + 1] - a[i]) * r;
  }

  double xAt(double t) => _sample(xs, t);
  double yAt(double t) => _sample(ys, t);

  /// Places each gust's tell where the ticket will be when it hits.
  static void placeTells(WindPlan plan, TicketPath path) {
    for (final g in plan.gusts) {
      g.tellX = path.xAt(g.t0) + 20;
    }
  }
}
