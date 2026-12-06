/// Canonical exposure rules (spec.md "Rules"). Pure Dart.
///
/// All exposure values are integers in thirds of a stop. Aperture index
/// Av 1..9 (f/1.4..f/22) is 3..27, shutter index Tv 0..10 (1 s..1/1000) is
/// 0..30. Set EV = Av + Tv, computed from the index, never from the printed
/// numbers.
library;

const int thirdsPerStop = 3;

/// Printed aperture marks for index 3..27 (thirds).
const List<String> apertureLabels = [
  'f/1.4', 'f/1.6', 'f/1.8', 'f/2', 'f/2.2', 'f/2.5', 'f/2.8', 'f/3.2', //
  'f/3.5', 'f/4', 'f/4.5', 'f/5', 'f/5.6', 'f/6.3', 'f/7.1', 'f/8', //
  'f/9', 'f/10', 'f/11', 'f/13', 'f/14', 'f/16', 'f/18', 'f/20', 'f/22',
];

/// Printed shutter marks for index 0..30 (thirds).
const List<String> shutterLabels = [
  '1 s', '0.8 s', '0.6 s', '1/2', '0.4 s', '0.3 s', '1/4', '1/5', '1/6', //
  '1/8', '1/10', '1/13', '1/15', '1/20', '1/25', '1/30', '1/40', '1/50', //
  '1/60', '1/80', '1/100', '1/125', '1/160', '1/200', '1/250', '1/320', //
  '1/400', '1/500', '1/640', '1/800', '1/1000',
];

const int minAperture = 3; // f/1.4 = Av 1
const int maxAperture = 27; // f/22 = Av 9
const int minShutter = 0; // 1 s = Tv 0
const int maxShutter = 30; // 1/1000 = Tv 10

String apertureLabel(int av) => apertureLabels[av - minAperture];
String shutterLabel(int tv) => shutterLabels[tv];

/// Index of a printed mark, for tests and the coach line.
int apertureIndex(String label) => apertureLabels.indexOf(label) + minAperture;
int shutterIndex(String label) => shutterLabels.indexOf(label);

int setEv(int av, int tv) => av + tv;

/// Fictional films [B4]. Latitude is inclusive, in stops.
enum Film {
  slide100('slide100', 'Slide 100', 100, 0.5, 0.5, 'tight, ½ under / ½ over'),
  colourNeg400(
    'cn400',
    'Colour Neg 400',
    400,
    1,
    2,
    'forgiving, 1 under / 2 over',
  ),
  bw400('bw400', 'B&W 400', 400, 1, 1.5, '1 under / 1½ over'),
  fastBw1600('fastbw1600', 'Fast B&W 1600', 1600, 1, 1, '1 under / 1 over');

  const Film(this.id, this.label, this.iso, this.under, this.over, this.blurb);

  final String id;
  final String label;
  final int iso;

  /// Stops of underexposure the film holds (positive number).
  final double under;

  /// Stops of overexposure the film holds.
  final double over;
  final String blurb;

  /// log2(ISO/100) in thirds.
  int get isoThirds => switch (iso) {
    100 => 0,
    400 => 6,
    1600 => 12,
    _ => throw StateError('unsupported ISO $iso'),
  };

  /// "Colour Neg 400: forgiving, 1 under / 2 over".
  String get card => '$label: $blurb';

  static Film byId(String id) => values.firstWhere(
    (f) => f.id == id,
    orElse: () => throw FormatException('unknown film $id'),
  );
}

/// Generic cameras [B4]. Limits are dial indices in thirds.
enum Camera {
  field('field', 'Field camera', 'full dials', 3, 27, 0, 30),
  box('box', 'Box camera', 'shutter fixed at 1/125', 3, 27, 21, 21),
  folder('folder', 'Old folder', 'shutter tops out at 1/250', 3, 27, 0, 24),
  glass('glass', 'Fast glass', 'f/1.4 to f/4 only', 3, 12, 0, 30);

  const Camera(
    this.id,
    this.label,
    this.blurb,
    this.minAv,
    this.maxAv,
    this.minTv,
    this.maxTv,
  );

  final String id;
  final String label;
  final String blurb;
  final int minAv;
  final int maxAv;
  final int minTv;
  final int maxTv;

  bool get fixedShutter => minTv == maxTv;

  String get card => '$label: $blurb';

  static Camera byId(String id) => values.firstWhere(
    (c) => c.id == id,
    orElse: () => throw FormatException('unknown camera $id'),
  );

  /// Can a set EV of exactly [target] thirds be dialled with dial [step]
  /// (3 = full stops, 1 = thirds)? Dial marks sit on multiples of [step].
  bool canReach(int target, int step) {
    if (target % step != 0) return false;
    return target >= minAv + minTv && target <= maxAv + maxTv;
  }
}

enum Grade {
  perfect('Perfect'),
  keeper('Keeper'),
  miss('Miss');

  const Grade(this.label);
  final String label;

  bool get isKeeper => this != miss;
}

const double _eps = 1e-9;

/// Grades an error of [stops] (positive = overexposed) on [film].
/// Perfect |e| <= ⅓, Keeper within latitude (inclusive), otherwise Miss.
Grade gradeStops(double stops, Film film) {
  if (stops.abs() <= 1 / 3 + _eps) return Grade.perfect;
  if (stops >= -film.under - _eps && stops <= film.over + _eps) {
    return Grade.keeper;
  }
  return Grade.miss;
}

/// Grades an error in thirds.
Grade gradeThirds(int thirds, Film film) => gradeStops(thirds / 3, film);

/// Stars from keepers (Perfect counts as a keeper): ★ >= 50 %,
/// ★★ >= 75 %, ★★★ >= 90 %. Integer maths, so the thresholds are exact.
int starsFor(int keepers, int frames) {
  if (frames <= 0) return 0;
  if (keepers * 100 >= frames * 90) return 3;
  if (keepers * 100 >= frames * 75) return 2;
  if (keepers * 100 >= frames * 50) return 1;
  return 0;
}

const String _minus = '−';

/// "1⅓", "⅔", "2" for a non-negative number of thirds.
String stopsText(int thirds) {
  final whole = thirds ~/ 3;
  final frac = switch (thirds % 3) {
    1 => '⅓',
    2 => '⅔',
    _ => '',
  };
  if (whole == 0) return frac.isEmpty ? '0' : frac;
  return '$whole$frac';
}

/// Contact-sheet tag: "✓" at 0, else "+1⅓" / "−⅔".
String errorTag(int thirds) {
  if (thirds == 0) return '✓';
  return '${thirds > 0 ? '+' : _minus}${stopsText(thirds.abs())}';
}
