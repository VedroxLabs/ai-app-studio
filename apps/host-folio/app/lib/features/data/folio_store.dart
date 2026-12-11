import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Local SQLite storage. Nothing here leaves the device. The database file is
/// excluded from cloud backup (android/app/src/main/res/xml, HF-5).
class FolioStore {
  FolioStore(this._db);

  final Database _db;

  static const fileName = 'host_folio.db';
  static const _version = 1;

  /// [singleInstance] false gives tests a fresh in-memory database per open.
  static Future<FolioStore> open(
    DatabaseFactory factory,
    String path, {
    bool singleInstance = true,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        singleInstance: singleInstance,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => _create(db),
      ),
    );
    return FolioStore(db);
  }

  static Future<void> _create(Database db) async {
    final batch = db.batch()
      ..execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)')
      ..execute(
        'CREATE TABLE guests (id TEXT PRIMARY KEY, name TEXT NOT NULL, '
        'likes TEXT NOT NULL, avoids TEXT NOT NULL, notes TEXT NOT NULL, '
        'sample INTEGER NOT NULL)',
      )
      ..execute(
        'CREATE TABLE dishes (key TEXT PRIMARY KEY, name TEXT NOT NULL, '
        'notes TEXT NOT NULL, sample INTEGER NOT NULL)',
      )
      ..execute(
        'CREATE TABLE dinners (id TEXT PRIMARY KEY, date TEXT NOT NULL, '
        'occasion TEXT NOT NULL, shape TEXT NOT NULL, seat_count INTEGER NOT '
        'NULL, kept_anyway TEXT NOT NULL, thanks_note TEXT NOT NULL, '
        'sample INTEGER NOT NULL)',
      )
      ..execute(
        'CREATE TABLE dinner_guests (dinner_id TEXT NOT NULL REFERENCES '
        'dinners(id) ON DELETE CASCADE, guest_id TEXT NOT NULL REFERENCES '
        'guests(id) ON DELETE CASCADE, pos INTEGER NOT NULL, '
        'PRIMARY KEY (dinner_id, guest_id))',
      )
      ..execute(
        'CREATE TABLE courses (dinner_id TEXT NOT NULL REFERENCES dinners(id) '
        'ON DELETE CASCADE, pos INTEGER NOT NULL, name TEXT NOT NULL, '
        'PRIMARY KEY (dinner_id, pos))',
      )
      ..execute(
        'CREATE TABLE menu_dishes (dinner_id TEXT NOT NULL REFERENCES '
        'dinners(id) ON DELETE CASCADE, course_pos INTEGER NOT NULL, '
        'pos INTEGER NOT NULL, dish_key TEXT NOT NULL REFERENCES dishes(key), '
        'PRIMARY KEY (dinner_id, course_pos, pos))',
      )
      ..execute(
        'CREATE TABLE seats (dinner_id TEXT NOT NULL REFERENCES dinners(id) '
        'ON DELETE CASCADE, seat INTEGER NOT NULL, guest_id TEXT NOT NULL '
        'REFERENCES guests(id) ON DELETE CASCADE, PRIMARY KEY (dinner_id, '
        'seat))',
      );
    await batch.commit(noResult: true);
  }

  Future<void> close() => _db.close();

  // Settings ----------------------------------------------------------------

  Future<Map<String, String>> loadSettings() async {
    final rows = await _db.query('settings');
    return {for (final r in rows) r['key']! as String: r['value']! as String};
  }

  Future<void> setSetting(String key, String? value) async {
    if (value == null) {
      await _db.delete('settings', where: 'key = ?', whereArgs: [key]);
    } else {
      await _db.insert('settings', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // Load ----------------------------------------------------------------------

  Future<Folio> load() async {
    final folio = Folio();
    for (final r in await _db.query('guests')) {
      final g = Guest(
        id: r['id']! as String,
        name: r['name']! as String,
        likes: r['likes']! as String,
        avoids: (jsonDecode(r['avoids']! as String) as List).cast<String>(),
        notes: r['notes']! as String,
        sample: r['sample'] == 1,
      );
      folio.guests[g.id] = g;
    }
    for (final r in await _db.query('dishes')) {
      final d = Dish(
        key: r['key']! as String,
        name: r['name']! as String,
        notes: r['notes']! as String,
        sample: r['sample'] == 1,
      );
      folio.dishes[d.key] = d;
    }
    final guestRows = await _db.query('dinner_guests', orderBy: 'pos');
    final courseRows = await _db.query('courses', orderBy: 'pos');
    final menuRows = await _db.query('menu_dishes', orderBy: 'pos');
    final seatRows = await _db.query('seats');
    for (final r in await _db.query('dinners')) {
      final id = r['id']! as String;
      final courses = [
        for (final c in courseRows.where((c) => c['dinner_id'] == id))
          Course(
            name: c['name']! as String,
            dishKeys: [
              for (final m in menuRows.where(
                (m) => m['dinner_id'] == id && m['course_pos'] == c['pos'],
              ))
                m['dish_key']! as String,
            ],
          ),
      ];
      folio.dinners[id] = Dinner(
        id: id,
        date: Day.parse(r['date']! as String),
        occasion: r['occasion']! as String,
        guestIds: [
          for (final g in guestRows.where((g) => g['dinner_id'] == id))
            g['guest_id']! as String,
        ],
        courses: courses,
        shape: TableShape.values.byName(r['shape']! as String),
        seatCount: r['seat_count']! as int,
        seats: {
          for (final s in seatRows.where((s) => s['dinner_id'] == id))
            s['seat']! as int: s['guest_id']! as String,
        },
        keptAnyway: (jsonDecode(r['kept_anyway']! as String) as List)
            .cast<String>()
            .toSet(),
        thanksNote: r['thanks_note']! as String,
        sample: r['sample'] == 1,
      );
    }
    return folio;
  }

  // Writes --------------------------------------------------------------------

  static Map<String, Object?> _guestRow(Guest g) => {
    'id': g.id,
    'name': g.name,
    'likes': g.likes,
    'avoids': jsonEncode(g.avoids),
    'notes': g.notes,
    'sample': g.sample ? 1 : 0,
  };

  static Map<String, Object?> _dishRow(Dish d) => {
    'key': d.key,
    'name': d.name,
    'notes': d.notes,
    'sample': d.sample ? 1 : 0,
  };

  Future<void> putGuest(Guest g) => _db.insert(
    'guests',
    _guestRow(g),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  /// Deletes the guest row; dinner links and seats cascade.
  Future<void> deleteGuest(String id) =>
      _db.delete('guests', where: 'id = ?', whereArgs: [id]);

  Future<void> putDish(Dish d) => _db.insert(
    'dishes',
    _dishRow(d),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<void> putDinner(Dinner d) =>
      _db.transaction((txn) => _putDinner(txn, d));

  static Future<void> _putDinner(DatabaseExecutor txn, Dinner d) async {
    await txn.delete('dinners', where: 'id = ?', whereArgs: [d.id]);
    await txn.insert('dinners', {
      'id': d.id,
      'date': d.date.iso,
      'occasion': d.occasion,
      'shape': d.shape.name,
      'seat_count': d.seatCount,
      'kept_anyway': jsonEncode(d.keptAnyway.toList()..sort()),
      'thanks_note': d.thanksNote,
      'sample': d.sample ? 1 : 0,
    });
    for (var i = 0; i < d.guestIds.length; i++) {
      await txn.insert('dinner_guests', {
        'dinner_id': d.id,
        'guest_id': d.guestIds[i],
        'pos': i,
      });
    }
    for (var c = 0; c < d.courses.length; c++) {
      await txn.insert('courses', {
        'dinner_id': d.id,
        'pos': c,
        'name': d.courses[c].name,
      });
      final keys = d.courses[c].dishKeys;
      for (var i = 0; i < keys.length; i++) {
        await txn.insert('menu_dishes', {
          'dinner_id': d.id,
          'course_pos': c,
          'pos': i,
          'dish_key': keys[i],
        });
      }
    }
    for (final e in d.seats.entries) {
      await txn.insert('seats', {
        'dinner_id': d.id,
        'seat': e.key,
        'guest_id': e.value,
      });
    }
  }

  Future<void> deleteDinner(String id) =>
      _db.delete('dinners', where: 'id = ?', whereArgs: [id]);

  /// Removes every row in every table.
  Future<void> deleteAll() => _db.transaction((txn) async {
    for (final t in [
      'seats',
      'menu_dishes',
      'courses',
      'dinner_guests',
      'dinners',
      'dishes',
      'guests',
      'settings',
    ]) {
      await txn.delete(t);
    }
  });

  /// Replaces all data (restore, sample table removal) in one transaction.
  Future<void> replaceAll(Folio folio, Map<String, String> settings) =>
      _db.transaction((txn) async {
        for (final t in [
          'seats',
          'menu_dishes',
          'courses',
          'dinner_guests',
          'dinners',
          'dishes',
          'guests',
          'settings',
        ]) {
          await txn.delete(t);
        }
        for (final e in settings.entries) {
          await txn.insert('settings', {'key': e.key, 'value': e.value});
        }
        for (final g in folio.guests.values) {
          await txn.insert('guests', _guestRow(g));
        }
        for (final d in folio.dishes.values) {
          await txn.insert('dishes', _dishRow(d));
        }
        for (final d in folio.dinners.values) {
          await _putDinner(txn, d);
        }
      });

  /// Row counts per table (tests and diagnostics).
  Future<Map<String, int>> rowCounts() async {
    final result = <String, int>{};
    for (final t in [
      'settings',
      'guests',
      'dishes',
      'dinners',
      'dinner_guests',
      'courses',
      'menu_dishes',
      'seats',
    ]) {
      result[t] =
          Sqflite.firstIntValue(
            await _db.rawQuery('SELECT COUNT(*) FROM $t'),
          ) ??
          0;
    }
    return result;
  }
}

/// JSON form of the whole folio for the encrypted backup file only.
Map<String, Object?> folioToJson(Folio folio, Map<String, String> settings) => {
  'format': 'host-folio-backup',
  'version': 1,
  'settings': settings,
  'guests': [
    for (final g in folio.guests.values)
      {
        'id': g.id,
        'name': g.name,
        'likes': g.likes,
        'avoids': g.avoids,
        'notes': g.notes,
        'sample': g.sample,
      },
  ],
  'dishes': [
    for (final d in folio.dishes.values)
      {'key': d.key, 'name': d.name, 'notes': d.notes, 'sample': d.sample},
  ],
  'dinners': [
    for (final d in folio.dinners.values)
      {
        'id': d.id,
        'date': d.date.iso,
        'occasion': d.occasion,
        'guests': d.guestIds,
        'courses': [
          for (final c in d.courses) {'name': c.name, 'dishes': c.dishKeys},
        ],
        'shape': d.shape.name,
        'seatCount': d.seatCount,
        'seats': {for (final e in d.seats.entries) '${e.key}': e.value},
        'keptAnyway': d.keptAnyway.toList(),
        'thanksNote': d.thanksNote,
        'sample': d.sample,
      },
  ],
};

/// Inverse of [folioToJson]. Throws [FormatException] on anything else.
(Folio, Map<String, String>) folioFromJson(Map<String, dynamic> json) {
  if (json['format'] != 'host-folio-backup') {
    throw const FormatException('not a Host Folio backup');
  }
  final folio = Folio();
  for (final g in (json['guests'] as List).cast<Map<String, dynamic>>()) {
    folio.guests[g['id'] as String] = Guest(
      id: g['id'] as String,
      name: g['name'] as String,
      likes: g['likes'] as String,
      avoids: (g['avoids'] as List).cast<String>(),
      notes: g['notes'] as String,
      sample: g['sample'] as bool,
    );
  }
  for (final d in (json['dishes'] as List).cast<Map<String, dynamic>>()) {
    folio.dishes[d['key'] as String] = Dish(
      key: d['key'] as String,
      name: d['name'] as String,
      notes: d['notes'] as String,
      sample: d['sample'] as bool,
    );
  }
  for (final d in (json['dinners'] as List).cast<Map<String, dynamic>>()) {
    folio.dinners[d['id'] as String] = Dinner(
      id: d['id'] as String,
      date: Day.parse(d['date'] as String),
      occasion: d['occasion'] as String,
      guestIds: (d['guests'] as List).cast<String>(),
      courses: [
        for (final c in (d['courses'] as List).cast<Map<String, dynamic>>())
          Course(
            name: c['name'] as String,
            dishKeys: (c['dishes'] as List).cast<String>(),
          ),
      ],
      shape: TableShape.values.byName(d['shape'] as String),
      seatCount: d['seatCount'] as int,
      seats: {
        for (final e in (d['seats'] as Map<String, dynamic>).entries)
          int.parse(e.key): e.value as String,
      },
      keptAnyway: (d['keptAnyway'] as List).cast<String>().toSet(),
      thanksNote: d['thanksNote'] as String,
      sample: d['sample'] as bool,
    );
  }
  final settings = (json['settings'] as Map<String, dynamic>).map(
    (k, v) => MapEntry(k, v as String),
  );
  return (folio, settings);
}
