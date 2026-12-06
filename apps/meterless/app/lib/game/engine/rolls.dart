/// Roll definitions (assets/levels/rolls.json), daily roll and free play.
library;

import 'exposure.dart';
import 'rng.dart';

enum RollKind { campaign, daily, free }

class RollSpec {
  const RollSpec({
    required this.kind,
    required this.id,
    required this.chapter,
    required this.title,
    required this.frames,
    required this.film,
    required this.camera,
    required this.step,
    required this.hidden,
    required this.pool,
    required this.seed,
    this.first,
    this.coach,
    this.note,
  });

  factory RollSpec.fromJson(Map<String, dynamic> j) => RollSpec(
    kind: RollKind.campaign,
    id: j['id'] as int,
    chapter: j['chapter'] as int,
    title: j['title'] as String,
    frames: j['frames'] as int,
    film: Film.byId(j['film'] as String),
    camera: Camera.byId(j['camera'] as String),
    step: j['step'] as int,
    hidden: j['hidden'] as bool,
    pool: [for (final p in j['pool'] as List<dynamic>) p as String],
    seed: j['seed'] as int,
    first: j['first'] as String?,
    coach: j['coach'] as String?,
    note: j['note'] as String?,
  );

  final RollKind kind;

  /// Campaign roll number (1..50); 0 for daily and free play.
  final int id;
  final int chapter;
  final String title;
  final int frames;
  final Film film;
  final Camera camera;

  /// Dial step in thirds: 3 (full stops, rolls 1–15) or 1.
  final int step;

  /// Hidden ±⅓ modifier (from roll 26).
  final bool hidden;

  /// Archetype ids frames are drawn from.
  final List<String> pool;
  final int seed;

  /// Archetype forced on frame 1 (roll 1: bright front-lit street).
  final String? first;

  /// Coach line shown on frame 1 only (roll 1 only).
  final String? coach;

  /// Field note unlocked by earning a star on this roll.
  final String? note;

  bool get isCampaign => kind == RollKind.campaign;

  /// Daily roll: 12 frames seeded by the local date (yyyymmdd). Offline.
  factory RollSpec.daily(DateTime localDate, List<String> allScenes) {
    final seed = dailySeed(localDate);
    final rng = Rng(seed);
    return RollSpec(
      kind: RollKind.daily,
      id: 0,
      chapter: 0,
      title: 'Daily roll',
      frames: 12,
      film: Film.values[rng.nextInt(Film.values.length)],
      camera: Camera.field,
      step: 1,
      hidden: false,
      pool: allScenes,
      seed: seed,
    );
  }

  /// Free play: 12 mixed frames from any seed.
  factory RollSpec.free(int seed, List<String> allScenes) {
    final rng = Rng(seed);
    return RollSpec(
      kind: RollKind.free,
      id: 0,
      chapter: 0,
      title: 'Free play',
      frames: 12,
      film: Film.values[rng.nextInt(Film.values.length)],
      camera: Camera.values[rng.nextInt(Camera.values.length)],
      step: 1,
      hidden: true,
      pool: allScenes,
      seed: seed,
    );
  }
}

/// yyyymmdd of a local date.
int dailySeed(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

class Chapter {
  const Chapter(this.id, this.title);
  final int id;
  final String title;
}
