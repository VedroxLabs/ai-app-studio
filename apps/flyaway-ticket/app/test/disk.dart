import 'dart:io';

import 'package:flyaway_ticket/game/content.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';

/// The shipped chases, read from disk (no asset bundle needed).
Content loadContentFromDisk() => Content(
  chases: [
    for (var i = 1; i <= Content.chaseCount; i++)
      Chase.parse(File(Content.chasePath(i)).readAsStringSync()),
  ],
);

final Content diskContent = loadContentFromDisk();
