import 'dart:math' as math;

import 'modes.dart';
import 'span.dart';
import 'span_rules.dart';
import 'tuning.dart';

/// How one bay is laid out: hanger count, spacing range and sag.
class BayPlan {
  const BayPlan({
    required this.count,
    required this.spaceMin,
    required this.spaceMax,
    required this.sag,
    this.margin = 40,
    this.endGap = 40,
    this.wideGaps = 0,
    this.wideExtra = 0,
  });

  final int count;
  final double spaceMin;
  final double spaceMax;
  final double sag;

  /// Distance from the left support to the first hanger.
  final double margin;

  /// Distance from the last hanger to the right support.
  final double endGap;

  /// Gaps stretched by up to [wideExtra] px (spans 11+: long gaps where a
  /// full swing, ideally a tuck release, is needed).
  final int wideGaps;
  final double wideExtra;
}

/// Lays hangers out along a bay so they follow the main-cable curve (short
/// near the towers, long mid-span), vary in spacing and length, and every
/// gap is reachable. The span authoring tool (`tool/make_spans.dart`) and
/// the Long Span both use it, so both pass the same [SpanRules].
abstract final class BayBuilder {
  /// Appends one bay (and its hangers) to [span]'s growable lists. With
  /// [finish] the gap to the end support is checked too. Returns false if
  /// no layout passed after [attempts] tries (nothing is appended then).
  static bool addBay(
    Span span,
    math.Random rng,
    BayPlan plan, {
    double? startX,
    bool finish = false,
    int attempts = 40,
  }) {
    final xL = span.bays.isEmpty ? startX! : span.bays.last.xR;
    final firstNew = span.cables.length;
    for (var a = 0; a < attempts; a++) {
      final gaps = <double>[
        plan.margin,
        for (var i = 1; i < plan.count; i++)
          plan.spaceMin + rng.nextDouble() * (plan.spaceMax - plan.spaceMin),
        plan.endGap,
      ];
      for (var w = 0; w < plan.wideGaps && plan.count > 2; w++) {
        final i = 1 + rng.nextInt(plan.count - 1);
        gaps[i] = plan.spaceMax + rng.nextDouble() * plan.wideExtra;
      }
      final offsets = [
        for (var i = 0; i < plan.count; i++)
          (rng.nextDouble() * 2 - 1) * Tuning.lenSlack * 0.75,
      ];
      for (var repair = 0; repair < 60; repair++) {
        _place(span, xL, gaps, offsets, plan.sag);
        final bad = _firstBadGap(span, firstNew, finish);
        if (bad == null && _rowsOk(span, math.max(0, firstNew - 2))) {
          return true;
        }
        _remove(span, firstNew);
        if (bad == null) break;
        // Too wide: pull that gap in a little and try again.
        if (gaps[bad] <= plan.spaceMin * 0.55) break;
        gaps[bad] *= 0.92;
      }
    }
    return false;
  }

  static void _place(
    Span span,
    double xL,
    List<double> gaps,
    List<double> offsets,
    double sag,
  ) {
    final xR = (xL + gaps.reduce((a, b) => a + b)).roundToDouble();
    final bay = Bay(
      xL: xL,
      xR: xR,
      yL: Tuning.saddleY,
      yR: Tuning.saddleY,
      sag: sag.roundToDouble(),
    );
    span.bays.add(bay);
    final b = span.bays.length - 1;
    var x = xL;
    for (var i = 0; i < offsets.length; i++) {
      x += gaps[i];
      final cx = x.roundToDouble();
      final top = bay.mainY(cx);
      var len = Span.expectedLen(bay, cx) + offsets[i];
      len = len.clamp(Tuning.minLen, Tuning.maxLen);
      len = math.min(len, Tuning.maxFootY - top).floorToDouble();
      span.cables.add(Span.makeCable(span.bays, b, cx, len, span.mode));
    }
  }

  static void _remove(Span span, int firstNew) {
    span.cables.removeRange(firstNew, span.cables.length);
    span.bays.removeLast();
  }

  /// Index into the bay's gap list of the first unreachable gap, or null.
  static int? _firstBadGap(Span span, int firstNew, bool finish) {
    for (var i = firstNew; i < span.cables.length; i++) {
      final ok = i == 0
          ? SpanRules.reachableFromLadder(span)
          : SpanRules.reachable(span, i - 1, i);
      if (!ok) return i - firstNew;
    }
    if (finish && !SpanRules.reachesFinish(span, span.cables.length - 1)) {
      return span.cables.length - firstNew;
    }
    return null;
  }

  static bool _rowsOk(Span span, int from) {
    final c = span.cables;
    for (var i = from; i + 2 < c.length; i++) {
      final sameLen =
          (c[i].len - c[i + 1].len).abs() <= SpanRules.sameTolerance &&
          (c[i + 1].len - c[i + 2].len).abs() <= SpanRules.sameTolerance &&
          (c[i].len - c[i + 2].len).abs() <= SpanRules.sameTolerance;
      final g1 = c[i + 1].x - c[i].x;
      final g2 = c[i + 2].x - c[i + 1].x;
      if (sameLen && (g1 - g2).abs() <= SpanRules.sameTolerance) return false;
    }
    return true;
  }
}

/// Generator rules for the seeded endless Long Span
/// (`assets/levels/long_span.json`).
class LongSpanRules {
  const LongSpanRules({
    required this.mode,
    required this.bayCablesMin,
    required this.bayCablesMax,
    required this.spaceMin,
    required this.spaceMax,
    required this.sagMin,
    required this.sagMax,
    required this.fogEvery,
    required this.cradleEvery,
    required this.wind,
  });

  final ScaleMode mode;
  final int bayCablesMin;
  final int bayCablesMax;
  final double spaceMin;
  final double spaceMax;
  final double sagMin;
  final double sagMax;

  /// Every n-th bay gets a fog bank / a cradle.
  final int fogEvery;
  final int cradleEvery;

  /// A gust every 30 s (spec).
  final Wind wind;

  factory LongSpanRules.fromJson(Map<String, dynamic> j) {
    List<num> pair(String k) => (j[k] as List).cast<num>();
    final w = j['wind'] as Map<String, dynamic>;
    return LongSpanRules(
      mode: ScaleMode.fromCode(j['mode'] as String),
      bayCablesMin: pair('bay_cables')[0].toInt(),
      bayCablesMax: pair('bay_cables')[1].toInt(),
      spaceMin: pair('spacing')[0].toDouble(),
      spaceMax: pair('spacing')[1].toDouble(),
      sagMin: pair('sag')[0].toDouble(),
      sagMax: pair('sag')[1].toDouble(),
      fogEvery: j['fog_every'] as int,
      cradleEvery: j['cradle_every'] as int,
      wind: Wind(
        period: (w['period'] as num).toDouble(),
        duration: (w['duration'] as num).toDouble(),
        force: (w['force'] as num).toDouble(),
        phase: (w['phase'] as num? ?? 0).toDouble(),
        sway: (w['sway'] as num? ?? 2).toDouble(),
      ),
    );
  }

  /// A fresh endless span for [seed], with its first bays laid out.
  (Span, LongSpanGrower) create(int seed) {
    final grower = LongSpanGrower(this, seed);
    final span = Span(
      id: 0,
      mode: mode,
      bays: [],
      cables: [],
      fog: [],
      cradles: [],
      wind: wind,
      hint: 'long',
      end: SpanEnd.none,
    );
    grower.extendTo(span, 2 * Tuning.fieldWidth);
    return (span, grower);
  }
}

/// Adds bays ahead of Halvard as he swings (only when a new bay is
/// needed, so ordinary frames do not allocate).
class LongSpanGrower {
  LongSpanGrower(this.rules, this.seed) : _rng = math.Random(seed);

  final LongSpanRules rules;
  final int seed;
  final math.Random _rng;
  int _bay = 0;

  static const double startTowerX = 24;

  void extendTo(Span span, double x) {
    while ((span.bays.isEmpty ? startTowerX : span.endX) < x) {
      _addBay(span);
    }
  }

  void _addBay(Span span) {
    final r = rules;
    final plan = BayPlan(
      count: r.bayCablesMin + _rng.nextInt(r.bayCablesMax - r.bayCablesMin + 1),
      spaceMin: r.spaceMin,
      spaceMax: r.spaceMax,
      sag: r.sagMin + _rng.nextDouble() * (r.sagMax - r.sagMin),
      margin: 18 + _rng.nextDouble() * 8,
      endGap: 18 + _rng.nextDouble() * 8,
    );
    final ok =
        BayBuilder.addBay(span, _rng, plan, startX: startTowerX) ||
        // Fall back to a tighter bay.
        BayBuilder.addBay(
          span,
          _rng,
          BayPlan(
            count: plan.count,
            spaceMin: 30,
            spaceMax: 44,
            sag: 30,
            margin: 16,
            endGap: 16,
          ),
          startX: startTowerX,
          attempts: 400,
        );
    if (!ok) throw StateError('Long Span: no bay fits after ${span.endX}');
    final bay = span.bays.last;
    _bay++;
    if (_bay > 1 && _bay % r.fogEvery == 0) {
      final w = bay.xR - bay.xL;
      final x0 = bay.xL + w * (0.3 + _rng.nextDouble() * 0.2);
      span.fog.add(FogBank(x0, x0 + 70 + _rng.nextDouble() * 40));
    }
    if (_bay > 1 && _bay % r.cradleEvery == 0) {
      final w = bay.xR - bay.xL;
      span.cradles.add(
        Cradle(
          x0: bay.xL + w * 0.2,
          x1: bay.xL + w * 0.8,
          period: 9 + _rng.nextDouble() * 5,
          phase: _rng.nextDouble() * 6,
        ),
      );
    }
  }
}
