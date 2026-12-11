import 'dart:math' as math;
import 'dart:typed_data';

import 'long_span.dart';
import 'melody.dart';
import 'span.dart';
import 'tuning.dart';

enum SwingState {
  ladder,
  hanging,
  flying,
  falling,
  reeling,
  outOfLanyard,
  done,
}

/// Events the sim raises for sound, haptics and the HUD. Stored in fixed
/// buffers, so a frame never allocates.
abstract final class SimEvent {
  static const int launch = 1;

  /// param: degree | clean << 8 | rated << 9.
  static const int catchNote = 2;
  static const int release = 3;
  static const int tuck = 4;
  static const int fall = 5;
  static const int lanyardCatch = 6;
  static const int reelStart = 7;
  static const int reelEnd = 8;
  static const int cradleHit = 9;
  static const int gustWarn = 10;
  static const int gust = 11;
  static const int beat = 12;
  static const int drumsStart = 13;
  static const int finish = 14;
  static const int outOfLanyard = 15;
}

/// Hints in the HUD strip (spec "First 60 seconds" and the "What's new"
/// column of the difficulty curve).
abstract final class Hints {
  static const String hold = 'Hold to grab';
  static const String letGo = 'Let go at the top of the swing';
  static const String beat = 'Catch on the beat for harmony';
  static const String wind = 'Gusts push you: watch the pennant';
  static const String tuck = 'Let go right at the top to tuck';
  static const String cradle = 'Cradles roll along the main cable';
  static const String fog = 'Fog hides cables: ticks show their notes';
  static const String long = 'How far can you swing?';
}

/// The swing rules for one span: pendulum physics, reach, pitch, the
/// clean-catch window, combo, falls and the finish. Pure Dart.
class SwingSim {
  SwingSim(this.span, {this.beatOffset = 0, this.grower})
    : beatSeconds = span.mode.beatSeconds,
      hx = span.ladderX,
      hy = Tuning.ladderY;

  final Span span;

  /// Player's beat offset in seconds (Settings, -0.1..+0.1).
  final double beatOffset;
  final double beatSeconds;
  final LongSpanGrower? grower;

  SwingState state = SwingState.ladder;
  double time = 0;

  /// Hands position and velocity (field px, px/s).
  double hx;
  double hy;
  double vx = 0;
  double vy = 0;

  /// Pendulum while hanging.
  int cable = -1;
  double radius = 0;
  double theta = 0;
  double omega = 0;

  /// Input: true while the player holds the field.
  bool holding = false;

  /// Index of the last caught cable (-1 = the start ladder).
  int lastCable = -1;
  int _released = -1;
  double _regrab = 0;
  double _knock = 0;
  double _apexAt = -1;
  double tuckLeft = 0;
  double releaseAge = 0;
  double stateAge = 0;

  double _fallFromX = 0;
  double _fallFromY = 0;
  double _reelToX = 0;
  double _reelToY = 0;

  int catches = 0;
  int rated = 0;
  int clean = 0;
  int combo = 0;
  int bestCombo = 0;
  int tucks = 0;

  /// Falls that use up the lanyard, and all falls.
  int falls = 0;
  int fallsTotal = 0;
  bool safetyUsed = false;
  bool reachedEnd = false;
  double maxX = 0;

  /// The run's melody so far.
  final List<NoteEvent> melody = [];

  bool drumsStarted = false;
  int _beat = -1;
  int _gustSeen = -1;
  bool _gustOn = false;

  /// Time of the last beat pulse (for the HUD ring).
  double lastBeatAt = -10;

  /// Time and degree of the last catch (for the pluck overlay).
  double lastCatchAt = -10;
  int lastCatchCable = -1;

  int _near = 0;
  static const int _substeps = 4;

  static const int _maxEvents = 32;
  final Int32List _codes = Int32List(_maxEvents);
  final Int32List _params = Int32List(_maxEvents);
  int eventCount = 0;

  int eventCode(int i) => _codes[i];
  int eventParam(int i) => _params[i];
  void clearEvents() => eventCount = 0;

  void _emit(int code, [int param = 0]) {
    if (eventCount >= _maxEvents) return;
    _codes[eventCount] = code;
    _params[eventCount] = param;
    eventCount++;
  }

  bool get finished =>
      state == SwingState.done || state == SwingState.outOfLanyard;

  int get fallsLeft => math.max(0, Tuning.fallsAllowed - falls);

  double get startX => span.ladderX;

  /// Distance in metres (Long Span read-out).
  int get metres => ((maxX - startX) * Tuning.metresPerPx).floor();

  // ---------------------------------------------------------------- input

  void press() {
    holding = true;
    if (state == SwingState.ladder) {
      _setState(SwingState.flying);
      vx = Tuning.launchVx;
      vy = Tuning.launchVy;
      releaseAge = 0;
      _emit(SimEvent.launch);
    } else if (state == SwingState.flying) {
      _tryGrab();
    }
  }

  void releaseInput() {
    holding = false;
    if (state == SwingState.hanging) _letGo();
  }

  // ------------------------------------------------------------ clean rule

  /// Whether a catch at [t] is clean: null before the beat runs, else true
  /// within ±[Tuning.cleanWindow] of a beat after shifting by [offset].
  static bool? cleanAt(
    double t, {
    required double drumsAt,
    required double beatSeconds,
    double offset = 0,
  }) {
    if (t < drumsAt) return null;
    final adj = t - drumsAt - offset;
    final phase = adj - beatSeconds * (adj / beatSeconds).roundToDouble();
    return phase.abs() <= Tuning.cleanWindow + 1e-9;
  }

  // ----------------------------------------------------------------- tick

  void advance(double dt) {
    if (finished) return;
    if (dt > 0.05) dt = 0.05;
    time += dt;
    stateAge += dt;
    releaseAge += dt;
    if (tuckLeft > 0) tuckLeft -= dt;
    if (_regrab > 0) _regrab -= dt;
    if (_knock > 0) _knock -= dt;
    grower?.extendTo(span, hx + 2 * Tuning.fieldWidth);
    _beats();
    _wind();
    switch (state) {
      case SwingState.ladder:
        break;
      case SwingState.hanging:
      case SwingState.flying:
        // Substeps keep fast flights from skipping past a cable.
        final h = dt / _substeps;
        for (var i = 0; i < _substeps; i++) {
          if (state == SwingState.hanging) {
            _hang(h);
          } else if (state == SwingState.flying) {
            _fly(h);
          } else {
            break;
          }
        }
      case SwingState.falling:
        _fall(dt);
      case SwingState.reeling:
        _reel(dt);
      case SwingState.outOfLanyard:
      case SwingState.done:
        break;
    }
    if (hx > maxX) maxX = hx;
  }

  void _setState(SwingState s) {
    state = s;
    stateAge = 0;
  }

  void _beats() {
    if (time < span.drumsAt) return;
    if (!drumsStarted) {
      drumsStarted = true;
      _emit(SimEvent.drumsStart);
    }
    final b = ((time - span.drumsAt) / beatSeconds).floor();
    if (b > _beat) {
      _beat = b;
      lastBeatAt = span.drumsAt + b * beatSeconds;
      _emit(SimEvent.beat, b);
    }
  }

  void _wind() {
    final w = span.wind;
    if (w == null) return;
    final g = w.gustIndex(time);
    if (w.warning(time) && g != _gustSeen) {
      _gustSeen = g;
      _emit(SimEvent.gustWarn);
    }
    final on = w.gusting(time);
    if (on && !_gustOn) _emit(SimEvent.gust);
    _gustOn = on;
  }

  double get windPush => span.wind?.push(time) ?? 0;

  /// Horizontal sway of a hanger's foot now (px).
  double swayOf(Cable c) {
    final w = span.wind;
    if (w == null) return 0;
    final amp = w.gusting(time) ? w.sway * 2 : w.sway;
    return amp * math.sin(time * 2.6 + c.x * 0.05);
  }

  // -------------------------------------------------------------- hanging

  void _hang(double dt) {
    final c = span.cables[cable];
    final px = c.x;
    final py = c.top;
    final g = Tuning.gravity;
    var r = radius;
    // Gloves slide down a short grip.
    final slideTarget = math.max(Tuning.minRadius, c.len * Tuning.slideTo);
    if (r < slideTarget) {
      final nr = math.min(slideTarget, r + Tuning.slideSpeed * dt);
      omega *= (r / nr) * (r / nr);
      r = nr;
      radius = nr;
    }
    var alpha = -(g / r) * math.sin(theta) + windPush * math.cos(theta) / r;
    final energy =
        0.5 * (r * omega) * (r * omega) + g * r * (1 - math.cos(theta));
    final target = g * r * (1 - math.cos(Tuning.pumpAmplitude));
    if (energy < target) {
      final dir = omega != 0 ? omega.sign : (theta <= 0 ? 1.0 : -1.0);
      alpha += dir * Tuning.pumpAccel;
    }
    final before = omega;
    omega += alpha * dt;
    // Energy cap: never wind past maxAngle.
    final cap = g * r * (1 - math.cos(Tuning.maxAngle));
    final e2 = 0.5 * (r * omega) * (r * omega) + g * r * (1 - math.cos(theta));
    if (e2 > cap) {
      final ke = math.max(0.0, cap - g * r * (1 - math.cos(theta)));
      omega = omega.sign * math.sqrt(2 * ke) / r;
    }
    theta += omega * dt;
    if (before != 0 && omega.sign != before.sign) _apexAt = time;
    hx = px + r * math.sin(theta);
    hy = py + r * math.cos(theta);
    // Cradles roll over the clamp of a held cable; they only knock a
    // rigger in flight.
    if (hx >= span.finishX) _finish();
  }

  /// True when letting go now would be a tuck release (within
  /// [Tuning.tuckWindow] s of an apex of the swing).
  bool get wouldTuck {
    if (state != SwingState.hanging) return false;
    final sinceApex = _apexAt < 0 ? double.infinity : time - _apexAt;
    final alpha = -(Tuning.gravity / radius) * math.sin(theta);
    final toApex = omega * alpha < 0 ? (omega / alpha).abs() : double.infinity;
    return sinceApex <= Tuning.tuckWindow || toApex <= Tuning.tuckWindow;
  }

  /// Velocity Halvard would leave the cable with if he let go now.
  double get releaseVx =>
      radius * omega * math.cos(theta) * (wouldTuck ? Tuning.tuckBoost : 1);
  double get releaseVy =>
      -radius * omega * math.sin(theta) * (wouldTuck ? Tuning.tuckBoost : 1);

  void _letGo() {
    final r = radius;
    final tuck = wouldTuck;
    vx = r * omega * math.cos(theta);
    vy = -r * omega * math.sin(theta);
    _released = cable;
    _regrab = Tuning.regrabDelay;
    releaseAge = 0;
    _setState(SwingState.flying);
    if (tuck) {
      vx *= Tuning.tuckBoost;
      vy *= Tuning.tuckBoost;
      tucks++;
      tuckLeft = Tuning.tuckSeconds;
      _emit(SimEvent.tuck);
    } else {
      _emit(SimEvent.release);
    }
  }

  // --------------------------------------------------------------- flying

  void _fly(double dt) {
    vy += Tuning.gravity * dt;
    vx += windPush * dt;
    final sp2 = vx * vx + vy * vy;
    if (sp2 > Tuning.maxSpeed * Tuning.maxSpeed) {
      final k = Tuning.maxSpeed / math.sqrt(sp2);
      vx *= k;
      vy *= k;
    }
    hx += vx * dt;
    hy += vy * dt;
    if (hx < span.startX + 4) {
      hx = span.startX + 4;
      if (vx < 0) vx = 0;
    }
    if (hy < Tuning.hudStaffHeight) {
      hy = Tuning.hudStaffHeight;
      if (vy < 0) vy = 0;
    }
    if (_knock <= 0 && _hitCradle()) {
      // Bumped: he bounces back and slips; the cable just left is fair
      // game again.
      vx = -0.4 * vx;
      vy = math.max(vy, 40);
      _released = -1;
      _knock = Tuning.cradleKnockSeconds;
      _emit(SimEvent.cradleHit);
    }
    if (hx >= span.finishX && hy < Tuning.fallLine) {
      _finish();
      return;
    }
    if (holding) _tryGrab();
    if (state == SwingState.flying && hy > Tuning.fallLine) _startFall();
  }

  bool _hitCradle() {
    for (final c in span.cradles) {
      final x = c.xAt(time);
      final top = span.mainY(x);
      if ((hx - x).abs() <= Tuning.cradleHalfW &&
          hy >= top - 4 &&
          hy <= top + Tuning.cradleH + 4) {
        return true;
      }
    }
    return false;
  }

  /// Nearest cable within reach of the hands, or -1.
  int cableInReach() {
    final cables = span.cables;
    if (cables.isEmpty) return -1;
    while (_near > 0 && cables[_near].x > hx - 60) {
      _near--;
    }
    while (_near < cables.length - 1 && cables[_near].x < hx - 60) {
      _near++;
    }
    var best = -1;
    var bestD = span.reach;
    for (var i = _near; i < cables.length; i++) {
      final c = cables[i];
      if (c.x > hx + 60) break;
      if (i == _released && _regrab > 0) continue;
      final d = _segDist(c);
      if (d <= bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }

  double _gx = 0;
  double _gy = 0;

  /// Distance from the hands to cable [c]; leaves the closest point in
  /// [_gx], [_gy].
  double _segDist(Cable c) {
    final ax = c.x;
    final ay = c.top;
    final bx = c.x + swayOf(c);
    final by = c.foot;
    final dx = bx - ax;
    final dy = by - ay;
    final l2 = dx * dx + dy * dy;
    var u = l2 == 0 ? 0.0 : ((hx - ax) * dx + (hy - ay) * dy) / l2;
    if (u < 0) u = 0;
    if (u > 1) u = 1;
    _gx = ax + u * dx;
    _gy = ay + u * dy;
    final ex = hx - _gx;
    final ey = hy - _gy;
    return math.sqrt(ex * ex + ey * ey);
  }

  void _tryGrab() {
    if (_knock > 0) return;
    final i = cableInReach();
    if (i < 0) return;
    _grab(i);
  }

  void _grab(int i) {
    final c = span.cables[i];
    _segDist(c);
    final px = c.x;
    final py = c.top;
    var r = math.sqrt((_gx - px) * (_gx - px) + (_gy - py) * (_gy - py));
    r = r.clamp(Tuning.minRadius, math.max(Tuning.minRadius, c.len));
    theta = math.atan2(_gx - px, _gy - py);
    final vt = vx * math.cos(theta) - vy * math.sin(theta);
    final sp = math.sqrt(vx * vx + vy * vy);
    omega = (vt >= 0 ? 1 : -1) * sp * Tuning.catchKeep / r;
    radius = r;
    cable = i;
    lastCable = i;
    hx = px + r * math.sin(theta);
    hy = py + r * math.cos(theta);
    _apexAt = -1;
    _setState(SwingState.hanging);
    _registerCatch(i, c);
  }

  void _registerCatch(int i, Cable c) {
    catches++;
    final ok = cleanAt(
      time,
      drumsAt: span.drumsAt,
      beatSeconds: beatSeconds,
      offset: beatOffset,
    );
    final isClean = ok == true;
    if (ok != null) {
      rated++;
      if (isClean) {
        clean++;
        combo++;
        if (combo > bestCombo) bestCombo = combo;
      } else {
        combo = 0;
      }
    }
    lastCatchAt = time;
    lastCatchCable = i;
    melody.add(NoteEvent(t: time, degree: c.degree, clean: isClean));
    _emit(
      SimEvent.catchNote,
      c.degree | (isClean ? 256 : 0) | (ok != null ? 512 : 0),
    );
  }

  // ---------------------------------------------------------- falls, reel

  void _startFall() {
    _setState(SwingState.falling);
    _fallFromX = hx;
    _fallFromY = hy;
    fallsTotal++;
    if (time >= span.fallGrace) falls++;
    combo = 0;
    melody.add(NoteEvent.rest(time));
    _emit(SimEvent.fall);
  }

  void _fall(double dt) {
    final k = (stateAge / Tuning.lanyardDrop).clamp(0.0, 1.0);
    hx = _fallFromX + vx * 0.15 * k;
    hy = _fallFromY + 10 * math.sin(k * math.pi / 2);
    if (stateAge < Tuning.lanyardDrop) return;
    _emit(SimEvent.lanyardCatch);
    if (falls > Tuning.fallsAllowed) {
      _setState(SwingState.outOfLanyard);
      _emit(SimEvent.outOfLanyard);
    } else {
      _startReel();
    }
  }

  void _startReel() {
    _fallFromX = hx;
    _fallFromY = hy;
    if (lastCable >= 0) {
      final c = span.cables[lastCable];
      final r = math.max(Tuning.minRadius, c.len * Tuning.slideTo);
      _reelToX = c.x;
      _reelToY = c.top + r;
    } else {
      _reelToX = span.ladderX;
      _reelToY = Tuning.ladderY;
    }
    vx = 0;
    vy = 0;
    _setState(SwingState.reeling);
    _emit(SimEvent.reelStart);
  }

  void _reel(double dt) {
    final k = (stateAge / Tuning.reelSeconds).clamp(0.0, 1.0);
    final e = k * k * (3 - 2 * k);
    hx = _fallFromX + (_reelToX - _fallFromX) * e;
    hy = _fallFromY + (_reelToY - _fallFromY) * e;
    if (k < 1) return;
    _emit(SimEvent.reelEnd);
    if (lastCable >= 0) {
      final c = span.cables[lastCable];
      cable = lastCable;
      radius = math.max(Tuning.minRadius, c.len * Tuning.slideTo);
      theta = 0;
      omega = 0;
      _apexAt = -1;
      // He hangs on until the player lets go (press, then release).
      _setState(SwingState.hanging);
    } else {
      _setState(SwingState.ladder);
      hx = span.ladderX;
      hy = Tuning.ladderY;
    }
  }

  /// Safety Line (rewarded): once per attempt after the 3rd fall, continue
  /// from the last cable. Returns false if not allowed.
  bool continueWithSafetyLine() {
    if (state != SwingState.outOfLanyard || safetyUsed) return false;
    safetyUsed = true;
    falls = Tuning.fallsAllowed;
    _startReel();
    return true;
  }

  void _finish() {
    reachedEnd = true;
    _setState(SwingState.done);
    _emit(SimEvent.finish);
  }

  // ----------------------------------------------------------------- hint

  String? get hint {
    switch (span.hint) {
      case 'first':
        if (drumsStarted && clean == 0 && time < span.drumsAt + 20) {
          return Hints.beat;
        }
        if (catches == 0) return Hints.hold;
        if (catches == 1) return Hints.letGo;
        return null;
      case 'wind':
        return time < 8 ? Hints.wind : null;
      case 'tuck':
        return tucks == 0 && time < 20 ? Hints.tuck : null;
      case 'cradle':
        return time < 8 ? Hints.cradle : null;
      case 'fog':
        return time < 8 ? Hints.fog : null;
      case 'long':
        return time < 6 ? Hints.long : null;
    }
    return null;
  }
}
