/// Scene archetypes (assets/levels/scenes.json) and the public EV100 table.
library;

import 'exposure.dart';

enum LightKind {
  clear,
  hazy,
  brightOvercast,
  heavyOvercast,
  openShade,
  goldenHour,
  dusk,
  litWindow,
  nightStreet;

  static LightKind byName(String name) => values.firstWhere(
    (l) => l.name == name,
    orElse: () => throw FormatException('unknown light $name'),
  );

  /// Sunny and hazy light take side/back modifiers.
  bool get directional => this == clear || this == hazy;
}

enum SurfaceKind {
  none,
  street,
  grass,
  snow,
  sand,
  streetNight;

  static SurfaceKind byName(String name) => values.firstWhere(
    (s) => s.name == name,
    orElse: () => throw FormatException('unknown surface $name'),
  );
}

enum LightDir {
  front,
  side,
  back,
  flat;

  static LightDir byName(String name) => values.firstWhere(
    (d) => d.name == name,
    orElse: () => throw FormatException('unknown direction $name'),
  );
}

/// Public EV100 table (spec "Rules"): snow/sand sun 16, clear sun 15,
/// hazy 14, bright overcast 13, heavy overcast 12, open shade 12, golden
/// hour 12, dusk 9, lit window 7, night street 6.
int tableEv100(LightKind light, SurfaceKind surface) {
  if (light == LightKind.clear &&
      (surface == SurfaceKind.snow || surface == SurfaceKind.sand)) {
    return 16;
  }
  return switch (light) {
    LightKind.clear => 15,
    LightKind.hazy => 14,
    LightKind.brightOvercast => 13,
    LightKind.heavyOvercast => 12,
    LightKind.openShade => 12,
    LightKind.goldenHour => 12,
    LightKind.dusk => 9,
    LightKind.litWindow => 7,
    LightKind.nightStreet => 6,
  };
}

/// Sunny/hazy light: side −1, back −2 (in stops). Other light: 0.
int directionModifier(LightKind light, LightDir dir) {
  if (!light.directional) return 0;
  return switch (dir) {
    LightDir.side => -1,
    LightDir.back => -2,
    _ => 0,
  };
}

class Archetype {
  const Archetype({
    required this.id,
    required this.name,
    required this.light,
    required this.surface,
    required this.direction,
    required this.ev100,
  });

  factory Archetype.fromJson(Map<String, dynamic> j) => Archetype(
    id: j['id'] as String,
    name: j['name'] as String,
    light: LightKind.byName(j['light'] as String),
    surface: SurfaceKind.byName(j['surface'] as String),
    direction: LightDir.byName(j['direction'] as String),
    ev100: j['ev100'] as int,
  );

  final String id;
  final String name;
  final LightKind light;
  final SurfaceKind surface;
  final LightDir direction;

  /// Base EV100 from the public table (before direction and hidden mods).
  final int ev100;

  int get directionStops => directionModifier(light, direction);
}

/// One frame of a roll: an archetype drawn with [seed], plus the hidden
/// ±⅓ modifier (from roll 26; 0 before).
class FrameSpec {
  const FrameSpec(this.archetype, this.seed, this.hiddenThirds);

  final Archetype archetype;
  final int seed;

  /// −1, 0 or +1 third: the scene is that much brighter than the table.
  final int hiddenThirds;

  /// Target = EV100 + log2(ISO/100) + modifiers, in thirds.
  int targetThirds(Film film) =>
      3 * (archetype.ev100 + archetype.directionStops) +
      film.isoThirds +
      hiddenThirds;

  String get key => '${archetype.id}#$seed';

  @override
  bool operator ==(Object other) =>
      other is FrameSpec &&
      other.archetype.id == archetype.id &&
      other.seed == seed &&
      other.hiddenThirds == hiddenThirds;

  @override
  int get hashCode => Object.hash(archetype.id, seed, hiddenThirds);
}
