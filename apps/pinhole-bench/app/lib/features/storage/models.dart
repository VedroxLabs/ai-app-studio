import '../engine/optics.dart';
import '../engine/reciprocity.dart';

/// Limits (spec "Limits & performance").
const int maxCameras = 30;
const int maxFilms = 50;
const int maxSolarCards = 50;
const int maxFrames = 36;
const int maxNoteLength = 120;
const int maxNameLength = 40;
const int minIso = 1;
const int maxIso = 12800;

double _d(Object? v) => (v as num).toDouble();
double? _dn(Object? v) => (v as num?)?.toDouble();
DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);

/// A saved pinhole camera.
class Camera {
  const Camera({
    required this.id,
    required this.name,
    required this.focalMm,
    required this.formatId,
    required this.widthMm,
    required this.heightMm,
    required this.constantKind,
    required this.constant,
    required this.mode,
    this.measuredMm,
    this.thicknessMm = defaultThicknessMm,
  });

  final String id;
  final String name;
  final double focalMm;
  final String formatId;

  /// Image area actually used (the format's, or custom W×H).
  final double widthMm;
  final double heightMm;
  final ConstantKind constantKind;
  final double constant;
  final HoleMode mode;
  final double? measuredMm;
  final double thicknessMm;

  DesignInput get input => DesignInput(
    focalMm: focalMm,
    widthMm: widthMm,
    heightMm: heightMm,
    constant: constant,
    mode: mode,
    measuredMm: measuredMm,
    thicknessMm: thicknessMm,
  );

  /// The diameter used for exposure: measured when measured, else optimal.
  double get diameterMm => mode == HoleMode.measured && measuredMm != null
      ? measuredMm!
      : optimalDiameter(focalMm, constant);

  /// Unrounded f-number used by every exposure.
  double get fNumberValue => fNumber(focalMm, diameterMm);

  Camera copyWith({String? id, String? name}) => Camera(
    id: id ?? this.id,
    name: name ?? this.name,
    focalMm: focalMm,
    formatId: formatId,
    widthMm: widthMm,
    heightMm: heightMm,
    constantKind: constantKind,
    constant: constant,
    mode: mode,
    measuredMm: measuredMm,
    thicknessMm: thicknessMm,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'f': focalMm,
    'format': formatId,
    'w': widthMm,
    'h': heightMm,
    'ck': constantKind.name,
    'c': constant,
    'mode': mode.name,
    if (measuredMm != null) 'measured': measuredMm,
    't': thicknessMm,
  };

  static Camera fromJson(Map<String, dynamic> j) => Camera(
    id: j['id'] as String,
    name: j['name'] as String,
    focalMm: _d(j['f']),
    formatId: j['format'] as String,
    widthMm: _d(j['w']),
    heightMm: _d(j['h']),
    constantKind: ConstantKind.values.byName(j['ck'] as String),
    constant: _d(j['c']),
    mode: HoleMode.values.byName(j['mode'] as String),
    measuredMm: _dn(j['measured']),
    thicknessMm: _d(j['t']),
  );
}

/// A film the user typed in. Nothing is bundled.
class Film {
  const Film({
    required this.id,
    required this.name,
    required this.iso,
    required this.reciprocity,
  });

  final String id;
  final String name;
  final int iso;
  final Reciprocity reciprocity;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iso': iso,
    'r': reciprocity.toJson(),
  };

  static Film fromJson(Map<String, dynamic> j) => Film(
    id: j['id'] as String,
    name: j['name'] as String,
    iso: (j['iso'] as num).toInt(),
    reciprocity: Reciprocity.fromJson(j['r'] as Map<String, dynamic>),
  );
}

/// One frame in the countdown queue.
class Frame {
  const Frame({
    required this.id,
    required this.cameraName,
    required this.filmName,
    required this.seconds,
    this.note = '',
    this.endAt,
    this.completed = false,
  });

  final String id;
  final String cameraName;

  /// Empty when no film was picked.
  final String filmName;

  /// Corrected exposure time.
  final double seconds;
  final String note;

  /// Wall-clock end of the running exposure. Null when not started.
  final DateTime? endAt;

  /// Reached 0 at least once (counted for the interstitial).
  final bool completed;

  Frame copyWith({
    String? note,
    DateTime? endAt,
    bool clearEnd = false,
    bool? completed,
  }) => Frame(
    id: id,
    cameraName: cameraName,
    filmName: filmName,
    seconds: seconds,
    note: note ?? this.note,
    endAt: clearEnd ? null : (endAt ?? this.endAt),
    completed: completed ?? this.completed,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'camera': cameraName,
    'film': filmName,
    's': seconds,
    'note': note,
    if (endAt != null) 'end': endAt!.toUtc().toIso8601String(),
    'done': completed,
  };

  static Frame fromJson(Map<String, dynamic> j) => Frame(
    id: j['id'] as String,
    cameraName: j['camera'] as String,
    filmName: j['film'] as String? ?? '',
    seconds: _d(j['s']),
    note: j['note'] as String? ?? '',
    endAt: _date(j['end'])?.toLocal(),
    completed: j['done'] as bool? ?? false,
  );
}

/// A solargraphy (very long exposure) log card.
class SolarCard {
  const SolarCard({
    required this.id,
    required this.label,
    required this.start,
    this.place = '',
    this.end,
    this.reminder = false,
    this.note = '',
  });

  final String id;
  final String label;
  final DateTime start;

  /// Typed text only. No GPS.
  final String place;
  final DateTime? end;
  final bool reminder;
  final String note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'start': _day(start),
    'place': place,
    if (end != null) 'end': _day(end!),
    'reminder': reminder,
    'note': note,
  };

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static SolarCard fromJson(Map<String, dynamic> j) => SolarCard(
    id: j['id'] as String,
    label: j['label'] as String,
    start: DateTime.parse(j['start'] as String),
    place: j['place'] as String? ?? '',
    end: _date(j['end']),
    reminder: j['reminder'] as bool? ?? false,
    note: j['note'] as String? ?? '',
  );
}
