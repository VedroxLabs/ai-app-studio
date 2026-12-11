// AC 4: content quota and the difficulty table.
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/scenes.dart';

import '../helpers.dart';

void main() {
  final rolls = content.rolls;
  final scenes = content.scenes;

  Set<String> band(int from, int to) => {
    for (final r in rolls.where((r) => r.id >= from && r.id <= to)) ...r.pool,
  };

  test('26 scene archetypes, EV100 from the public table', () {
    expect(scenes, hasLength(26));
    for (final a in scenes.values) {
      expect(a.ev100, tableEv100(a.light, a.surface), reason: a.id);
    }
    // Every table row is used.
    expect(
      scenes.values.map((a) => a.ev100).toSet(),
      containsAll([16, 15, 14, 13, 12, 9, 7, 6]),
    );
    // Side/back only in sunny or hazy light.
    for (final a in scenes.values) {
      if (a.direction == LightDir.side || a.direction == LightDir.back) {
        expect(a.light.directional, isTrue, reason: a.id);
      }
    }
  });

  test('at least 12 field notes, each reachable from a roll', () {
    expect(content.notes.length, greaterThanOrEqualTo(12));
    expect(
      content.notes.map((n) => n.id).toSet(),
      hasLength(content.notes.length),
    );
    for (final n in content.notes) {
      expect(content.rollForNote(n.id), isNotNull, reason: n.id);
      expect(n.body.length, greaterThan(60));
    }
    for (final r in rolls.where((r) => r.note != null)) {
      expect(content.note(r.note), isNotNull, reason: 'roll ${r.id}');
    }
  });

  test('notes that introduce a film or camera unlock on its first roll', () {
    int firstFilm(Film f) => rolls.firstWhere((r) => r.film == f).id;
    expect(content.rollForNote('fast-film')!.id, firstFilm(Film.fastBw1600));
    expect(content.rollForNote('slide')!.id, firstFilm(Film.slide100));
    expect(content.rollForNote('bw-latitude')!.id, firstFilm(Film.bw400));
    expect(
      content.rollForNote('cameras')!.id,
      rolls.firstWhere((r) => r.camera != Camera.field).id,
    );
    // A roll titled after a film uses that film.
    for (final r in rolls.where((r) => r.title == 'Fast film')) {
      expect(r.film, Film.fastBw1600, reason: 'R${r.id}');
    }
    expect(content.chapters.map((c) => c.title), [
      'First light',
      'Hard light',
      'Thin margins',
      'Odd cameras, low light',
      'Night and full rolls',
    ]);
  });

  group('rolls.json follows the difficulty table', () {
    test('exactly 50 rolls in 5 chapters of 10, ids 1..50', () {
      expect(rolls, hasLength(50));
      expect(content.chapters, hasLength(5));
      for (var i = 0; i < 50; i++) {
        expect(rolls[i].id, i + 1);
        expect(rolls[i].chapter, i ~/ 10 + 1);
      }
    });

    test('frame counts: 4, 8×4, 12×30, 24×10, 36×5 = 816', () {
      for (final r in rolls) {
        final want = switch (r.id) {
          1 => 4,
          <= 5 => 8,
          <= 35 => 12,
          <= 45 => 24,
          _ => 36,
        };
        expect(r.frames, want, reason: 'roll ${r.id}');
      }
      expect(rolls.fold<int>(0, (a, r) => a + r.frames), 816);
    });

    test('R1 test strip: Colour Neg 400, clear front-lit only', () {
      final r1 = rolls.first;
      expect(r1.film, Film.colourNeg400);
      expect(r1.pool.toSet(), {'clear-front-street', 'clear-front-grass'});
      expect(r1.first, 'clear-front-street');
      expect(r1.coach, 'Bright sun. Fast film. Try f/16 at 1/500.');
    });

    test('content arrives in its band', () {
      Set<String> ids(bool Function(Archetype) f) =>
          scenes.values.where(f).map((a) => a.id).toSet();
      final r2 = band(2, 5);
      expect(
        r2.containsAll(
          ids(
            (a) => a.light == LightKind.hazy && a.direction == LightDir.front,
          ),
        ),
        isTrue,
      );
      expect(
        r2.containsAll(ids((a) => a.light == LightKind.brightOvercast)),
        isTrue,
      );
      expect(
        r2.intersection(
          ids(
            (a) => a.direction == LightDir.side || a.direction == LightDir.back,
          ),
        ),
        isEmpty,
      );
      final r6 = band(6, 15);
      expect(
        r6.containsAll(
          ids(
            (a) => a.direction == LightDir.side || a.direction == LightDir.back,
          ).where((id) => !id.startsWith('snow') && !id.startsWith('sand')),
        ),
        isTrue,
      );
      expect(
        r6.containsAll(
          ids(
            (a) =>
                a.light == LightKind.heavyOvercast ||
                a.light == LightKind.openShade,
          ),
        ),
        isTrue,
      );
      expect(
        r6.intersection(
          ids((a) => a.ev100 == 16 || a.light == LightKind.goldenHour),
        ),
        isEmpty,
      );
      final r16 = band(16, 35);
      expect(
        r16.containsAll(
          ids((a) => a.ev100 == 16 || a.light == LightKind.goldenHour),
        ),
        isTrue,
      );
      final night = ids((a) => a.ev100 <= 9);
      expect(night, hasLength(3));
      expect(band(1, 35).intersection(night), isEmpty);
      expect(band(36, 45).containsAll(night), isTrue);
      for (final r in rolls.where((r) => r.id >= 46)) {
        expect(r.pool.toSet(), scenes.keys.toSet(), reason: 'R${r.id} mixed');
      }
    });

    test(
      'films: B&W 400 from R10, Slide 100 from R16, Fast B&W 1600 from R36',
      () {
        for (final r in rolls) {
          if (r.id < 10) expect(r.film, Film.colourNeg400, reason: 'R${r.id}');
          if (r.id < 16) {
            expect(r.film, isNot(Film.slide100), reason: 'R${r.id}');
          }
          if (r.id < 36) {
            expect(r.film, isNot(Film.fastBw1600), reason: 'R${r.id}');
          }
        }
        expect(
          rolls.where((r) => r.id >= 10 && r.id <= 15).map((r) => r.film),
          contains(Film.bw400),
        );
        expect(
          rolls.where((r) => r.id >= 16 && r.id <= 25).map((r) => r.film),
          contains(Film.slide100),
        );
        expect(
          rolls.where((r) => r.id >= 36 && r.id <= 45).map((r) => r.film),
          contains(Film.fastBw1600),
        );
      },
    );

    test(
      'full-stop dials R1–15, thirds after; cameras and hidden ⅓ from R26',
      () {
        for (final r in rolls) {
          expect(r.step, r.id <= 15 ? 3 : 1, reason: 'R${r.id}');
          expect(r.hidden, r.id >= 26, reason: 'R${r.id}');
          if (r.id < 26) expect(r.camera, Camera.field, reason: 'R${r.id}');
        }
        final r26 = rolls
            .where((r) => r.id >= 26 && r.id <= 35)
            .map((r) => r.camera)
            .toSet();
        expect(r26, containsAll([Camera.box, Camera.folder, Camera.glass]));
      },
    );

    test('coach line only on roll 1', () {
      for (final r in rolls.skip(1)) {
        expect(r.coach, isNull, reason: 'R${r.id}');
      }
    });
  });

  group('generated frames', () {
    final all = {for (final r in rolls) r.id: content.framesFor(r)};

    test('every roll gets exactly its frame count', () {
      for (final r in rolls) {
        expect(all[r.id], hasLength(r.frames), reason: 'R${r.id}');
      }
    });

    test(
      "every frame's target is reachable with the roll's camera and step",
      () {
        for (final r in rolls) {
          for (final f in all[r.id]!) {
            final target = f.targetThirds(r.film);
            var found = false;
            for (
              var av = r.camera.minAv;
              av <= r.camera.maxAv && !found;
              av++
            ) {
              if (av % r.step != 0) continue;
              for (var tv = r.camera.minTv; tv <= r.camera.maxTv; tv++) {
                if (tv % r.step != 0) continue;
                if (setEv(av, tv) == target) {
                  found = true;
                  break;
                }
              }
            }
            expect(found, isTrue, reason: 'R${r.id} ${f.key} target $target');
          }
        }
      },
    );

    test('frames come from the roll pool; hidden ⅓ only from R26', () {
      for (final r in rolls) {
        for (final f in all[r.id]!) {
          expect(r.pool, contains(f.archetype.id));
          if (!r.hidden) expect(f.hiddenThirds, 0);
          expect(f.hiddenThirds.abs(), lessThanOrEqualTo(1));
        }
      }
      final hidden = [
        for (final r in rolls.where((r) => r.hidden)) ...all[r.id]!,
      ];
      expect(hidden.map((f) => f.hiddenThirds).toSet(), {-1, 0, 1});
    });

    test('no frame repeats within a roll', () {
      for (final r in rolls) {
        final keys = all[r.id]!.map((f) => f.key).toList();
        expect(keys.toSet(), hasLength(keys.length), reason: 'R${r.id}');
      }
    });

    test('>= 500 distinct (archetype, seed) pairs; 816 frames', () {
      final frames = [for (final r in rolls) ...all[r.id]!];
      expect(frames, hasLength(816));
      final pairs = frames.map((f) => f.key).toSet();
      expect(pairs.length, greaterThanOrEqualTo(500));
      // Every archetype is used somewhere in the campaign.
      expect(frames.map((f) => f.archetype.id).toSet(), hasLength(26));
    });

    test('roll 1 frame 1 is the bright front-lit street', () {
      expect(all[1]!.first.archetype.id, 'clear-front-street');
    });
  });
}
