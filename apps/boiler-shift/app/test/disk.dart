import 'dart:io';

import 'package:boiler_shift/game/content.dart';
import 'package:boiler_shift/game/engine/room.dart';

/// The shipped rooms, read from disk (no asset bundle needed).
Content loadContentFromDisk() => Content(
  shifts: [
    for (var i = 1; i <= Content.shiftCount; i++)
      Room.parse(File(Content.shiftPath(i)).readAsStringSync()),
  ],
  overtime: Room.parse(File(Content.overtimePath).readAsStringSync()),
);

final Content diskContent = loadContentFromDisk();
