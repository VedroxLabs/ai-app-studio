/// Every number the swing rules use, in one place. Units: field pixels
/// (the play field is 320 x 176) and seconds. Pure Dart, no Flutter.
abstract final class Tuning {
  static const double fieldWidth = 320;
  static const double fieldHeight = 176;

  /// One tile is 8 field pixels; reach is 1.5 tiles of the hands (spec).
  static const double tile = 8;
  static const double reach = 1.5 * tile;

  /// Tower geometry (bridge.png "tower" is 40 x 152).
  static const double towerTop = 16;
  static const double saddleY = towerTop + 4;
  static const double towerWidth = 40;
  static const double towerHeight = 152;

  /// Anchorage block (48 x 40), sitting on the deck past the end tower.
  static const double anchorageTop = 112;
  static const double anchorageGap = 44;

  /// Deck rows.
  static const double deckRailY = 144;
  static const double deckTopY = 152;
  static const double deckTrussY = 160;
  static const double waterY = 168;

  /// HUD staff strip (the only thing drawn over the field): staff row and
  /// a hint row under it.
  static const double hudStaffHeight = 14;
  static const double hudHintHeight = 9;

  /// Hands below this line while airborne: the safety lanyard catches.
  static const double fallLine = 140;

  /// Gravity and speed cap (px/s^2, px/s).
  static const double gravity = 600;
  static const double maxSpeed = 340;

  /// Halvard keeps his swing going by kicking: below this amplitude the
  /// pendulum gets [pumpAccel] rad/s^2 along its motion.
  static const double pumpAmplitude = 1.5;
  static const double pumpAccel = 5;

  /// Shortest grip radius (hands to clamp).
  static const double minRadius = 14;

  /// After a catch the gloves slide down to at least this share of the
  /// cable, at [slideSpeed] px/s.
  static const double slideTo = 0.7;
  static const double slideSpeed = 30;

  /// The swing never winds past this angle (energy is capped).
  static const double maxAngle = 2.4;

  /// Share of the flight speed kept when a cable is caught.
  static const double catchKeep = 0.85;

  /// Launch from the tower ladder.
  static const double launchVx = 150;
  static const double launchVy = -150;

  /// Ladder grip point relative to the start tower centre.
  static const double ladderDx = 14;
  static const double ladderY = 50;

  /// Tuck release: within this many seconds of an apex, speed x [tuckBoost].
  static const double tuckWindow = 0.2;
  static const double tuckBoost = 1.10;
  static const double tuckSeconds = 0.25;

  /// A just-released cable cannot be re-caught for this long.
  static const double regrabDelay = 0.3;

  /// Clean catch window around a beat (after the player's beat offset).
  static const double cleanWindow = 0.090;

  /// Falls: the lanyard pays out, then reels Halvard to his last cable.
  static const double lanyardDrop = 0.4;
  static const double reelSeconds = 2.0;
  static const int fallsAllowed = 2;

  /// Gust tell: pennant and wisps show this long before the gust.
  static const double gustWarn = 1.0;

  /// Cradle hit box half width / height under the main cable.
  static const double cradleHalfW = 11;
  static const double cradleH = 12;
  static const double cradleKnockSeconds = 0.15;

  /// The end tower / anchorage counts as reached this far before its centre.
  static const double finishReach = 14;

  /// Hanger lengths (pitch range). Shortest = highest note.
  static const double minLen = 18;
  static const double maxLen = 66;

  /// Expected hanger length on the main-cable curve: [lenBase] near the
  /// towers plus [lenPerSag] of the local sag; authored offsets stay within
  /// [lenSlack] of it (spec "Span rules").
  static const double lenBase = 22;
  static const double lenPerSag = 0.8;
  static const double lenSlack = 12;

  /// Lowest a hanger foot may hang (keeps every grip above the fall line).
  static const double maxFootY = 128;

  /// Camera: Halvard's hands sit this far from the left edge.
  static const double cameraLead = 120;

  /// Long Span: metres per field pixel for the distance read-out.
  static const double metresPerPx = 0.25;
}
