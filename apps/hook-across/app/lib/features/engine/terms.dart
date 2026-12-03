/// Term table and glossary data, parsed from `assets/terms.json`.
///
/// Pure Dart (no Flutter imports), so the engine can run in tests, in a
/// background isolate and in the UI alike.
library;

/// The two crochet dialects.
enum Dialect {
  us,
  uk;

  Dialect get other => this == Dialect.us ? Dialect.uk : Dialect.us;

  /// "US" or "UK". Used in rule lines and chips.
  String get label => this == Dialect.us ? 'US' : 'UK';
}

enum TermCategory { stitches, hooks, yarn, other }

TermCategory _category(String s) => switch (s) {
  'stitches' => TermCategory.stitches,
  'hooks' => TermCategory.hooks,
  'yarn' => TermCategory.yarn,
  'other' => TermCategory.other,
  _ => throw FormatException('Unknown category "$s"'),
};

/// One row of the term table.
///
/// [uk] and [us] pair up by position: `uk[i]` converts to `us[i]` and back.
/// An alias converts one way, like the form it names (UK "treble" converts
/// like "treble crochet", US "sk" like "skip"). Matches on the [ambiguous]
/// side are flagged and left unchanged.
class TermEntry {
  const TermEntry({
    required this.id,
    required this.category,
    required this.uk,
    required this.us,
    required this.convert,
    required this.note,
    this.ambiguous,
    this.ukAlias = const {},
    this.usAlias = const {},
  });

  factory TermEntry.fromJson(Map<String, dynamic> json) {
    final amb = json['ambiguous'] as String?;
    final alias = json['alias'] as Map<String, dynamic>? ?? const {};
    Map<String, String> aliases(String side) => {
      for (final e
          in (alias[side] as Map<String, dynamic>? ?? const {}).entries)
        e.key: e.value as String,
    };
    return TermEntry(
      id: json['id'] as String,
      category: _category(json['category'] as String),
      uk: [for (final f in json['uk'] as List) f as String],
      us: [for (final f in json['us'] as List) f as String],
      convert: json['convert'] as bool,
      note: json['note'] as String,
      ambiguous: amb == null ? null : (amb == 'uk' ? Dialect.uk : Dialect.us),
      ukAlias: aliases('uk'),
      usAlias: aliases('us'),
    );
  }

  final String id;
  final TermCategory category;
  final List<String> uk;
  final List<String> us;

  /// False for glossary-only rows (terms that are the same in both).
  final bool convert;
  final String note;
  final Dialect? ambiguous;

  /// One-way forms: alias → the form (in [uk] / [us]) it converts like.
  final Map<String, String> ukAlias;
  final Map<String, String> usAlias;

  List<String> formsOf(Dialect d) => d == Dialect.uk ? uk : us;
  Map<String, String> aliasesOf(Dialect d) =>
      d == Dialect.uk ? ukAlias : usAlias;

  /// Number of forms that pair one-to-one and so survive a round trip.
  int get pairedCount =>
      ambiguous != null ? 0 : (uk.length < us.length ? uk.length : us.length);
}

/// One hook size.
class HookSize {
  const HookSize({
    required this.mm,
    required this.us,
    this.letter,
    this.ukOld,
    this.note,
  });

  factory HookSize.fromJson(Map<String, dynamic> json) => HookSize(
    mm: json['mm'] as String,
    us: [for (final f in json['us'] as List) f as String],
    letter: json['letter'] as String?,
    ukOld: json['ukOld'] as String?,
    note: json['note'] as String?,
  );

  /// Millimetres as written in output, e.g. "5" or "2.25".
  final String mm;

  /// US letter-number forms that convert wherever they appear ("H-8").
  final List<String> us;

  /// Bare US letter; converts only after "size " or before " hook".
  final String? letter;

  /// Old UK hook number.
  final String? ukOld;
  final String? note;

  double get mmValue => double.parse(mm);

  /// "5 mm".
  String get mmLabel => '$mm mm';

  /// Main US label: "H-8", or the bare letter when there is no number.
  String? get usLabel => us.isNotEmpty ? us.first : letter;
}

/// One glossary row, built from a term entry or a hook size.
class GlossaryRow {
  const GlossaryRow({
    required this.id,
    required this.category,
    required this.uk,
    required this.us,
    required this.note,
  });

  final String id;
  final TermCategory category;
  final String uk;
  final String us;
  final String note;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return uk.toLowerCase().contains(q) ||
        us.toLowerCase().contains(q) ||
        note.toLowerCase().contains(q);
  }
}

class TermTable {
  const TermTable({
    required this.entries,
    required this.hooks,
    required this.detectUs,
    required this.detectUk,
    required this.detectShared,
    required this.hookNumberNote,
    this.pluralForms = const {},
  });

  factory TermTable.fromJson(Map<String, dynamic> json) {
    final detect = json['detect'] as Map<String, dynamic>;
    List<String> strings(Object? l) => [for (final s in l as List) s as String];
    return TermTable(
      entries: [
        for (final e in json['terms'] as List)
          TermEntry.fromJson(e as Map<String, dynamic>),
      ],
      hooks: [
        for (final h in json['hooks'] as List)
          HookSize.fromJson(h as Map<String, dynamic>),
      ],
      detectUs: strings(detect['us']),
      detectUk: strings(detect['uk']),
      detectShared: strings(detect['shared']),
      pluralForms: strings(detect['plural'] ?? const <String>[]).toSet(),
      hookNumberNote:
          (json['notes'] as Map<String, dynamic>)['hookNumber'] as String,
    );
  }

  final List<TermEntry> entries;
  final List<HookSize> hooks;
  final List<String> detectUs;
  final List<String> detectUk;
  final List<String> detectShared;
  final String hookNumberNote;

  /// Stitch abbreviations that also match with a plural "s" ("trs").
  final Set<String> pluralForms;

  /// The hook size for a millimetre value, if the table has it.
  HookSize? hookForMm(double mm) {
    for (final h in hooks) {
      if ((h.mmValue - mm).abs() < 0.001) return h;
    }
    return null;
  }

  HookSize? hookForOldUk(String number) {
    for (final h in hooks) {
      if (h.ukOld == number) return h;
    }
    return null;
  }

  /// Every glossary row: term entries first, then hook sizes.
  List<GlossaryRow> get glossary => [
    for (final e in entries)
      GlossaryRow(
        id: e.id,
        category: e.category,
        uk: e.uk.isEmpty ? '–' : e.uk.take(2).join(' / '),
        us: e.us.isEmpty ? '–' : e.us.take(2).join(' / '),
        note: e.note,
      ),
    for (final h in hooks)
      GlossaryRow(
        id: 'hook_${h.mm}',
        category: TermCategory.hooks,
        uk: h.ukOld == null ? h.mmLabel : '${h.mmLabel} (old ${h.ukOld})',
        us: h.usLabel ?? '–',
        note: h.note ?? '',
      ),
  ];
}
