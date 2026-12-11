// QA: independent re-check of the difficulty table (spec "Games only"), of
// playability (every frame of every mode can be shot Perfect with that
// roll's camera and dial step) and of daily / free-play robustness.
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/rolls.dart';
import 'package:meterless/game/engine/scenes.dart';

import '../helpers.dart';

void main() {
  Set<LightKind> lights(RollSpec r) => {
    for (final id in r.pool) content.scenes[id]!.light,
  };
  bool hasSnowSand(RollSpec r) => r.pool.any((id) {
    final s = content.scenes[id]!.surface;
    return s == SurfaceKind.snow || s == SurfaceKind.sand;
  });
  bool hasDir(RollSpec r, LightDir d) =>
      r.pool.any((id) => content.scenes[id]!.direction == d);

  /// A Perfect setting exists on the camera's dial grid for [target].
  bool perfectReachable(int target, Camera c, int step) {
    for (var a = c.minAv; a <= c.maxAv; a++) {
      if (a % step != 0) continue;
      for (var t = c.minTv; t <= c.maxTv; t++) {
        if (t % step != 0 && !c.fixedShutter) continue;
        if (c.fixedShutter && t != c.minTv) continue;
        if (a + t == target) return true;
      }
    }
    return false;
  }

  void expectPlayable(RollSpec r, String what) {
    final frames = content.framesFor(r);
    expect(frames, hasLength(r.frames), reason: what);
    final keys = <String>{};
    for (final f in frames) {
      expect(keys.add(f.key), isTrue, reason: '$what repeats ${f.key}');
      expect(
        perfectReachable(f.targetThirds(r.film), r.camera, r.step),
        isTrue,
        reason: '$what ${f.key} on ${r.camera.label}',
      );
    }
  }

  test('band table: frames, film, camera, dial step, hidden ⅓', () {
    for (final r in content.rolls) {
      final id = r.id;
      final frames = switch (id) {
        1 => 4,
        <= 5 => 8,
        <= 35 => 12,
        <= 45 => 24,
        _ => 36,
      };
      expect(r.frames, frames, reason: 'R$id frames');
      expect(r.step, id <= 15 ? 3 : 1, reason: 'R$id dial step');
      expect(r.hidden, id >= 26, reason: 'R$id hidden');
      if (id < 26) expect(r.camera, Camera.field, reason: 'R$id camera');
      if (id < 16) expect(r.film, isNot(Film.slide100), reason: 'R$id film');
      if (id < 10) expect(r.film, Film.colourNeg400, reason: 'R$id film');
      if (id < 36) {
        expect(r.film, isNot(Film.fastBw1600), reason: 'R$id film');
      }
    }
  });

  test('band table: light arrives in order', () {
    for (final r in content.rolls) {
      final id = r.id;
      final l = lights(r);
      if (id == 1) {
        expect(l, {LightKind.clear});
        expect(hasDir(r, LightDir.side) || hasDir(r, LightDir.back), isFalse);
      }
      if (id < 6) {
        expect(hasDir(r, LightDir.side), isFalse, reason: 'R$id side');
        expect(hasDir(r, LightDir.back), isFalse, reason: 'R$id back');
        expect(l.contains(LightKind.openShade), isFalse, reason: 'R$id');
        expect(l.contains(LightKind.heavyOvercast), isFalse, reason: 'R$id');
      }
      if (id < 16) {
        expect(hasSnowSand(r), isFalse, reason: 'R$id snow/sand');
        expect(l.contains(LightKind.goldenHour), isFalse, reason: 'R$id');
      }
      if (id < 36) {
        for (final late in [
          LightKind.dusk,
          LightKind.litWindow,
          LightKind.nightStreet,
        ]) {
          expect(l.contains(late), isFalse, reason: 'R$id $late');
        }
      }
    }
    // Each band actually introduces its content.
    expect(lights(content.roll(2)), contains(LightKind.hazy));
    expect(hasDir(content.roll(6), LightDir.side), isTrue);
    expect(hasSnowSand(content.roll(16)), isTrue);
    expect(
      content.rolls.where((r) => r.id >= 26 && r.id <= 35).map((r) => r.camera),
      containsAll([Camera.box, Camera.folder, Camera.glass]),
    );
    expect(lights(content.roll(36)), contains(LightKind.nightStreet));
    expect(
      content.rolls.where((r) => r.id >= 36).map((r) => r.film),
      contains(Film.fastBw1600),
    );
  });

  test('every campaign frame can be shot Perfect on its camera grid', () {
    for (final r in content.rolls) {
      expectPlayable(r, 'R${r.id}');
    }
  });

  test('daily roll: 2 years of dates generate, Field camera, no hidden, '
      'all frames Perfect-reachable, film varies', () {
    final films = <Film>{};
    var d = DateTime(2026, 1, 1);
    for (var i = 0; i < 731; i++) {
      final r = content.daily(d);
      expect(r.camera, Camera.field);
      expect(r.step, 1);
      expect(r.hidden, isFalse);
      expect(r.kind, RollKind.daily);
      expectPlayable(r, 'daily $d');
      films.add(r.film);
      d = DateTime(d.year, d.month, d.day + 1);
    }
    expect(films, hasLength(Film.values.length));
  });

  test('daily roll across a DST change and at 23:59 / 00:00', () {
    final late = content.framesFor(
      content.daily(DateTime(2026, 3, 29, 23, 59)),
    );
    final early = content.framesFor(content.daily(DateTime(2026, 3, 29)));
    expect(late, early);
    final next = content.framesFor(content.daily(DateTime(2026, 3, 30)));
    expect(next, isNot(early));
  });

  test('free play: every film × camera pairing occurs and is playable', () {
    final pairs = <String>{};
    for (var seed = 0; seed < 3000; seed++) {
      final r = content.free(seed * 7919 + 13);
      pairs.add('${r.film.id}/${r.camera.id}');
      expect(r.hidden, isTrue);
      expect(r.step, 1);
      expectPlayable(r, 'free $seed');
    }
    expect(pairs, hasLength(Film.values.length * Camera.values.length));
  });

  test('free play seeds from the clock: large and negative-free values', () {
    for (final seed in [0, 1, 0x7FFFFFFF, 0x7FFFFFFE, 123456789]) {
      expectPlayable(content.free(seed), 'free $seed');
    }
  });

  test('stars needed to progress are attainable on every roll', () {
    // A player hitting Perfect on half the frames gets one star.
    for (final r in content.rolls) {
      expect(starsFor((r.frames + 1) ~/ 2, r.frames), greaterThanOrEqualTo(1));
    }
  });
}
