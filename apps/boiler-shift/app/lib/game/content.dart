import 'package:flutter/services.dart';

import 'engine/room.dart';

/// The 30 shifts and the Overtime room from `assets/levels/`.
class Content {
  Content({required this.shifts, required this.overtime});

  static const int shiftCount = 30;

  /// Overtime unlocks once this shift is cleared.
  static const int overtimeAfter = 10;

  static String shiftPath(int id) =>
      'assets/levels/shift_${id.toString().padLeft(2, '0')}.json';
  static const String overtimePath = 'assets/levels/overtime.json';

  static Future<Content> load(AssetBundle bundle) async {
    final shifts = <Room>[
      for (var i = 1; i <= shiftCount; i++)
        Room.parse(await bundle.loadString(shiftPath(i))),
    ];
    final overtime = Room.parse(await bundle.loadString(overtimePath));
    return Content(shifts: shifts, overtime: overtime);
  }

  final List<Room> shifts;
  final Room overtime;

  Room shift(int id) => shifts[id - 1];
}
