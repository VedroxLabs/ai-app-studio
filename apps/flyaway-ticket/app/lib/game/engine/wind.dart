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

/// A dip: after a gust, the wind brings the ticket down to a lane's reach
/// height [y] (the catch window), holds it there, then lifts it back to the
/// cruise height. [start] is when the descent begins.
class Dip {
  Dip(this.start, this.holdFrom, this.holdTo, this.end, this.y, this.lane);

  final double start;
  final double holdFrom;
  final double holdTo;
  final double end;
  final double y;
  final int lane;

  /// Descent and climb time.
  static const double ramp = 0.6;
}

/// The seeded wind for one chase: gusts, updrafts, eddies, still air and
/// crosswind. Everything is a function of (x, y, t) and the seed only. It
/// never reads Tove's state: no rubber-banding (spec "Wind field").
class WindPlan {
  WindPlan(this.chase, this.gusts, this.phase, [this.cruise = 0]);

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
    if (!chase.hasDips) return WindPlan(chase, gusts, phase);
    final cruise = chase.cruiseY[rng.nextU32() % chase.cruiseY.length];
    final plan = WindPlan(chase, gusts, phase, cruise);
    plan._placeDips(rng);
    return plan;
  }

  /// Dips follow gusts only, never before [Chase.dipFrom] of the flight:
  /// the first gust after that point always dips, later ones by chance.
  /// The lane is one that has a surface under the ticket at that moment
  /// (from a dip-free flight; dips move the ticket up and down only).
  void _placeDips(Rng rng) {
    final c = chase;
    final free = TicketPath.compute(this);
    final from = c.dipFrom * free.escapeTime;
    var last = -1.0;
    for (final g in gusts) {
      final start = g.end + rng.range(0.2, 0.5);
      final hold = rng.range(c.dipHoldMin, c.dipHoldMax);
      final roll = rng.next();
      final pick = rng.nextU32();
      if (start < from || start < last + 1) continue;
      if (start > free.escapeTime) break;
      if (dips.isNotEmpty && roll >= c.dipChance) continue;
      final holdFrom = start + Dip.ramp;
      final holdTo = holdFrom + hold;
      final tx = free.xAt((holdFrom + holdTo) / 2);
      final lanes = [
        for (final l in c.dipLanes)
          if (l == Tuning.street ||
              (c.laneAt(l, tx - 48) &&
                  c.laneAt(l, tx - Tuning.reach1X) &&
                  c.laneAt(l, tx + 24)))
            l,
      ];
      final lane = lanes[pick % lanes.length];
      final y = Tuning.laneFeet[lane] + Tuning.reach1Y;
      dips.add(Dip(start, holdFrom, holdTo, holdTo + Dip.ramp, y, lane));
      last = holdTo + Dip.ramp;
    }
  }

  final Chase chase;
  final List<Gust> gusts;
  final double phase;

  /// Seeded chases: the height the wind holds the ticket at between dips.
  final double cruise;
  final List<Dip> dips = [];

  /// Height the wind holds the ticket at, at [t] (seeded chases).
  double trackAt(double t) {
    for (var i = 0; i < dips.length; i++) {
      final d = dips[i];
      if (t < d.start) break;
      if (t > d.end) continue;
      if (t < d.holdFrom) {
        return cruise + (d.y - cruise) * _ease((t - d.start) / Dip.ramp);
      }
      if (t <= d.holdTo) return d.y;
      return d.y + (cruise - d.y) * _ease((t - d.holdTo) / Dip.ramp);
    }
    return cruise;
  }

  static double _ease(double p) => p * p * (3 - 2 * p);

  /// The dip that is open (or coming down) at [t], if any.
  Dip? dipAt(double t) {
    for (var i = 0; i < dips.length; i++) {
      final d = dips[i];
      if (t >= d.start && t <= d.end) return d;
    }
    return null;
  }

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
    final held = c.hasDips;
    var w = 0.0;
    // The flip out of Tove's hand (intro, not a gust).
    if (t < Tuning.introSeconds) {
      w -= 70 * (1 - t / Tuning.introSeconds);
    }
    // Seeded chases: the gust's push is along the street; the height comes
    // from the cruise and dip track below.
    for (var i = 0; !held && i < gusts.length; i++) {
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
    if (held) w += c.hold * (trackAt(t) - y) - c.sink;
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
