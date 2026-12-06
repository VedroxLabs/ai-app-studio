// Scene generation determinism; AC 6 daily roll.
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/engine/generator.dart';
import 'package:meterless/game/engine/rng.dart';
import 'package:meterless/game/engine/rolls.dart';
import 'package:meterless/game/render/scene_geometry.dart';

import '../helpers.dart';

List<String> keys(RollSpec r) => generateFrames(
  r,
  content.scenes,
).map((f) => '${f.key}/${f.hiddenThirds}').toList();

void main() {
  test('Rng is a fixed sequence (golden values)', () {
    final r = Rng(20261205);
    expect(
      [for (var i = 0; i < 3; i++) r.nextU32()],
      [1941282567, 3405183629, 2706201502],
    );
    expect(Rng(1).nextU32(), isNot(Rng(2).nextU32()));
  });

  test('every campaign roll generates the same frames twice', () {
    for (final r in content.rolls) {
      expect(keys(r), keys(r), reason: 'R${r.id}');
    }
  });

  test('campaign and daily frames are pinned (guards against drift)', () {
    // If this changes, every player's campaign changes: treat it as a
    // content change and re-run the AC 4 content checks.
    expect(keys(content.roll(1)), [
      'clear-front-street#43025/0',
      'clear-front-grass#22123/0',
      'clear-front-street#59323/0',
      'clear-front-grass#32749/0',
    ]);
    expect(keys(content.roll(30)).take(4), [
      'heavy-overcast-grass#51403/1',
      'bright-overcast-street#19934/-1',
      'hazy-front-street#17501/-1',
      'snow-back#47274/-1',
    ]);
    final daily = content.daily(DateTime(2026, 12, 5));
    expect(daily.film.label, 'Fast B&W 1600');
    expect(keys(daily).take(3), [
      'clear-side-grass#64141/0',
      'clear-back-street#20129/0',
      'clear-front-grass#30209/0',
    ]);
  });

  test('scene geometry is deterministic per (archetype, seed)', () {
    for (final a in content.scenes.values) {
      for (final seed in [0, 7, 65535]) {
        final g1 = geometryFor(a, seed).prims;
        // Bypass the cache: a different seed then the same again.
        final other = geometryFor(a, seed ^ 0x5555).prims;
        final g2 = geometryFor(a, seed).prims;
        expect(g1.length, g2.length);
        for (var i = 0; i < g1.length; i++) {
          expect(
            (g1[i].layer, g1[i].shape, g1[i].x, g1[i].y, g1[i].w, g1[i].h),
            (g2[i].layer, g2[i].shape, g2[i].x, g2[i].y, g2[i].w, g2[i].h),
          );
        }
        expect(g1.length > 5, isTrue, reason: a.id);
        expect(other, isNotEmpty);
      }
    }
  });

  test('different seeds give different compositions', () {
    final a = content.scenes['clear-front-street']!;
    final shapes = {
      for (var s = 0; s < 20; s++)
        geometryFor(a, s).prims.map((p) => p.x.toStringAsFixed(4)).join(),
    };
    expect(shapes.length, 20);
  });

  group('AC 6 daily roll', () {
    test('same local date → identical frames, any time of day', () {
      final morning = content.daily(DateTime(2026, 12, 5, 0, 1));
      final night = content.daily(DateTime(2026, 12, 5, 23, 59));
      expect(morning.seed, 20261205);
      expect(keys(morning), keys(night));
      expect(morning.film, night.film);
      expect(morning.frames, 12);
    });

    test('next date → different frames', () {
      final a = keys(content.daily(DateTime(2026, 12, 5)));
      final b = keys(content.daily(DateTime(2026, 12, 6)));
      expect(a, isNot(b));
      expect(dailySeed(DateTime(2027, 1, 1)), 20270101);
    });

    test('a year of daily rolls all generate (offline: no IO involved)', () {
      var d = DateTime(2027, 1, 1);
      for (var i = 0; i < 366; i++) {
        final r = content.daily(d);
        final frames = generateFrames(r, content.scenes);
        expect(frames, hasLength(12));
        expect(frames.map((f) => f.key).toSet(), hasLength(12));
        for (final f in frames) {
          expect(r.camera.canReach(f.targetThirds(r.film), r.step), isTrue);
        }
        d = d.add(const Duration(days: 1));
      }
    });

    test('daily rolls are not campaign rolls and have no re-shoot', () {
      final r = content.daily(DateTime(2026, 12, 5));
      expect(r.kind, RollKind.daily);
      expect(r.isCampaign, isFalse);
    });
  });

  test('free play generates for many seeds', () {
    for (var s = 0; s < 200; s++) {
      final r = content.free(s * 7919);
      expect(generateFrames(r, content.scenes), hasLength(12));
    }
  });
}
