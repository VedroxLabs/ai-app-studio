/// Meter transfer and the "No meter?" light list. Pure Dart.
library;

/// Marked meter apertures, f/1.4 to f/32 in ⅓ stops. Maths uses the marked
/// value (the one the user reads off the meter).
const List<double> meterApertures = [
  1.4, 1.6, 1.8, 2, 2.2, 2.5, 2.8, 3.2, 3.5, 4, 4.5, 5, 5.6, 6.3, 7.1, 8, //
  9, 10, 11, 13, 14, 16, 18, 20, 22, 25, 29, 32,
];

/// Marked meter times in ⅓ stops, 1/4000 s to 60 s, as typed labels.
const List<String> meterTimeLabels = [
  '1/4000', '1/3200', '1/2500', '1/2000', '1/1600', '1/1250', '1/1000', //
  '1/800', '1/640', '1/500', '1/400', '1/320', '1/250', '1/200', '1/160',
  '1/125', '1/100', '1/80', '1/60', '1/50', '1/40', '1/30', '1/25', '1/20',
  '1/15', '1/13', '1/10', '1/8', '1/6', '1/5', '1/4', '0.3', '0.4', '0.5',
  '0.6', '0.8', '1', '1.3', '1.6', '2', '2.5', '3', '4', '5', '6', '8', '10',
  '13', '15', '20', '25', '30', '40', '50', '60',
];

const double minMeterSeconds = 1 / 4000;
const double maxMeterSeconds = 60;

/// Parses "1/25", "1/25 s", "0.5", "2", "2s" or "2,5" into seconds.
/// Returns null when the text is not a positive time.
double? parseSeconds(String text) {
  var t = text.trim().toLowerCase().replaceAll(',', '.');
  if (t.endsWith('s')) t = t.substring(0, t.length - 1).trim();
  if (t.isEmpty) return null;
  final slash = t.indexOf('/');
  double? v;
  if (slash >= 0) {
    final a = double.tryParse(t.substring(0, slash).trim());
    final b = double.tryParse(t.substring(slash + 1).trim());
    if (a == null || b == null || b == 0) return null;
    v = a / b;
  } else {
    v = double.tryParse(t);
  }
  if (v == null || v.isNaN || v.isInfinite || v <= 0) return null;
  return v;
}

/// Meter transfer `t_p = t_m × (N / N_m)²`.
double transferTime({
  required double meterSeconds,
  required double meterAperture,
  required double pinholeFNumber,
}) {
  final r = pinholeFNumber / meterAperture;
  return meterSeconds * r * r;
}

/// One row of the plain "No meter? pick light" list (Sunny 16 rule).
/// [aperture] is the rule's aperture at 1/ISO s.
class LightRow {
  const LightRow(this.id, this.aperture);
  final String id;
  final double aperture;

  /// The equivalent meter reading at f/16: time in seconds for [iso].
  double secondsAtF16(int iso) {
    final r = 16 / aperture;
    return (1 / iso) * r * r;
  }
}

/// The six light rows. Labels live in Strings.
const List<LightRow> lightRows = [
  LightRow('snow', 22),
  LightRow('sun', 16),
  LightRow('slightOvercast', 11),
  LightRow('overcast', 8),
  LightRow('heavyOvercast', 5.6),
  LightRow('shade', 4),
];
