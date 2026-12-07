import 'dart:math' as math;
import 'dart:typed_data';

import 'chase.dart';
import 'rules.dart';
import 'tuning.dart';
import 'wind.dart';

enum ChaseState { intro, running, caught, escaped }

/// What Tove is doing. Lane moves and the lunge are timed actions.
enum ToveAction {
  intro,
  run,
  hop,
  vault,
  climb,
  drop,
  lunge,
  recover,
  stumble,
  caught,
}

/// First-60-seconds hints (chase 1 only). The text lives in Strings.
enum Hint { sprint, laundry, vault, lunge }

/// Held buttons. Lane moves and the lunge fire on the press (buffered for
/// [Tuning.inputBuffer]); ◀ / ▶ act while held.
class Controls {
  bool left = false;
  bool right = false;
  bool up = false;
  bool down = false;
  bool lunge = false;

  void clear() {
    left = false;
    right = false;
    up = false;
    down = false;
    lunge = false;
  }
}

/// Sim events, drained by the game each frame (sound, haptics).
abstract final class SimEvent {
  static const int tellStart = 1; // param: TellKind index
  static const int gust = 2;
  static const int hop = 3;
  static const int vault = 4;
  static const int climb = 5;
  static const int drop = 6;
  static const int lunge = 7;
  static const int stumble = 8;
  static const int caught = 9;
  static const int splash = 10;
}

/// One chase. Pure Dart: no Flutter, no Flame, no allocation per step.
/// Runs at a fixed 60 Hz step so the same inputs give the same result on
/// every device. The ticket follows [path], which depends on the seed and
/// time only.
class ChaseSim {
  ChaseSim(this.chase) : plan = WindPlan.forChase(chase) {
    path = TicketPath.compute(plan);
    TicketPath.placeTells(plan, path);
    _scatter = Float32List(chase.obstacles.length)
      ..fillRange(0, chase.obstacles.length, -1);
    _startX = path.xAt(0);
  }

  final Chase chase;
  final WindPlan plan;
  late final TicketPath path;
  final Controls controls = Controls();

  ChaseState state = ChaseState.intro;
  double time = 0;
  double _acc = 0;

  // Tove.
  double x = Tuning.startX;
  int lane = Tuning.street;
  double feetY = Tuning.laneFeet[Tuning.street];
  double speed = 0;
  ToveAction action = ToveAction.intro;
  double actionT = 0;
  int _toLane = 0;
  double _fromY = 0;
  double _toY = 0;
  double _graceUntil = -1;
  double _upBuf = 0, _downBuf = 0, _lungeBuf = 0;
  bool _prevUp = false, _prevDown = false, _prevLunge = false;

  /// Stumbles this chase (stats).
  int stumbles = 0;

  /// When the chase ended (catch or escape).
  double endTime = 0;
  double _caughtX = 0, _caughtY = 0;
  late final double _startX;

  bool secondWindUsed = false;

  /// Pigeon flocks: when they scattered (-1 = still on the street).
  late final Float32List _scatter;

  int _nextTell = 0;
  int _nextGust = 0;

  // History every 0.1 s (Second Wind and the gust-ghost replay).
  static const int historyRate = 10;
  final Float32List histX = Float32List(
    (Tuning.maxSeconds * historyRate).round() + 2,
  );
  final Uint8List histLane = Uint8List(
    (Tuning.maxSeconds * historyRate).round() + 2,
  );
  int histCount = 0;

  // Events.
  final Uint8List _evCode = Uint8List(32);
  final Int16List _evParam = Int16List(32);
  int eventCount = 0;
  int eventCode(int i) => _evCode[i];
  int eventParam(int i) => _evParam[i];
  void clearEvents() => eventCount = 0;
  void _emit(int code, [int param = 0]) {
    if (eventCount >= _evCode.length) return;
    _evCode[eventCount] = code;
    _evParam[eventCount] = param;
    eventCount++;
  }

  bool get finished =>
      state == ChaseState.caught || state == ChaseState.escaped;
  bool get caught => state == ChaseState.caught;

  double get ticketX => caught ? _caughtX : path.xAt(time);
  double get ticketY => caught ? _caughtY : path.yAt(time);

  double get riverDistance => chase.riverX - _startX;

  /// Share of the river distance the ticket still has to go (0..1).
  double get riverLeftFraction =>
      ((chase.riverX - ticketX) / riverDistance).clamp(0.0, 1.0);
  double get riverLeftMetres =>
      math.max(0.0, chase.riverX - ticketX) / Tuning.pxPerMetre;

  /// Centre of the reach ring (lunge_1's reach_hand).
  double get ringX => x + Tuning.reach1X;
  double get ringY => feetY + Tuning.reach1Y;

  /// True distance from the reach ring to the ticket, in metres. The gap
  /// meter shows exactly this.
  double get gapMetres {
    final dx = ticketX - ringX;
    final dy = ticketY - ringY;
    return math.sqrt(dx * dx + dy * dy) / Tuning.pxPerMetre;
  }

  /// The ticket is inside the reach ring right now: the ring glows.
  bool get ringHot =>
      state == ChaseState.running && insideRing(ringX, ringY, ticketX, ticketY);

  int get stars =>
      starsFor(caught: caught, riverLeftFraction: riverLeftFraction);
  int get score => scoreFor(caught: caught, riverLeftMetres: riverLeftMetres);

  /// Tote and hem row: local wind relative to facing, -2..+2.
  int get windRow => plan.windLevel(x, feetY - 12, time);

  bool get onStreetGround =>
      lane == Tuning.street &&
      (action == ToveAction.run ||
          action == ToveAction.lunge ||
          action == ToveAction.recover);

  /// Advances by [dt] seconds in fixed steps.
  void advance(double dt) {
    if (finished) return;
    _acc += dt > 0.25 ? 0.25 : dt;
    while (_acc >= Tuning.step && !finished) {
      _step();
      _acc -= Tuning.step;
    }
  }

  /// Skips the opening flip (spec: skippable).
  void skipIntro() {
    if (state != ChaseState.intro) return;
    while (time < Tuning.introSeconds) {
      _record();
      time += Tuning.step;
    }
    _syncEventCursors();
    _beginRun();
  }

  void _beginRun() {
    state = ChaseState.running;
    action = ToveAction.run;
    actionT = 0;
  }

  void _syncEventCursors() {
    _nextTell = 0;
    _nextGust = 0;
    final g = plan.gusts;
    while (_nextTell < g.length && g[_nextTell].tellStart <= time) {
      _nextTell++;
    }
    while (_nextGust < g.length && g[_nextGust].t0 <= time) {
      _nextGust++;
    }
  }

  void _record() {
    final i = (time * historyRate).floor();
    if (i < 0 || i >= histX.length) return;
    histX[i] = x;
    histLane[i] = lane;
    if (i + 1 > histCount) histCount = i + 1;
  }

  void _step() {
    final g = plan.gusts;
    while (_nextTell < g.length && g[_nextTell].tellStart <= time) {
      _emit(SimEvent.tellStart, g[_nextTell].kind.index);
      _nextTell++;
    }
    while (_nextGust < g.length && g[_nextGust].t0 <= time) {
      _emit(SimEvent.gust);
      _nextGust++;
    }
    _record();
    if (state == ChaseState.intro) {
      time += Tuning.step;
      if (time >= Tuning.introSeconds) _beginRun();
      return;
    }
    _updateTove(Tuning.step);
    if (finished) return;
    time += Tuning.step;
    if (time >= path.escapeTime) {
      state = ChaseState.escaped;
      endTime = time;
      action = ToveAction.recover;
      _emit(SimEvent.splash);
    }
  }

  void _updateTove(double dt) {
    final c = controls;
    if (c.up && !_prevUp) _upBuf = Tuning.inputBuffer;
    if (c.down && !_prevDown) _downBuf = Tuning.inputBuffer;
    if (c.lunge && !_prevLunge) _lungeBuf = Tuning.inputBuffer;
    _prevUp = c.up;
    _prevDown = c.down;
    _prevLunge = c.lunge;

    actionT += dt;
    var carry = 1.0;
    switch (action) {
      case ToveAction.run:
        final target = c.right
            ? Tuning.sprintSpeed
            : (c.left ? 0.0 : Tuning.runSpeed);
        speed = _approach(speed, target, Tuning.accel * dt);
        if (_lungeBuf > 0) {
          _lungeBuf = 0;
          _start(ToveAction.lunge);
          _emit(SimEvent.lunge);
        } else if (_upBuf > 0 && _tryUp()) {
          _upBuf = 0;
        } else if (_downBuf > 0 && lane > Tuning.street) {
          _downBuf = 0;
          _startDrop();
        }
      case ToveAction.hop:
        final p = (actionT / Tuning.hopTime).clamp(0.0, 1.0);
        feetY =
            Tuning.laneFeet[lane] - Tuning.hopHeight * math.sin(math.pi * p);
        if (actionT >= Tuning.hopTime) {
          if (chase.laneAt(lane, x)) {
            _land(lane);
          } else {
            _startDrop();
          }
        }
      case ToveAction.vault:
      case ToveAction.climb:
      case ToveAction.drop:
        carry = Tuning.moveCarry;
        final len = action == ToveAction.vault
            ? Tuning.vaultTime
            : (action == ToveAction.climb ? Tuning.climbTime : Tuning.dropTime);
        final p = (actionT / len).clamp(0.0, 1.0);
        final e = p * p * (3 - 2 * p);
        feetY = _fromY + (_toY - _fromY) * e;
        if (action != ToveAction.drop) feetY -= 6 * math.sin(math.pi * p);
        if (actionT >= len) _land(_toLane);
      case ToveAction.lunge:
        final off = reachOffset(actionT);
        if (off != null &&
            insideRing(x + off.$1, feetY + off.$2, ticketX, ticketY)) {
          _catch();
          return;
        }
        if (actionT >= Tuning.lungeActive) _start(ToveAction.recover);
      case ToveAction.recover:
        speed = _approach(speed, 0, Tuning.accel * 2 * dt);
        if (actionT >= Tuning.lungeRecover) _start(ToveAction.run);
      case ToveAction.stumble:
        speed = 0;
        if (actionT >= Tuning.stumble) _start(ToveAction.run);
      case ToveAction.intro:
      case ToveAction.caught:
        break;
    }
    if (_upBuf > 0) _upBuf -= dt;
    if (_downBuf > 0) _downBuf -= dt;
    if (_lungeBuf > 0) _lungeBuf -= dt;

    x += speed * carry * dt;
    final maxX = chase.riverX - 10;
    if (x > maxX) {
      x = maxX;
      speed = 0;
    }

    // Running off the end of an awning or roof: leap the alley when the
    // lane goes on within one hop at this speed, else drop a lane.
    if (action == ToveAction.run &&
        lane > Tuning.street &&
        !chase.laneAt(lane, x)) {
      if (chase.laneAt(lane, x + speed * Tuning.hopTime - 2)) {
        _start(ToveAction.hop);
        _emit(SimEvent.hop);
      } else {
        _startDrop();
      }
    }
    _obstacles();
  }

  void _start(ToveAction a) {
    action = a;
    actionT = 0;
  }

  void _land(int toLane) {
    lane = toLane;
    feetY = Tuning.laneFeet[lane];
    _start(ToveAction.run);
  }

  /// ▲: post vault at a bollard or crate stack (street), climb to the roof
  /// where a ledge is reachable (awning), else a hop. Lamp posts are never
  /// checked: they are scenery.
  bool _tryUp() {
    if (lane == Tuning.street) {
      final v = chase.vaultNear(x);
      if (v != null) {
        final to = chase.laneAt(Tuning.awning, v.x)
            ? Tuning.awning
            : (chase.laneAt(Tuning.roof, v.x) ? Tuning.roof : -1);
        if (to > 0) {
          // Both hands on the post top (vault_hands anchor).
          x = v.x - Tuning.vaultHandsX;
          _move(ToveAction.vault, to);
          _emit(SimEvent.vault);
          return true;
        }
      }
      _start(ToveAction.hop);
      _emit(SimEvent.hop);
      return true;
    }
    if (lane == Tuning.awning && chase.laneAt(Tuning.roof, x + 4)) {
      _move(ToveAction.climb, Tuning.roof);
      _emit(SimEvent.climb);
      return true;
    }
    return false;
  }

  void _startDrop() {
    var to = lane - 1;
    while (to > Tuning.street && !chase.laneAt(to, x)) {
      to--;
    }
    _move(ToveAction.drop, to);
    _emit(SimEvent.drop);
  }

  void _move(ToveAction a, int toLane) {
    _fromY = feetY;
    _toY = Tuning.laneFeet[toLane];
    _toLane = toLane;
    _start(a);
  }

  void _obstacles() {
    final obs = chase.obstacles;
    for (var i = 0; i < obs.length; i++) {
      final o = obs[i];
      final ox = o.xAt(time);
      final d = ox - x;
      if (o.type == ObstacleType.pigeons) {
        if (_scatter[i] < 0 && d > -6 && d < 28) _scatter[i] = time;
        if (_scatter[i] >= 0 && time - _scatter[i] > 0.25) continue;
      }
      if (!onStreetGround || time < _graceUntil) continue;
      if (d.abs() < o.width / 2 + 3) {
        stumbles++;
        speed = 0;
        _graceUntil = time + Tuning.stumbleGrace;
        _start(ToveAction.stumble);
        _emit(SimEvent.stumble);
        return;
      }
    }
  }

  /// When pigeon flock [i] took off, or -1.
  double scatterTime(int i) => _scatter[i];

  void _catch() {
    _caughtX = path.xAt(time);
    _caughtY = path.yAt(time);
    state = ChaseState.caught;
    endTime = time;
    _start(ToveAction.caught);
    speed = 0;
    _emit(SimEvent.caught);
  }

  static double _approach(double v, double target, double delta) {
    if (v < target) return math.min(target, v + delta);
    return math.max(target, v - delta);
  }

  /// Hint for the first chase, or null.
  Hint? get hint {
    if (!chase.tutorial || state != ChaseState.running) return null;
    if (ringHot && action != ToveAction.lunge) return Hint.lunge;
    final gusts = plan.gusts;
    final first = gusts.isEmpty ? null : gusts.first;
    if (first != null && time >= first.tellStart && time <= first.end) {
      return Hint.laundry;
    }
    if (time < 15) return Hint.sprint;
    if (first != null &&
        time > first.end &&
        time < 45 &&
        lane == Tuning.street &&
        ticketY < Tuning.laneFeet[Tuning.street] - 30) {
      return Hint.vault;
    }
    return null;
  }

  // Second Wind (rewarded, once per attempt).
  bool get canSecondWind => state == ChaseState.escaped && !secondWindUsed;

  /// Resumes 3 s before the escape, on the lane Tove was on.
  bool secondWind() {
    if (!canSecondWind) return false;
    final lastLane = lane;
    final t = math.max(Tuning.introSeconds, endTime - Tuning.secondWindRewind);
    final i = (t * historyRate).floor().clamp(0, histCount - 1);
    time = t;
    _acc = 0;
    x = histX[i];
    lane = chase.laneAt(lastLane, x) ? lastLane : histLane[i];
    feetY = Tuning.laneFeet[lane];
    speed = Tuning.runSpeed;
    secondWindUsed = true;
    _upBuf = _downBuf = _lungeBuf = 0;
    controls.clear();
    _syncEventCursors();
    _beginRun();
    eventCount = 0;
    return true;
  }

  /// Tove's x at time [t] (from the 0.1 s history).
  double toveXAt(double t) {
    if (histCount == 0) return x;
    final i = (t * historyRate).floor().clamp(0, histCount - 1);
    return histX[i];
  }

  /// Gusts whose tell played out off Tove's screen before the chase ended
  /// (the gust-ghost replay marks these).
  List<Gust> missedTells() => [
    for (final g in plan.gusts)
      if (g.tellStart < endTime &&
          (g.tellX - toveXAt(math.max(0, g.tellStart))).abs() >
              Tuning.missedTellDistance)
        g,
  ];
}
