import 'dart:convert';

import 'package:flutter/services.dart';

import 'engine/long_span.dart';
import 'engine/modes.dart';
import 'engine/span.dart';

/// All spans from `assets/levels/`: span_01..span_30 plus the Long Span
/// generator rules. Spans are parsed once; a [SwingSim] never mutates an
/// authored span.
class Content {
  Content(this.spans, this.longRules);

  static const int spanCount = 30;
  static const int spansPerMode = 10;

  /// Long Span unlocks after this span.
  static const int longAfter = 10;

  final List<Span> spans;
  final LongSpanRules longRules;

  Span span(int id) => spans[id - 1];

  static ScaleMode modeOf(int id) =>
      ScaleMode.values[((id - 1) ~/ spansPerMode).clamp(0, 2)];

  /// First span of [mode] (1, 11, 21).
  static int firstOf(ScaleMode mode) => mode.index * spansPerMode + 1;

  static String fileFor(int id) =>
      'assets/levels/span_${id.toString().padLeft(2, '0')}.json';

  static Future<Content> load(AssetBundle bundle) async {
    final spans = <Span>[];
    for (var id = 1; id <= spanCount; id++) {
      final j = jsonDecode(await bundle.loadString(fileFor(id)));
      spans.add(Span.fromJson(j as Map<String, dynamic>));
    }
    final lj = jsonDecode(
      await bundle.loadString('assets/levels/long_span.json'),
    );
    return Content(spans, LongSpanRules.fromJson(lj as Map<String, dynamic>));
  }
}
