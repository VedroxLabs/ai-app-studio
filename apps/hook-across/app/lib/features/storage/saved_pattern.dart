import '../engine/engine.dart';

/// Card data for the Patterns list. Kept small so the list loads fast even
/// with 100 long patterns saved.
class PatternSummary {
  const PatternSummary({
    required this.id,
    required this.title,
    required this.from,
    required this.savedAt,
    required this.changed,
    required this.ambiguous,
  });

  static PatternSummary? tryFromJson(Object? json) {
    try {
      final j = json as Map<String, dynamic>;
      return PatternSummary(
        id: j['id'] as String,
        title: j['title'] as String,
        from: Dialect.values.byName(j['from'] as String),
        savedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
        changed: j['changed'] as int,
        ambiguous: j['ambiguous'] as int,
      );
    } catch (_) {
      return null;
    }
  }

  final String id;
  final String title;
  final Dialect from;
  final DateTime savedAt;
  final int changed;
  final int ambiguous;

  PatternSummary copyWith({String? title}) => PatternSummary(
    id: id,
    title: title ?? this.title,
    from: from,
    savedAt: savedAt,
    changed: changed,
    ambiguous: ambiguous,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'from': from.name,
    'at': savedAt.millisecondsSinceEpoch,
    'changed': changed,
    'ambiguous': ambiguous,
  };
}

/// A saved conversion: the original, the converted text, the diff and the
/// detector's evidence.
class SavedPattern {
  const SavedPattern({
    required this.summary,
    required this.conversion,
    required this.detection,
  });

  static SavedPattern? tryFromJson(PatternSummary summary, Object? json) {
    try {
      final j = json as Map<String, dynamic>;
      return SavedPattern(
        summary: summary,
        conversion: Conversion(
          from: summary.from,
          source: j['source'] as String,
          output: j['output'] as String,
          changes: [
            for (final c in j['changes'] as List)
              Change.fromJson(c as Map<String, dynamic>),
          ],
        ),
        detection: Detection.fromJson(j['detection'] as Map<String, dynamic>),
      );
    } catch (_) {
      return null;
    }
  }

  final PatternSummary summary;
  final Conversion conversion;
  final Detection detection;

  String get id => summary.id;

  Map<String, Object> toJson() => {
    'source': conversion.source,
    'output': conversion.output,
    'changes': [for (final c in conversion.changes) c.toJson()],
    'detection': detection.toJson(),
  };
}

/// Default title: the first non-empty line, up to 60 characters.
String defaultTitle(String text, {String fallback = ''}) {
  for (final line in text.split('\n')) {
    final t = line.trim();
    if (t.isNotEmpty) {
      return t.length <= maxTitleLength ? t : t.substring(0, maxTitleLength);
    }
  }
  return fallback;
}

const int maxTitleLength = 60;
const int maxSavedPatterns = 100;
