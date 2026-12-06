import 'dart:math';

/// Every rule number from spec.md in one place. Distances are in field
/// pixels (1 tile = 8 px), times in seconds. The y axis points down.
abstract final class Tuning {
  static const int cols = 40;
  static const int rows = 22;
  static const double tile = 8;
  static const double fieldWidth = cols * tile; // 320
  static const double fieldHeight = rows * tile; // 176

  /// Fixed simulation step. The game loop runs the sim in these steps.
  static const double step = 1 / 120;

  // Ebba.
  static const double runSpeed = 48;
  static const double climbSpeed = 36;
  static const double gravity = 600;
  static const double maxFallSpeed = 260;

  /// Height of a normal jump (2.5 tiles).
  static const double jumpHeight = 20;

  /// The steam hop adds 3 tiles to a normal jump (spec "Jets").
  static const double hopExtra = 3 * tile;
  static const double halfWidth = 3;
  static const double bodyHeight = 20;

  /// How far from the valve tile centre Ebba may stand and still crank.
  static const double valveReach = 5;

  /// While cranking, Ebba's centre stands this far from the valve centre
  /// (behind it, against her facing): the sprite's jaw (15, 20) then sits on
  /// the nut and her body leaves the wheel visible.
  static const double crankStance = 7;

  /// Hold Crank this long at a valve to bleed it.
  static const double crankSeconds = 0.6;

  /// A bleed fires the gauge's jet for this long.
  static const double jetSeconds = 2;

  /// Scald: 1-tile knockback and a 1.2 s stagger.
  static const double knockback = tile;
  static const double staggerSeconds = 1.2;

  /// After a stagger Ebba cannot be scalded again for this long, so one
  /// jet never chains scalds.
  static const double graceSeconds = 0.6;

  static const double beltSpeed = 24;

  // Gauges.
  static const double burstAt = 100;

  /// Spare Gauge (rewarded continue) sets the burst gauge to this level.
  static const double spareLevel = 50;

  // Fuse boxes: 0.5 s telegraph, then sparks.
  static const double fuseTelegraph = 0.5;
  static const double fuseSpark = 0.6;

  /// Spark frames change at most this often (spec: <= 3 flashes/s).
  static const int maxFlashesPerSecond = 3;

  // Overtime.
  static const int overtimeStartGauges = 3;
  static const int overtimeMaxGauges = 7;
  static const double overtimeAddEvery = 30;

  // Stars (spec "Reward economy").
  static const double twoStarPeak = 85;
  static const double threeStarPeak = 70;

  /// Initial speed of a normal jump.
  static final double jumpSpeed = sqrt(2 * gravity * jumpHeight);
}
