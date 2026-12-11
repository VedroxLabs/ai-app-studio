/// Every gameplay number in one place (spec "Core loop" and "Games only").
/// World units are field pixels: the play field is 320 x 176 px (40 x 22
/// tiles of 8 px); y grows downwards.
abstract final class Tuning {
  static const double fieldWidth = 320;
  static const double fieldHeight = 176;
  static const double tile = 8;

  /// One metre on the gap meter and the river bar is one tile.
  static const double pxPerMetre = 8;

  /// Fixed simulation step. The ticket path is sampled at the same rate.
  static const double step = 1 / 60;
  static const int stepsPerSecond = 60;

  /// Lane surfaces (feet y): street, awning, roof.
  static const List<double> laneFeet = [160, 112, 64];
  static const int street = 0;
  static const int awning = 1;
  static const int roof = 2;

  // Tove.
  static const double startX = 40;
  static const double runSpeed = 56;
  static const double sprintSpeed = 84;
  static const double accel = 220;

  /// Intro: the ticket flips out of Tove's hand (0-3 s, skippable).
  static const double introSeconds = 3;

  /// Lunge: 0.35 s full-body reach, then 0.5 s recovery (spec).
  static const double lungeActive = 0.35;
  static const double lungeRecover = 0.5;

  /// Lunge frame boundaries from tove.json (0.05 / 0.15 / 0.15 s).
  static const double lungeFrame1 = 0.05;
  static const double lungeFrame2 = 0.20;

  /// Reach ring radius: 1.5 tiles (ui.json reach_ring, r 12 px).
  static const double reachRadius = 12;

  /// reach_hand offsets from the feet anchor (tove.json, feet 12,31).
  static const double reach0X = 5, reach0Y = -12;
  static const double reach1X = 17, reach1Y = -12;
  static const double reach2X = 16, reach2Y = -11;

  /// Stumble on contact: 0.4 s, then a short grace so one obstacle never
  /// trips Tove twice.
  static const double stumble = 0.4;
  static const double stumbleGrace = 1.0;

  /// Moves between lanes.
  static const double vaultTime = 1 / 3; // 4 frames at 12 fps
  static const double climbTime = 0.3;
  static const double dropTime = 0.2;
  static const double hopTime = 0.42;
  static const double hopHeight = 22;

  /// Horizontal speed kept during a vault, climb or drop.
  static const double moveCarry = 0.6;

  /// A vault starts within this distance of a bollard or crate stack.
  static const double vaultReach = 10;

  /// vault_0's vault_hands anchor is 5 px ahead of the feet: Tove snaps so
  /// both hands land on the post top.
  static const double vaultHandsX = 5;

  /// Lane presses are buffered this long.
  static const double inputBuffer = 0.15;

  // Ticket.
  static const double ticketMinY = 24;
  static const double ticketFloorY = 150;
  static const double floorDrag = 0.5;
  static const double ticketW = 12;
  static const double ticketH = 8;

  /// Chimney updraft: lift within this half-width above the roof line.
  static const double updraftHalfWidth = 12;
  static const double updraftLift = 70;

  /// Longest possible chase (path precompute bound).
  static const double maxSeconds = 150;

  /// Stars (spec "Reward economy"): share of the river distance left.
  static const double twoStars = 0.40;
  static const double threeStars = 0.60;

  /// Second Wind resumes this long before the escape.
  static const double secondWindRewind = 3;

  /// A tell counts as missed when it played this far from Tove (off the
  /// visible field).
  static const double missedTellDistance = 160;
}
