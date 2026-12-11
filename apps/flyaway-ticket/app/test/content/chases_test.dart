// AC 7: all 30 chase files: size, three lanes, a vault point within reach
// of each awning section (and a way onto every roof), lamp posts never
// vault points, chase length 45-90 s, and every chase catchable by the
// scripted bot on its fixed test seed.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/content.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

void main() {
  test('exactly 30 chase files, 6 per district, ids in order', () {
    final files =
        Directory('assets/levels')
            .listSync()
            .whereType<File>()
            .map((f) => f.uri.pathSegments.last)
            .toList()
          ..sort();
    expect(files, [
      for (var i = 1; i <= 30; i++)
        'chase_${i.toString().padLeft(2, '0')}.json',
    ]);
    for (final c in diskContent.chases) {
      expect(c.district, Content.districtOf(c.id), reason: 'chase ${c.id}');
    }
  });

  test('size: river 150-600 m out, world fits, JSON is well formed', () {
    for (var i = 1; i <= 30; i++) {
      final raw = jsonDecode(
        File(Content.chasePath(i)).readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(raw['id'], i);
      final c = diskContent.chase(i);
      final metres = c.riverX / Tuning.pxPerMetre;
      expect(metres, inInclusiveRange(150, 600), reason: 'chase $i');
      for (final s in [...c.awnings, ...c.roofs]) {
        expect(s.x0, lessThan(s.x1));
        expect(s.x1, lessThanOrEqualTo(c.riverX), reason: 'chase $i');
      }
    }
  });

  test('three lanes: street everywhere; awnings in every chase; roofs from '
      'Tram Depot on (Market Row is street + awning)', () {
    expect(Chase.laneCount, 3);
    expect(Tuning.laneFeet, [160, 112, 64]);
    for (final c in diskContent.chases) {
      expect(c.awnings, isNotEmpty, reason: 'chase ${c.id}');
      if (c.id <= 6) {
        expect(c.roofs, isEmpty, reason: 'chase ${c.id}');
      } else {
        expect(c.roofs, isNotEmpty, reason: 'chase ${c.id}');
      }
    }
  });

  test('a vault point within reach of each awning section; every roof '
      'reachable (from an awning ledge or a vault point)', () {
    for (final c in diskContent.chases) {
      for (final a in c.awnings) {
        final ok = c.vaults.any((v) => a.contains(v.x));
        expect(ok, isTrue, reason: 'chase ${c.id} awning ${a.x0}-${a.x1}');
      }
      for (final r in c.roofs) {
        final fromVault = c.vaults.any(
          (v) => r.contains(v.x) && !c.laneAt(Tuning.awning, v.x),
        );
        final fromLedge = c.awnings.any((a) => a.x0 < r.x1 && r.x0 < a.x1);
        expect(fromVault || fromLedge, isTrue, reason: 'chase ${c.id} roof');
      }
    }
  });

  test('lamp posts are never vault points (scenery only)', () {
    for (final c in diskContent.chases) {
      for (final l in c.lamps) {
        expect(c.vaultNear(l), isNull, reason: 'chase ${c.id} lamp $l');
      }
    }
  });

  test('difficulty curve: tells, features and lengths by district', () {
    for (final c in diskContent.chases) {
      final kinds = c.tellKinds.map((k) => k.name).toSet();
      switch (c.district) {
        case District.market:
          expect(kinds, {'laundry'});
          expect(c.chimneys, isEmpty);
        case District.tram:
          expect(kinds, containsAll(['laundry', 'smoke']));
          expect(c.chimneys, isNotEmpty);
          expect(c.obstacles.any((o) => o.type == ObstacleType.tram), isTrue);
        case District.arcade:
          expect(kinds, contains('awning'));
          expect(c.galleries, isNotEmpty, reason: 'chase ${c.id}');
          expect(c.eddies, isNotEmpty, reason: 'chase ${c.id}');
        case District.dock:
          expect(kinds, contains('leaves'));
          expect(c.crosswind, greaterThan(0));
        case District.ferry:
          expect(kinds, hasLength(4));
          expect(c.doubleGust, greaterThan(0));
      }
      if (c.district != District.tram) {
        expect(c.obstacles.any((o) => o.type == ObstacleType.tram), isFalse);
      }
    }
    // Dockside: shorter river distance than Tram Depot and Old Arcade St.
    double avg(District d) =>
        diskContent.chases
            .where((c) => c.district == d)
            .map((c) => c.riverX)
            .reduce((a, b) => a + b) /
        6;
    expect(avg(District.dock), lessThan(avg(District.tram)));
    // Ferry Steps: the longest chases.
    final ferry = diskContent.chases.where((c) => c.district == District.ferry);
    for (final c in ferry) {
      expect(ChaseSim(c).path.escapeTime, greaterThan(70));
    }
  });

  test('every chase lasts 45-90 s if nobody catches the ticket', () {
    for (final c in diskContent.chases) {
      final t = ChaseSim(c).path.escapeTime;
      expect(t, inInclusiveRange(45, 90), reason: 'chase ${c.id}');
    }
  });

  test('every chase is catchable by the scripted bot on its fixed seed', () {
    for (final c in diskContent.chases) {
      final sim = runBot(ChaseSim(c));
      expect(sim.caught, isTrue, reason: 'chase ${c.id}');
      expect(sim.endTime, lessThan(sim.path.escapeTime));
    }
  });

  test('chase 1: fixed seed and authored wind (first 60 seconds)', () {
    final c = diskContent.chase(1);
    expect(c.tutorial, isTrue);
    expect(c.authoredGusts, isNotNull);
    expect(c.authoredGusts!.first.kind, TellKind.laundry);
    expect(diskContent.chases.where((c) => c.tutorial), hasLength(1));
    // The ticket cannot reach the river before 60 s.
    expect(ChaseSim(c).path.escapeTime, greaterThan(60));
  });
}
