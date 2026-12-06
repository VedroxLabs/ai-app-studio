import 'dart:convert';

import 'optics.dart';

/// Bundled reference data: formats and drill sizes.
class Content {
  const Content({required this.formats, required this.drillSizes});

  final List<FilmFormat> formats;
  final List<double> drillSizes;

  static Content parse({required String formats, required String drills}) {
    final f = jsonDecode(formats) as Map<String, dynamic>;
    final d = jsonDecode(drills) as Map<String, dynamic>;
    return Content(
      formats: [
        for (final e in f['formats'] as List)
          FilmFormat.fromJson(e as Map<String, dynamic>),
      ],
      drillSizes: [
        for (final e in d['sizes_mm'] as List) (e as num).toDouble(),
      ],
    );
  }

  FilmFormat format(String id) =>
      formats.firstWhere((f) => f.id == id, orElse: () => formats.first);
}
