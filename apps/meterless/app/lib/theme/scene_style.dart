// Meterless scene style sheet: layer colours per light condition, surface and light
// direction, plus the shared tone curve for the contact-sheet render.
// Original work, studio (asset-art), 2026-12-05. No photo reference, no real place.
// Copy to apps/meterless/app/lib/theme/ after scripts/new_app.py.
//
// How the builder uses it
// - Archetype ids and the 26-entry list live in assets/levels/scenes.json (game-builder).
//   Each archetype picks one SceneLight, one SurfaceStyle (or none) and one LightDirection.
// - Every layer is a LayerTone: `color` is how the layer looks at the correct exposure
//   (e = 0); `stops` is its scene luminance relative to the frame's mid-grey.
// - Contact sheet at error e (positive = over): for each layer
//     d0 = toneAt(stops), d1 = toneAt(stops + e)
//     shown colour = color with its HSL lightness scaled by d1 / d0 (clamped to 0..1),
//   then, per film latitude [under, over]: if stops + e > kClipStops + (over − 0) the layer is
//   pure white (#FFFFFF); if stops + e < kBlockStops − (−under) it is pure black (#000000).
//   Because brighter layers have higher `stops`, the clipped area grows one layer group per
//   further stop, as the spec requires. All values are const: no allocation in the render loop.
// - Style: muted, flat, realistic. No people, characters, mascots, logos or signs with text.
import 'package:flutter/painting.dart';

/// A layer's colour at correct exposure and its luminance in stops from mid-grey.
class LayerTone {
  const LayerTone(this.color, this.stops);
  final Color color;
  final double stops;
}

/// S-shaped tone curve: (stops from mid-grey, display value 0..1). Interpolate with a
/// monotone cubic (Fritsch–Carlson) or linearly; 0 stops maps to 0.46 (print mid-grey).
const List<(double, double)> kToneCurve = [
  (-6.0, 0.00),
  (-4.5, 0.02),
  (-3.0, 0.07),
  (-2.0, 0.15),
  (-1.0, 0.29),
  (0.0, 0.46),
  (1.0, 0.64),
  (2.0, 0.80),
  (3.0, 0.91),
  (4.5, 0.98),
  (6.0, 1.00),
];

/// A layer whose shifted stops exceed this (plus the film's over-latitude) clips to white.
const double kClipStops = 2.5;

/// A layer whose shifted stops fall below this (minus the film's under-latitude) blocks to black.
const double kBlockStops = -2.5;

/// Sky and ambient layers for one light condition.
class SceneLight {
  const SceneLight({
    required this.skyTop,
    required this.skyHorizon,
    required this.sun,
    required this.buildingLit,
    required this.buildingShade,
    required this.treeCanopy,
    required this.treeShade,
    required this.trunk,
    required this.window,
    required this.lampGlow,
    required this.lampPole,
    required this.castShadow,
  });
  final LayerTone skyTop;
  final LayerTone skyHorizon;
  final LayerTone? sun; // null = no visible sun disc
  final LayerTone buildingLit;
  final LayerTone buildingShade;
  final LayerTone treeCanopy;
  final LayerTone treeShade;
  final LayerTone trunk;
  final LayerTone? window; // lit window panes (null = panes use buildingShade)
  final LayerTone? lampGlow; // street-lamp head and halo (null = lamps unlit)
  final LayerTone lampPole;
  final LayerTone? castShadow; // hard shadow on the ground (null = diffuse light, no cast shadow)
}

abstract final class SceneLights {
  static const clearSun = SceneLight(
    skyTop: LayerTone(Color(0xFF6E97B8), 1.2),
    skyHorizon: LayerTone(Color(0xFFB9CEDC), 1.9),
    sun: LayerTone(Color(0xFFFFF6DC), 4.0),
    buildingLit: LayerTone(Color(0xFFD9CBB3), 1.0),
    buildingShade: LayerTone(Color(0xFF7C7A80), -1.3),
    treeCanopy: LayerTone(Color(0xFF6F8455), -0.4),
    treeShade: LayerTone(Color(0xFF3F4F37), -1.8),
    trunk: LayerTone(Color(0xFF5A4A3E), -1.6),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF4B4D50), -1.4),
    castShadow: LayerTone(Color(0xFF6A6B72), -1.7),
  );

  static const hazy = SceneLight(
    skyTop: LayerTone(Color(0xFF9DB0C0), 1.4),
    skyHorizon: LayerTone(Color(0xFFD3D9DD), 2.0),
    sun: LayerTone(Color(0xFFF7F1E3), 3.2),
    buildingLit: LayerTone(Color(0xFFCFC5B6), 0.8),
    buildingShade: LayerTone(Color(0xFF8A8A8E), -0.9),
    treeCanopy: LayerTone(Color(0xFF75855F), -0.4),
    treeShade: LayerTone(Color(0xFF4D5A45), -1.3),
    trunk: LayerTone(Color(0xFF5F5045), -1.3),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF54565A), -1.1),
    castShadow: LayerTone(Color(0xFF85868C), -1.1),
  );

  static const brightOvercast = SceneLight(
    skyTop: LayerTone(Color(0xFFC9CCCE), 1.8),
    skyHorizon: LayerTone(Color(0xFFDCDDDC), 2.1),
    sun: null,
    buildingLit: LayerTone(Color(0xFFBDB6AC), 0.4),
    buildingShade: LayerTone(Color(0xFF97948F), -0.5),
    treeCanopy: LayerTone(Color(0xFF6D7A5E), -0.6),
    treeShade: LayerTone(Color(0xFF55604A), -1.1),
    trunk: LayerTone(Color(0xFF5E544C), -1.2),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF5A5B5D), -1.0),
    castShadow: null,
  );

  static const heavyOvercast = SceneLight(
    skyTop: LayerTone(Color(0xFF9A9EA2), 1.3),
    skyHorizon: LayerTone(Color(0xFFB4B6B7), 1.6),
    sun: null,
    buildingLit: LayerTone(Color(0xFFA59F97), 0.2),
    buildingShade: LayerTone(Color(0xFF85837F), -0.4),
    treeCanopy: LayerTone(Color(0xFF5E6A52), -0.8),
    treeShade: LayerTone(Color(0xFF4A5242), -1.2),
    trunk: LayerTone(Color(0xFF524A43), -1.3),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF4F5052), -1.1),
    castShadow: null,
  );

  /// Open shade: the subject sits in a building's shadow under a clear sky.
  /// Sky stays clearSun-bright (it is outside the shade), so it clips first when over.
  static const openShade = SceneLight(
    skyTop: LayerTone(Color(0xFF7FA3C2), 3.0),
    skyHorizon: LayerTone(Color(0xFFC4D5E1), 3.4),
    sun: null,
    buildingLit: LayerTone(Color(0xFF9EA6B0), 0.3), // cool, sky-lit wall
    buildingShade: LayerTone(Color(0xFF6F7480), -0.7),
    treeCanopy: LayerTone(Color(0xFF5E7158), -0.7),
    treeShade: LayerTone(Color(0xFF3E4C3E), -1.6),
    trunk: LayerTone(Color(0xFF4E4540), -1.5),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF46494E), -1.3),
    castShadow: null,
  );

  static const goldenHour = SceneLight(
    skyTop: LayerTone(Color(0xFF8C9CB3), 1.0),
    skyHorizon: LayerTone(Color(0xFFE9C49A), 2.2),
    sun: LayerTone(Color(0xFFFFE3B0), 3.8),
    buildingLit: LayerTone(Color(0xFFE0B98C), 0.9),
    buildingShade: LayerTone(Color(0xFF6F6577), -1.5),
    treeCanopy: LayerTone(Color(0xFF8A8450), -0.3),
    treeShade: LayerTone(Color(0xFF3D4236), -2.0),
    trunk: LayerTone(Color(0xFF5B4436), -1.8),
    window: null,
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF43403F), -1.7),
    castShadow: LayerTone(Color(0xFF5E566A), -1.9),
  );

  static const dusk = SceneLight(
    skyTop: LayerTone(Color(0xFF3E4A6B), 0.6),
    skyHorizon: LayerTone(Color(0xFFC08A7C), 1.6),
    sun: null,
    buildingLit: LayerTone(Color(0xFF6E6A78), -0.4),
    buildingShade: LayerTone(Color(0xFF45444F), -1.4),
    treeCanopy: LayerTone(Color(0xFF3A4038), -1.6),
    treeShade: LayerTone(Color(0xFF282C28), -2.4),
    trunk: LayerTone(Color(0xFF2E2A28), -2.3),
    window: LayerTone(Color(0xFFE8C27E), 2.0),
    lampGlow: LayerTone(Color(0xFFF2D49A), 2.8),
    lampPole: LayerTone(Color(0xFF2C2C30), -2.2),
    castShadow: null,
  );

  /// Lit window: an interior lit by a window; the window pane is the brightest layer.
  /// Map layers: skyTop/skyHorizon = view through the pane, buildingLit = wall facing the
  /// window, buildingShade = far wall, treeCanopy = a plant on the sill (no figures, no furniture brands).
  static const litWindow = SceneLight(
    skyTop: LayerTone(Color(0xFFCFD8DE), 3.0),
    skyHorizon: LayerTone(Color(0xFFE6EAEA), 3.3),
    sun: null,
    buildingLit: LayerTone(Color(0xFFCDBFA9), 0.6),
    buildingShade: LayerTone(Color(0xFF6F665C), -1.4),
    treeCanopy: LayerTone(Color(0xFF5F7050), -0.6),
    treeShade: LayerTone(Color(0xFF3B4434), -1.8),
    trunk: LayerTone(Color(0xFF7B6450), -0.9), // sill / pot
    window: LayerTone(Color(0xFFF1F0EA), 3.3),
    lampGlow: null,
    lampPole: LayerTone(Color(0xFF4C4740), -1.6),
    castShadow: LayerTone(
      Color(0xFF7E7568),
      -0.8,
    ), // light patch edge on the floor
  );

  static const nightStreet = SceneLight(
    skyTop: LayerTone(Color(0xFF14171F), -3.5),
    skyHorizon: LayerTone(Color(0xFF2A2A33), -2.6),
    sun: null,
    buildingLit: LayerTone(Color(0xFF7A6C5C), -0.2), // lamp-lit facade
    buildingShade: LayerTone(Color(0xFF2B2A2E), -2.3),
    treeCanopy: LayerTone(Color(0xFF3B4231), -1.4),
    treeShade: LayerTone(Color(0xFF1C2019), -3.0),
    trunk: LayerTone(Color(0xFF262321), -2.8),
    window: LayerTone(Color(0xFFE3B66C), 2.2),
    lampGlow: LayerTone(Color(0xFFF6DFA8), 3.5),
    lampPole: LayerTone(Color(0xFF1E1E21), -2.9),
    castShadow: null,
  );
}

/// Ground layer per surface. `lit` is in sun or flat light, `shade` is under cast shadow.
class SurfaceStyle {
  const SurfaceStyle(this.lit, this.shade, this.detail);
  final LayerTone lit;
  final LayerTone shade;
  final LayerTone detail; // kerb lines, tufts, ripples (thin strokes)
}

abstract final class Surfaces {
  // Snow and sand are only paired with clear sun (EV 16 in the rules table).
  static const snow = SurfaceStyle(
    LayerTone(Color(0xFFF2F4F6), 2.4),
    LayerTone(Color(0xFFA9B6C8), 0.3),
    LayerTone(Color(0xFFD7DEE6), 1.6),
  );
  static const sand = SurfaceStyle(
    LayerTone(Color(0xFFE4D3B0), 1.8),
    LayerTone(Color(0xFFA6957A), -0.2),
    LayerTone(Color(0xFFCDB993), 1.2),
  );
  static const grass = SurfaceStyle(
    LayerTone(Color(0xFF7F9460), -0.3),
    LayerTone(Color(0xFF4C5B3E), -1.6),
    LayerTone(Color(0xFF657A4C), -0.8),
  );
  static const street = SurfaceStyle(
    LayerTone(Color(0xFF9C9A96), 0.0),
    LayerTone(Color(0xFF5F5E5D), -1.6),
    LayerTone(Color(0xFFCFCBC2), 0.9), // painted kerb and lane marks (no text)
  );
  // Night street and dusk use this darker asphalt instead of `street`.
  static const streetNight = SurfaceStyle(
    LayerTone(Color(0xFF4A4744), -1.0), // under a lamp
    LayerTone(Color(0xFF1F1F21), -3.0),
    LayerTone(Color(0xFF6C6862), -0.5),
  );
}

/// How sun direction reshapes the same layers (sunny and hazy skies only).
/// `litShare` = fraction of building/tree faces that take the lit tone;
/// `subjectStopsOffset` is added to every non-sky layer (the rules' side −1 / back −2 is
/// what the player compensates for; this is the visible cue for it);
/// `sunX` = horizontal sun/glow position as a fraction of width (null = behind the viewer).
class LightDirection {
  const LightDirection(
    this.litShare,
    this.subjectStopsOffset,
    this.sunX,
    this.shadowAngleDeg,
  );
  final double litShare;
  final double subjectStopsOffset;
  final double? sunX;
  final double
  shadowAngleDeg; // cast-shadow direction on the ground, 0 = away from viewer

  static const front = LightDirection(0.85, 0.0, null, 0);
  static const side = LightDirection(0.5, -0.3, 0.06, 80);
  static const back = LightDirection(0.12, -0.8, 0.62, 180);
  static const flat = LightDirection(
    1.0,
    0.0,
    null,
    0,
  ); // overcast, shade, night, window
}

/// Layer order, back to front. Scenes may omit layers they do not use.
const List<String> kLayerOrder = [
  'skyTop',
  'skyHorizon',
  'sun',
  'buildingShade',
  'buildingLit',
  'window',
  'ground',
  'castShadow',
  'groundDetail',
  'trunk',
  'treeShade',
  'treeCanopy',
  'lampPole',
  'lampGlow',
];
