import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// One of the 12 bilingual service presets in `assets/presets.json`.
class ServicePreset {
  const ServicePreset({
    required this.key,
    required this.hi,
    required this.en,
    required this.shape,
    required this.usual,
    required this.step,
    required this.unitHi,
    required this.unitEn,
    required this.rate,
    this.freeLeaves = 0,
  });

  factory ServicePreset.fromJson(Map<String, dynamic> j) => ServicePreset(
    key: j['key'] as String,
    hi: j['hi'] as String,
    en: j['en'] as String,
    shape: ServiceShape.values.byName(j['shape'] as String),
    usual: (j['usual'] as num).toDouble(),
    step: (j['step'] as num).toDouble(),
    unitHi: j['unit_hi'] as String,
    unitEn: j['unit_en'] as String,
    rate: (j['rate'] as num).toDouble(),
    freeLeaves: (j['free_leaves'] as num?)?.toInt() ?? 0,
  );

  final String key;
  final String hi;
  final String en;
  final ServiceShape shape;
  final double usual;

  /// −/+ step on the Aaj screen.
  final double step;
  final String unitHi;
  final String unitEn;

  /// Suggested rate, only a starting value for the form.
  final double rate;
  final int freeLeaves;

  String name(bool hindi) => hindi ? hi : en;
  String unit(bool hindi) => hindi ? unitHi : unitEn;

  /// Asset path of the tile glyph (tint with `Image.asset(color:)`).
  String get glyph => 'assets/glyphs/$key.png';

  static const String asset = 'assets/presets.json';

  static Future<List<ServicePreset>> load(AssetBundle bundle) async {
    final raw = await bundle.loadString(asset);
    final list = (jsonDecode(raw) as Map<String, dynamic>)['presets'] as List;
    return [
      for (final p in list) ServicePreset.fromJson(p as Map<String, dynamic>),
    ];
  }
}
