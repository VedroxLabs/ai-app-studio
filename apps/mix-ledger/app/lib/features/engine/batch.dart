import 'clip.dart';
import 'rules.dart';
import 'status.dart';

enum BathType { developer, stop, fixer, blix, other }

/// One format line of a logged run, frozen at save time.
class RunLine {
  const RunLine({
    required this.label,
    required this.eqCenti,
    required this.count,
  });

  final String label;
  final int eqCenti;
  final int count;

  Map<String, Object> toJson() => {'l': label, 'e': eqCenti, 'c': count};

  static RunLine? tryFromJson(Object? j) {
    if (j is! Map) return null;
    final l = j['l'], e = j['e'], c = j['c'];
    if (l is! String || e is! int || c is! int) return null;
    return RunLine(label: l, eqCenti: e, count: c);
  }
}

/// A logged developing session. Its roll equivalents are stored, so later
/// edits to the format table change future runs only.
class RunEntry {
  const RunEntry({
    required this.at,
    required this.lines,
    required this.equivCenti,
    this.timeSec,
    this.replenishCentiMl = 0,
    this.note = '',
  });

  final DateTime at;
  final List<RunLine> lines;
  final int equivCenti;

  /// The development time this run used (developer batches only).
  final int? timeSec;

  /// Rule D only: z × rolls, in hundredths of a ml.
  final int replenishCentiMl;
  final String note;

  Map<String, Object> toJson() => {
    'at': at.toIso8601String(),
    'lines': [for (final l in lines) l.toJson()],
    'eq': equivCenti,
    't': ?timeSec,
    if (replenishCentiMl > 0) 'rep': replenishCentiMl,
    if (note.isNotEmpty) 'note': note,
  };

  static RunEntry? tryFromJson(Object? j) {
    if (j is! Map) return null;
    final at = DateTime.tryParse(j['at'] is String ? j['at'] as String : '');
    final eq = j['eq'];
    final lines = j['lines'];
    if (at == null || eq is! int || lines is! List) return null;
    return RunEntry(
      at: at,
      lines: [for (final l in lines) ?RunLine.tryFromJson(l)],
      equivCenti: eq,
      timeSec: j['t'] is int ? j['t'] as int : null,
      replenishCentiMl: j['rep'] is int ? j['rep'] as int : 0,
      note: j['note'] is String ? j['note'] as String : '',
    );
  }
}

class ClipTest {
  const ClipTest({
    required this.at,
    required this.clearTenths,
    required this.multiplierTenths,
  });

  final DateTime at;
  final int clearTenths;
  final int multiplierTenths;

  int get fixSeconds => ClipRule.fixSeconds(clearTenths, multiplierTenths);

  Map<String, Object> toJson() => {
    'at': at.toIso8601String(),
    'c': clearTenths,
    'm': multiplierTenths,
  };

  static ClipTest? tryFromJson(Object? j) {
    if (j is! Map) return null;
    final at = DateTime.tryParse(j['at'] is String ? j['at'] as String : '');
    final c = j['c'], m = j['m'];
    if (at == null || c is! int || m is! int) return null;
    return ClipTest(at: at, clearTenths: c, multiplierTenths: m);
  }
}

/// A mixed bath and everything that went through it.
class Batch {
  Batch({
    required this.id,
    required this.type,
    required this.label,
    required this.mixed,
    this.volumeMl,
    this.oneShot = false,
    this.capacityCenti,
    this.shelfDays,
    this.baseSec,
    this.rule,
    this.tempNote = '',
    this.reminder = false,
    this.dumpedOn,
    List<RunEntry>? runs,
    List<ClipTest>? clips,
  }) : runs = runs ?? [],
       clips = clips ?? [];

  final int id;
  BathType type;
  String label;

  /// Calendar date the bath was mixed (local, time ignored).
  DateTime mixed;
  int? volumeMl;
  bool oneShot;
  int? capacityCenti;
  int? shelfDays;

  /// Developer only.
  int? baseSec;

  /// Developer + reusable only.
  ReuseRule? rule;
  String tempNote;
  bool reminder;
  DateTime? dumpedOn;
  final List<RunEntry> runs;
  final List<ClipTest> clips;

  bool get isDeveloper => type == BathType.developer;
  bool get takesClipTests => type == BathType.fixer || type == BathType.blix;
  bool get isDumped => dumpedOn != null;

  int get usedCenti => runs.fold(0, (s, r) => s + r.equivCenti);

  int get replenishedCentiMl => runs.fold(0, (s, r) => s + r.replenishCentiMl);

  int ageDays(DateTime today) => daysBetween(mixed, today);

  /// Time the next run uses, or null for non-developer baths.
  int? nextTimeSec() {
    final base = baseSec;
    if (!isDeveloper || base == null) return null;
    final r = rule;
    if (oneShot || r == null) return base;
    return r.timeFor(base, usedCenti);
  }

  ClipTest? get freshClip => clips.isEmpty ? null : clips.first;
  ClipTest? get latestClip => clips.isEmpty ? null : clips.last;

  bool get fixerExhausted {
    final fresh = freshClip;
    if (fresh == null) return false;
    return clips.any(
      (c) => ClipRule.exhausted(c.clearTenths, fresh.clearTenths),
    );
  }

  BatchStatus status(DateTime today) => statusOf(
    usedCenti: usedCenti,
    capacityCenti: capacityCenti,
    ageDays: ageDays(today),
    shelfDays: shelfDays,
    hasClipTest: clips.isNotEmpty,
    fixerExhausted: fixerExhausted,
    dumped: isDumped,
    oneShot: oneShot,
    runs: runs.length,
  );

  /// When the shelf life ends, at [hour] local time (reminder time).
  DateTime? shelfEnd(int hour) {
    final s = shelfDays;
    if (s == null) return null;
    return DateTime(mixed.year, mixed.month, mixed.day + s, hour);
  }

  Map<String, Object> toJson() => {
    'id': id,
    'type': type.name,
    'label': label,
    'mixed': _date(mixed),
    'vol': ?volumeMl,
    'oneShot': oneShot,
    'cap': ?capacityCenti,
    'shelf': ?shelfDays,
    'base': ?baseSec,
    'rule': ?rule?.toJson(),
    if (tempNote.isNotEmpty) 'temp': tempNote,
    'reminder': reminder,
    'dumped': ?(dumpedOn == null ? null : _date(dumpedOn!)),
    'runs': [for (final r in runs) r.toJson()],
    'clips': [for (final c in clips) c.toJson()],
  };

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDate(Object? s) {
    if (s is! String) return null;
    final d = DateTime.tryParse(s);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  static Batch? tryFromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'];
    final type = BathType.values.where((t) => t.name == j['type']).firstOrNull;
    final label = j['label'];
    final mixed = _parseDate(j['mixed']);
    if (id is! int || type == null || label is! String || mixed == null) {
      return null;
    }
    int? i(String k) => j[k] is int ? j[k] as int : null;
    final runs = j['runs'], clips = j['clips'];
    return Batch(
      id: id,
      type: type,
      label: label,
      mixed: mixed,
      volumeMl: i('vol'),
      oneShot: j['oneShot'] == true,
      capacityCenti: i('cap'),
      shelfDays: i('shelf'),
      baseSec: i('base'),
      rule: ReuseRule.tryFromJson(j['rule']),
      tempNote: j['temp'] is String ? j['temp'] as String : '',
      reminder: j['reminder'] == true,
      dumpedOn: _parseDate(j['dumped']),
      runs: [
        if (runs is List)
          for (final r in runs) ?RunEntry.tryFromJson(r),
      ],
      clips: [
        if (clips is List)
          for (final c in clips) ?ClipTest.tryFromJson(c),
      ],
    );
  }
}
