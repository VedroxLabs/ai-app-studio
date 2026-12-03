import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../engine/engine.dart';

/// A text split into display lines, with the changed spans to highlight.
/// Lines are built lazily by [DiffLine], so a 50,000-character pattern
/// renders only what is on screen.
///
/// A display line is a text line, or a chunk of at most [maxChunk]
/// characters of a longer one (text shared from a web page often has no
/// line breaks at all). Chunks end after whitespace when possible and never
/// split a change span.
class DiffDocument {
  DiffDocument._(this.text, this._spans) : _ranges = _split(text, _spans);

  /// The converted text, with spans in output positions.
  factory DiffDocument.converted(Conversion c) => DiffDocument._(c.output, [
    for (final ch in c.changes) (ch.start, ch.end, ch),
  ]);

  /// The source text, with spans in source positions.
  factory DiffDocument.original(Conversion c) => DiffDocument._(c.source, [
    for (final ch in c.changes) (ch.srcStart, ch.srcEnd, ch),
  ]);

  /// Longest display line, in characters.
  static const int maxChunk = 1200;

  /// A chunk is not cut shorter than this to reach whitespace.
  static const int _minChunk = 600;

  final String text;

  /// (start, end, change), sorted by start, never overlapping.
  final List<(int, int, Change)> _spans;

  /// Display lines as (start, end), end exclusive, without the newline.
  final List<(int, int)> _ranges;

  static bool _isSpace(int c) => c == 0x20 || c == 0x09 || c == 0x0D;

  /// The span containing position [p] strictly inside it, if any.
  static (int, int, Change)? _spanAround(
    List<(int, int, Change)> spans,
    int p,
  ) {
    var lo = 0;
    var hi = spans.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (spans[mid].$2 <= p) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    if (lo < spans.length && spans[lo].$1 < p && p < spans[lo].$2) {
      return spans[lo];
    }
    return null;
  }

  static List<(int, int)> _split(String text, List<(int, int, Change)> spans) {
    final ranges = <(int, int)>[];
    var lineStart = 0;
    while (true) {
      var lineEnd = text.indexOf('\n', lineStart);
      final last = lineEnd < 0;
      if (last) lineEnd = text.length;
      var a = lineStart;
      while (lineEnd - a > maxChunk) {
        // Cut after the last whitespace in (a + min, a + max].
        var cut = a + maxChunk;
        var p = cut;
        while (p > a + _minChunk && !_isSpace(text.codeUnitAt(p - 1))) {
          p--;
        }
        if (p > a + _minChunk) cut = p;
        final span = _spanAround(spans, cut);
        if (span != null) cut = span.$1 > a ? span.$1 : span.$2;
        if (cut > lineEnd) cut = lineEnd;
        ranges.add((a, cut));
        a = cut;
      }
      ranges.add((a, lineEnd));
      if (last) break;
      lineStart = lineEnd + 1;
    }
    return ranges;
  }

  int get lineCount => _ranges.length;

  (int, int) lineRange(int line) => _ranges[line];

  /// Spans overlapping [line], clipped to it.
  List<(int, int, Change)> spansIn(int line) {
    final (start, end) = lineRange(line);
    // First span ending after the line start (binary search).
    var lo = 0;
    var hi = _spans.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (_spans[mid].$2 <= start) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final out = <(int, int, Change)>[];
    for (var i = lo; i < _spans.length && _spans[i].$1 < end; i++) {
      final s = _spans[i];
      final a = s.$1 < start ? start : s.$1;
      final b = s.$2 > end ? end : s.$2;
      if (b > a) out.add((a, b, s.$3));
    }
    return out;
  }
}

/// One line of a [DiffDocument]. Changed terms are tinted mint and
/// underlined; ambiguous ones amber with a dotted underline. Tapping a term
/// calls [onTap]. (Inline terms are smaller than 48 dp, so every change is
/// also listed in the Changes sheet with full-size rows.)
class DiffLine extends StatefulWidget {
  const DiffLine({
    super.key,
    required this.document,
    required this.line,
    required this.onTap,
  });

  final DiffDocument document;
  final int line;
  final ValueChanged<Change> onTap;

  @override
  State<DiffLine> createState() => _DiffLineState();
}

class _DiffLineState extends State<DiffLine> {
  final List<TapGestureRecognizer> _recognizers = [];

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final doc = widget.document;
    final (start, end) = doc.lineRange(widget.line);
    final brightness = Theme.of(context).brightness;
    final changed = AppTheme.changedStyle(brightness);
    final ambiguous = AppTheme.ambiguousStyle(brightness);
    final spans = <InlineSpan>[];
    var pos = start;
    for (final (a, b, change) in doc.spansIn(widget.line)) {
      if (a > pos) spans.add(TextSpan(text: doc.text.substring(pos, a)));
      final r = TapGestureRecognizer()..onTap = () => widget.onTap(change);
      _recognizers.add(r);
      spans.add(
        TextSpan(
          text: doc.text.substring(a, b),
          style: change.isAmbiguous ? ambiguous : changed,
          recognizer: r,
        ),
      );
      pos = b;
    }
    if (pos < end) spans.add(TextSpan(text: doc.text.substring(pos, end)));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(children: spans.isEmpty ? [const TextSpan(text: ' ')] : spans),
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
      ),
    );
  }
}
