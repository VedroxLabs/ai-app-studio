/// US ↔ UK pattern converter.
///
/// One left-to-right scan with longest match first, so every source span is
/// converted at most once ("dc → sc → …" chains cannot happen). Numbers,
/// punctuation and repeat markers between terms are copied unchanged.
library;

import 'scanner.dart';
import 'terms.dart';

enum ChangeKind { changed, ambiguous }

/// One converted (or flagged) span.
class Change {
  const Change({
    required this.start,
    required this.end,
    required this.srcStart,
    required this.srcEnd,
    required this.original,
    required this.replacement,
    required this.kind,
    required this.category,
    required this.fromForm,
    required this.toForm,
    this.note,
  });

  factory Change.fromJson(Map<String, dynamic> j) => Change(
    start: j['s'] as int,
    end: j['e'] as int,
    srcStart: j['ss'] as int,
    srcEnd: j['se'] as int,
    original: j['o'] as String,
    replacement: j['r'] as String,
    kind: ChangeKind.values.byName(j['k'] as String),
    category: TermCategory.values.byName(j['c'] as String),
    fromForm: j['ff'] as String,
    toForm: j['tf'] as String,
    note: j['n'] as String?,
  );

  /// Span in the converted text (end exclusive).
  final int start;
  final int end;

  /// Span in the source text (end exclusive).
  final int srcStart;
  final int srcEnd;

  /// Text as written in the source, and as written in the output. Equal for
  /// ambiguous terms, which are left unchanged.
  final String original;
  final String replacement;
  final ChangeKind kind;
  final TermCategory category;

  /// Table forms behind the rule, e.g. "tr" → "dc".
  final String fromForm;
  final String toForm;

  /// Why an ambiguous term was left alone.
  final String? note;

  bool get isAmbiguous => kind == ChangeKind.ambiguous;

  Map<String, Object> toJson() => {
    's': start,
    'e': end,
    'ss': srcStart,
    'se': srcEnd,
    'o': original,
    'r': replacement,
    'k': kind.name,
    'c': category.name,
    'ff': fromForm,
    'tf': toForm,
    'n': ?note,
  };
}

class Conversion {
  const Conversion({
    required this.from,
    required this.source,
    required this.output,
    required this.changes,
  });

  final Dialect from;
  Dialect get to => from.other;
  final String source;
  final String output;

  /// In text order.
  final List<Change> changes;

  int get changedCount =>
      changes.where((c) => c.kind == ChangeKind.changed).length;
  int get ambiguousCount => changes.length - changedCount;
}

class _TermTarget {
  const _TermTarget(this.entry, this.form, this.target, this.ambiguous);

  final TermEntry entry;
  final String form;
  final String target;
  final bool ambiguous;
}

String _ci(String s) {
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final up = ch.toUpperCase();
    final low = ch.toLowerCase();
    if (up != low) {
      b.write('[$up$low]');
    } else {
      b.write(RegExp.escape(ch));
    }
  }
  return b.toString();
}

String _alt(Iterable<String> parts) {
  final list = parts.toSet().toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  return list.join('|');
}

final RegExp _number = RegExp(r'\d+(?:[.,]\d+)?');

double _mmOf(String text) =>
    double.parse(_number.firstMatch(text)!.group(0)!.replaceAll(',', '.'));

class Converter {
  Converter(this.table, this.from) {
    for (final e in table.entries) {
      if (!e.convert) continue;
      final forms = e.formsOf(from);
      final targets = e.formsOf(from.other);
      final ambiguous = e.ambiguous == from;
      void add(String form, int index) {
        final String target;
        if (ambiguous) {
          target = form;
        } else if (targets.isEmpty) {
          return;
        } else {
          target = targets[index < targets.length ? index : targets.length - 1];
        }
        final t = _TermTarget(e, form, target, ambiguous);
        final plural = table.pluralForms.contains(form);
        if (!_trie.add(form, t, plural: plural)) duplicates.add(form);
        if (e.category == TermCategory.stitches) {
          _stitches.add(form, t, plural: plural);
        }
      }

      for (var i = 0; i < forms.length; i++) {
        add(forms[i], i);
      }
      for (final a in e.aliasesOf(from).entries) {
        final i = forms.indexOf(a.value);
        if (i < 0) throw FormatException('Alias ${a.key} → missing ${a.value}');
        add(a.key, i);
      }
    }
    _hookRe = _buildHookRegExp();
    for (final h in table.hooks) {
      for (final f in h.us) {
        _hookByForm[f.toUpperCase()] = h;
      }
      final l = h.letter;
      if (l != null) _hookByForm[l] = h;
    }
  }

  final TermTable table;
  final Dialect from;
  Dialect get to => from.other;

  /// Forms listed twice on the [from] side (should stay empty; tested).
  final List<String> duplicates = [];

  final _trie = PhraseTrie<_TermTarget>();
  final _stitches = PhraseTrie<_TermTarget>();
  final _hookByForm = <String, HookSize>{};
  late final RegExp _hookRe;

  RegExp _buildHookRegExp() {
    final letterForms = _alt([
      for (final h in table.hooks)
        for (final f in h.us) _ci(f),
    ]);
    final bare = [
      for (final h in table.hooks)
        if (h.letter != null) h.letter!,
    ];
    final bareAll = _alt(bare.map(RegExp.escape));
    // "I hook" is too often the pronoun: bare I converts only after "size".
    final bareNoI = _alt(bare.where((l) => l != 'I').map(RegExp.escape));
    final oldNumbers = _alt([
      for (final h in table.hooks)
        if (h.ukOld != null) h.ukOld!,
    ]);
    const mmCore = r'\d+(?:[.,]\d+)?\s?[Mm][Mm](?![A-Za-z])';
    const mmStart = r'(?<![\d.,A-Za-z])';
    const hookAfter = r'(?=\s+(?:[Cc]rochet\s+)?[Hh]ook)';
    final usLabel = '(?:$letterForms|$bareAll)';
    final pairA =
        '(?<pa>$mmStart(?<pamm>$mmCore)\\s*(?:\\(\\s*(?:US\\s*)?$usLabel\\s*\\)'
        '|/\\s*(?:US\\s*)?$usLabel(?![A-Za-z0-9])))';
    final pairB =
        '(?<pb>(?<![A-Za-z0-9/])(?:US\\s*)?(?:$letterForms)\\s*'
        '(?:\\((?=\\s*\\d)|/)\\s*(?<pbmm>$mmCore)(?:\\s*\\))?)';
    final oldUk =
        '(?<old>(?<![A-Za-z])(?:[Ss]ize\\s+|[Nn]o\\.\\s*|[Nn]o\\s+|[Nn]umber\\s+)'
        '(?<oldn>$oldNumbers)(?![\\d.,])$hookAfter)';
    final parts = <String>[pairA, pairB, oldUk];
    if (to == Dialect.uk) {
      parts.addAll([
        '(?<lf>(?<![A-Za-z0-9/])(?:$letterForms)(?![A-Za-z0-9½]|[.,]\\d))',
        '(?<bs>(?<=[Ss]ize\\s+)(?:$bareAll)(?![A-Za-z0-9/-]))',
        '(?<bh>(?<![A-Za-z0-9/])(?:$bareNoI)$hookAfter)',
      ]);
    } else {
      parts.add('(?<mm>$mmStart$mmCore)');
    }
    return RegExp(parts.join('|'));
  }

  Conversion convert(String text) {
    final out = StringBuffer();
    final changes = <Change>[];
    final hooks = _hookRe.allMatches(text).toList();
    final mmInContext = to == Dialect.us
        ? _mmInHookContext(text, hooks)
        : const <int>{};
    var h = 0;
    var copied = 0; // Source index up to which text was written to [out].

    void emit(
      int start,
      int end,
      String replacement, {
      required TermCategory category,
      required String fromForm,
      required String toForm,
      bool ambiguous = false,
      String? note,
    }) {
      final original = text.substring(start, end);
      if (!ambiguous && replacement == original) return;
      out.write(text.substring(copied, start));
      final outStart = out.length;
      out.write(replacement);
      copied = end;
      changes.add(
        Change(
          start: outStart,
          end: out.length,
          srcStart: start,
          srcEnd: end,
          original: original,
          replacement: replacement,
          kind: ambiguous ? ChangeKind.ambiguous : ChangeKind.changed,
          category: category,
          fromForm: fromForm,
          toForm: toForm,
          note: note,
        ),
      );
    }

    void emitTerm(PhraseMatch<_TermTarget> m) {
      final t = m.value;
      final source = text.substring(m.start, m.end);
      final String replacement;
      if (t.ambiguous) {
        replacement = source;
      } else if (m.plural) {
        // "trs" → "dcs": convert the stem, keep the "s" as written.
        final stem = source.substring(0, source.length - 1);
        replacement =
            applyCase(stem, t.form, t.target) + source[source.length - 1];
      } else {
        replacement = applyCase(source, t.form, t.target);
      }
      emit(
        m.start,
        m.end,
        replacement,
        category: t.entry.category,
        fromForm: t.form,
        toForm: t.target,
        ambiguous: t.ambiguous,
        note: t.ambiguous ? t.entry.note : null,
      );
    }

    final n = text.length;
    var i = 0;
    while (i < n) {
      while (h < hooks.length && hooks[h].start < i) {
        h++;
      }
      final nextHook = h < hooks.length ? hooks[h].start : n + 1;
      if (i == nextHook) {
        final m = hooks[h];
        _emitHook(m, emit, mmInContext: mmInContext.contains(m.start));
        i = m.end > i ? m.end : i + 1;
        h++;
        continue;
      }
      final c = text.codeUnitAt(i);
      if ((isLetter(c) || isDigit(c)) && PhraseTrie.canStart(text, i)) {
        final m = _trie.matchAt(text, i);
        if (m != null && m.end <= nextHook) {
          emitTerm(m);
          i = m.end;
          continue;
        }
        // Post stitches: keep the FP/BP prefix, convert the stitch.
        if (m == null && i + 2 < n) {
          final p0 = c | 0x20;
          final p1 = text.codeUnitAt(i + 1) | 0x20;
          if ((p0 == 0x66 || p0 == 0x62) && p1 == 0x70) {
            final s = _stitches.matchAt(text, i + 2);
            if (s != null && s.end <= nextHook) {
              emitTerm(s);
              i = s.end;
              continue;
            }
          }
        }
      }
      i++;
    }
    out.write(text.substring(copied));
    return Conversion(
      from: from,
      source: text,
      output: out.toString(),
      changes: changes,
    );
  }

  static final RegExp _word = RegExp(r'[A-Za-z]+');

  /// A sentence end: ". ", "! ", "? " (not a decimal point).
  static final RegExp _sentenceEnd = RegExp(r'[.!?](?=\s|$)');

  /// The word right after a size (only spaces between) and right before it
  /// (only spaces or a label colon between).
  static final RegExp _adjacentAfter = RegExp(r'^[ \t]*([A-Za-z]+)');
  static final RegExp _adjacentBefore = RegExp(r'([A-Za-z]+)[ \t]*:?[ \t]*$');

  /// Nouns that mark an mm size as not a hook when right next to it.
  static const Set<String> _notHook = {
    'safety',
    'eye',
    'eyes',
    'button',
    'buttons',
    'bead',
    'beads',
    'needle',
    'needles',
    'knitting',
    'nose',
    'noses',
    'snap',
    'snaps',
    'ribbon',
    'elastic',
    'wire',
    'dowel',
    'dowels',
  };
  static final RegExp _mmSize = RegExp(r'\d+(?:[.,]\d+)?\s?[Mm][Mm]');
  static final RegExp _sizeOnlyRest = RegExp(r'^[\s\d.,;:/()\-–&+*]*$');
  static final RegExp _andOr = RegExp(
    r'\b(?:and|or|to)\b',
    caseSensitive: false,
  );
  static final RegExp _listGap = RegExp(
    r'^[ \t]*[,;/]?[ \t]*(?:(?:and|or|to)[ \t]+)?$',
    caseSensitive: false,
  );

  /// Starts of the bare mm sizes (to US) that are hook sizes: "hook" or
  /// "hooks" within 3 words in the same sentence, a line that holds only
  /// sizes ("5 mm", "4 mm, 5 mm"), or a size listed next to one of those
  /// ("Hooks: 4 mm, 5 mm and 6 mm"; a run ends at a sentence end). A
  /// non-hook noun right next to the size (safety eyes, buttons, beads,
  /// needles, …) always wins. Those sizes never get a US hook letter.
  Set<int> _mmInHookContext(String text, List<RegExpMatch> hooks) {
    final mms = [
      for (final m in hooks)
        if (m.groupNames.contains('mm') && m.namedGroup('mm') != null) m,
    ];
    if (mms.isEmpty) return const {};
    bool isHookWord(String w) {
      final l = w.toLowerCase();
      return l == 'hook' || l == 'hooks';
    }

    final inContext = List<bool>.filled(mms.length, false);
    final vetoed = List<bool>.filled(mms.length, false);
    for (var k = 0; k < mms.length; k++) {
      final m = mms[k];
      final lineStart = m.start == 0
          ? 0
          : text.lastIndexOf('\n', m.start - 1) + 1;
      var lineEnd = text.indexOf('\n', m.end);
      if (lineEnd < 0) lineEnd = text.length;
      final from = m.start - 80 > lineStart ? m.start - 80 : lineStart;
      final to = m.end + 80 < lineEnd ? m.end + 80 : lineEnd;
      // The window stays inside the sentence (QA D8).
      var beforeText = text.substring(from, m.start);
      final ends = _sentenceEnd.allMatches(beforeText).toList();
      if (ends.isNotEmpty) beforeText = beforeText.substring(ends.last.end);
      var afterText = text.substring(m.end, to);
      final end = _sentenceEnd.firstMatch(afterText);
      if (end != null) afterText = afterText.substring(0, end.start);
      final before = [
        for (final w in _word.allMatches(beforeText))
          if (w.group(0)!.toLowerCase() != 'mm') w.group(0)!,
      ];
      final after = [
        for (final w in _word.allMatches(afterText))
          if (w.group(0)!.toLowerCase() != 'mm') w.group(0)!,
      ];
      // A non-hook noun right next to the size wins ("9 mm safety eyes",
      // "Eyes: 9 mm", "eyes 6mm").
      final next = _adjacentAfter.firstMatch(afterText)?.group(1);
      final prev = _adjacentBefore.firstMatch(beforeText)?.group(1);
      if ((next != null && _notHook.contains(next.toLowerCase())) ||
          (prev != null && _notHook.contains(prev.toLowerCase()))) {
        vetoed[k] = true;
        continue;
      }
      if (before.reversed.take(3).any(isHookWord) ||
          after.take(3).any(isHookWord)) {
        inContext[k] = true;
        continue;
      }
      if (lineEnd - lineStart <= 200) {
        final rest = text
            .substring(lineStart, lineEnd)
            .replaceAll(_mmSize, '')
            .replaceAll(_andOr, '');
        if (_sizeOnlyRest.hasMatch(rest)) inContext[k] = true;
      }
    }
    bool linked(int a, int b) =>
        _listGap.hasMatch(text.substring(mms[a].end, mms[b].start));
    for (var k = 1; k < mms.length; k++) {
      if (vetoed[k]) continue;
      if (inContext[k - 1] && !inContext[k] && linked(k - 1, k)) {
        inContext[k] = true;
      }
    }
    for (var k = mms.length - 2; k >= 0; k--) {
      if (vetoed[k]) continue;
      if (inContext[k + 1] && !inContext[k] && linked(k, k + 1)) {
        inContext[k] = true;
      }
    }
    return {
      for (var k = 0; k < mms.length; k++)
        if (inContext[k]) mms[k].start,
    };
  }

  void _emitHook(
    RegExpMatch m,
    void Function(
      int start,
      int end,
      String replacement, {
      required TermCategory category,
      required String fromForm,
      required String toForm,
      bool ambiguous,
      String? note,
    })
    emit, {
    required bool mmInContext,
  }) {
    final whole = m.group(0)!;
    const cat = TermCategory.hooks;
    final names = m.groupNames.toSet();
    String? g(String name) => names.contains(name) ? m.namedGroup(name) : null;
    if (g('pa') != null || g('pb') != null) {
      if (to == Dialect.us) return; // Already has a US size.
      final mm = (g('pamm') ?? g('pbmm'))!;
      emit(m.start, m.end, mm, category: cat, fromForm: whole, toForm: mm);
      return;
    }
    if (g('old') != null) {
      final number = g('oldn')!;
      final hook = table.hookForOldUk(number)!;
      if (to == Dialect.uk) {
        // A US pattern's bare number may be a US size: never guess.
        emit(
          m.start,
          m.end,
          whole,
          category: cat,
          fromForm: whole,
          toForm: whole,
          ambiguous: true,
          note: table.hookNumberNote,
        );
        return;
      }
      final label = hook.usLabel;
      final target = label == null ? hook.mmLabel : '${hook.mmLabel} ($label)';
      emit(
        m.start,
        m.end,
        target,
        category: cat,
        fromForm: whole,
        toForm: target,
      );
      return;
    }
    if (g('mm') != null) {
      // Safety eyes, buttons, beads, needles: only hook sizes get a letter.
      if (!mmInContext) return;
      final hook = table.hookForMm(_mmOf(whole));
      final label = hook?.usLabel;
      if (label == null) return; // No US letter: stays as it is.
      final target = '$whole ($label)';
      emit(
        m.start,
        m.end,
        target,
        category: cat,
        fromForm: hook!.mmLabel,
        toForm: '${hook.mmLabel} ($label)',
      );
      return;
    }
    // Letter forms and bare letters → mm (to UK).
    final key = g('lf') != null ? whole.toUpperCase() : whole;
    final hook = _hookByForm[key];
    if (hook == null) return;
    emit(
      m.start,
      m.end,
      hook.mmLabel,
      category: cat,
      fromForm: whole,
      toForm: hook.mmLabel,
    );
  }
}
