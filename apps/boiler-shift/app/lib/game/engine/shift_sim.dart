import 'dart:math';
import 'dart:typed_data';

import 'room.dart';
import 'tuning.dart';

/// What the player is pressing. The gutter buttons write it, the sim reads
/// it once per step. One instance lives for the whole shift.
class Controls {
  bool left = false;
  bool right = false;
  bool up = false;
  bool down = false;
  bool jump = false;
  bool crank = false;

  void clear() {
    left = right = up = down = jump = crank = false;
  }
}

enum ShiftState { running, burst, whistle }

/// Ebba's pose, for the sprite sheet.
enum Pose { idle, run, climb, jump, crank, stagger, hop }

/// Event codes the sim queues for sound and haptics. The queue is a fixed
/// pair of typed arrays, so stepping the sim never allocates.
abstract final class SimEvent {
  static const int crankStart = 1;
  static const int bleed = 2;
  static const int hop = 3;
  static const int scald = 4;
  static const int burst = 5;
  static const int spark = 6;

  /// Param: whistle step 1-10 (one semitone per 10 %).
  static const int whistle = 7;
  static const int shiftEnd = 8;

  /// Overtime only. Param: gauge index.
  static const int gaugeAdded = 9;
}

/// The whole game rule set as plain Dart: gauges, jets, hazards and Ebba's
/// movement. No Flame or Flutter types, so unit tests drive it directly.
///
/// Call [advance] with real frame time; it runs fixed [Tuning.step] steps.
class ShiftSim {
  ShiftSim(this.room)
    : pressure = Float64List(room.gauges.length),
      jetLeft = Float64List(room.gauges.length),
      _whistleStep = Int32List(room.gauges.length),
      sootX = Float64List(room.soot.length),
      sootVx = Float64List(room.soot.length),
      _fuseWasSparking = List<bool>.filled(room.fuses.length, false) {
    reset();
  }

  final Room room;
  final Controls controls = Controls();

  // Gauges.
  final Float64List pressure;

  /// Seconds left on each gauge's bleed jet (0 = off).
  final Float64List jetLeft;
  final Int32List _whistleStep;
  int activeGauges = 0;

  // Soot clouds: left edge x in px and horizontal velocity.
  final Float64List sootX;
  final Float64List sootVx;
  final List<bool> _fuseWasSparking;

  ShiftState state = ShiftState.running;
  double time = 0;
  double peak = 0;
  int bleeds = 0;
  int burstGauge = -1;
  bool spareUsed = false;
  double _lastBleedAt = -100;
  double _accumulator = 0;

  // Ebba. (x = centre, y = feet; y points down.)
  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  int facing = 1;
  bool grounded = true;
  bool onLadder = false;
  bool _climbing = false;
  double _ladderTopY = 0;
  double _ladderBottomY = 0;
  double stagger = 0;
  double _grace = 0;
  double crankT = 0;
  int crankGauge = -1;
  bool _crankLatch = false;
  bool _jumpWasDown = false;
  bool _hopping = false;
  int _ignoreRow = -1;
  Pose pose = Pose.idle;

  /// Seconds in the current pose (animation clock).
  double poseTime = 0;
  int scalds = 0;

  /// Gauge whose jet caused the last scald (-1: another hazard).
  int lastScaldGauge = -1;

  /// The jet Ebba just opened never scalds her: she is immune to it until
  /// she steps out of it (or it stops).
  int _ownJet = -1;

  // Event queue.
  static const int _maxEvents = 64;
  final Int32List _eventCodes = Int32List(_maxEvents);
  final Int32List _eventParams = Int32List(_maxEvents);
  int eventCount = 0;

  int eventCode(int i) => _eventCodes[i];
  int eventParam(int i) => _eventParams[i];
  void clearEvents() => eventCount = 0;

  void _emit(int code, [int param = 0]) {
    if (eventCount >= _maxEvents) return;
    _eventCodes[eventCount] = code;
    _eventParams[eventCount] = param;
    eventCount++;
  }

  void reset() {
    for (var i = 0; i < room.gauges.length; i++) {
      pressure[i] = room.gauges[i].start;
      jetLeft[i] = 0;
      _whistleStep[i] = (room.gauges[i].start / 10).floor();
    }
    activeGauges = room.isOvertime
        ? min(Tuning.overtimeStartGauges, room.gauges.length)
        : room.gauges.length;
    peak = 0;
    for (var i = 0; i < activeGauges; i++) {
      peak = max(peak, pressure[i]);
    }
    for (var i = 0; i < room.soot.length; i++) {
      final s = room.soot[i];
      final x0 = s.x0 * Tuning.tile;
      final x1 = s.x1 * Tuning.tile;
      sootX[i] = x0 + (x1 - x0) * s.phase;
      sootVx[i] = s.speed;
    }
    for (var i = 0; i < _fuseWasSparking.length; i++) {
      _fuseWasSparking[i] = false;
    }
    state = ShiftState.running;
    time = 0;
    bleeds = 0;
    burstGauge = -1;
    spareUsed = false;
    _lastBleedAt = -100;
    _accumulator = 0;
    x = room.spawnX * Tuning.tile + Tuning.tile / 2;
    y = room.spawnRow * Tuning.tile;
    vx = vy = 0;
    facing = 1;
    grounded = true;
    onLadder = false;
    stagger = _grace = crankT = 0;
    crankGauge = -1;
    _crankLatch = _jumpWasDown = _hopping = false;
    _ignoreRow = -1;
    pose = Pose.idle;
    poseTime = 0;
    scalds = 0;
    lastScaldGauge = -1;
    _ownJet = -1;
    controls.clear();
    eventCount = 0;
  }

  bool get finished => state != ShiftState.running;

  /// Shift length reached (always false in Overtime).
  bool get reachedWhistle => state == ShiftState.whistle;

  /// 0..1 progress to the whistle (Overtime: progress to the next gauge).
  double get whistleProgress {
    if (room.isOvertime) {
      if (activeGauges >= room.gauges.length) return 1;
      return (time % Tuning.overtimeAddEvery) / Tuning.overtimeAddEvery;
    }
    return (time / room.seconds).clamp(0, 1);
  }

  /// Runs as many fixed steps as [dt] holds. Returns the steps run.
  int advance(double dt) {
    _accumulator += min(dt, 0.25);
    var n = 0;
    while (_accumulator >= Tuning.step) {
      _accumulator -= Tuning.step;
      step(Tuning.step);
      n++;
    }
    return n;
  }

  /// One fixed step.
  void step(double dt) {
    if (finished) return;
    time += dt;
    _jets(dt);
    _soot(dt);
    _fuses();
    _player(dt);
    _hazards();
    _gauges(dt);
    if (finished) return;
    if (room.isOvertime) {
      final due =
          Tuning.overtimeStartGauges + (time / Tuning.overtimeAddEvery).floor();
      if (activeGauges < min(due, room.gauges.length)) {
        _emit(SimEvent.gaugeAdded, activeGauges);
        activeGauges++;
      }
    } else if (time >= room.seconds - 1e-9) {
      state = ShiftState.whistle;
      _emit(SimEvent.shiftEnd);
    }
  }

  // ------------------------------------------------------------ gauges
  void _gauges(double dt) {
    for (var i = 0; i < activeGauges; i++) {
      var p = pressure[i] + room.gauges[i].rate * dt;
      if (p >= Tuning.burstAt) p = Tuning.burstAt;
      pressure[i] = p;
      if (p > peak) peak = p;
      final stepNow = min(10, (p / 10).floor());
      if (stepNow > _whistleStep[i]) {
        _whistleStep[i] = stepNow;
        if (stepNow >= 1) _emit(SimEvent.whistle, stepNow);
      }
      if (p >= Tuning.burstAt) {
        state = ShiftState.burst;
        burstGauge = i;
        _emit(SimEvent.burst, i);
        return;
      }
    }
  }

  /// A valve only takes a crank once its gauge shows at least this much,
  /// so bleeds (100 points each) cannot be farmed on an empty gauge.
  static const double minBleedPressure = 10;

  void _bleed(int i) {
    pressure[i] = 0;
    _whistleStep[i] = 0;
    jetLeft[i] = Tuning.jetSeconds;
    bleeds++;
    _lastBleedAt = time;
    _ownJet = i;
    _emit(SimEvent.bleed, i);
  }

  /// Spare Gauge (rewarded continue): once per attempt, the burst gauge
  /// goes back to 50 % and the shift runs on.
  bool continueWithSpare() {
    if (state != ShiftState.burst || spareUsed || burstGauge < 0) {
      return false;
    }
    pressure[burstGauge] = Tuning.spareLevel;
    _whistleStep[burstGauge] = (Tuning.spareLevel / 10).floor();
    spareUsed = true;
    burstGauge = -1;
    state = ShiftState.running;
    controls.clear();
    return true;
  }

  // ------------------------------------------------------------ jets
  void _jets(double dt) {
    for (var i = 0; i < jetLeft.length; i++) {
      if (jetLeft[i] > 0) jetLeft[i] = max(0, jetLeft[i] - dt);
    }
  }

  bool ventOn(int i) {
    final v = room.vents[i];
    return (time + v.phase) % v.period < v.on;
  }

  // ------------------------------------------------------------ soot
  void _soot(double dt) {
    for (var i = 0; i < room.soot.length; i++) {
      final s = room.soot[i];
      final x0 = s.x0 * Tuning.tile;
      final x1 = s.x1 * Tuning.tile;
      var nx = sootX[i] + sootVx[i] * dt;
      if (nx <= x0) {
        nx = x0;
        sootVx[i] = s.speed;
      } else if (nx >= x1) {
        nx = x1;
        sootVx[i] = -s.speed;
      }
      sootX[i] = nx;
    }
  }

  // ------------------------------------------------------------ fuses
  /// 0 idle, 1 telegraph, 2 sparking.
  int fusePhase(int i) {
    final f = room.fuses[i];
    final local = (time + f.phase) % f.period;
    if (local >= f.period - Tuning.fuseSpark) return 2;
    if (local >= f.period - Tuning.fuseSpark - Tuning.fuseTelegraph) return 1;
    return 0;
  }

  /// Spark frame 0-2; changes at most [Tuning.maxFlashesPerSecond] times
  /// per second.
  int sparkFrame(int i) {
    final f = room.fuses[i];
    final local = (time + f.phase) % f.period - (f.period - Tuning.fuseSpark);
    if (local < 0) return 0;
    return min(2, (local * Tuning.maxFlashesPerSecond).floor());
  }

  void _fuses() {
    for (var i = 0; i < room.fuses.length; i++) {
      final sparking = fusePhase(i) == 2;
      if (sparking && !_fuseWasSparking[i]) _emit(SimEvent.spark, i);
      _fuseWasSparking[i] = sparking;
    }
  }

  // ------------------------------------------------------------ Ebba
  int get _col => (x / Tuning.tile).floor();

  bool _supportedAt(double px, int row) =>
      room.standableAt(((px - 2) / Tuning.tile).floor(), row) ||
      room.standableAt(((px + 2) / Tuning.tile).floor(), row);

  int get _footRow => (y / Tuning.tile).round();

  /// Index of the gauge whose valve Ebba is standing at, or -1.
  int get valveHere {
    if (!grounded || onLadder) return -1;
    final row = _footRow;
    for (var i = 0; i < activeGauges; i++) {
      final g = room.gauges[i];
      if (g.valveRow != row) continue;
      final cx = g.valveX * Tuning.tile + Tuning.tile / 2;
      // In front of the valve, or in the crank stance beside it.
      final d = (x - cx) * (facing >= 0 ? 1 : -1);
      if (d >= -Tuning.crankStance - 1 && d <= Tuning.valveReach) return i;
    }
    return -1;
  }

  void _setPose(Pose p) {
    if (pose != p) {
      pose = p;
      poseTime = 0;
    }
  }

  void _player(double dt) {
    final c = controls;
    final jumpEdge = c.jump && !_jumpWasDown;
    _jumpWasDown = c.jump;
    poseTime += dt;
    if (_grace > 0) _grace = max(0, _grace - dt);

    if (stagger > 0) {
      stagger = max(0, stagger - dt);
      crankT = 0;
      crankGauge = -1;
      vx = 0;
      if (!onLadder) _fall(dt);
      _setPose(Pose.stagger);
      return;
    }

    // Crank: hold at a valve for 0.6 s. Works only at a valve.
    if (!c.crank) _crankLatch = false;
    final valve = valveHere;
    if (c.crank &&
        !_crankLatch &&
        valve >= 0 &&
        pressure[valve] >= minBleedPressure) {
      if (crankT == 0) _emit(SimEvent.crankStart, valve);
      crankGauge = valve;
      crankT += dt;
      vx = 0;
      // Crank stance: beside the valve, so the open jaw sits on the nut
      // and the turning wheel stays in view (ebba.json crank_wrench_jaw).
      // Take the stance on the side that has catwalk under it; turn round
      // if only the other side does. (Every shipped valve has support on
      // at least one side; the content test checks this.)
      // Take the stance on the side away from the valve's jet, facing the
      // valve; use the other side only if the away side has no catwalk.
      final spec = room.gauges[valve];
      final cx = spec.valveX * Tuning.tile + Tuning.tile / 2;
      final row = _footRow;
      final away = spec.jetDir == JetDir.right ? -1 : 1;
      if (_supportedAt(cx + away * Tuning.crankStance, row)) {
        x = cx + away * Tuning.crankStance;
        facing = -away;
      } else if (_supportedAt(cx - away * Tuning.crankStance, row)) {
        x = cx - away * Tuning.crankStance;
        facing = away;
      } else {
        x = cx;
      }
      _setPose(Pose.crank);
      if (crankT >= Tuning.crankSeconds - 1e-9) {
        _bleed(valve);
        crankT = 0;
        crankGauge = -1;
        _crankLatch = true;
      }
      return;
    }
    crankT = 0;
    crankGauge = -1;

    if (onLadder) {
      _ladder(dt);
      return;
    }

    // Grab a ladder.
    if (c.up || c.down) {
      final col = _col;
      final row = _footRow;
      if (c.up &&
          (room.at(col, (y / Tuning.tile).floor() - 1) == TileChar.ladder ||
              (grounded && room.at(col, row - 1) == TileChar.ladder))) {
        _grabLadder(col);
        _ladder(dt);
        return;
      }
      if (c.down && grounded && room.at(col, row) == TileChar.ladderTop) {
        _grabLadder(col);
        y += 0.5;
        _ladder(dt);
        return;
      }
    }

    // Drop through a hatch.
    if (c.down && grounded) {
      final row = _footRow;
      if (room.at(_col, row) == TileChar.hatch) {
        grounded = false;
        _ignoreRow = row;
        vy = 0;
      }
    }

    final dir = (c.right ? 1 : 0) - (c.left ? 1 : 0);
    if (dir != 0) facing = dir;
    vx = dir * Tuning.runSpeed;
    var belt = 0.0;
    if (grounded) {
      final under = room.at(_col, _footRow);
      if (under == TileChar.beltLeft) belt = -Tuning.beltSpeed;
      if (under == TileChar.beltRight) belt = Tuning.beltSpeed;
    }
    x = (x + (vx + belt) * dt).clamp(
      Tuning.halfWidth,
      Tuning.fieldWidth - Tuning.halfWidth,
    );

    if (grounded && jumpEdge) {
      grounded = false;
      vy = -Tuning.jumpSpeed;
    } else if (grounded && !_supportedAt(x, _footRow)) {
      grounded = false;
      vy = 0;
    }
    if (!grounded) _fall(dt);

    if (!grounded) {
      _setPose(_hopping ? Pose.hop : Pose.jump);
    } else {
      _setPose(dir != 0 ? Pose.run : Pose.idle);
    }
  }

  void _grabLadder(int col) {
    // Find the top (T) of this ladder, then the catwalk at its foot.
    var r = (y / Tuning.tile).floor();
    while (r > 0 && room.at(col, r) != TileChar.ladderTop) {
      r--;
    }
    var b = r + 1;
    while (b < Tuning.rows && !room.standableAt(col, b)) {
      b++;
    }
    _ladderTopY = r * Tuning.tile;
    _ladderBottomY = b * Tuning.tile;
    onLadder = true;
    grounded = false;
    _hopping = false;
    vx = vy = 0;
    x = col * Tuning.tile + Tuning.tile / 2;
  }

  void _ladder(double dt) {
    final c = controls;
    final dir = (c.down ? 1 : 0) - (c.up ? 1 : 0);
    _climbing = dir != 0;
    y += dir * Tuning.climbSpeed * dt;
    if (y <= _ladderTopY) {
      y = _ladderTopY;
      onLadder = false;
      grounded = true;
    } else if (y >= _ladderBottomY) {
      y = _ladderBottomY;
      onLadder = false;
      grounded = true;
    }
    _setPose(onLadder ? Pose.climb : Pose.idle);
  }

  /// True while Ebba moves on a ladder (the climb animation runs).
  bool get climbing => onLadder && _climbing;

  void _fall(double dt) {
    final prevY = y;
    y += vy * dt + 0.5 * Tuning.gravity * dt * dt;
    vy = min(vy + Tuning.gravity * dt, Tuning.maxFallSpeed);
    if (y - Tuning.bodyHeight < 0) {
      y = Tuning.bodyHeight;
      if (vy < 0) vy = 0;
    }
    if (y > prevY) {
      final first = (prevY / Tuning.tile).ceil();
      final last = (y / Tuning.tile).floor();
      for (var r = first; r <= last; r++) {
        if (r == _ignoreRow) continue;
        if (_supportedAt(x, r)) {
          y = r * Tuning.tile;
          vy = 0;
          grounded = true;
          _hopping = false;
          _ignoreRow = -1;
          return;
        }
      }
      if (_ignoreRow >= 0 && y > (_ignoreRow + 1) * Tuning.tile) {
        _ignoreRow = -1;
      }
    }
    if (y > Tuning.fieldHeight) y = Tuning.fieldHeight;
  }

  // ------------------------------------------------------------ hazards
  bool _hits(double l, double t, double r, double b) =>
      x + Tuning.halfWidth > l &&
      x - Tuning.halfWidth < r &&
      y > t &&
      y - Tuning.bodyHeight < b;

  bool _hitsHorizontalJet(int col, int row, JetDir dir, int len) {
    const t = Tuning.tile;
    final top = (row - 1) * t;
    final l = dir == JetDir.right ? (col + 1) * t : (col - len) * t;
    return _hits(l, top, l + len * t, top + t);
  }

  void _hazards() {
    const t = Tuning.tile;
    for (var i = 0; i < room.vents.length; i++) {
      if (!ventOn(i)) continue;
      final v = room.vents[i];
      if (v.dir == JetDir.up) {
        final floor = v.row * t;
        if (!_hits(v.x * t, floor - v.len * t, (v.x + 1) * t, floor)) {
          continue;
        }
        if (!grounded && !onLadder) {
          if (!_hopping) _hop(floor);
        } else {
          _scald();
        }
      } else if (_hitsHorizontalJet(v.x, v.row, v.dir, v.len)) {
        _scald();
      }
    }
    for (var i = 0; i < room.gauges.length; i++) {
      if (jetLeft[i] <= 0) {
        if (_ownJet == i) _ownJet = -1;
        continue;
      }
      final g = room.gauges[i];
      final hit = _hitsHorizontalJet(g.valveX, g.valveRow, g.jetDir, g.jetLen);
      if (_ownJet == i) {
        if (!hit) _ownJet = -1;
        continue;
      }
      if (hit) _scald(gauge: i);
    }
    for (var i = 0; i < room.soot.length; i++) {
      final top = room.soot[i].row * t;
      if (_hits(sootX[i], top, sootX[i] + 2 * t, top + t)) _scald();
    }
    for (var i = 0; i < room.fuses.length; i++) {
      if (fusePhase(i) != 2) continue;
      final f = room.fuses[i];
      final cy = (f.row - 2) * t;
      if (_hits((f.x - 1) * t, cy - t, (f.x + 2) * t, cy + 2 * t)) _scald();
    }
  }

  /// Steam hop: the jet carries Ebba to 3 tiles above a normal jump's apex,
  /// measured from the vent's floor.
  void _hop(double ventFloor) {
    final apex = ventFloor - Tuning.jumpHeight - Tuning.hopExtra;
    if (y <= apex) return;
    vy = -sqrt(2 * Tuning.gravity * (y - apex));
    _hopping = true;
    _setPose(Pose.hop);
    _emit(SimEvent.hop);
  }

  void _scald({int gauge = -1}) {
    if (stagger > 0 || _grace > 0) return;
    scalds++;
    lastScaldGauge = gauge;
    if (!onLadder) {
      // Knocked one tile back, away from where she faces.
      x = (x - facing * Tuning.knockback).clamp(
        Tuning.halfWidth,
        Tuning.fieldWidth - Tuning.halfWidth,
      );
      if (grounded && !_supportedAt(x, _footRow)) {
        grounded = false;
        vy = 0;
      }
    }
    vx = 0;
    stagger = Tuning.staggerSeconds;
    _grace = Tuning.staggerSeconds + Tuning.graceSeconds;
    crankT = 0;
    crankGauge = -1;
    _hopping = false;
    _setPose(Pose.stagger);
    _emit(SimEvent.scald);
  }

  // ------------------------------------------------------------ queries
  /// Nominal speed of steam in a jet, for the velocity audit and the jet
  /// animation. Steam only ever flows sideways or up.
  static const double steamSpeed = 120;

  /// Calls [f] with the velocity of every hazard (everything that is not
  /// Ebba). y points down, so a falling hazard would have vy > 0. None does.
  void forEachHazardVelocity(void Function(double vx, double vy) f) {
    for (var i = 0; i < room.soot.length; i++) {
      f(sootVx[i], 0);
    }
    for (var i = 0; i < room.vents.length; i++) {
      if (!ventOn(i)) continue;
      switch (room.vents[i].dir) {
        case JetDir.up:
          f(0, -steamSpeed);
        case JetDir.left:
          f(-steamSpeed, 0);
        case JetDir.right:
          f(steamSpeed, 0);
      }
    }
    for (var i = 0; i < room.gauges.length; i++) {
      if (jetLeft[i] <= 0) continue;
      f(room.gauges[i].jetDir == JetDir.left ? -steamSpeed : steamSpeed, 0);
    }
    for (var i = 0; i < room.fuses.length; i++) {
      f(0, 0);
    }
  }

  /// The hint to show now, or null.
  String? get hint {
    for (final h in room.hints) {
      if (h.onBleed && time - _lastBleedAt < h.forSeconds) return h.text;
    }
    for (final h in room.hints) {
      if (!h.onBleed && time >= h.at && time < h.until) return h.text;
    }
    return null;
  }
}
