/// State of one roll being shot: dials, exposures, opt-in rewarded uses.
/// Pure Dart; widgets listen through [changes].
library;

import 'package:flutter/foundation.dart';

import 'exposure.dart';
import 'rolls.dart';
import 'scenes.dart';

class FrameResult {
  const FrameResult({
    required this.frame,
    required this.av,
    required this.tv,
    required this.errorThirds,
    required this.grade,
    required this.reshot,
  });

  final FrameSpec frame;
  final int av;
  final int tv;

  /// target − set EV, in thirds (positive = overexposed).
  final int errorThirds;
  final Grade grade;
  final bool reshot;
}

class RollSession {
  RollSession(this.roll, this.frames)
    : _results = List<FrameResult?>.filled(frames.length, null) {
    // Dials park at f/8 1/60, clamped to the camera.
    av = _clampAv(apertureIndex('f/8'));
    tv = _clampTv(shutterIndex('1/60'));
  }

  /// Spot meter uses per roll.
  static const int maxSpot = 2;

  /// Re-shoot uses per roll (campaign and free play only).
  static const int maxReshoot = 1;

  final RollSpec roll;
  final List<FrameSpec> frames;
  final List<FrameResult?> _results;
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  late int av;
  late int tv;
  int index = 0;
  int spotUsed = 0;
  int reshootUsed = 0;
  final Set<int> spotFrames = {};

  Film get film => roll.film;
  Camera get camera => roll.camera;
  int get step => roll.step;
  bool get done => index >= frames.length;
  FrameSpec get current => frames[index];

  int _clampAv(int v) {
    final lo = _ceilTo(camera.minAv, step);
    final hi = camera.maxAv - camera.maxAv % step;
    return (v - v % step).clamp(lo, hi);
  }

  int _clampTv(int v) {
    final lo = _ceilTo(camera.minTv, step);
    final hi = camera.maxTv - camera.maxTv % step;
    return (v - v % step).clamp(lo, hi);
  }

  static int _ceilTo(int v, int step) => (v + step - 1) ~/ step * step;

  bool get canOpenUp => av - step >= camera.minAv;
  bool get canStopDown => av + step <= camera.maxAv;
  bool get canSlower => !camera.fixedShutter && tv - step >= camera.minTv;
  bool get canFaster => !camera.fixedShutter && tv + step <= camera.maxTv;

  /// Moves the aperture dial one step: +1 = smaller aperture (bigger f/).
  bool stepAperture(int dir) {
    final next = av + dir * step;
    if (next < camera.minAv || next > camera.maxAv) return false;
    av = next;
    changes.value++;
    return true;
  }

  /// Moves the shutter dial one step: +1 = faster.
  bool stepShutter(int dir) {
    if (camera.fixedShutter) return false;
    final next = tv + dir * step;
    if (next < camera.minTv || next > camera.maxTv) return false;
    tv = next;
    changes.value++;
    return true;
  }

  /// Sets both dials (clamped to camera and step). For re-shoots and tests.
  void setDials(int newAv, int newTv) {
    av = _clampAv(newAv);
    tv = _clampTv(newTv);
    changes.value++;
  }

  FrameResult _grade(int i, {required bool reshot}) {
    final f = frames[i];
    final e = f.targetThirds(film) - setEv(av, tv);
    return FrameResult(
      frame: f,
      av: av,
      tv: tv,
      errorThirds: e,
      grade: gradeThirds(e, film),
      reshot: reshot,
    );
  }

  /// Presses the shutter on the current frame and advances.
  FrameResult shoot() {
    if (done) throw StateError('roll finished');
    final r = _grade(index, reshot: false);
    _results[index] = r;
    index++;
    changes.value++;
    return r;
  }

  List<FrameResult> get results => [for (final r in _results) r!];

  int get keepers => _results.where((r) => r?.grade.isKeeper ?? false).length;

  int get stars => starsFor(keepers, frames.length);

  // Spot meter: opt-in rewarded, at most [maxSpot] per roll, one per frame.
  bool get canSpot =>
      !done && spotUsed < maxSpot && !spotFrames.contains(index);
  int get spotLeft => maxSpot - spotUsed;
  bool get spotShownHere => spotFrames.contains(index);

  /// Grants the spot reading for the current frame (after a rewarded ad).
  bool grantSpot() {
    if (!canSpot) return false;
    spotUsed++;
    spotFrames.add(index);
    changes.value++;
    return true;
  }

  /// The spot reading: the scene's base EV100, before light direction and
  /// hidden modifiers. Never a recommended setting.
  int get spotEv100 => current.archetype.ev100;

  // Re-shoot: opt-in rewarded, at most [maxReshoot] per roll, campaign and
  // free play only, after the roll is shot.
  bool get reshootAllowed => roll.kind != RollKind.daily;
  bool get canReshoot => reshootAllowed && done && reshootUsed < maxReshoot;

  /// Consumes the re-shoot (after a rewarded ad). The dials go back to the
  /// setting used on that frame.
  bool grantReshoot(int frameIndex) {
    if (!canReshoot) return false;
    if (frameIndex < 0 || frameIndex >= frames.length) return false;
    reshootUsed++;
    final old = _results[frameIndex]!;
    av = old.av;
    tv = old.tv;
    changes.value++;
    return true;
  }

  /// Shoots frame [frameIndex] again with the current dials; tagged re-shot.
  FrameResult applyReshoot(int frameIndex) {
    final r = _grade(frameIndex, reshot: true);
    _results[frameIndex] = r;
    changes.value++;
    return r;
  }
}
