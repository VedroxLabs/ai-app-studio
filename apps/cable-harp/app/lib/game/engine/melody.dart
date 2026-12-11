import 'dart:math' as math;

import 'modes.dart';

/// One event of a run's melody: a caught cable's note (with a chord tone
/// when [clean]) or a rest for a fall.
class NoteEvent {
  const NoteEvent({
    required this.t,
    required this.degree,
    this.clean = false,
    this.rest = false,
  });

  const NoteEvent.rest(this.t) : degree = -1, clean = false, rest = true;

  /// Seconds since the span started.
  final double t;
  final int degree;
  final bool clean;
  final bool rest;

  List<Object> toJson() => [(t * 1000).round(), degree, if (clean) 1 else 0];

  static NoteEvent fromJson(List<dynamic> j) {
    final degree = j[1] as int;
    final t = (j[0] as num) / 1000;
    if (degree < 0) return NoteEvent.rest(t);
    return NoteEvent(t: t, degree: degree, clean: (j[2] as int) == 1);
  }

  @override
  bool operator ==(Object other) =>
      other is NoteEvent &&
      (other.t - t).abs() < 0.0015 &&
      other.degree == degree &&
      other.clean == clean &&
      other.rest == rest;

  @override
  int get hashCode => Object.hash((t * 1000).round(), degree, clean, rest);
}

/// A run's melody. Kept melodies store only these note events (local).
class Melody {
  Melody({
    required this.mode,
    required this.notes,
    required this.name,
    this.spanId = 0,
  });

  final ScaleMode mode;
  final List<NoteEvent> notes;
  String name;
  final int spanId;

  int get noteCount => notes.where((n) => !n.rest).length;

  Map<String, dynamic> toJson() => {
    'mode': mode.code,
    'name': name,
    'span': spanId,
    'notes': [for (final n in notes) n.toJson()],
  };

  static Melody fromJson(Map<String, dynamic> j) => Melody(
    mode: ScaleMode.fromCode(j['mode'] as String),
    name: j['name'] as String,
    spanId: j['span'] as int? ?? 0,
    notes: [for (final n in j['notes'] as List) NoteEvent.fromJson(n as List)],
  );

  /// Playback times: the run's own timing, with long hangs (silences over
  /// [maxGapBeats] beats) shortened to that gap. Order, pitches, chord tones
  /// and rests are the run's exactly.
  List<double> playTimes({double maxGapBeats = 2, double lead = 0.25}) {
    final gap = mode.beatSeconds * maxGapBeats;
    final out = <double>[];
    var at = lead;
    for (var i = 0; i < notes.length; i++) {
      if (i > 0) {
        final dt = notes[i].t - notes[i - 1].t;
        at += dt.clamp(0.08, gap);
      }
      out.add(at);
    }
    return out;
  }

  /// A short generated phrase for the title whistle when no melody exists
  /// yet: a seeded walk on the pentatonic scale (no quoted tune).
  static Melody seeded(int seed, {int length = 8}) {
    final r = math.Random(seed);
    const mode = ScaleMode.pentatonic;
    var d = 5 + r.nextInt(5);
    final notes = <NoteEvent>[];
    var t = 0.0;
    for (var i = 0; i < length; i++) {
      notes.add(NoteEvent(t: t, degree: d));
      final step = [-2, -1, -1, 1, 1, 2, 3][r.nextInt(7)];
      d = (d + step).clamp(3, mode.noteCount - 3);
      t += mode.beatSeconds * (r.nextBool() ? 1 : 0.5);
    }
    return Melody(mode: mode, notes: notes, name: 'PHRASE $seed');
  }
}
