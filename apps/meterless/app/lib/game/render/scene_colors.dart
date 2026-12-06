/// Layer colours at an exposure error, through the shared S tone curve
/// [B2]. Computed once per (archetype, error, film) and cached, never in
/// the render loop.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

import '../../theme/scene_style.dart';
import '../engine/exposure.dart';
import '../engine/scenes.dart';
import 'scene_geometry.dart';

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// Display value of the tone curve at [stops] (linear interpolation).
double toneAt(double stops) {
  const c = kToneCurve;
  if (stops <= c.first.$1) return c.first.$2;
  if (stops >= c.last.$1) return c.last.$2;
  for (var i = 1; i < c.length; i++) {
    if (stops <= c[i].$1) {
      final (x0, y0) = c[i - 1];
      final (x1, y1) = c[i];
      return y0 + (y1 - y0) * (stops - x0) / (x1 - x0);
    }
  }
  return c.last.$2;
}

SceneLight sceneLightOf(LightKind l) => switch (l) {
  LightKind.clear => SceneLights.clearSun,
  LightKind.hazy => SceneLights.hazy,
  LightKind.brightOvercast => SceneLights.brightOvercast,
  LightKind.heavyOvercast => SceneLights.heavyOvercast,
  LightKind.openShade => SceneLights.openShade,
  LightKind.goldenHour => SceneLights.goldenHour,
  LightKind.dusk => SceneLights.dusk,
  LightKind.litWindow => SceneLights.litWindow,
  LightKind.nightStreet => SceneLights.nightStreet,
};

SurfaceStyle? surfaceStyleOf(SurfaceKind s) => switch (s) {
  SurfaceKind.none => null,
  SurfaceKind.street => Surfaces.street,
  SurfaceKind.grass => Surfaces.grass,
  SurfaceKind.snow => Surfaces.snow,
  SurfaceKind.sand => Surfaces.sand,
  SurfaceKind.streetNight => Surfaces.streetNight,
};

/// The tone of [layer] in archetype [a] at correct exposure, or null if the
/// scene has no such layer.
LayerTone? toneOf(Archetype a, Layer layer) {
  final l = sceneLightOf(a.light);
  final s = surfaceStyleOf(a.surface);
  return switch (layer) {
    Layer.skyTop => l.skyTop,
    Layer.skyHorizon => l.skyHorizon,
    Layer.sun => l.sun,
    Layer.buildingShade => l.buildingShade,
    Layer.buildingLit => l.buildingLit,
    Layer.window => l.window ?? l.buildingShade,
    Layer.ground => s?.lit ?? l.castShadow,
    Layer.castShadow => s?.shade ?? l.castShadow,
    Layer.groundDetail => s?.detail ?? l.trunk,
    Layer.trunk => l.trunk,
    Layer.treeShade => l.treeShade,
    Layer.treeCanopy => l.treeCanopy,
    Layer.lampPole => l.lampPole,
    Layer.lampGlow => l.lampGlow ?? l.lampPole,
  };
}

/// Scene luminance of [layer] in stops from mid-grey, including the light
/// direction's offset on non-sky layers.
double layerStops(Archetype a, Layer layer) {
  final t = toneOf(a, layer);
  if (t == null) return double.nan;
  final offset = layer.isSky ? 0.0 : lightDirectionOf(a).subjectStopsOffset;
  return t.stops + offset;
}

enum ToneState { normal, clipped, blocked }

/// Stops of clip/block threshold lost per stop past the latitude edge.
const double kClipGrowthPerStop = 2;

/// How a layer renders at error [e] stops on a film with latitude
/// [under]/[over] (positive numbers).
///
/// Inside the latitude nothing clips or blocks (a Keeper is always
/// readable). Past the over edge, layers brighter than
/// `kClipStops − 2 × (stops past the edge)` clip to white, so the clipped
/// area grows with every further stop, brightest layers first; the under
/// edge mirrors this with [kBlockStops].
ToneState toneState(double stops, double e, double under, double over) {
  const eps = 1e-9;
  final pastOver = e - over;
  if (pastOver > eps && stops > kClipStops - kClipGrowthPerStop * pastOver) {
    return ToneState.clipped;
  }
  final pastUnder = -e - under;
  if (pastUnder > eps && stops < kBlockStops + kClipGrowthPerStop * pastUnder) {
    return ToneState.blocked;
  }
  return ToneState.normal;
}

/// Lightness limits for layers that are inside the film's latitude. Only
/// layers past the latitude edge ([ToneState.clipped] / [ToneState.blocked])
/// become pure white or black, so a Keeper always develops readable.
const double kInLatitudeMaxLightness = 0.90;
const double kInLatitudeMinLightness = 0.06;

/// Soft limit: identity for small moves away from [from], approaching
/// [limit] asymptotically and never reaching it.
double _soft(double from, double raw, double limit) {
  final room = limit - from;
  if (room.abs() < 1e-6 || (raw - from) * room <= 0) {
    return raw.clamp(math.min(from, limit), math.max(from, limit));
  }
  return from + room * (1 - math.exp(-(raw - from) / room));
}

/// A layer's colour at error [e] stops, through the shared tone curve.
/// The tone-curve ratio sets how far the layer moves; the move is soft-
/// limited to [kInLatitudeMinLightness]..[kInLatitudeMaxLightness], and
/// colour fades as the layer nears white or black, like a print.
Color shiftedColor(Color base, double stops, double e) {
  if (e == 0) return base;
  final d0 = toneAt(stops);
  final d1 = toneAt(stops + e);
  final hsl = HSLColor.fromColor(base);
  final l0 = hsl.lightness;
  final raw = l0 * d1 / (d0 < 0.01 ? 0.01 : d0);
  final double l;
  final double fade;
  if (raw >= l0) {
    final hi = math.max(l0, kInLatitudeMaxLightness);
    l = _soft(l0, raw, hi);
    fade = hi > l0 ? (l - l0) / (1 - l0) : 0;
  } else {
    final lo = math.min(l0, kInLatitudeMinLightness);
    l = _soft(l0, raw, lo);
    fade = l0 > lo ? (l0 - l) / l0 : 0;
  }
  final sat = hsl.saturation * (1 - 0.6 * fade.clamp(0.0, 1.0));
  return hsl.withLightness(l.clamp(0.0, 1.0)).withSaturation(sat).toColor();
}

/// Colours for every [Layer] (null = layer absent).
class SceneColors {
  const SceneColors(this.byLayer, this.states);
  final List<Color?> byLayer;
  final List<ToneState?> states;

  int count(ToneState s) => states.where((x) => x == s).length;
}

/// Latitude of the eye: the Shoot screen shows the scene as seen, so only
/// extreme highlights clip there.
const double eyeLatitude = 3;

final Map<String, SceneColors> _colorCache = {};

/// Colours of [a] rendered at error [e] stops (positive = over) on a film
/// holding [under]/[over] stops.
SceneColors colorsFor(
  Archetype a, {
  double e = 0,
  double under = eyeLatitude,
  double over = eyeLatitude,
}) {
  final key = '${a.id}|$e|$under|$over';
  return _colorCache.putIfAbsent(key, () {
    final colors = List<Color?>.filled(Layer.values.length, null);
    final states = List<ToneState?>.filled(Layer.values.length, null);
    for (final layer in Layer.values) {
      final t = toneOf(a, layer);
      if (t == null) continue;
      final stops = layerStops(a, layer);
      final st = toneState(stops, e, under, over);
      states[layer.index] = st;
      colors[layer.index] = switch (st) {
        ToneState.clipped => _white,
        ToneState.blocked => _black,
        ToneState.normal => shiftedColor(t.color, stops, e),
      };
    }
    return SceneColors(colors, states);
  });
}

/// Contact-sheet colours for a frame shot [errorThirds] off on [film].
SceneColors developedColors(Archetype a, int errorThirds, Film film) =>
    colorsFor(a, e: errorThirds / 3, under: film.under, over: film.over);

/// What the player sees on the Shoot screen: the scene by eye. A hidden
/// modifier shows as a slightly brighter or darker scene (its only cue).
SceneColors eyeColors(Archetype a, int hiddenThirds) =>
    colorsFor(a, e: hiddenThirds / 3);
