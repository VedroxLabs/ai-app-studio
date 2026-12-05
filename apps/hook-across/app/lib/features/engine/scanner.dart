/// Longest-match phrase scanner shared by the detector and the converter.
///
/// Matching is case-insensitive and whole-word: a phrase may not start or
/// end next to a letter. Digits may touch a phrase, so "2tr" and "tr2tog"
/// both contain "tr". A space inside a phrase matches any run of spaces or
/// tabs in the text.
library;

const int _space = 0x20;
const int _tab = 0x09;

/// True for letters (ASCII and Latin-1/Latin Extended).
bool isLetter(int c) =>
    (c >= 0x61 && c <= 0x7A) ||
    (c >= 0x41 && c <= 0x5A) ||
    (c >= 0xC0 && c <= 0x24F && c != 0xD7 && c != 0xF7);

bool isDigit(int c) => c >= 0x30 && c <= 0x39;

int _lower(int c) => (c >= 0x41 && c <= 0x5A) ? c + 32 : c;

class _Node<T> {
  final Map<int, _Node<T>> next = {};
  T? value;
  bool plural = false;
}

/// A match: [end] is exclusive.
class PhraseMatch<T> {
  const PhraseMatch(this.start, this.end, this.value, {this.plural = false});

  final int start;
  final int end;
  final T value;

  /// Matched with a trailing plural "s" ([end] includes it).
  final bool plural;
}

class PhraseTrie<T> {
  final _Node<T> _root = _Node<T>();

  bool get isEmpty => _root.next.isEmpty;

  /// Adds [phrase]. Returns false if it was already present (first wins).
  /// With [plural], the phrase also matches followed by "s" ("trs").
  bool add(String phrase, T value, {bool plural = false}) {
    var node = _root;
    final p = phrase.toLowerCase().trim();
    for (var i = 0; i < p.length; i++) {
      var c = p.codeUnitAt(i);
      if (c == _tab) c = _space;
      if (c == _space && i > 0 && p.codeUnitAt(i - 1) == _space) continue;
      node = node.next.putIfAbsent(c, _Node<T>.new);
    }
    if (node.value != null) return false;
    node.value = value;
    node.plural = plural;
    return true;
  }

  /// Whether a phrase may start at [i]: the character before is not a
  /// letter (and, for a phrase starting with a digit, not a digit either).
  static bool canStart(String text, int i) {
    if (i == 0) return true;
    final prev = text.codeUnitAt(i - 1);
    if (isLetter(prev)) return false;
    if (isDigit(text.codeUnitAt(i)) && isDigit(prev)) return false;
    return true;
  }

  /// Longest phrase starting exactly at [start] that ends on a word
  /// boundary, or null.
  PhraseMatch<T>? matchAt(String text, int start) {
    var node = _root;
    var i = start;
    final n = text.length;
    PhraseMatch<T>? best;
    while (i < n) {
      final c = text.codeUnitAt(i);
      if (c == _space || c == _tab) {
        final child = node.next[_space];
        if (child == null) break;
        while (i < n) {
          final d = text.codeUnitAt(i);
          if (d != _space && d != _tab) break;
          i++;
        }
        node = child;
        // A phrase never ends in a space, so keep going.
        continue;
      }
      final child = node.next[_lower(c)];
      if (child == null) break;
      node = child;
      i++;
      final v = node.value;
      if (v != null) {
        if (i == n || !isLetter(text.codeUnitAt(i))) {
          best = PhraseMatch(start, i, v);
        } else if (node.plural &&
            (text.codeUnitAt(i) | 0x20) == 0x73 &&
            (i + 1 == n || !isLetter(text.codeUnitAt(i + 1)))) {
          best = PhraseMatch(start, i + 1, v, plural: true);
        }
      }
    }
    return best;
  }
}

/// Case style of [source], applied to [target]:
/// - [source] equal to the table form [sourceForm]: [target] as written
/// - all capitals: capitals ("TR" → "DC")
/// - first letter capital: first letter capital ("Tr" → "Dc")
/// - otherwise: [target] as written in the table.
String applyCase(String source, String sourceForm, String target) {
  if (source == sourceForm) return target;
  var letters = 0;
  var upper = 0;
  for (var i = 0; i < source.length; i++) {
    final c = source.codeUnitAt(i);
    if (isLetter(c)) {
      letters++;
      if (c >= 0x41 && c <= 0x5A) upper++;
    }
  }
  if (letters > 1 && upper == letters) return target.toUpperCase();
  final first = source.isEmpty ? 0 : source.codeUnitAt(0);
  if (first >= 0x41 && first <= 0x5A) {
    if (target.isEmpty) return target;
    return target[0].toUpperCase() + target.substring(1);
  }
  final firstTarget = target.isEmpty ? 0 : target.codeUnitAt(0);
  if (firstTarget >= 0x41 &&
      firstTarget <= 0x5A &&
      target.toUpperCase() == target) {
    // Table form is an abbreviation in capitals ("DK"): keep it.
    return target;
  }
  return target.toLowerCase();
}
