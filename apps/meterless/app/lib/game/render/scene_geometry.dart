/// Procedural scene geometry [B3]: flat vector layers drawn in code from an
/// archetype and a seed. No photos, landmarks, people or text.
library;

import '../../theme/scene_style.dart';
import '../engine/rng.dart';
import '../engine/scenes.dart';

/// Layers, back to front (scene_style.dart kLayerOrder).
enum Layer {
  skyTop,
  skyHorizon,
  sun,
  buildingShade,
  buildingLit,
  window,
  ground,
  castShadow,
  groundDetail,
  trunk,
  treeShade,
  treeCanopy,
  lampPole,
  lampGlow;

  bool get isSky => this == skyTop || this == skyHorizon || this == sun;
}

enum Shape { rect, oval, tri }

/// One primitive in unit space (0..1 on both axes of a 3:2 frame).
class Prim {
  const Prim(this.layer, this.shape, this.x, this.y, this.w, this.h);
  final Layer layer;
  final Shape shape;
  final double x;
  final double y;
  final double w;
  final double h;
}

class SceneGeometry {
  const SceneGeometry(this.prims);
  final List<Prim> prims;
}

/// Stable 32-bit FNV-1a of a string (String.hashCode is not stable).
int stableHash(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// Width/height of the frame, used to keep circles round in unit space.
const double frameAspect = 1.5;

LightDirection lightDirectionOf(Archetype a) {
  if (!a.light.directional) return LightDirection.flat;
  return switch (a.direction) {
    LightDir.front => LightDirection.front,
    LightDir.side => LightDirection.side,
    LightDir.back => LightDirection.back,
    LightDir.flat => LightDirection.flat,
  };
}

final Map<String, SceneGeometry> _geometryCache = {};

/// Geometry for (archetype, seed); built once and cached.
SceneGeometry geometryFor(Archetype a, int seed) => _geometryCache.putIfAbsent(
  '${a.id}#$seed',
  () => _Builder(a, seed).build(),
);

class _Builder {
  _Builder(this.a, int seed) : rng = Rng(seed ^ stableHash(a.id));

  final Archetype a;
  final Rng rng;
  final List<Prim> out = [];
  final List<(double, double)> _bases = [];

  LightDirection get dir => lightDirectionOf(a);
  bool get night =>
      a.light == LightKind.dusk || a.light == LightKind.nightStreet;
  bool get hasCast =>
      a.light == LightKind.clear ||
      a.light == LightKind.hazy ||
      a.light == LightKind.goldenHour;

  void add(Layer l, Shape s, double x, double y, double w, double h) =>
      out.add(Prim(l, s, x, y, w, h));

  /// Circle of unit-height diameter [d] centred at (cx, cy).
  void circle(Layer l, double cx, double cy, double d) {
    final w = d / frameAspect;
    add(l, Shape.oval, cx - w / 2, cy - d / 2, w, d);
  }

  SceneGeometry build() {
    if (a.light == LightKind.litWindow) {
      _interior();
    } else {
      switch (a.surface) {
        case SurfaceKind.grass:
          _park();
        case SurfaceKind.snow:
          _snow();
        case SurfaceKind.sand:
          _sand();
        default:
          _street();
      }
    }
    return SceneGeometry(List.unmodifiable(out));
  }

  void _sky(double horizon) {
    add(Layer.skyTop, Shape.rect, 0, 0, 1, horizon);
    add(Layer.skyHorizon, Shape.rect, 0, horizon * 0.55, 1, horizon * 0.45);
    if (a.light == LightKind.goldenHour) {
      circle(Layer.sun, rng.range(0.65, 0.85), horizon - 0.07, 0.11);
    } else if (dir.sunX != null) {
      final x = (dir.sunX! + rng.range(-0.04, 0.04)).clamp(0.05, 0.95);
      circle(Layer.sun, x, rng.range(0.1, 0.2), 0.12);
    }
  }

  void _buildings(
    double horizon,
    double minH,
    double maxH, {
    bool far = false,
  }) {
    var x = rng.range(-0.08, 0);
    while (x < 1) {
      final w = far ? rng.range(0.06, 0.12) : rng.range(0.12, 0.24);
      final h = rng.range(minH, maxH);
      final top = horizon - h;
      final lit = rng.nextDouble() < dir.litShare;
      add(
        lit ? Layer.buildingLit : Layer.buildingShade,
        Shape.rect,
        x,
        top,
        w,
        h,
      );
      // Side face away from the light.
      final side = w * 0.16;
      final sunLeft = (dir.sunX ?? 0.5) < 0.5;
      add(
        Layer.buildingShade,
        Shape.rect,
        sunLeft ? x + w - side : x,
        top,
        side,
        h,
      );
      if (!far && rng.nextDouble() < 0.3) {
        add(
          Layer.buildingShade,
          Shape.tri,
          x - 0.01,
          top - 0.06,
          w + 0.02,
          0.06,
        );
      }
      if (!far) _windows(x + w * 0.12, top + 0.03, w * 0.7, h - 0.06);
      if (!far) _bases.add((x, w));
      x += w + rng.range(0.0, 0.03);
    }
  }

  void _windows(double x, double y, double w, double h) {
    final cols = 2 + rng.nextInt(2);
    final rows = (h / 0.08).floor().clamp(1, 5);
    final cw = w / cols;
    final rh = h / rows;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final lit = night && rng.nextDouble() < 0.45;
        add(
          lit ? Layer.window : Layer.buildingShade,
          Shape.rect,
          x + c * cw + cw * 0.22,
          y + r * rh + rh * 0.25,
          cw * 0.5,
          rh * 0.45,
        );
      }
    }
  }

  void _castFromBase(double x, double w, double horizon) {
    switch (a.direction) {
      case LightDir.back:
        add(Layer.castShadow, Shape.rect, x, horizon, w, rng.range(0.1, 0.18));
      case LightDir.side:
        add(Layer.castShadow, Shape.rect, x + w * 0.5, horizon, w * 1.2, 0.035);
      default:
        if (a.light == LightKind.goldenHour) {
          add(
            Layer.castShadow,
            Shape.rect,
            x - w * 0.6,
            horizon,
            w * 1.4,
            0.05,
          );
        } else {
          add(Layer.castShadow, Shape.rect, x, horizon, w, 0.018);
        }
    }
  }

  void _tree(double cx, double base, double size) {
    add(
      Layer.trunk,
      Shape.rect,
      cx - 0.008,
      base - size * 0.9,
      0.016,
      size * 0.9,
    );
    final shadeLeft = (dir.sunX ?? 0.5) > 0.5;
    circle(Layer.treeShade, cx, base - size, size * 0.95);
    circle(
      Layer.treeCanopy,
      cx + (shadeLeft ? 0.015 : -0.015),
      base - size * 1.08,
      size * 0.7 * (0.6 + dir.litShare * 0.5),
    );
    if (hasCast) {
      final dx = switch (a.direction) {
        LightDir.side => 0.05,
        _ => 0.0,
      };
      final h = a.direction == LightDir.back ? 0.08 : 0.025;
      add(
        Layer.castShadow,
        Shape.oval,
        cx - size * 0.35 + dx,
        base - 0.01,
        size * 0.7,
        h,
      );
    }
  }

  void _lamp(double x, double base, double height) {
    add(Layer.lampPole, Shape.rect, x, base - height, 0.007, height);
    add(Layer.lampPole, Shape.rect, x - 0.02, base - height, 0.03, 0.008);
    if (night) {
      circle(Layer.lampGlow, x - 0.015, base - height + 0.02, 0.05);
      add(Layer.ground, Shape.oval, x - 0.09, base - 0.01, 0.18, 0.06);
    } else {
      circle(Layer.lampPole, x - 0.015, base - height + 0.015, 0.025);
    }
  }

  void _street() {
    final horizon = rng.range(0.5, 0.62);
    _sky(horizon);
    _buildings(horizon, 0.18, 0.42);
    // Night streets: dark asphalt with lit pools under the lamps.
    add(
      night ? Layer.castShadow : Layer.ground,
      Shape.rect,
      0,
      horizon,
      1,
      1 - horizon,
    );
    if (a.light == LightKind.openShade) {
      add(Layer.castShadow, Shape.rect, 0, horizon, 1, (1 - horizon) * 0.6);
    }
    if (hasCast) {
      for (final (x, w) in _bases) {
        _castFromBase(x, w, horizon);
      }
    }
    add(Layer.groundDetail, Shape.rect, 0, horizon + 0.03, 1, 0.008);
    final laneY = horizon + (1 - horizon) * 0.55;
    for (var x = rng.range(0, 0.1); x < 1; x += 0.18) {
      add(Layer.groundDetail, Shape.rect, x, laneY, 0.09, 0.012);
    }
    final lamps = 1 + rng.nextInt(2);
    for (var i = 0; i < lamps; i++) {
      _lamp(rng.range(0.1, 0.9), horizon + 0.04, rng.range(0.28, 0.36));
    }
    if (!night && rng.nextDouble() < 0.6) {
      _tree(rng.range(0.1, 0.9), horizon + 0.06, rng.range(0.12, 0.18));
    }
  }

  void _park() {
    final horizon = rng.range(0.48, 0.6);
    _sky(horizon);
    _buildings(horizon, 0.05, 0.12, far: true);
    add(Layer.ground, Shape.rect, 0, horizon, 1, 1 - horizon);
    final trees = 2 + rng.nextInt(4);
    for (var i = 0; i < trees; i++) {
      final base = rng.range(horizon + 0.04, horizon + 0.2);
      _tree(rng.range(0.05, 0.95), base, rng.range(0.1, 0.2) * (base + 0.3));
    }
    final tufts = 6 + rng.nextInt(7);
    for (var i = 0; i < tufts; i++) {
      add(
        Layer.groundDetail,
        Shape.oval,
        rng.range(0, 0.95),
        rng.range(horizon + 0.05, 0.95),
        rng.range(0.03, 0.07),
        0.015,
      );
    }
    if (rng.nextDouble() < 0.5) _lamp(rng.range(0.1, 0.9), horizon + 0.12, 0.3);
  }

  void _snow() {
    final horizon = rng.range(0.42, 0.55);
    _sky(horizon);
    final hills = 2 + rng.nextInt(2);
    for (var i = 0; i < hills; i++) {
      final w = rng.range(0.4, 0.7);
      add(
        Layer.buildingShade,
        Shape.tri,
        rng.range(-0.2, 0.8),
        horizon - rng.range(0.08, 0.18),
        w,
        0.2,
      );
    }
    add(Layer.ground, Shape.rect, 0, horizon, 1, 1 - horizon);
    final trees = 3 + rng.nextInt(5);
    for (var i = 0; i < trees; i++) {
      final base = rng.range(horizon + 0.02, horizon + 0.25);
      final h = rng.range(0.12, 0.22) * (base + 0.2);
      final x = rng.range(0.02, 0.95);
      add(Layer.treeShade, Shape.tri, x - h * 0.3, base - h, h * 0.6, h);
      add(
        Layer.treeCanopy,
        Shape.tri,
        x - h * 0.15,
        base - h * 0.9,
        h * 0.3,
        h * 0.5,
      );
      add(
        Layer.castShadow,
        Shape.oval,
        x - h * 0.3,
        base - 0.01,
        a.direction == LightDir.back ? h * 0.5 : h * 0.8,
        a.direction == LightDir.back ? 0.08 : 0.02,
      );
    }
    final drifts = 4 + rng.nextInt(5);
    for (var i = 0; i < drifts; i++) {
      add(
        Layer.groundDetail,
        Shape.oval,
        rng.range(0, 0.9),
        rng.range(horizon + 0.05, 0.95),
        rng.range(0.08, 0.2),
        0.02,
      );
    }
  }

  void _sand() {
    final horizon = rng.range(0.5, 0.6);
    _sky(horizon);
    add(Layer.ground, Shape.rect, 0, horizon, 1, 1 - horizon);
    final dunes = 3 + rng.nextInt(3);
    for (var i = 0; i < dunes; i++) {
      add(
        Layer.groundDetail,
        Shape.oval,
        rng.range(-0.1, 0.8),
        rng.range(horizon + 0.04, 0.85),
        rng.range(0.2, 0.4),
        rng.range(0.04, 0.08),
      );
    }
    if (rng.nextDouble() < 0.7) {
      final x = rng.range(0.1, 0.7);
      final base = horizon + rng.range(0.08, 0.18);
      add(Layer.buildingLit, Shape.rect, x, base - 0.12, 0.14, 0.12);
      add(Layer.buildingShade, Shape.rect, x + 0.11, base - 0.12, 0.03, 0.12);
      add(Layer.buildingShade, Shape.tri, x - 0.01, base - 0.18, 0.16, 0.06);
      add(Layer.castShadow, Shape.rect, x + 0.07, base, 0.16, 0.025);
    }
    final posts = 2 + rng.nextInt(4);
    for (var i = 0; i < posts; i++) {
      final x = rng.range(0.05, 0.95);
      final base = rng.range(horizon + 0.05, 0.9);
      add(Layer.trunk, Shape.rect, x, base - 0.08, 0.008, 0.08);
      add(Layer.castShadow, Shape.rect, x, base, 0.05, 0.008);
    }
  }

  void _interior() {
    // Wall facing the window, far wall, floor with the window's light patch.
    add(Layer.buildingLit, Shape.rect, 0, 0, 1, 0.78);
    final farX = rng.range(0.7, 0.82);
    add(Layer.buildingShade, Shape.rect, farX, 0, 1 - farX, 0.78);
    add(Layer.trunk, Shape.rect, 0, 0.78, 1, 0.22);
    add(Layer.castShadow, Shape.rect, 0.1, 0.82, 0.45, 0.14);
    // Window: frame, view, glare.
    final wx = rng.range(0.12, 0.3);
    final wy = rng.range(0.1, 0.16);
    final ww = rng.range(0.28, 0.36);
    final wh = rng.range(0.38, 0.46);
    add(
      Layer.lampPole,
      Shape.rect,
      wx - 0.015,
      wy - 0.02,
      ww + 0.03,
      wh + 0.04,
    );
    add(Layer.skyTop, Shape.rect, wx, wy, ww, wh * 0.6);
    add(Layer.skyHorizon, Shape.rect, wx, wy + wh * 0.6, ww, wh * 0.4);
    add(
      Layer.window,
      Shape.rect,
      wx + ww * 0.08,
      wy + wh * 0.08,
      ww * 0.35,
      wh * 0.84,
    );
    add(Layer.lampPole, Shape.rect, wx + ww / 2 - 0.006, wy, 0.012, wh);
    add(Layer.lampPole, Shape.rect, wx, wy + wh / 2 - 0.008, ww, 0.016);
    // Sill and a plant.
    add(Layer.trunk, Shape.rect, wx - 0.03, wy + wh + 0.02, ww + 0.06, 0.025);
    final px = wx + rng.range(0.05, ww - 0.08);
    add(Layer.trunk, Shape.rect, px, wy + wh - 0.04, 0.05, 0.06);
    circle(Layer.treeShade, px + 0.025, wy + wh - 0.08, 0.1);
    circle(Layer.treeCanopy, px + 0.015, wy + wh - 0.1, 0.06);
    // A shelf on the far wall.
    add(
      Layer.treeShade,
      Shape.rect,
      farX + 0.03,
      rng.range(0.3, 0.45),
      0.14,
      0.02,
    );
  }
}
