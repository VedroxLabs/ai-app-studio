import 'dart:math' as math;

import 'modes.dart';
import 'tuning.dart';

/// One bay of the bridge: the main cable hangs between two supports.
class Bay {
  const Bay({
    required this.xL,
    required this.xR,
    required this.yL,
    required this.yR,
    required this.sag,
  });

  final double xL;
  final double xR;

  /// Saddle heights at the two supports.
  final double yL;
  final double yR;

  /// Extra dip at mid-bay.
  final double sag;

  /// Main cable height at [x] (a parabola between the saddles).
  double mainY(double x) {
    final u = ((x - xL) / (xR - xL)).clamp(0.0, 1.0);
    return yL + (yR - yL) * u + sag * 4 * u * (1 - u);
  }

  /// The sag part only (0 at the supports, [sag] at mid-bay).
  double sagAt(double x) {
    final u = ((x - xL) / (xR - xL)).clamp(0.0, 1.0);
    return sag * 4 * u * (1 - u);
  }
}

/// A hanger cable: hangs from the main cable at [x], [len] pixels long.
class Cable {
  Cable({
    required this.x,
    required this.len,
    required this.bay,
    required this.top,
    required this.degree,
  });

  final double x;
  final double len;
  final int bay;

  /// Clamp height on the main cable.
  final double top;

  /// Scale degree (0 = lowest). Longer cables are lower notes.
  final int degree;

  double get foot => top + len;
}

class FogBank {
  const FogBank(this.x0, this.x1);
  final double x0;
  final double x1;
  bool covers(double x) => x >= x0 && x <= x1;
}

/// A maintenance cradle sliding to and fro along the main cable.
class Cradle {
  const Cradle({
    required this.x0,
    required this.x1,
    required this.period,
    this.phase = 0,
  });

  final double x0;
  final double x1;
  final double period;
  final double phase;

  double xAt(double t) {
    final a = 2 * math.pi * (t + phase) / period;
    return x0 + (x1 - x0) * (0.5 - 0.5 * math.cos(a));
  }
}

/// Wind gusts. Every [period] s a gust of [force] px/s^2 blows for
/// [duration] s, alternating direction; [Tuning.gustWarn] s before each
/// gust the pennant and fog wisps tell it. [sway] is the hanger sway (px).
class Wind {
  const Wind({
    required this.period,
    required this.duration,
    required this.force,
    this.phase = 0,
    this.sway = 2,
  });

  final double period;
  final double duration;
  final double force;
  final double phase;
  final double sway;

  /// Seconds into the current cycle (gust tell starts at 0).
  double cycle(double t) {
    final c = (t + phase) % period;
    return c < 0 ? c + period : c;
  }

  int gustIndex(double t) => ((t + phase) / period).floor();

  bool warning(double t) => cycle(t) < Tuning.gustWarn;

  bool gusting(double t) {
    final c = cycle(t);
    return c >= Tuning.gustWarn && c < Tuning.gustWarn + duration;
  }

  /// Horizontal push now (0 between gusts).
  double push(double t) {
    if (!gusting(t)) return 0;
    return gustIndex(t).isEven ? force : -force * 0.6;
  }
}

enum SpanEnd { tower, anchorage, none }

/// A span: bays, hangers, fog, cradles, wind. Authored spans load from
/// `assets/levels/span_NN.json`; the Long Span grows from a seed.
class Span {
  Span({
    required this.id,
    required this.mode,
    required this.bays,
    required this.cables,
    this.fog = const [],
    this.cradles = const [],
    this.wind,
    this.reach = Tuning.reach,
    this.fallGrace = 0,
    this.drumsAt = 0,
    this.hint,
    this.end = SpanEnd.tower,
  });

  /// 1..30; 0 for the Long Span.
  final int id;
  final ScaleMode mode;
  final List<Bay> bays;
  final List<Cable> cables;
  final List<FogBank> fog;
  final List<Cradle> cradles;
  final Wind? wind;

  /// Hands-to-cable reach (span 1 is generous).
  final double reach;

  /// Falls before this many seconds do not use up the lanyard (span 1).
  final double fallGrace;

  /// When the bass-and-drum loop starts (span 1 fades it in at 25 s).
  final double drumsAt;

  /// Teaching hint: first, wind, tuck, cradle, fog.
  final String? hint;
  final SpanEnd end;

  bool get isLong => id == 0;

  double get startX => bays.first.xL;

  /// Where the end tower stands (an anchorage end has its block just
  /// beyond, tied to the tower by a backstay).
  double get endX => bays.last.xR;

  /// Reaching this x ends the span.
  double get finishX =>
      end == SpanEnd.none ? double.infinity : endX - Tuning.finishReach;

  /// Halvard's hands on the start tower ladder.
  double get ladderX => startX + Tuning.ladderDx;

  int bayAt(double x) {
    for (var i = 0; i < bays.length; i++) {
      if (x <= bays[i].xR) return i;
    }
    return bays.length - 1;
  }

  double mainY(double x) => bays[bayAt(x)].mainY(x);

  bool inFog(double x) {
    for (final f in fog) {
      if (f.covers(x)) return true;
    }
    return false;
  }

  /// Expected hanger length at [x] on [bay] (spec: short near the towers,
  /// long mid-span).
  static double expectedLen(Bay bay, double x) =>
      Tuning.lenBase + Tuning.lenPerSag * bay.sagAt(x);

  /// Length -> scale degree. Every length maps inside the mode's range, so
  /// every catch is in key.
  static int degreeFor(double len, ScaleMode mode) {
    final t = (Tuning.maxLen - len) / (Tuning.maxLen - Tuning.minLen);
    return (t * (mode.noteCount - 1)).round().clamp(0, mode.noteCount - 1);
  }

  static Cable makeCable(
    List<Bay> bays,
    int bay,
    double x,
    double len,
    ScaleMode mode,
  ) {
    return Cable(
      x: x,
      len: len,
      bay: bay,
      top: bays[bay].mainY(x),
      degree: degreeFor(len, mode),
    );
  }

  /// Parses `span_NN.json`.
  factory Span.fromJson(Map<String, dynamic> j) {
    final mode = ScaleMode.fromCode(j['mode'] as String);
    final towers = [for (final t in j['towers'] as List) (t as num).toDouble()];
    final end = switch (j['end'] as String? ?? 'tower') {
      'anchorage' => SpanEnd.anchorage,
      'none' => SpanEnd.none,
      _ => SpanEnd.tower,
    };
    final sag = (j['sag'] as num).toDouble();
    final bays = <Bay>[
      for (var i = 0; i + 1 < towers.length; i++)
        Bay(
          xL: towers[i],
          xR: towers[i + 1],
          yL: Tuning.saddleY,
          yR: Tuning.saddleY,
          sag: sag,
        ),
    ];
    final cables = <Cable>[];
    for (final c in j['cables'] as List) {
      final x = ((c as List)[0] as num).toDouble();
      final len = (c[1] as num).toDouble();
      var b = 0;
      while (b < bays.length - 1 && x > bays[b].xR) {
        b++;
      }
      cables.add(makeCable(bays, b, x, len, mode));
    }
    final windJ = j['wind'] as Map<String, dynamic>?;
    return Span(
      id: j['id'] as int,
      mode: mode,
      bays: bays,
      cables: cables,
      fog: [
        for (final f in (j['fog'] as List? ?? const []))
          FogBank(((f as List)[0] as num).toDouble(), (f[1] as num).toDouble()),
      ],
      cradles: [
        for (final c in (j['cradles'] as List? ?? const []))
          Cradle(
            x0: ((c as List)[0] as num).toDouble(),
            x1: (c[1] as num).toDouble(),
            period: (c[2] as num).toDouble(),
            phase: c.length > 3 ? (c[3] as num).toDouble() : 0,
          ),
      ],
      wind: windJ == null
          ? null
          : Wind(
              period: (windJ['period'] as num).toDouble(),
              duration: (windJ['duration'] as num).toDouble(),
              force: (windJ['force'] as num).toDouble(),
              phase: (windJ['phase'] as num? ?? 0).toDouble(),
              sway: (windJ['sway'] as num? ?? 2).toDouble(),
            ),
      reach: (j['reach'] as num? ?? Tuning.reach).toDouble(),
      fallGrace: (j['fall_grace'] as num? ?? 0).toDouble(),
      drumsAt: (j['drums_at'] as num? ?? 0).toDouble(),
      hint: j['hint'] as String?,
      end: end,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'mode': mode.code,
    'towers': [for (final b in bays) b.xL, bays.last.xR],
    'end': end.name,
    'sag': bays.first.sag,
    'cables': [
      for (final c in cables) [c.x, c.len],
    ],
    if (fog.isNotEmpty)
      'fog': [
        for (final f in fog) [f.x0, f.x1],
      ],
    if (cradles.isNotEmpty)
      'cradles': [
        for (final c in cradles) [c.x0, c.x1, c.period, c.phase],
      ],
    if (wind != null)
      'wind': {
        'period': wind!.period,
        'duration': wind!.duration,
        'force': wind!.force,
        'phase': wind!.phase,
        'sway': wind!.sway,
      },
    if (reach != Tuning.reach) 'reach': reach,
    if (fallGrace > 0) 'fall_grace': fallGrace,
    if (drumsAt > 0) 'drums_at': drumsAt,
    if (hint != null) 'hint': hint,
  };
}
