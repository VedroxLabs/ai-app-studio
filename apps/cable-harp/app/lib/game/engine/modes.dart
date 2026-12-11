/// The three scale modes (spec "Difficulty curve"), their tempo and the
/// pre-rendered note files from asset-art (index 0 = lowest note).
enum ScaleMode {
  pentatonic('pen', 'Pentatonic', 92, 48, [0, 2, 4, 7, 9], 15),
  dorian('dor', 'Dorian', 104, 50, [0, 2, 3, 5, 7, 9, 10], 21),
  mixolydian('mix', 'Mixolydian', 116, 55, [0, 2, 4, 5, 7, 9, 10], 21);

  const ScaleMode(
    this.code,
    this.label,
    this.bpm,
    this.rootMidi,
    this.intervals,
    this.noteCount,
  );

  /// File code: pluck_<code>_NN, chord_<code>_NN, loop_<code>.
  final String code;
  final String label;
  final int bpm;

  /// MIDI number of degree 0 (C3, D3, G3).
  final int rootMidi;

  /// Semitones of one octave of the scale.
  final List<int> intervals;

  /// Degrees available (3 octaves).
  final int noteCount;

  double get beatSeconds => 60.0 / bpm;

  static ScaleMode fromCode(String code) {
    for (final m in values) {
      if (m.code == code || m.name == code) return m;
    }
    throw FormatException('unknown mode $code');
  }

  /// MIDI note of [degree] (clamped into range).
  int midi(int degree) {
    final d = degree.clamp(0, noteCount - 1);
    final n = intervals.length;
    return rootMidi + 12 * (d ~/ n) + intervals[d % n];
  }

  /// True when [midiNote] belongs to this mode's scale.
  bool inScale(int midiNote) => intervals.contains((midiNote - rootMidi) % 12);

  String pluckFile(int degree) => 'pluck_${code}_${_two(degree)}.wav';
  String chordFile(int degree) => 'chord_${code}_${_two(degree)}.wav';
  String get loopFile => 'loop_$code.wav';

  /// Whistle files cover C4..F7 (index = MIDI - 60). Melodies are whistled
  /// one octave above their plucks.
  static const int whistleBase = 60;
  static const int whistleCount = 42;
  static int whistleIndex(int midiNote) {
    var m = midiNote + 12;
    while (m < whistleBase) {
      m += 12;
    }
    while (m >= whistleBase + whistleCount) {
      m -= 12;
    }
    return m - whistleBase;
  }

  static String whistleFile(int index) => 'whistle_${_two(index)}.wav';

  static String _two(int i) => i.toString().padLeft(2, '0');
}
