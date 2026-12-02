import 'dart:convert';
import 'dart:io';

import 'package:float_rule/game/level_catalog.dart';
import 'package:float_rule/game/logic/level_data.dart';

LevelData loadLevelFile(int id) => LevelData.fromJson(
  jsonDecode(
    File('assets/levels/level_${id.toString().padLeft(3, '0')}.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>,
);

/// The shipped catalogue, read from disk (no asset bundle needed).
LevelCatalog loadCatalogFromDisk() {
  final index = jsonDecode(
    File('assets/levels/index.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final packs = packsFromIndexJson(index);
  final levels = <LevelData>[];
  for (final p in packs) {
    for (final f in p.levelFiles) {
      levels.add(
        LevelData.fromJson(
          jsonDecode(File('assets/levels/$f').readAsStringSync())
              as Map<String, dynamic>,
        ),
      );
    }
  }
  return LevelCatalog(packs, levels);
}
