/// A saved design: bands, palette, gauge and the chosen count. Pure Dart.
library;

import 'band.dart';
import 'gauge.dart';
import 'limits.dart';
import 'palette.dart';
import 'solver.dart';

enum TargetMode { stitches, circumference }

class Design {
  Design({
    required this.id,
    required this.name,
    required List<Band> bands,
    List<int> palette = defaultPalette,
    this.targetMode = TargetMode.stitches,
    this.targetSts = 160,
    this.circumferenceCm = 56,
    this.stsPer10 = 22,
    this.rowsPer10 = 28,
    this.chosenCount,
    this.updated = 0,
  }) : bands = List.unmodifiable(bands),
       palette = List.unmodifiable(palette);

  final String id;
  final String name;
  final List<Band> bands;

  /// 2–4 indexes into [swatchArgb]. Index 0 is the background.
  final List<int> palette;
  final TargetMode targetMode;
  final int targetSts;
  final double circumferenceCm;
  final double stsPer10;
  final double rowsPer10;
  final int? chosenCount;

  /// Milliseconds since epoch of the last change.
  final int updated;

  Design copyWith({
    String? id,
    String? name,
    List<Band>? bands,
    List<int>? palette,
    TargetMode? targetMode,
    int? targetSts,
    double? circumferenceCm,
    double? stsPer10,
    double? rowsPer10,
    int? Function()? chosenCount,
    int? updated,
  }) => Design(
    id: id ?? this.id,
    name: name ?? this.name,
    bands: bands ?? this.bands,
    palette: palette ?? this.palette,
    targetMode: targetMode ?? this.targetMode,
    targetSts: targetSts ?? this.targetSts,
    circumferenceCm: circumferenceCm ?? this.circumferenceCm,
    stsPer10: stsPer10 ?? this.stsPer10,
    rowsPer10: rowsPer10 ?? this.rowsPer10,
    chosenCount: chosenCount != null ? chosenCount() : this.chosenCount,
    updated: updated ?? this.updated,
  );

  /// The target T in stitches.
  int get target => targetMode == TargetMode.stitches
      ? targetSts
      : targetFromCircumference(circumferenceCm, stsPer10);

  /// Seam view cell width ÷ height.
  double get aspect => cellAspect(stsPer10: stsPer10, rowsPer10: rowsPer10);

  int get totalRows => bands.fold(0, (sum, b) => sum + b.rows);

  List<SolverBand> get solverBands => [
    for (final b in bands) SolverBand(b.width, filler: b.filler),
  ];

  /// Null when the target is out of range or there are no bands.
  SolveResult? solveTarget() {
    final t = target;
    if (bands.isEmpty || t < minTarget || t > maxTarget) return null;
    return solve(solverBands, t);
  }

  /// The count the Seam view draws: the chosen count, or else the solver's
  /// best usable count.
  int? get seamCount {
    final chosen = chosenCount;
    if (chosen != null && isUsableCount(chosen)) return chosen;
    final r = solveTarget();
    if (r == null) return null;
    for (final o in r.results) {
      if (isUsableCount(o.count)) return o.count;
    }
    return null;
  }

  /// Bands (indexes) that do not divide [count] and are not seam fillers.
  List<int> breakingBands(int count) => [
    for (var i = 0; i < bands.length; i++)
      if (!bands[i].filler && count % bands[i].width != 0) i,
  ];

  Design withBand(int index, Band band) =>
      copyWith(bands: [...bands]..[index] = band);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'bands': [for (final b in bands) b.toJson()],
    'palette': palette,
    'targetMode': targetMode.name,
    'targetSts': targetSts,
    'circumferenceCm': circumferenceCm,
    'stsPer10': stsPer10,
    'rowsPer10': rowsPer10,
    'chosenCount': chosenCount,
    'updated': updated,
  };

  /// Null for malformed data. Out-of-range values are clamped back into the
  /// spec limits so a damaged file never produces an unusable design.
  static Design? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final rawBands = json['bands'];
    final rawPalette = json['palette'];
    if (id is! String || name is! String || rawBands is! List) return null;
    final bands = <Band>[];
    for (final b in rawBands.take(maxBands)) {
      final band = Band.tryFromJson(b);
      if (band != null) bands.add(band);
    }
    if (bands.isEmpty) return null;
    final palette = <int>[];
    if (rawPalette is List) {
      for (final p in rawPalette.take(maxPaletteColours)) {
        if (p is int && p >= 0 && p < swatchArgb.length) palette.add(p);
      }
    }
    if (palette.length < minPaletteColours) {
      palette
        ..clear()
        ..addAll(defaultPalette);
    }
    double dbl(Object? v, double fallback, double min, double max) =>
        v is num ? v.toDouble().clamp(min, max) : fallback;
    final chosen = json['chosenCount'];
    final targetSts = json['targetSts'];
    return Design(
      id: id,
      name: name,
      bands: [for (final b in bands) b.clampColours(palette.length)],
      palette: palette,
      targetMode: json['targetMode'] == TargetMode.circumference.name
          ? TargetMode.circumference
          : TargetMode.stitches,
      targetSts: targetSts is int ? targetSts.clamp(minTarget, maxTarget) : 160,
      circumferenceCm: dbl(
        json['circumferenceCm'],
        56,
        minCircumferenceCm,
        maxCircumferenceCm,
      ),
      stsPer10: dbl(json['stsPer10'], 22, minStsPer10, maxStsPer10),
      rowsPer10: dbl(json['rowsPer10'], 28, minRowsPer10, maxRowsPer10),
      chosenCount: chosen is int && isUsableCount(chosen) ? chosen : null,
      updated: json['updated'] is int ? json['updated'] as int : 0,
    );
  }
}
