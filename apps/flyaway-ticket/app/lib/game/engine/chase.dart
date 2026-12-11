import 'dart:convert';

import 'tuning.dart';

/// The five fictional districts (spec "Content set" [C6]). [key] matches
/// the tile rows in assets/images/districts.json.
enum District {
  market('market', 'Market Row'),
  tram('tram', 'Tram Depot'),
  arcade('arcade', 'Old Arcade Street'),
  dock('dock', 'Dockside'),
  ferry('ferry', 'Ferry Steps');

  const District(this.key, this.title);
  final String key;
  final String title;

  static District byKey(String k) =>
      values.firstWhere((d) => d.key == k, orElse: () => market);
}

/// Wind tells (spec "Tells"): what signals a gust 1.0-2.0 s ahead.
enum TellKind { laundry, smoke, awning, leaves }

TellKind tellKindByName(String n) =>
    TellKind.values.firstWhere((k) => k.name == n);

/// A [x0, x1) stretch of a lane or a wind zone, in field pixels.
class Span {
  const Span(this.x0, this.x1);
  final double x0;
  final double x1;
  bool contains(double x) => x >= x0 && x < x1;
  double get width => x1 - x0;

  static Span parse(Object? j) {
    final l = j! as List;
    return Span((l[0] as num).toDouble(), (l[1] as num).toDouble());
  }

  List<num> toJson() => [x0, x1];
}

enum VaultKind { bollard, crates }

/// A post-vault point [C2]: a bollard or a crate stack. Lamp posts are
/// never vault points.
class VaultPoint {
  const VaultPoint(this.x, this.kind);
  final double x;
  final VaultKind kind;
}

enum ObstacleType { ped, cart, crate, pigeons, tram }

/// Street-level obstacle. Positions depend on time only.
class Obstacle {
  const Obstacle({
    required this.type,
    required this.x,
    this.v = 0,
    this.range = 0,
    this.t0 = 0,
    this.tone = 0,
  });

  final ObstacleType type;
  final double x;

  /// Walking speed (ped, ping-pong over [range]) or tram speed (leftwards).
  final double v;
  final double range;

  /// Tram: when it starts moving.
  final double t0;

  /// Pedestrian tone pair 0-5.
  final int tone;

  double get width => switch (type) {
    ObstacleType.ped => 8,
    ObstacleType.cart => 24,
    ObstacleType.crate => 8,
    ObstacleType.pigeons => 10,
    ObstacleType.tram => 54,
  };

  /// Centre x at time [t].
  double xAt(double t) {
    switch (type) {
      case ObstacleType.ped:
        if (range <= 0 || v == 0) return x;
        // Ping-pong over [x - range/2, x + range/2].
        final period = 2 * range / v.abs();
        var p = (t % period) / period; // 0..1
        p = p < 0.5 ? p * 2 : 2 - p * 2;
        return x - range / 2 + range * (v > 0 ? p : 1 - p);
      case ObstacleType.tram:
        final dt = t - t0;
        return dt <= 0 ? x : x - v * dt;
      case ObstacleType.cart:
      case ObstacleType.crate:
      case ObstacleType.pigeons:
        return x;
    }
  }
}

/// An authored gust (chase 1 only; every other chase is seeded).
class AuthoredGust {
  const AuthoredGust(this.t0, this.dur, this.ax, this.ay, this.kind, this.lead);
  final double t0;
  final double dur;
  final double ax;
  final double ay;
  final TellKind kind;
  final double lead;
}

/// One hand-authored chase layout (assets/levels/chase_NN.json) plus the
/// parameters its seeded wind is drawn from.
class Chase {
  Chase({
    required this.id,
    required this.district,
    required this.seed,
    required this.riverX,
    required this.baseWind,
    required this.sink,
    required this.leadMin,
    required this.leadMax,
    required this.gapMin,
    required this.gapMax,
    required this.durMin,
    required this.durMax,
    required this.axMin,
    required this.axMax,
    required this.ayMin,
    required this.ayMax,
    required this.doubleGust,
    required this.crosswind,
    required this.tellKinds,
    required this.awnings,
    required this.roofs,
    required this.vaults,
    required this.lamps,
    required this.chimneys,
    required this.eddies,
    required this.galleries,
    required this.obstacles,
    this.authoredGusts,
    this.hover,
    this.tutorial = false,
    this.cruiseY = const [],
    this.hold = 4,
    this.dipFrom = 0,
    this.dipChance = 1,
    this.dipHoldMin = 1,
    this.dipHoldMax = 1,
    this.dipLanes = const [Tuning.street],
  });

  final int id;
  final District district;

  /// The fixed wind seed (also the bot's test seed).
  final int seed;
  final double riverX;
  final double baseWind;
  final double sink;
  final double leadMin;
  final double leadMax;
  final double gapMin;
  final double gapMax;
  final double durMin;
  final double durMax;
  final double axMin;
  final double axMax;
  final double ayMin;
  final double ayMax;

  /// Chance that a gust is followed by a second one (Ferry Steps).
  final double doubleGust;

  /// Vertical crosswind off the water (Dockside, Ferry Steps), px/s.
  final double crosswind;
  final List<TellKind> tellKinds;
  final List<Span> awnings;
  final List<Span> roofs;
  final List<VaultPoint> vaults;

  /// Lamp posts: scenery only, no collision, no interaction [C2].
  final List<double> lamps;
  final List<double> chimneys;
  final List<Span> eddies;

  /// Covered gallery (Old Arcade Street): still air under the glass.
  final List<Span> galleries;
  final List<Obstacle> obstacles;
  final List<AuthoredGust>? authoredGusts;

  /// Chase 1 only: authored height track (t, y) the wind holds the ticket
  /// near, so the first 60 seconds play out as scripted.
  final List<(double, double)>? hover;

  /// Hover target height at [t] (piecewise linear), or null.
  double? hoverAt(double t) {
    final h = hover;
    if (h == null || h.isEmpty) return null;
    if (t <= h.first.$1) return h.first.$2;
    for (var i = 1; i < h.length; i++) {
      if (t <= h[i].$1) {
        final a = h[i - 1];
        final b = h[i];
        return a.$2 + (b.$2 - a.$2) * (t - a.$1) / (b.$1 - a.$1);
      }
    }
    return null;
  }

  /// Chase 1: first-60-seconds hints.
  final bool tutorial;

  /// Seeded chases: heights (field px) the wind holds the ticket at between
  /// dips, all outside every lane's reach. One is drawn per seed. Empty =
  /// free flight (chase 1 uses [hover] instead).
  final List<double> cruiseY;

  /// How firmly the wind holds the ticket on its height track (1/s).
  final double hold;

  /// Share of the uncaught flight time before the first dip: the ticket
  /// rides high over the first stretch of street.
  final double dipFrom;

  /// Chance that a gust after [dipFrom] is followed by a dip into a lane's
  /// reach (the first one always is).
  final double dipChance;

  /// How long the ticket stays down in a dip (s): the catch window.
  final double dipHoldMin;
  final double dipHoldMax;

  /// Lanes a dip may come down to.
  final List<int> dipLanes;

  /// Whether the ticket rides a cruise height with gust-led dips.
  bool get hasDips => cruiseY.isNotEmpty && authoredGusts == null;

  /// Three lane surfaces, always (street, awning, roof).
  static const int laneCount = 3;

  double get worldWidth => riverX + 64;

  bool get hasRoofLane => roofs.isNotEmpty;

  /// Whether [lane] has a walkable surface at [x].
  bool laneAt(int lane, double x) {
    if (x >= riverX) return false;
    switch (lane) {
      case Tuning.street:
        return true;
      case Tuning.awning:
        return _inAny(awnings, x);
      default:
        return _inAny(roofs, x);
    }
  }

  static bool _inAny(List<Span> spans, double x) {
    for (var i = 0; i < spans.length; i++) {
      if (spans[i].contains(x)) return true;
    }
    return false;
  }

  bool inGallery(double x) => _inAny(galleries, x);

  /// The vault point within [Tuning.vaultReach] of [x], or null.
  VaultPoint? vaultNear(double x) {
    for (var i = 0; i < vaults.length; i++) {
      final v = vaults[i];
      if ((v.x - x).abs() <= Tuning.vaultReach) return v;
    }
    return null;
  }

  static Chase parse(String source) =>
      fromJson(jsonDecode(source) as Map<String, dynamic>);

  static Chase fromJson(Map<String, dynamic> j) {
    double d(String k, [double def = 0]) => (j[k] as num?)?.toDouble() ?? def;
    List<double> pair(String k) {
      final l = j[k] as List;
      return [(l[0] as num).toDouble(), (l[1] as num).toDouble()];
    }

    List<Span> spans(String k) => [
      for (final s in (j[k] as List? ?? const [])) Span.parse(s),
    ];
    final lead = pair('tell_lead');
    final gap = pair('gust_gap');
    final dur = pair('gust_dur');
    final ax = pair('gust_ax');
    final ay = pair('gust_ay');
    final gusts = j['gusts'] as List?;
    final hover = j['hover'] as List?;
    final dipHold = (j['dip_hold'] as List?) ?? const [1, 1];
    return Chase(
      id: j['id'] as int,
      district: District.byKey(j['district'] as String),
      seed: j['seed'] as int,
      riverX: d('river_x'),
      baseWind: d('base_wind'),
      sink: d('sink'),
      leadMin: lead[0],
      leadMax: lead[1],
      gapMin: gap[0],
      gapMax: gap[1],
      durMin: dur[0],
      durMax: dur[1],
      axMin: ax[0],
      axMax: ax[1],
      ayMin: ay[0],
      ayMax: ay[1],
      doubleGust: d('double_gust'),
      crosswind: d('crosswind'),
      tellKinds: [
        for (final k in j['tell_kinds'] as List) tellKindByName(k as String),
      ],
      awnings: spans('awnings'),
      roofs: spans('roofs'),
      vaults: [
        for (final v in (j['vaults'] as List? ?? const []))
          VaultPoint(
            ((v as Map)['x'] as num).toDouble(),
            v['kind'] == 'bollard' ? VaultKind.bollard : VaultKind.crates,
          ),
      ],
      lamps: [
        for (final x in (j['lamps'] as List? ?? const []))
          (x as num).toDouble(),
      ],
      chimneys: [
        for (final x in (j['chimneys'] as List? ?? const []))
          (x as num).toDouble(),
      ],
      eddies: spans('eddies'),
      galleries: spans('galleries'),
      obstacles: [
        for (final o in (j['obstacles'] as List? ?? const []))
          Obstacle(
            type: ObstacleType.values.byName((o as Map)['type'] as String),
            x: (o['x'] as num).toDouble(),
            v: (o['v'] as num?)?.toDouble() ?? 0,
            range: (o['range'] as num?)?.toDouble() ?? 0,
            t0: (o['t0'] as num?)?.toDouble() ?? 0,
            tone: (o['tone'] as int?) ?? 0,
          ),
      ],
      authoredGusts: gusts == null
          ? null
          : [
              for (final g in gusts)
                AuthoredGust(
                  ((g as Map)['t0'] as num).toDouble(),
                  (g['dur'] as num).toDouble(),
                  (g['ax'] as num).toDouble(),
                  (g['ay'] as num).toDouble(),
                  tellKindByName(g['kind'] as String),
                  (g['lead'] as num).toDouble(),
                ),
            ],
      hover: hover == null
          ? null
          : [
              for (final p in hover)
                (((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
            ],
      tutorial: j['tutorial'] == true,
      cruiseY: [
        for (final y in (j['cruise_y'] as List? ?? const []))
          (y as num).toDouble(),
      ],
      hold: d('hold', 4),
      dipFrom: d('dip_from'),
      dipChance: d('dip_chance', 1),
      dipHoldMin: (dipHold[0] as num).toDouble(),
      dipHoldMax: (dipHold[1] as num).toDouble(),
      dipLanes: [
        for (final l in (j['dip_lanes'] as List? ?? const ['street']))
          _laneByName(l as String),
      ],
    );
  }

  static int _laneByName(String n) => switch (n) {
    'roof' => Tuning.roof,
    'awning' => Tuning.awning,
    _ => Tuning.street,
  };

  /// A copy with another wind seed (Daily Wind uses today's date).
  Chase withSeed(int newSeed) => Chase(
    id: id,
    district: district,
    seed: newSeed,
    riverX: riverX,
    baseWind: baseWind,
    sink: sink,
    leadMin: leadMin,
    leadMax: leadMax,
    gapMin: gapMin,
    gapMax: gapMax,
    durMin: durMin,
    durMax: durMax,
    axMin: axMin,
    axMax: axMax,
    ayMin: ayMin,
    ayMax: ayMax,
    doubleGust: doubleGust,
    crosswind: crosswind,
    tellKinds: tellKinds,
    awnings: awnings,
    roofs: roofs,
    vaults: vaults,
    lamps: lamps,
    chimneys: chimneys,
    eddies: eddies,
    galleries: galleries,
    obstacles: obstacles,
    cruiseY: cruiseY,
    hold: hold,
    dipFrom: dipFrom,
    dipChance: dipChance,
    dipHoldMin: dipHoldMin,
    dipHoldMax: dipHoldMax,
    dipLanes: dipLanes,
  );
}
