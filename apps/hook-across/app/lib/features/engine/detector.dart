/// Dialect detector: counts whole-word hits on terms only one system uses.
library;

import 'scanner.dart';
import 'terms.dart';

enum VerdictKind { us, uk, mostlyUs, mostlyUk, mixed, cantTell }

enum _Side { us, uk, shared }

/// One evidence entry, e.g. "htr" ×6.
class Hit {
  const Hit(this.term, this.count);

  final String term;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is Hit && other.term == term && other.count == count;

  @override
  int get hashCode => Object.hash(term, count);

  @override
  String toString() => '$term ×$count';

  Map<String, Object> toJson() => {'t': term, 'n': count};

  static Hit fromJson(Map<String, dynamic> json) =>
      Hit(json['t'] as String, json['n'] as int);
}

class Detection {
  const Detection({
    required this.kind,
    required this.usHits,
    required this.ukHits,
    required this.sharedHits,
  });

  factory Detection.fromJson(Map<String, dynamic> json) {
    List<Hit> hits(String k) => [
      for (final h in (json[k] as List? ?? const []))
        Hit.fromJson(h as Map<String, dynamic>),
    ];
    return Detection(
      kind: VerdictKind.values.byName(json['kind'] as String),
      usHits: hits('us'),
      ukHits: hits('uk'),
      sharedHits: hits('shared'),
    );
  }

  final VerdictKind kind;

  /// Hits, most frequent first, then in term-table order.
  final List<Hit> usHits;
  final List<Hit> ukHits;
  final List<Hit> sharedHits;

  int get usTotal => usHits.fold(0, (a, h) => a + h.count);
  int get ukTotal => ukHits.fold(0, (a, h) => a + h.count);

  /// The dialect preselected on Detect, or null when the app must not guess
  /// (Mixed, Can't tell).
  Dialect? get preselect => switch (kind) {
    VerdictKind.us || VerdictKind.mostlyUs => Dialect.us,
    VerdictKind.uk || VerdictKind.mostlyUk => Dialect.uk,
    VerdictKind.mixed || VerdictKind.cantTell => null,
  };

  /// The evidence behind the verdict: the winning side's hits, both sides
  /// for Mixed, and the shared terms for Can't tell.
  List<Hit> get evidence => switch (kind) {
    VerdictKind.us || VerdictKind.mostlyUs => usHits,
    VerdictKind.uk || VerdictKind.mostlyUk => ukHits,
    VerdictKind.mixed => [...usHits, ...ukHits],
    VerdictKind.cantTell => sharedHits,
  };

  /// Hits that point the other way ("Mostly" verdicts only).
  List<Hit> get conflicts => switch (kind) {
    VerdictKind.mostlyUs => ukHits,
    VerdictKind.mostlyUk => usHits,
    _ => const [],
  };

  Map<String, Object> toJson() => {
    'kind': kind.name,
    'us': [for (final h in usHits) h.toJson()],
    'uk': [for (final h in ukHits) h.toJson()],
    'shared': [for (final h in sharedHits) h.toJson()],
  };
}

/// "htr ×6, miss ×3".
String hitList(List<Hit> hits) => hits.join(', ');

class Detector {
  Detector(TermTable table) {
    void addAll(List<String> terms, _Side side) {
      for (var i = 0; i < terms.length; i++) {
        _trie.add(terms[i], (
          side,
          terms[i],
          i,
        ), plural: table.pluralForms.contains(terms[i]));
      }
    }

    addAll(table.detectUs, _Side.us);
    addAll(table.detectUk, _Side.uk);
    addAll(table.detectShared, _Side.shared);
  }

  final _trie = PhraseTrie<(_Side, String, int)>();

  Detection detect(String text) {
    final counts = <(_Side, String, int), int>{};
    final n = text.length;
    var i = 0;
    while (i < n) {
      final c = text.codeUnitAt(i);
      if ((isLetter(c) || isDigit(c)) && PhraseTrie.canStart(text, i)) {
        final m = _trie.matchAt(text, i);
        if (m != null) {
          counts[m.value] = (counts[m.value] ?? 0) + 1;
          i = m.end;
          continue;
        }
      }
      i++;
    }
    List<Hit> side(_Side s) {
      final keys = counts.keys.where((k) => k.$1 == s).toList()
        ..sort((a, b) {
          final byCount = counts[b]!.compareTo(counts[a]!);
          return byCount != 0 ? byCount : a.$3.compareTo(b.$3);
        });
      return [for (final k in keys) Hit(k.$2, counts[k]!)];
    }

    final us = side(_Side.us);
    final uk = side(_Side.uk);
    final shared = side(_Side.shared);
    final usN = us.fold(0, (a, h) => a + h.count);
    final ukN = uk.fold(0, (a, h) => a + h.count);
    final VerdictKind kind;
    if (usN == 0 && ukN == 0) {
      kind = VerdictKind.cantTell;
    } else if (ukN == 0) {
      kind = VerdictKind.us;
    } else if (usN == 0) {
      kind = VerdictKind.uk;
    } else if (usN >= 3 * ukN) {
      kind = VerdictKind.mostlyUs;
    } else if (ukN >= 3 * usN) {
      kind = VerdictKind.mostlyUk;
    } else {
      kind = VerdictKind.mixed;
    }
    return Detection(kind: kind, usHits: us, ukHits: uk, sharedHits: shared);
  }
}
