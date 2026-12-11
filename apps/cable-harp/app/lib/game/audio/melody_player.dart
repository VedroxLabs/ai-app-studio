import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/melody.dart';
import '../engine/modes.dart';
import 'game_audio.dart';

/// Plays a melody's note events back (replay on the Melody card and in
/// the library, and the title whistle). [current] is the index of the
/// note sounding now (-1 when idle), for highlighting the score.
class MelodyPlayer {
  MelodyPlayer(this.audio);

  final GameAudio audio;
  final ValueNotifier<int> current = ValueNotifier<int>(-1);
  final List<Timer> _timers = [];

  bool get playing => current.value >= 0 || _timers.isNotEmpty;

  /// Plays [m] as plucks (with chord tones on clean notes) or, with
  /// [whistled], on the title whistle one octave up.
  void play(Melody m, {bool whistled = false, double delay = 0}) {
    stop();
    final times = m.playTimes();
    for (var i = 0; i < m.notes.length; i++) {
      final n = m.notes[i];
      final at = Duration(milliseconds: ((delay + times[i]) * 1000).round());
      _timers.add(
        Timer(at, () {
          current.value = i;
          if (n.rest) return;
          if (whistled) {
            audio.whistle(ScaleMode.whistleIndex(m.mode.midi(n.degree)));
          } else {
            audio.pluck(m.mode, n.degree, chord: n.clean);
          }
        }),
      );
    }
    final end = m.notes.isEmpty ? delay : delay + times.last + 0.5;
    _timers.add(
      Timer(Duration(milliseconds: (end * 1000).round()), () {
        _timers.clear();
        current.value = -1;
      }),
    );
  }

  void stop() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    current.value = -1;
  }

  void dispose() {
    stop();
    current.dispose();
  }
}
