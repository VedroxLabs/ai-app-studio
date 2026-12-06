import 'package:flutter/foundation.dart';

import 'bill.dart';
import 'day.dart';
import 'models.dart';
import 'presets.dart';
import 'store.dart';

/// Undo information for a batch of entry changes: what each touched cell
/// held before (null = usual).
class EntryUndo {
  EntryUndo(this.previous);

  final Map<(int, Day), Entry?> previous;

  int get length => previous.length;
}

/// The register in memory, written through to [RegisterStore]. The UI
/// listens to it.
class RegisterController extends ChangeNotifier {
  RegisterController({
    required this.store,
    required this._clock,
    required this.presets,
  });

  final RegisterStore store;
  final DateTime Function() _clock;
  final List<ServicePreset> presets;

  bool _loaded = false;
  bool get loaded => _loaded;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  final Map<int, Vendor> _vendors = {};
  final Map<int, List<RateChange>> _rates = {};
  final Map<int, Map<Day, Entry>> _entries = {};
  final Map<(int, Month), Settlement> _settlements = {};

  Day get today => Day.fromDateTime(_clock());

  List<Vendor> get vendors =>
      _vendors.values.toList()..sort((a, b) => a.order.compareTo(b.order));

  Vendor? vendor(int id) => _vendors[id];

  ServicePreset? preset(String key) {
    for (final p in presets) {
      if (p.key == key) return p;
    }
    return null;
  }

  double stepFor(Vendor v) => preset(v.presetKey)?.step ?? 1;

  List<RateChange> rates(int vendorId) =>
      List.unmodifiable(_rates[vendorId] ?? const []);

  double rateOn(int vendorId, Day d) {
    final list = _rates[vendorId] ?? const <RateChange>[];
    var r = list.isEmpty ? 0.0 : list.first.rate;
    for (final c in list) {
      if (c.from.isAfter(d)) break;
      r = c.rate;
    }
    return r;
  }

  double currentRate(int vendorId) => rateOn(vendorId, today);

  /// Total number of stored (non-usual) entries. Used by tests.
  int get entryCount => _entries.values.fold(0, (n, m) => n + m.length);

  Future<void> load() async {
    final snap = await store.load();
    _settings = AppSettings.fromMap(snap.settings);
    _vendors
      ..clear()
      ..addEntries(snap.vendors.map((v) => MapEntry(v.id, v)));
    _rates.clear();
    for (final r in snap.rates) {
      (_rates[r.vendorId] ??= []).add(r);
    }
    for (final l in _rates.values) {
      l.sort((a, b) => a.from.compareTo(b.from));
    }
    _entries.clear();
    for (final e in snap.entries) {
      (_entries[e.vendorId] ??= {})[e.day] = e;
    }
    _settlements
      ..clear()
      ..addEntries(
        snap.settlements.map((s) => MapEntry((s.vendorId, s.month), s)),
      );
    _loaded = true;
    notifyListeners();
  }

  // Settings ---------------------------------------------------------------

  Future<void> updateSettings(AppSettings s) async {
    _settings = s;
    notifyListeners();
    await store.putSettings(s.toMap());
  }

  // Vendors ----------------------------------------------------------------

  /// Adds a vendor. Its register starts on the 1st of the current month, so
  /// the days of this month before setup count as usual too.
  Future<Vendor> addVendor({
    required String presetKey,
    required String name,
    required ServiceShape shape,
    required double usual,
    required String unit,
    required double rate,
    required int freeLeaves,
    required bool noDeduction,
    required String note,
  }) async {
    final start = today.firstOfMonth;
    final draft = Vendor(
      id: 0,
      presetKey: presetKey,
      name: name.trim(),
      shape: shape,
      usual: usual,
      unit: unit.trim(),
      freeLeaves: freeLeaves,
      noDeduction: noDeduction,
      note: _clipNote(note),
      start: start,
      order: _vendors.isEmpty
          ? 0
          : _vendors.values
                    .map((v) => v.order)
                    .reduce((a, b) => a > b ? a : b) +
                1,
    );
    final id = await store.insertVendor(draft);
    final v = draft.copyWith(id: id);
    _vendors[id] = v;
    final r = RateChange(vendorId: id, from: start, rate: rate);
    _rates[id] = [r];
    notifyListeners();
    await store.putRate(r);
    return v;
  }

  /// Saves edited vendor fields. [rate] corrects the rate currently in force.
  Future<void> updateVendor(Vendor v, {double? rate}) async {
    final clean = v.copyWith(name: v.name.trim(), note: _clipNote(v.note));
    _vendors[v.id] = clean;
    RateChange? changed;
    if (rate != null) {
      final list = _rates[v.id] ??= [];
      final at = list.lastIndexWhere((c) => !c.from.isAfter(today));
      final i = at < 0 ? 0 : at;
      if (list.isEmpty) {
        changed = RateChange(vendorId: v.id, from: v.start, rate: rate);
        list.add(changed);
      } else if (list[i].rate != rate) {
        changed = RateChange(vendorId: v.id, from: list[i].from, rate: rate);
        list[i] = changed;
      }
    }
    notifyListeners();
    await store.updateVendor(clean);
    if (changed != null) await store.putRate(changed);
  }

  /// "Rate from date": a new rate applying from [from].
  Future<void> addRateChange(int vendorId, Day from, double rate) async {
    final v = _vendors[vendorId];
    if (v == null) return;
    final day = from.isBefore(v.start) ? v.start : from;
    final r = RateChange(vendorId: vendorId, from: day, rate: rate);
    final list = _rates[vendorId] ??= [];
    list
      ..removeWhere((c) => c.from == day)
      ..add(r)
      ..sort((a, b) => a.from.compareTo(b.from));
    notifyListeners();
    await store.putRate(r);
  }

  Future<void> deleteVendor(int id) async {
    _vendors.remove(id);
    _rates.remove(id);
    _entries.remove(id);
    _settlements.removeWhere((k, _) => k.$1 == id);
    notifyListeners();
    await store.deleteVendor(id);
  }

  // Days -------------------------------------------------------------------

  Entry? entryOn(int vendorId, Day d) => _entries[vendorId]?[d];

  Map<Day, Entry> entriesOf(int vendorId) =>
      Map.unmodifiable(_entries[vendorId] ?? const <Day, Entry>{});

  /// Quantity or count on [d] (usual when unmarked, 0 when off).
  double qtyOn(Vendor v, Day d) {
    final e = entryOn(v.id, d);
    return switch (e?.mark) {
      null => v.usual,
      DayMark.changed => e!.qty,
      DayMark.absent || DayMark.leave => 0,
    };
  }

  /// Whether the vendor's register covers [d].
  bool counts(Vendor v, Day d) => !d.isBefore(v.start);

  Future<EntryUndo> _apply(Map<(int, Day), Entry?> next) async {
    final previous = <(int, Day), Entry?>{};
    final put = <Entry>[];
    final remove = <(int, Day)>[];
    next.forEach((k, e) {
      previous[k] = _entries[k.$1]?[k.$2];
      if (e == null) {
        _entries[k.$1]?.remove(k.$2);
        remove.add(k);
      } else {
        (_entries[k.$1] ??= {})[k.$2] = e;
        put.add(e);
      }
    });
    notifyListeners();
    await store.writeEntries(put: put, remove: remove);
    return EntryUndo(previous);
  }

  /// −/+ : sets the quantity for the day. Back to usual removes the entry.
  Future<EntryUndo> setQty(Vendor v, Day d, double qty) {
    final q = qty < 0 ? 0.0 : qty;
    final e = q == v.usual
        ? null
        : Entry(vendorId: v.id, day: d, mark: DayMark.changed, qty: q);
    return _apply({(v.id, d): e});
  }

  /// "Didn't come" / "Leave". Tapping the active mark again goes back to
  /// usual.
  Future<EntryUndo> toggleMark(Vendor v, Day d, DayMark mark) {
    final current = entryOn(v.id, d);
    final e = current?.mark == mark
        ? null
        : Entry(vendorId: v.id, day: d, mark: mark);
    return _apply({(v.id, d): e});
  }

  /// Sets the day back to usual.
  Future<EntryUndo> clearDay(Vendor v, Day d) => _apply({(v.id, d): null});

  /// Away: marks every date from [from] to [to] (inclusive, either order) as
  /// leave for the chosen vendors, in one action. Days before a vendor's
  /// start are skipped.
  Future<EntryUndo> markRange(Iterable<int> vendorIds, Day from, Day to) {
    final a = from.isAfter(to) ? to : from;
    final b = from.isAfter(to) ? from : to;
    final next = <(int, Day), Entry?>{};
    for (final id in vendorIds) {
      final v = _vendors[id];
      if (v == null) continue;
      for (var d = a; !d.isAfter(b); d = d.add(1)) {
        if (!counts(v, d)) continue;
        next[(id, d)] = Entry(vendorId: id, day: d, mark: DayMark.leave);
      }
    }
    return _apply(next);
  }

  Future<void> undo(EntryUndo u) async {
    await _apply(Map.of(u.previous));
  }

  // Bills ------------------------------------------------------------------

  MonthBill bill(Vendor v, Month m) => MonthBill.compute(
    vendor: v,
    rates: rates(v.id),
    entries: _entries[v.id] ?? const {},
    month: m,
  );

  Settlement? settlement(int vendorId, Month m) => _settlements[(vendorId, m)];

  Future<Settlement> settle(Vendor v, Month m, double asked) async {
    final s = Settlement(
      vendorId: v.id,
      month: m,
      asked: asked,
      register: bill(v, m).total.roundToDouble(),
      paid: _settlements[(v.id, m)]?.paid ?? false,
    );
    _settlements[(v.id, m)] = s;
    notifyListeners();
    await store.putSettlement(s);
    return s;
  }

  Future<void> setPaid(int vendorId, Month m, bool paid) async {
    final s = _settlements[(vendorId, m)];
    if (s == null) return;
    final n = s.copyWith(paid: paid);
    _settlements[(vendorId, m)] = n;
    notifyListeners();
    await store.putSettlement(n);
  }

  /// "Months settled": consecutive months, ending at the latest settled
  /// month, with at least one settled vendor.
  int get settledStreak {
    final months = _settlements.keys.map((k) => k.$2).toSet().toList()..sort();
    if (months.isEmpty) return 0;
    var streak = 1;
    for (var i = months.length - 1; i > 0; i--) {
      if (months[i - 1] == months[i].previous) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  // Deletion ---------------------------------------------------------------

  Future<void> deleteMonth(Month m) async {
    for (final map in _entries.values) {
      map.removeWhere((d, _) => m.contains(d));
    }
    _settlements.removeWhere((k, _) => k.$2 == m);
    notifyListeners();
    await store.deleteMonth(m);
  }

  /// Deletes the whole register and returns to vendor setup.
  Future<void> deleteAll() async {
    _vendors.clear();
    _rates.clear();
    _entries.clear();
    _settlements.clear();
    _settings = _settings.copyWith(setupDone: false);
    notifyListeners();
    await store.deleteRegister();
    await store.putSettings(_settings.toMap());
  }

  static String _clipNote(String note) {
    final t = note.trim();
    return t.length > Vendor.maxNote ? t.substring(0, Vendor.maxNote) : t;
  }
}
