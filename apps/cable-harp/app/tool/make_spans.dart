// Span authoring tool (game-builder). Writes assets/levels/span_01.json ..
// span_30.json from the per-span plans below, which follow the spec's
// difficulty curve. Each span is laid out by BayBuilder and must pass
// SpanRules (varied spacing, no repeated rows, lengths on the main-cable
// curve, every gap reachable); seeds are fixed, so the output is stable.
//
//   dart run tool/make_spans.dart
//
// Not bundled in the app. The checked-in JSON files are the content.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cable_harp/game/engine/long_span.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:cable_harp/game/engine/span.dart';
import 'package:cable_harp/game/engine/span_rules.dart';

const double startTower = 24;

int cablesFor(int id) {
  if (id <= 3) return const [8, 10, 12][id - 1];
  if (id <= 10) return 12 + ((id - 4) * 6 / 6).round(); // 12..18
  if (id <= 20) return 16 + ((id - 11) * 6 / 9).round(); // 16..22
  return 18 + ((id - 21) * 8 / 9).round(); // 18..26
}

ScaleMode modeFor(int id) => id <= 10
    ? ScaleMode.pentatonic
    : id <= 20
    ? ScaleMode.dorian
    : ScaleMode.mixolydian;

BayPlan planFor(int id) {
  final sag = 30.0 + (id % 5) * 3;
  if (id <= 3) {
    return BayPlan(count: cablesFor(id), spaceMin: 32, spaceMax: 50, sag: sag);
  }
  if (id <= 10) {
    return BayPlan(count: cablesFor(id), spaceMin: 34, spaceMax: 60, sag: sag);
  }
  return BayPlan(
    count: cablesFor(id),
    spaceMin: 36,
    spaceMax: id <= 20 ? 66 : 70,
    sag: sag,
    wideGaps: id <= 20 ? 2 : 3,
    wideExtra: 24,
  );
}

Wind? windFor(int id, math.Random r) {
  if (id < 4) return null;
  final phase = (r.nextDouble() * 4).roundToDouble();
  if (id <= 10) {
    return Wind(period: 11, duration: 1.4, force: 60, phase: phase, sway: 2);
  }
  if (id <= 20) {
    return Wind(period: 10, duration: 1.5, force: 70, phase: phase, sway: 2);
  }
  return Wind(period: 8, duration: 1.6, force: 80, phase: phase, sway: 3);
}

String? hintFor(int id) => switch (id) {
  1 => 'first',
  4 => 'wind',
  5 => 'tuck',
  7 => 'cradle',
  11 => 'fog',
  _ => null,
};

Span? build(int id, int seed) {
  final r = math.Random(seed);
  final mode = modeFor(id);
  final span = Span(
    id: id,
    mode: mode,
    bays: [],
    cables: [],
    reach: id == 1 ? 20 : 12,
    fallGrace: id == 1 ? 60 : 0,
    drumsAt: id == 1 ? 25 : 0,
    hint: hintFor(id),
    end: id % 10 == 0 ? SpanEnd.anchorage : SpanEnd.tower,
  );
  if (!BayBuilder.addBay(
    span,
    r,
    planFor(id),
    startX: startTower,
    finish: true,
  )) {
    return null;
  }
  final bay = span.bays.single;
  final w = bay.xR - bay.xL;
  final fog = <FogBank>[];
  if (id >= 11) {
    final banks = id <= 20 ? 1 + id % 2 : 2;
    for (var b = 0; b < banks; b++) {
      final x0 = (bay.xL + w * (0.25 + 0.4 * b) + r.nextDouble() * 30)
          .roundToDouble();
      fog.add(FogBank(x0, x0 + 60 + (r.nextDouble() * 40).roundToDouble()));
    }
  }
  final cradles = <Cradle>[];
  final nCradles = id < 7 ? 0 : (id <= 10 ? 1 : 2);
  for (var c = 0; c < nCradles; c++) {
    final a = nCradles == 1 ? 0.3 : 0.12 + 0.46 * c;
    cradles.add(
      Cradle(
        x0: (bay.xL + w * a).roundToDouble(),
        x1: (bay.xL + w * (a + 0.36)).roundToDouble(),
        period: (9 + r.nextDouble() * 5).roundToDouble(),
        phase: (r.nextDouble() * 6).roundToDouble(),
      ),
    );
  }
  final out = Span(
    id: id,
    mode: mode,
    bays: span.bays,
    cables: span.cables,
    fog: fog,
    cradles: cradles,
    wind: windFor(id, r),
    reach: span.reach,
    fallGrace: span.fallGrace,
    drumsAt: span.drumsAt,
    hint: span.hint,
    end: span.end,
  );
  // Round-trip through JSON so the checked file is what the game loads.
  final back = Span.fromJson(out.toJson());
  if (SpanRules.violations(back).isNotEmpty) return null;
  return back;
}

String encode(Span s) {
  var out = const JsonEncoder.withIndent('  ').convert(s.toJson());
  // One line per number list, whole numbers without ".0".
  out = out.replaceAllMapped(
    RegExp(r'\[\s*(-?[\d.]+(?:,\s*-?[\d.]+)*)\s*\]'),
    (m) => '[${m[1]!.split(RegExp(r',\s*')).join(', ')}]',
  );
  out = out.replaceAllMapped(RegExp(r'(\d)\.0\b'), (m) => m[1]!);
  return '$out\n';
}

void main() {
  for (var id = 1; id <= 30; id++) {
    Span? s;
    var seed = id * 1009;
    while ((s = build(id, seed)) == null) {
      seed++;
    }
    final f = File('assets/levels/span_${id.toString().padLeft(2, '0')}.json');
    f.writeAsStringSync(encode(s!));
    final sp = SpanRules.spacings(s.cables);
    stdout.writeln(
      'span $id seed $seed: ${s.cables.length} cables, '
      'width ${s.endX - s.startX}, cv '
      '${SpanRules.coefficientOfVariation(sp).toStringAsFixed(2)}',
    );
  }
}
