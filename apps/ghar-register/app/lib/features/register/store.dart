import 'day.dart';
import 'models.dart';

/// Everything the register keeps on the device.
class StoreSnapshot {
  StoreSnapshot({
    required this.vendors,
    required this.rates,
    required this.entries,
    required this.settlements,
    required this.settings,
  });

  final List<Vendor> vendors;
  final List<RateChange> rates;
  final List<Entry> entries;
  final List<Settlement> settlements;
  final Map<String, String> settings;
}

/// Local storage for the register. Production uses SQLite
/// ([SqliteRegisterStore]); tests use [MemoryRegisterStore]. Nothing here
/// talks to the network.
abstract class RegisterStore {
  Future<StoreSnapshot> load();

  /// Saves a new vendor and returns its id (the given id is ignored).
  Future<int> insertVendor(Vendor v);
  Future<void> updateVendor(Vendor v);

  /// Deletes the vendor with its rates, entries and settlements.
  Future<void> deleteVendor(int id);
  Future<void> putRate(RateChange r);

  /// Writes [put] and removes the entries at [remove] in one transaction.
  Future<void> writeEntries({
    List<Entry> put = const [],
    List<(int, Day)> remove = const [],
  });
  Future<void> putSettlement(Settlement s);

  /// Deletes all entries and settlements of [month] for every vendor.
  Future<void> deleteMonth(Month month);

  /// Deletes vendors, rates, entries and settlements (keeps settings).
  Future<void> deleteRegister();
  Future<void> putSettings(Map<String, String> settings);
}

/// In-memory store for tests and previews.
class MemoryRegisterStore implements RegisterStore {
  final Map<int, Vendor> vendors = {};
  final Map<(int, int), RateChange> rates = {};
  final Map<(int, int), Entry> entries = {};
  final Map<(int, int), Settlement> settlements = {};
  Map<String, String> settings = {};
  int _nextId = 1;

  @override
  Future<StoreSnapshot> load() async => StoreSnapshot(
    vendors: vendors.values.toList(),
    rates: rates.values.toList(),
    entries: entries.values.toList(),
    settlements: settlements.values.toList(),
    settings: Map.of(settings),
  );

  @override
  Future<int> insertVendor(Vendor v) async {
    final id = _nextId++;
    vendors[id] = v.copyWith(id: id);
    return id;
  }

  @override
  Future<void> updateVendor(Vendor v) async => vendors[v.id] = v;

  @override
  Future<void> deleteVendor(int id) async {
    vendors.remove(id);
    rates.removeWhere((k, _) => k.$1 == id);
    entries.removeWhere((k, _) => k.$1 == id);
    settlements.removeWhere((k, _) => k.$1 == id);
  }

  @override
  Future<void> putRate(RateChange r) async =>
      rates[(r.vendorId, r.from.key)] = r;

  @override
  Future<void> writeEntries({
    List<Entry> put = const [],
    List<(int, Day)> remove = const [],
  }) async {
    for (final r in remove) {
      entries.remove((r.$1, r.$2.key));
    }
    for (final e in put) {
      entries[(e.vendorId, e.day.key)] = e;
    }
  }

  @override
  Future<void> putSettlement(Settlement s) async =>
      settlements[(s.vendorId, s.month.key)] = s;

  @override
  Future<void> deleteMonth(Month month) async {
    entries.removeWhere((_, e) => month.contains(e.day));
    settlements.removeWhere((_, s) => s.month == month);
  }

  @override
  Future<void> deleteRegister() async {
    vendors.clear();
    rates.clear();
    entries.clear();
    settlements.clear();
  }

  @override
  Future<void> putSettings(Map<String, String> s) async => settings = Map.of(s);
}
