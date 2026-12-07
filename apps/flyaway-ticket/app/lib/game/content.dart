import 'package:flutter/services.dart';

import 'engine/chase.dart';
import 'engine/daily.dart';

/// The 30 chases (assets/levels/chase_01.json ... chase_30.json).
class Content {
  Content({required this.chases}) : assert(chases.length == chaseCount);

  static const int chaseCount = 30;
  static const int perDistrict = 6;

  /// Daily Wind opens after this chase is caught.
  static const int dailyAfter = 6;

  static String chasePath(int id) =>
      'assets/levels/chase_${id.toString().padLeft(2, '0')}.json';

  final List<Chase> chases;

  Chase chase(int id) => chases[id - 1];

  static District districtOf(int id) =>
      District.values[(id - 1) ~/ perDistrict];

  /// Today's Daily Wind: one district, seed = local date.
  Chase daily(DateTime localDate) {
    final d = DailyWind.forDate(localDate);
    return chase(d.layoutId).withSeed(d.seed);
  }

  static Future<Content> load(AssetBundle bundle) async => Content(
    chases: [
      for (var i = 1; i <= chaseCount; i++)
        Chase.parse(await bundle.loadString(chasePath(i))),
    ],
  );
}
