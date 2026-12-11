/// Pinhole geometry. Pure Dart, canonical formulas from spec.md "Rules".
library;

import 'dart:math' as math;

/// Wavelength used by every formula (mm), spec λ = 550 nm.
const double lambdaMm = 0.00055;

/// Valid input ranges (spec "Limits & performance").
const double minFocalMm = 5;
const double maxFocalMm = 500;
const double minHoleMm = 0.05;
const double maxHoleMm = 5;
const double minThicknessMm = 0.01;
const double maxThicknessMm = 1;
const double defaultThicknessMm = 0.05;
const double minConstant = 1.0;
const double maxConstant = 2.5;
const double minCustomSideMm = 5;
const double maxCustomSideMm = 600;

/// Falloff above this (stops) gets the "strong vignetting" warning.
const double strongVignettingStops = 2;

enum ConstantKind {
  rayleigh(1.9),
  petzval(1.56),
  custom(null);

  const ConstantKind(this.fixed);
  final double? fixed;
}

/// A film or paper format: image area in mm.
class FilmFormat {
  const FilmFormat({
    required this.id,
    required this.label,
    this.widthMm,
    this.heightMm,
  });

  factory FilmFormat.fromJson(Map<String, dynamic> j) => FilmFormat(
    id: j['id'] as String,
    label: j['label'] as String,
    widthMm: (j['width_mm'] as num?)?.toDouble(),
    heightMm: (j['height_mm'] as num?)?.toDouble(),
  );

  final String id;
  final String label;

  /// Null for the custom format (the camera stores its own W×H).
  final double? widthMm;
  final double? heightMm;

  bool get isCustom => widthMm == null || heightMm == null;

  static const String customId = 'custom';
}

/// Optimal pinhole diameter `d = c × √(f × λ)` (mm).
double optimalDiameter(double focalMm, double constant) =>
    constant * math.sqrt(focalMm * lambdaMm);

/// f-number `N = f / d` (unrounded).
double fNumber(double focalMm, double diameterMm) => focalMm / diameterMm;

/// Half of the image diagonal (mm).
double halfDiagonal(double widthMm, double heightMm) =>
    math.sqrt(widthMm * widthMm + heightMm * heightMm) / 2;

/// Corner angle θ = atan(halfDiag / f), radians.
double cornerAngle(double focalMm, double widthMm, double heightMm) =>
    math.atan(halfDiagonal(widthMm, heightMm) / focalMm);

/// Diagonal angle of view `2 × atan(halfDiag / f)`, degrees.
double angleOfViewDeg(double focalMm, double widthMm, double heightMm) =>
    2 * cornerAngle(focalMm, widthMm, heightMm) * 180 / math.pi;

/// Corner falloff `−log2(cos⁴θ)` in stops.
double cornerFalloffStops(double focalMm, double widthMm, double heightMm) {
  final c = math.cos(cornerAngle(focalMm, widthMm, heightMm));
  return -math.log(math.pow(c, 4)) / math.ln2;
}

/// The hole's edge cuts the corners when `tan θ ≥ d / thickness`.
bool cutsCorners({
  required double focalMm,
  required double widthMm,
  required double heightMm,
  required double diameterMm,
  required double thicknessMm,
}) => halfDiagonal(widthMm, heightMm) / focalMm >= diameterMm / thicknessMm;

/// Nearest size from [sizes]; ties go to the smaller size.
double nearestDrill(double diameterMm, List<double> sizes) {
  var best = sizes.first;
  for (final s in sizes) {
    if ((s - diameterMm).abs() < (best - diameterMm).abs() - 1e-12) best = s;
  }
  return best;
}

enum HoleMode { design, measured }

enum CoverageWarning { strongVignetting, cutsCorners }

/// Everything the Designer shows for one set of inputs.
class DesignResult {
  const DesignResult({
    required this.optimalDiameterMm,
    required this.diameterMm,
    required this.fNumber,
    required this.angleOfViewDeg,
    required this.falloffStops,
    required this.warnings,
    required this.nearestDrillMm,
    required this.vsOptimalPercent,
  });

  /// From the constant, always.
  final double optimalDiameterMm;

  /// Used for the f-number: optimal (design) or measured.
  final double diameterMm;
  final double fNumber;
  final double angleOfViewDeg;
  final double falloffStops;
  final List<CoverageWarning> warnings;

  /// Nearest drill to the optimal diameter.
  final double nearestDrillMm;

  /// Measured vs optimal, percent (+27 means 27 % larger). Null in design
  /// mode.
  final double? vsOptimalPercent;
}

/// Inputs of a camera design. Shared by the Designer and saved cameras.
class DesignInput {
  const DesignInput({
    required this.focalMm,
    required this.widthMm,
    required this.heightMm,
    required this.constant,
    required this.mode,
    this.measuredMm,
    this.thicknessMm = defaultThicknessMm,
  });

  final double focalMm;
  final double widthMm;
  final double heightMm;
  final double constant;
  final HoleMode mode;
  final double? measuredMm;
  final double thicknessMm;

  DesignResult compute(List<double> drillSizes) {
    final optimal = optimalDiameter(focalMm, constant);
    final measured = mode == HoleMode.measured ? measuredMm : null;
    final d = measured ?? optimal;
    final falloff = cornerFalloffStops(focalMm, widthMm, heightMm);
    return DesignResult(
      optimalDiameterMm: optimal,
      diameterMm: d,
      fNumber: fNumber(focalMm, d),
      angleOfViewDeg: angleOfViewDeg(focalMm, widthMm, heightMm),
      falloffStops: falloff,
      warnings: [
        if (falloff > strongVignettingStops) CoverageWarning.strongVignetting,
        if (cutsCorners(
          focalMm: focalMm,
          widthMm: widthMm,
          heightMm: heightMm,
          diameterMm: d,
          thicknessMm: thicknessMm,
        ))
          CoverageWarning.cutsCorners,
      ],
      nearestDrillMm: nearestDrill(optimal, drillSizes),
      vsOptimalPercent: measured == null
          ? null
          : (measured / optimal - 1) * 100,
    );
  }
}
