import 'package:sqflite/sqflite.dart';

import 'day.dart';
import 'models.dart';
import 'store.dart';

/// SQLite storage in the app's private database directory. Covered by Auto
/// Backup (compliance GR-8); never sent anywhere by the app.
class SqliteRegisterStore implements RegisterStore {
  SqliteRegisterStore({this.fileName = 'ghar_register.db'});

  final String fileName;
  Future<Database>? _db;

  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      '$dir/$fileName',
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE vendors(id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'preset TEXT NOT NULL, name TEXT NOT NULL, shape INTEGER NOT NULL, '
          'usual REAL NOT NULL, unit TEXT NOT NULL, free_leaves INTEGER NOT NULL, '
          'no_deduction INTEGER NOT NULL, note TEXT NOT NULL, '
          'start INTEGER NOT NULL, sort INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE rates(vendor_id INTEGER NOT NULL, from_day INTEGER NOT NULL, '
          'rate REAL NOT NULL, PRIMARY KEY(vendor_id, from_day))',
        );
        await db.execute(
          'CREATE TABLE entries(vendor_id INTEGER NOT NULL, day INTEGER NOT NULL, '
          'mark INTEGER NOT NULL, qty REAL NOT NULL, PRIMARY KEY(vendor_id, day))',
        );
        await db.execute(
          'CREATE TABLE settlements(vendor_id INTEGER NOT NULL, ym INTEGER NOT NULL, '
          'asked REAL NOT NULL, register REAL NOT NULL, paid INTEGER NOT NULL, '
          'PRIMARY KEY(vendor_id, ym))',
        );
        await db.execute(
          'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
  }

  Map<String, Object?> _vendorRow(Vendor v) => {
    'preset': v.presetKey,
    'name': v.name,
    'shape': v.shape.index,
    'usual': v.usual,
    'unit': v.unit,
    'free_leaves': v.freeLeaves,
    'no_deduction': v.noDeduction ? 1 : 0,
    'note': v.note,
    'start': v.start.key,
    'sort': v.order,
  };

  @override
  Future<StoreSnapshot> load() async {
    final d = await db;
    final vendors = [
      for (final r in await d.query('vendors'))
        Vendor(
          id: r['id'] as int,
          presetKey: r['preset'] as String,
          name: r['name'] as String,
          shape: ServiceShape.values[r['shape'] as int],
          usual: (r['usual'] as num).toDouble(),
          unit: r['unit'] as String,
          freeLeaves: r['free_leaves'] as int,
          noDeduction: r['no_deduction'] == 1,
          note: r['note'] as String,
          start: Day.fromKey(r['start'] as int),
          order: r['sort'] as int,
        ),
    ];
    final rates = [
      for (final r in await d.query('rates'))
        RateChange(
          vendorId: r['vendor_id'] as int,
          from: Day.fromKey(r['from_day'] as int),
          rate: (r['rate'] as num).toDouble(),
        ),
    ];
    final entries = [
      for (final r in await d.query('entries'))
        Entry(
          vendorId: r['vendor_id'] as int,
          day: Day.fromKey(r['day'] as int),
          mark: DayMark.values[r['mark'] as int],
          qty: (r['qty'] as num).toDouble(),
        ),
    ];
    final settlements = [
      for (final r in await d.query('settlements'))
        Settlement(
          vendorId: r['vendor_id'] as int,
          month: Month((r['ym'] as int) ~/ 100, (r['ym'] as int) % 100),
          asked: (r['asked'] as num).toDouble(),
          register: (r['register'] as num).toDouble(),
          paid: r['paid'] == 1,
        ),
    ];
    final settings = {
      for (final r in await d.query('settings'))
        r['key'] as String: r['value'] as String,
    };
    return StoreSnapshot(
      vendors: vendors,
      rates: rates,
      entries: entries,
      settlements: settlements,
      settings: settings,
    );
  }

  @override
  Future<int> insertVendor(Vendor v) async =>
      (await db).insert('vendors', _vendorRow(v));

  @override
  Future<void> updateVendor(Vendor v) async => (await db).update(
    'vendors',
    _vendorRow(v),
    where: 'id = ?',
    whereArgs: [v.id],
  );

  @override
  Future<void> deleteVendor(int id) async {
    await (await db).transaction((t) async {
      for (final table in ['rates', 'entries', 'settlements']) {
        await t.delete(table, where: 'vendor_id = ?', whereArgs: [id]);
      }
      await t.delete('vendors', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<void> putRate(RateChange r) async => (await db).insert('rates', {
    'vendor_id': r.vendorId,
    'from_day': r.from.key,
    'rate': r.rate,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> writeEntries({
    List<Entry> put = const [],
    List<(int, Day)> remove = const [],
  }) async {
    await (await db).transaction((t) async {
      final b = t.batch();
      for (final r in remove) {
        b.delete(
          'entries',
          where: 'vendor_id = ? AND day = ?',
          whereArgs: [r.$1, r.$2.key],
        );
      }
      for (final e in put) {
        b.insert('entries', {
          'vendor_id': e.vendorId,
          'day': e.day.key,
          'mark': e.mark.index,
          'qty': e.qty,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await b.commit(noResult: true);
    });
  }

  @override
  Future<void> putSettlement(Settlement s) async =>
      (await db).insert('settlements', {
        'vendor_id': s.vendorId,
        'ym': s.month.key,
        'asked': s.asked,
        'register': s.register,
        'paid': s.paid ? 1 : 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> deleteMonth(Month month) async {
    await (await db).transaction((t) async {
      await t.delete(
        'entries',
        where: 'day BETWEEN ? AND ?',
        whereArgs: [month.first.key, month.last.key],
      );
      await t.delete('settlements', where: 'ym = ?', whereArgs: [month.key]);
    });
  }

  @override
  Future<void> deleteRegister() async {
    await (await db).transaction((t) async {
      for (final table in ['vendors', 'rates', 'entries', 'settlements']) {
        await t.delete(table);
      }
    });
  }

  @override
  Future<void> putSettings(Map<String, String> settings) async {
    await (await db).transaction((t) async {
      await t.delete('settings');
      for (final e in settings.entries) {
        await t.insert('settings', {'key': e.key, 'value': e.value});
      }
    });
  }
}
