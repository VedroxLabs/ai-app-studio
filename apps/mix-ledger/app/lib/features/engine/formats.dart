import 'dart:convert';

import 'limits.dart';

/// A film format and how many roll equivalents one piece of it counts as.
class FilmFormat {
  const FilmFormat({
    required this.id,
    required this.label,
    required this.eqCenti,
    this.custom = false,
  });

  final String id;
  final String label;

  /// Roll equivalents in hundredths (0.67 → 67).
  final int eqCenti;

  /// Added by the user in Settings (can be removed).
  final bool custom;

  FilmFormat copyWith({int? eqCenti}) => FilmFormat(
    id: id,
    label: label,
    eqCenti: eqCenti ?? this.eqCenti,
    custom: custom,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'label': label,
    'eq': eqCenti,
    'custom': custom,
  };

  static FilmFormat? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final label = json['label'];
    final eq = json['eq'];
    if (id is! String || label is! String || eq is! int) return null;
    if (eq < Limits.minEqCenti || eq > Limits.maxEqCenti) return null;
    return FilmFormat(
      id: id,
      label: label,
      eqCenti: eq,
      custom: json['custom'] == true,
    );
  }
}

/// The format equivalence table. Defaults come from `assets/formats.json`.
class FormatTable {
  const FormatTable(this.formats);

  final List<FilmFormat> formats;

  /// Parses the bundled defaults (`equivalent` as a decimal number).
  static FormatTable defaultsFromJson(String raw) {
    final list = (jsonDecode(raw) as Map<String, dynamic>)['formats'] as List;
    return FormatTable([
      for (final f in list.cast<Map<String, dynamic>>())
        FilmFormat(
          id: f['id'] as String,
          label: f['label'] as String,
          eqCenti: ((f['equivalent'] as num) * 100).round(),
        ),
    ]);
  }

  FilmFormat? byId(String id) {
    for (final f in formats) {
      if (f.id == id) return f;
    }
    return null;
  }

  FormatTable withEquivalent(String id, int eqCenti) => FormatTable([
    for (final f in formats) f.id == id ? f.copyWith(eqCenti: eqCenti) : f,
  ]);

  FormatTable withCustom(FilmFormat format) =>
      FormatTable([...formats, format]);

  FormatTable without(String id) => FormatTable([
    for (final f in formats)
      if (f.id != id) f,
  ]);

  int get customCount => formats.where((f) => f.custom).length;

  /// Roll equivalents (hundredths) of [counts] (format id → pieces).
  int equivalents(Map<String, int> counts) {
    var total = 0;
    counts.forEach((id, n) {
      final f = byId(id);
      if (f != null) total += f.eqCenti * n;
    });
    return total;
  }

  List<Map<String, Object>> toJson() => [for (final f in formats) f.toJson()];
}
