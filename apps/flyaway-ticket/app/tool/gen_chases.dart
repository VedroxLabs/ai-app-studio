// Writes assets/levels/chase_01.json ... chase_30.json.
//
//   dart run tool/gen_chases.dart          (write files)
//   dart run tool/gen_chases.dart --check  (print stats only)
//
// Studio-authored content tool (game-builder). Each chase's district rules,
// target length and difficulty step are set in the tables below; layout
// details come from a per-chase layout seed. The river line is placed where
// the uncaught ticket is at the target length, and a layout is only kept
// when the scripted bot can catch the ticket on the chase's fixed seed.
// The files are checked in; the app never runs this tool.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/rng.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

class DistrictRules {
  const DistrictRules({
    required this.key,
    required this.baseWind,
    required this.lead,
    required this.gap,
    required this.dur,
    required this.ax,
    required this.ay,
    required this.kinds,
    required this.targets,
    this.roofs = true,
    this.doubleGust = 0,
    this.crosswind = 0,
    this.eddies = false,
    this.galleries = false,
    this.trams = false,
    this.carts = false,
    required this.cruise,
    required this.dipFrom,
    required this.dipChance,
    required this.dipHold,
    required this.dipLanes,
  });

  final String key;
  final double baseWind;
  final List<double> lead;
  final List<double> gap;
  final List<double> dur;
  final List<double> ax;
  final List<double> ay;
  final List<String> kinds;

  /// Target chase length (s) for its six chases.
  final List<double> targets;
  final bool roofs;
  final double doubleGust;
  final double crosswind;
  final bool eddies;
  final bool galleries;
  final bool trams;
  final bool carts;

  /// Cruise heights (outside every lane's reach) and the dips that open the
  /// catch windows: fewer, shorter and later by district.
  final List<double> cruise;
  final double dipFrom;
  final double dipChance;
  final List<double> dipHold;
  final List<String> dipLanes;
}

const rules = [
  DistrictRules(
    key: 'market',
    cruise: [78, 124],
    dipFrom: 0.16,
    dipChance: 0.8,
    dipHold: [2.4, 3.2],
    dipLanes: ['street', 'awning'],
    baseWind: 46,
    lead: [2.0, 2.0],
    gap: [6, 9],
    dur: [1.6, 2.4],
    ax: [16, 30],
    ay: [70, 110],
    kinds: ['laundry'],
    targets: [72, 52, 54, 56, 58, 60],
    roofs: false,
    carts: true,
  ),
  DistrictRules(
    key: 'tram',
    cruise: [30, 78, 124],
    dipFrom: 0.36,
    dipChance: 0.6,
    dipHold: [1.6, 2.2],
    dipLanes: ['street', 'awning', 'roof'],
    baseWind: 50,
    lead: [1.8, 1.8],
    gap: [5.5, 8.5],
    dur: [1.5, 2.4],
    ax: [18, 34],
    ay: [70, 115],
    kinds: ['laundry', 'smoke'],
    targets: [56, 58, 60, 62, 64, 66],
    trams: true,
  ),
  DistrictRules(
    key: 'arcade',
    cruise: [30, 78, 124],
    dipFrom: 0.38,
    dipChance: 0.5,
    dipHold: [1.3, 1.8],
    dipLanes: ['street', 'awning', 'roof'],
    baseWind: 52,
    lead: [1.6, 1.6],
    gap: [5, 8],
    dur: [1.5, 2.4],
    ax: [18, 36],
    ay: [70, 115],
    kinds: ['laundry', 'smoke', 'awning'],
    targets: [60, 62, 64, 66, 68, 70],
    eddies: true,
    galleries: true,
    carts: true,
  ),
  DistrictRules(
    key: 'dock',
    cruise: [30, 78, 124],
    dipFrom: 0.41,
    dipChance: 0.45,
    dipHold: [1.1, 1.5],
    dipLanes: ['street', 'awning', 'roof'],
    baseWind: 42,
    lead: [1.4, 1.4],
    gap: [4.5, 7.5],
    dur: [1.4, 2.2],
    ax: [18, 36],
    ay: [70, 120],
    kinds: ['laundry', 'smoke', 'awning', 'leaves'],
    targets: [56, 58, 60, 62, 64, 66],
    crosswind: 18,
    eddies: true,
  ),
  DistrictRules(
    key: 'ferry',
    cruise: [30, 78, 124],
    dipFrom: 0.44,
    dipChance: 0.4,
    dipHold: [0.8, 1.1],
    dipLanes: ['street', 'awning', 'roof'],
    baseWind: 50,
    lead: [1.0, 1.4],
    gap: [4, 7],
    dur: [1.4, 2.2],
    ax: [20, 38],
    ay: [70, 120],
    kinds: ['laundry', 'smoke', 'awning', 'leaves'],
    targets: [72, 75, 78, 81, 84, 86],
    doubleGust: 0.4,
    crosswind: 14,
    eddies: true,
    carts: true,
  ),
];

/// Oracle-bot catch time as a share of the escape time, per district.
const catchBands = [
  [0.12, 0.34],
  [0.37, 0.46],
  [0.41, 0.50],
  [0.45, 0.54],
  [0.48, 0.58],
];

/// Chase 1 (first 60 seconds): authored gusts. One laundry gust at 18 s
/// lifts the ticket to the awning lane, it dips from about 30 s, and a
/// back-draft at 48 s (leaves) brings it back once if missed.
const chaseOneGusts = [
  {'t0': 18.0, 'dur': 2.4, 'ax': 12, 'ay': -40, 'kind': 'laundry', 'lead': 2.0},
  {
    't0': 48.0,
    'dur': 3.0,
    'ax': -70,
    'ay': -10,
    'kind': 'laundry',
    'lead': 2.0,
  },
  {'t0': 62.0, 'dur': 2.2, 'ax': 24, 'ay': -60, 'kind': 'laundry', 'lead': 2.0},
  {'t0': 70.0, 'dur': 2.2, 'ax': 24, 'ay': -60, 'kind': 'laundry', 'lead': 2.0},
  {'t0': 78.0, 'dur': 2.2, 'ax': 24, 'ay': -60, 'kind': 'laundry', 'lead': 2.0},
];

/// Chase 1 height track (t, y): low over the street until the laundry
/// gust, above the awning until 30 s, then dipping into the awning lane's
/// reach (ring centre y 100) until 60 s; free flight after that.
const chaseOneHover = [
  [3.0, 124.0],
  [17.0, 124.0],
  [20.0, 72.0],
  [29.0, 72.0],
  [33.0, 100.0],
  [60.0, 100.0],
];

Map<String, dynamic> layout(int id, DistrictRules r, int layoutSeed) {
  final rng = Rng(layoutSeed);
  const length = 7000.0;
  final awnings = <List<double>>[];
  final roofs = <List<double>>[];
  final vaults = <Map<String, Object>>[];
  final lamps = <double>[];
  final chimneys = <double>[];
  final eddies = <List<double>>[];
  final galleries = <List<double>>[];
  final obstacles = <Map<String, Object>>[];

  double snap(double v) => (v / 8).round() * 8.0;

  // Blocks along the street: shopfronts (awning), tall houses (roof),
  // both, alleys.
  var x = 112.0;
  while (x < length) {
    final w = snap(rng.range(112, 288));
    final roll = rng.next();
    final hasAwning = id == 1 || roll < 0.8;
    final hasRoof = r.roofs && (roll > 0.45);
    if (hasAwning) {
      awnings.add([x, x + w]);
      final kind = rng.chance(0.5) ? 'crates' : 'bollard';
      vaults.add({'x': snap(x + rng.range(8, 24)) + 4, 'kind': kind});
    }
    if (hasRoof) {
      final r0 = hasAwning ? x + 16 : x;
      roofs.add([r0, x + w]);
      if (!hasAwning) vaults.add({'x': r0 + 12, 'kind': 'bollard'});
      chimneys.add(
        snap(r0 + rng.range(16, (x + w - r0 - 8).clamp(17, 200))) + 4,
      );
    }
    if (r.eddies && hasRoof && rng.chance(0.5)) {
      eddies.add([x + w, x + w + 40]);
    }
    if (r.galleries && !hasRoof && rng.chance(0.6)) {
      galleries.add([x, x + w]);
    }
    final alley = snap(rng.range(16, 48));
    // Lamp posts stand in alleys, clear of any vault point.
    if (rng.chance(0.6)) lamps.add(x + w + alley / 2);
    x += w + alley;
  }
  // Street obstacles.
  var ox = 220.0;
  var tone = 0;
  while (ox < length) {
    final roll = rng.next();
    double clearOfVaults(double v) {
      for (final p in vaults) {
        if (((p['x'] as num) - v).abs() < 20) return clearOfVaults(v + 28);
      }
      for (final l in lamps) {
        if ((l - v).abs() < 16) return clearOfVaults(v + 24);
      }
      return v;
    }

    final at = clearOfVaults(snap(ox));
    if (roll < 0.5) {
      obstacles.add({
        'type': 'ped',
        'x': at,
        'v': rng.chance(0.5) ? 10 : -10,
        'range': 32,
        'tone': tone++ % 6,
      });
    } else if (roll < 0.65 && r.carts) {
      obstacles.add({'type': 'cart', 'x': at});
    } else if (roll < 0.8) {
      obstacles.add({'type': 'crate', 'x': at});
    } else {
      obstacles.add({'type': 'pigeons', 'x': at});
    }
    ox += rng.range(140, 240);
  }
  if (r.trams) {
    for (var k = 0; k < 6; k++) {
      obstacles.add({
        'type': 'tram',
        'x': 600.0 + k * 700,
        't0': 4.0 + k * 9,
        'v': 40,
      });
    }
  }
  final d = rules.indexOf(r);
  return {
    'id': id,
    'district': r.key,
    'seed': 0,
    'river_x': 0,
    'base_wind': r.baseWind,
    'sink': 14,
    'tell_lead': r.lead,
    'gust_gap': r.gap,
    'gust_dur': r.dur,
    'gust_ax': r.ax,
    'gust_ay': r.ay,
    'double_gust': r.doubleGust,
    'crosswind': r.crosswind,
    'tell_kinds': r.kinds,
    'awnings': awnings,
    'roofs': roofs,
    'vaults': vaults,
    'lamps': lamps,
    'chimneys': chimneys,
    'eddies': eddies,
    'galleries': galleries,
    'obstacles': obstacles,
    'cruise_y': r.cruise,
    'hold': 6,
    'dip_from': r.dipFrom,
    'dip_chance': r.dipChance,
    'dip_hold': r.dipHold,
    'dip_lanes': r.dipLanes,
    'difficulty': d + 1,
  };
}

/// Drops everything at or beyond the river line.
void trim(Map<String, dynamic> j, double river) {
  List<List<double>> spans(String k) => [
    for (final s in (j[k] as List).cast<List<double>>())
      if (s[0] < river - 64) [s[0], s[1] > river - 16 ? river - 16 : s[1]],
  ];
  for (final k in ['awnings', 'roofs', 'eddies', 'galleries']) {
    j[k] = spans(k);
  }
  j['vaults'] = [
    for (final v in j['vaults'] as List)
      if (((v as Map)['x'] as num) < river - 24) v,
  ];
  j['lamps'] = [
    for (final l in j['lamps'] as List)
      if ((l as num) < river - 16) l,
  ];
  j['chimneys'] = [
    for (final c in j['chimneys'] as List)
      if ((c as num) < river - 16) c,
  ];
  j['obstacles'] = [
    for (final o in j['obstacles'] as List)
      if (((o as Map)['x'] as num) < river - 24 || o['type'] == 'tram') o,
  ];
}

void main(List<String> args) {
  final check = args.contains('--check');
  final out = Directory('assets/levels');
  for (var id = 1; id <= 30; id++) {
    final r = rules[(id - 1) ~/ 6];
    final target = r.targets[(id - 1) % 6];
    Map<String, dynamic>? chosen;
    String stats = '';
    for (var attempt = 0; attempt < 40; attempt++) {
      final layoutSeed = id * 1000 + attempt;
      final j = layout(id, r, layoutSeed);
      j['seed'] = id * 7919 + attempt * 13;
      j['layout_seed'] = layoutSeed;
      if (id == 1) {
        j['gusts'] = chaseOneGusts;
        j['tutorial'] = true;
        j['hover'] = chaseOneHover;
        j['sink'] = 10;
        for (final k in [
          'cruise_y',
          'hold',
          'dip_from',
          'dip_chance',
          'dip_hold',
          'dip_lanes',
        ]) {
          j.remove(k);
        }
      }
      // Path without a river, to find where the ticket is at the target.
      j['river_x'] = 1e9;
      final probe = ChaseSim(Chase.fromJson(j));
      final river = (probe.path.xAt(target) / 8).round() * 8.0;
      j['river_x'] = river;
      trim(j, river);
      // Round-trip through JSON so the check uses exactly the file.
      final text = const JsonEncoder.withIndent(' ').convert(j);
      final chase = Chase.parse(text);
      final sim = ChaseSim(chase);
      if (r.galleries && chase.galleries.isEmpty) continue;
      if (r.eddies && chase.eddies.isEmpty) continue;
      final esc = sim.path.escapeTime;
      if (esc < 45 || esc > 90) continue;
      final bot = runBot(ChaseSim(chase));
      if (!bot.caught) continue;
      // Difficulty bands (QA D1): from Tram Depot on, the oracle bot catches
      // at >= 35 % of the escape time (kept with a margin here).
      // The band rises by district so the catch comes later on average.
      final frac = bot.endTime / esc;
      final band = catchBands[rules.indexOf(r)];
      if (id > 1 && (frac < band[0] || frac > band[1])) continue;
      final late = runBotDelayed(ChaseSim(chase), 15);
      // Ticket height spread (share of time near each lane's reach).
      final near = [0, 0, 0];
      for (var t = 3.0; t < esc; t += 0.1) {
        final y = sim.path.yAt(t);
        for (var l = 0; l < 3; l++) {
          if ((Tuning.laneFeet[l] + Tuning.reach1Y - y).abs() <= 12) near[l]++;
        }
      }
      chosen = j;
      stats =
          'chase $id ${r.key} river ${river.round()} esc ${esc.toStringAsFixed(1)} '
          'bot ${bot.endTime.toStringAsFixed(1)}s '
          '(${(frac * 100).round()}%) ★${bot.stars} '
          'late ${late.caught ? late.endTime.toStringAsFixed(1) : 'MISS'} '
          '★${late.stars} '
          'gusts ${sim.plan.gusts.where((g) => g.t0 < esc).length} '
          'near $near attempt $attempt';
      break;
    }
    if (chosen == null) {
      print('chase $id: no layout passed');
      exitCode = 1;
      continue;
    }
    print(stats);
    if (!check) {
      final name = 'chase_${id.toString().padLeft(2, '0')}.json';
      File('${out.path}/$name').writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert(chosen)}\n',
      );
    }
  }
}
