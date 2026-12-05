/// The clip-test stopwatch: the only running clock in the app [B1]. It
/// measures a fixer's clearing time; it never counts down.
class ClipStopwatch {
  ClipStopwatch(this._now);

  final Duration Function() _now;
  Duration? _startedAt;
  Duration _held = Duration.zero;

  bool get running => _startedAt != null;

  Duration get elapsed {
    final s = _startedAt;
    return s == null ? _held : _held + (_now() - s);
  }

  /// Elapsed time in whole tenths of a second (truncated, so the shown value
  /// is never ahead of real time and at most 0.1 s behind).
  int get tenths => elapsed.inMilliseconds ~/ 100;

  void start() {
    if (running) return;
    _startedAt = _now();
  }

  void stop() {
    final s = _startedAt;
    if (s == null) return;
    _held += _now() - s;
    _startedAt = null;
  }

  void clear() {
    _startedAt = null;
    _held = Duration.zero;
  }
}
