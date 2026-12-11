// Difficulty bands (QA attempt 1, D1): the ticket rides out of reach until
// a gust-led dip opens a catch window, the first window comes late enough
// that the chase is a chase, and late presses cost stars in Ferry Steps.
// Applied to the 30 shipped chases and to Daily Wind seeds.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/daily.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

/// 0.25 s of input delay at the 60 Hz step.
const int lateSteps = 15;

/// Whether a ticket at height [y] is inside some lane's lunge reach.
bool inReach(double y) => Tuning.laneFeet.any(
  (f) =>
      (f + Tuning.reach1Y - y).abs() <= Tuning.reachRadius ||
      (f + Tuning.reach2Y - y).abs() <= Tuning.reachRadius,
);

class Probe {
  Probe(Chase c) {
    final sim = ChaseSim(c);
    escape = sim.path.escapeTime;
    oracle = runBot(ChaseSim(c));
    late = runBotDelayed(ChaseSim(c), lateSteps);
    // Before the first dip the ticket is out of reach.
    final plan = sim.plan;
    firstDip = plan.dips.isEmpty ? escape : plan.dips.first.start;
    firstTell = plan.gusts.first.tellStart;
    for (var t = Tuning.introSeconds; t < firstDip; t += Tuning.step) {
      if (inReach(sim.path.yAt(t))) {
        reachBeforeDip = t;
        break;
      }
    }
  }

  late final double escape;
  late final ChaseSim oracle;
  late final ChaseSim late;
  late final double firstDip;
  late final double firstTell;
  double? reachBeforeDip;

  double get catchShare => oracle.endTime / escape;
}

/// Daily Wind over 50 consecutive dates: 10 seeds for each district.
List<Chase> dailySeeds() {
  final out = <Chase>[];
  var day = DateTime(2026, 12, 1);
  for (var i = 0; i < 50; i++) {
    out.add(diskContent.daily(day));
    day = day.add(const Duration(days: 1));
  }
  return out;
}

void checkBands(List<Chase> chases, String label) {
  final probes = {for (final c in chases) c: Probe(c)};
  for (final MapEntry(key: c, value: p) in probes.entries) {
    final name = '$label chase ${c.id} seed ${c.seed}';
    expect(p.oracle.caught, isTrue, reason: '$name: oracle must catch');
    if (c.tutorial) continue;
    expect(c.hasDips, isTrue, reason: name);
    // No catch window before the first tell has played.
    expect(p.firstDip, greaterThan(p.firstTell), reason: name);
    expect(p.reachBeforeDip, isNull, reason: '$name: reachable early');
    if (c.district != District.market) {
      expect(
        p.catchShare,
        greaterThanOrEqualTo(0.35),
        reason: '$name: oracle caught at ${p.oracle.endTime}',
      );
    }
  }
  final ferry = [
    for (final e in probes.entries)
      if (e.key.district == District.ferry) e.value,
  ];
  if (ferry.isNotEmpty) {
    final avg =
        ferry.map((p) => p.late.stars).reduce((a, b) => a + b) / ferry.length;
    expect(avg, lessThanOrEqualTo(2), reason: '$label Ferry Steps late bot');
  }
}

void main() {
  test('shipped chases: windows after a tell, catch >= 35 % of the escape '
      'from Tram Depot on, late bot <= 2 stars on average in Ferry Steps', () {
    checkBands(diskContent.chases, 'shipped');
  });

  test('shipped chases: the catch comes later by district on average', () {
    double avg(District d) {
      final ps = [
        for (final c in diskContent.chases)
          if (c.district == d && !c.tutorial) Probe(c).catchShare,
      ];
      return ps.reduce((a, b) => a + b) / ps.length;
    }

    final shares = [for (final d in District.values) avg(d)];
    for (var i = 1; i < shares.length; i++) {
      expect(shares[i], greaterThanOrEqualTo(shares[i - 1]), reason: '$shares');
    }
    expect(shares.last, greaterThan(shares[1]));
  });

  test('catch windows shrink by district: fewer and shorter dips', () {
    final byDistrict = <District, List<Chase>>{};
    for (final c in diskContent.chases.where((c) => !c.tutorial)) {
      byDistrict.putIfAbsent(c.district, () => []).add(c);
    }
    double prevHold = double.infinity, prevChance = double.infinity;
    for (final d in District.values) {
      final c = byDistrict[d]!.first;
      expect(c.dipHoldMax, lessThanOrEqualTo(prevHold), reason: d.title);
      expect(c.dipChance, lessThanOrEqualTo(prevChance), reason: d.title);
      prevHold = c.dipHoldMax;
      prevChance = c.dipChance;
    }
  });

  test('Daily Wind: 10 seeds per district meet the same bands', () {
    final seeds = dailySeeds();
    for (final d in District.values) {
      expect(seeds.where((c) => c.district == d), hasLength(10));
    }
    checkBands(seeds, 'daily');
    expect(DailyWind.forDate(DateTime(2026, 12, 1)).seed, 20261201);
  });

  test('chase 1 stays the gentle scripted intro (authored, no dips)', () {
    final c = diskContent.chase(1);
    expect(c.tutorial, isTrue);
    expect(c.hasDips, isFalse);
    expect(ChaseSim(c).plan.dips, isEmpty);
  });
}
