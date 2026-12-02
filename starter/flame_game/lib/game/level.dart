import 'dart:convert';

import 'package:flutter/services.dart';

/// Level data lives in assets/levels/*.json so content can be counted and
/// audited (spec content quota, originality scorecard).
class Level {
  const Level({
    required this.id,
    required this.name,
    required this.targets,
    required this.timeLimitSeconds,
    required this.targetRadius,
    required this.targetLifetimeSeconds,
  });

  factory Level.fromJson(Map<String, dynamic> json) => Level(
    id: json['id'] as int,
    name: json['name'] as String,
    targets: json['targets'] as int,
    timeLimitSeconds: (json['timeLimitSeconds'] as num).toDouble(),
    targetRadius: (json['targetRadius'] as num).toDouble(),
    targetLifetimeSeconds: (json['targetLifetimeSeconds'] as num).toDouble(),
  );

  final int id;
  final String name;
  final int targets;
  final double timeLimitSeconds;
  final double targetRadius;
  final double targetLifetimeSeconds;

  static Future<List<Level>> loadAll(AssetBundle bundle) async {
    final index = jsonDecode(
      await bundle.loadString('assets/levels/index.json'),
    ) as List<dynamic>;
    final levels = <Level>[];
    for (final file in index) {
      final raw = await bundle.loadString('assets/levels/$file');
      levels.add(Level.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    return levels;
  }
}
