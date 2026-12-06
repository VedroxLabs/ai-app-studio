import 'package:boiler_shift/game/engine/shift_sim.dart';

/// Plays shift 1 the way its hints teach it (spec "First 60 seconds"):
/// 0-10 s walk ▶ to the valve, 10-20 s hold Crank (then wait out the jet),
/// 20-40 s climb to gauge 2, 40-60 s jump into the floor vent for a steam
/// hop up to gauge 3. Call [drive] before every frame.
class ShiftOneAutopilot {
  int phase = 0;
  final List<String> log = [];

  void _walk(ShiftSim s, double targetX, [double tol = 1.5]) {
    final d = targetX - s.x;
    s.controls.right = d > tol;
    s.controls.left = d < -tol;
  }

  bool _at(ShiftSim s, double x, [double tol = 1.5]) =>
      (s.x - x).abs() <= tol && s.grounded;

  void _next(ShiftSim s, String what) {
    phase++;
    log.add('${s.time.toStringAsFixed(1)} s: $what');
    s.controls.clear();
  }

  void drive(ShiftSim s) {
    final c = s.controls;
    switch (phase) {
      case 0: // read the hint, then walk to valve 1 (column 9)
        if (s.time < 3) return;
        _walk(s, 9 * 8 + 4);
        if (s.valveHere == 0) _next(s, 'at valve 1');
      case 1: // hold Crank
        c.crank = true;
        if (s.bleeds >= 1) _next(s, 'bled gauge 1');
      case 2: // steam blocks the way for 2 s, then go to the ladder
        if (s.jetLeft[0] > 0 || s.time < 20) return;
        _walk(s, 15 * 8 + 4);
        if (_at(s, 15 * 8 + 4, 2.5)) _next(s, 'at the ladder');
      case 3:
        c.up = true;
        if (!s.onLadder && s.grounded && s.y == 16 * 8) {
          _next(s, 'climbed');
        }
      case 4:
        _walk(s, 24 * 8 + 4);
        if (s.valveHere == 1) _next(s, 'at valve 2');
      case 5:
        c.crank = true;
        if (s.bleeds >= 2) _next(s, 'bled gauge 2');
      case 6: // walk beside the floor vent (column 29)
        if (s.time < 40) return;
        _walk(s, 27 * 8 + 4);
        if (_at(s, 27 * 8 + 4)) _next(s, 'beside the vent');
      case 7: // jump in just after the vent opens
        final v = s.room.vents[0];
        final t = (s.time + v.phase) % v.period;
        if (s.ventOn(0) && t < 0.3) {
          c.jump = true;
          c.right = true;
          _next(s, 'jumped');
          c.jump = true;
          c.right = true;
        }
      case 8:
        if (s.x >= 29 * 8 + 4) c.right = false;
        if (s.grounded) {
          c.clear();
          if (s.y == 11 * 8) {
            _next(s, 'steam hop up');
          } else {
            phase = 6; // missed: try again
            log.add('${s.time.toStringAsFixed(1)} s: missed the hop');
          }
        }
      case 9:
        _walk(s, 33 * 8 + 4);
        if (s.valveHere == 2) _next(s, 'at valve 3');
      case 10:
        c.crank = true;
        if (s.bleeds >= 3) _next(s, 'bled gauge 3');
      default:
        c.clear();
    }
  }
}
