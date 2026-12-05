import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/time_format.dart';
import '../platform/device.dart';
import '../storage/app_store.dart';
import '../storage/models.dart';

/// Exposures at least this long get the T−10 s cue.
const Duration warnFrom = Duration(seconds: 30);
const Duration warnBefore = Duration(seconds: 10);

/// No end cue when the end is noticed this late (app was away).
const Duration lateCueLimit = Duration(minutes: 1);

enum FrameState { queued, running, ended }

/// Runs the frame queue against the wall clock. Each running frame stores
/// its end time, so leaving the app and coming back (or a restart) shows the
/// right remainder, or how long ago it ended.
class CountdownController extends ChangeNotifier {
  CountdownController({
    required this.store,
    required this.clock,
    required this.haptics,
    required this.screen,
    this.onFrameCompleted,
    this.tickInterval = const Duration(milliseconds: 100),
  }) {
    _sync();
  }

  final AppStore store;
  final Clock clock;
  final Haptics haptics;
  final ScreenAwake screen;
  final Duration tickInterval;

  /// Called once per frame that reaches 0. Never shows anything itself.
  VoidCallback? onFrameCompleted;

  final Set<String> _warned = {};
  Timer? _timer;
  bool? _screenOn;
  bool _disposed = false;

  List<Frame> get frames => store.frames;

  FrameState stateOf(Frame f, [DateTime? now]) {
    final end = f.endAt;
    if (end == null) return FrameState.queued;
    return end.isAfter(now ?? clock()) ? FrameState.running : FrameState.ended;
  }

  Frame? get running {
    final now = clock();
    return frames
        .where((f) => stateOf(f, now) == FrameState.running)
        .firstOrNull;
  }

  bool get isRunning => running != null;

  /// Time left on a running frame (≤ 0 when ended).
  Duration remaining(Frame f) =>
      f.endAt == null ? Duration.zero : f.endAt!.difference(clock());

  /// How long ago a frame ended.
  Duration endedAgo(Frame f) =>
      f.endAt == null ? Duration.zero : clock().difference(f.endAt!);

  int get completedCount => frames.where((f) => f.completed).length;

  Future<void> start(String id) async {
    if (isRunning) return;
    final f = frames.where((e) => e.id == id).firstOrNull;
    // Refuse anything that cannot be timed (also covers stored data, QA D2).
    if (f == null || !isTimeable(f.seconds)) return;
    _warned.remove(id);
    final ms = (f.seconds * 1000).round();
    await store.saveFrame(
      f.copyWith(
        endAt: clock().add(Duration(milliseconds: ms)),
        completed: false,
      ),
    );
    _sync();
  }

  /// Stops a running frame early: it goes back to the queue.
  Future<void> stop(String id) async {
    final f = frames.where((e) => e.id == id).firstOrNull;
    if (f == null) return;
    _warned.remove(id);
    await store.saveFrame(f.copyWith(clearEnd: true));
    _sync();
  }

  Future<void> setNote(String id, String note) async {
    final f = frames.where((e) => e.id == id).firstOrNull;
    if (f == null) return;
    final n = note.length > maxNoteLength
        ? note.substring(0, maxNoteLength)
        : note;
    await store.saveFrame(f.copyWith(note: n));
  }

  Future<void> remove(String id) async {
    await store.deleteFrame(id);
    _sync();
  }

  /// Checks cues and completion now. Called by the ticker and on resume.
  Future<void> tick() async {
    if (_disposed) return;
    final now = clock();
    for (final f in frames) {
      final end = f.endAt;
      if (end == null || f.completed) continue;
      final left = end.difference(now);
      if (left > Duration.zero) {
        if (f.seconds >= warnFrom.inSeconds &&
            left <= warnBefore &&
            _warned.add(f.id)) {
          unawaited(haptics.cue());
        }
        continue;
      }
      // Reached 0.
      _warned.add(f.id);
      if (-left <= lateCueLimit) unawaited(haptics.cue());
      await store.saveFrame(f.copyWith(completed: true));
      onFrameCompleted?.call();
    }
    _sync(notify: false);
    // Redraw only when time moved (a frozen test clock stays idle).
    if (!_disposed && now != _lastTick) {
      _lastTick = now;
      notifyListeners();
    }
  }

  DateTime? _lastTick;

  /// Starts or stops the ticker and the keep-screen-on flag.
  void _sync({bool notify = true}) {
    if (_disposed) return;
    final now = clock();
    final pending = frames.any((f) => f.endAt != null && !f.completed);
    final on = frames.any((f) => stateOf(f, now) == FrameState.running);
    if (pending && _timer == null) {
      _timer = Timer.periodic(tickInterval, (_) => tick());
    } else if (!pending && _timer != null) {
      _timer!.cancel();
      _timer = null;
    }
    if (_screenOn != on) {
      _screenOn = on;
      unawaited(screen.keepOn(on));
    }
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    if (_screenOn ?? false) unawaited(screen.keepOn(false));
    super.dispose();
  }
}
