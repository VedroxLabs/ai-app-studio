import 'dart:convert';

import 'package:flutter/services.dart';

import 'logic/level_data.dart';

/// All packs and levels, loaded from `assets/levels/index.json`.
class LevelCatalog {
  LevelCatalog(this.packs, List<LevelData> levels)
    : levels = List.unmodifiable(levels..sort((a, b) => a.id - b.id));

  final List<PackInfo> packs;
  final List<LevelData> levels;

  static Future<LevelCatalog> load(AssetBundle bundle) async {
    final index = jsonDecode(
      await bundle.loadString('assets/levels/index.json'),
    ) as Map<String, dynamic>;
    final packs = packsFromIndexJson(index);
    final levels = <LevelData>[];
    for (final pack in packs) {
      for (final file in pack.levelFiles) {
        final raw = await bundle.loadString('assets/levels/$file');
        levels.add(LevelData.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      }
    }
    return LevelCatalog(packs, levels);
  }

  LevelData? byId(int id) {
    for (final l in levels) {
      if (l.id == id) return l;
    }
    return null;
  }

  PackInfo packOf(LevelData level) =>
      packs.firstWhere((p) => p.id == level.pack);

  List<LevelData> levelsIn(PackInfo pack) => [
    for (final l in levels)
      if (l.pack == pack.id) l,
  ];

  int maxStarsIn(PackInfo pack) => levelsIn(pack).length * 3;
}
