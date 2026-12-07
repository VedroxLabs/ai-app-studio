import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../app/strings.dart';
import '../edition/edition_code.dart';
import '../guard/guard.dart';
import 'folio_store.dart';
import 'models.dart';

/// Paper sizes for card PDFs.
enum PaperSize { a4, letter, a5 }

/// App state on top of [FolioStore]. Screens listen to it.
class FolioController extends ChangeNotifier {
  FolioController({
    required this.store,
    this.verifier,
    Day Function()? today,
    Random? random,
  }) : _today = today ?? (() => Day.fromDateTime(DateTime.now())),
       _random = random ?? Random.secure();

  final FolioStore store;

  /// Null when codes are not active in this build (no public key).
  final EditionVerifier? verifier;
  final Day Function() _today;
  final Random _random;

  Folio folio = Folio();
  Map<String, String> settings = {};
  EditionHolding? edition;
  bool loaded = false;

  static const kInitials = 'initials';
  static const kCrest = 'crest';
  static const kOnboarded = 'onboarded';
  static const kTheme = 'theme';
  static const kPaper = 'paper';
  static const kEdition = 'edition';
  static const kShowSeal = 'showSeal';

  Day get today => _today();

  Future<void> load() async {
    folio = await store.load();
    settings = await store.loadSettings();
    await _loadEdition();
    loaded = true;
    notifyListeners();
  }

  Future<void> _loadEdition() async {
    final text = settings[kEdition];
    edition = (text == null || verifier == null)
        ? null
        : await verifier!.verifyEntry(text);
  }

  String _newId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 30).toRadixString(36)}';

  // Host --------------------------------------------------------------------

  bool get onboarded => settings[kOnboarded] == '1';
  String get initials => settings[kInitials] ?? '';
  String get crest => settings[kCrest] ?? 'ring';
  String get themeMode => settings[kTheme] ?? 'system';
  PaperSize get paper => PaperSize.values.firstWhere(
    (p) => p.name == settings[kPaper],
    orElse: () => PaperSize.a4,
  );
  bool get showSeal => settings[kShowSeal] != '0';

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      settings.remove(key);
    } else {
      settings[key] = value;
    }
    await store.setSetting(key, value);
    notifyListeners();
  }

  /// Keeps letters only, upper case, at most three.
  static String cleanInitials(String raw) =>
      raw.replaceAll(RegExp(r'[^A-Za-zÀ-ɏ]'), '').toUpperCase().characters3();

  Future<void> setMonogram(String initials, String crest) async {
    await _set(kInitials, cleanInitials(initials));
    await _set(kCrest, crest);
  }

  Future<void> finishWelcome({
    required String initials,
    required String crest,
    Map<String, dynamic>? sample,
  }) async {
    await setMonogram(initials, crest);
    if (sample != null) await loadSample(sample);
    await _set(kOnboarded, '1');
  }

  Future<void> setTheme(String mode) => _set(kTheme, mode);
  Future<void> setPaper(PaperSize p) => _set(kPaper, p.name);
  Future<void> setShowSeal(bool show) => _set(kShowSeal, show ? '1' : '0');

  // Edition -----------------------------------------------------------------

  /// Verifies and stores a pasted code or Founding bundle. Returns false when
  /// it is not valid (nothing is stored).
  Future<bool> enterCode(String text) async {
    final v = verifier;
    if (v == null) return false;
    final holding = await v.verifyEntry(text);
    if (holding == null) return false;
    edition = holding;
    final stored = [
      holding.owned.text,
      ...holding.guestCodes.map((c) => c.text),
    ].join(' ');
    await _set(kEdition, stored);
    return true;
  }

  Future<void> removeCode() async {
    edition = null;
    await _set(kEdition, null);
  }

  // Sample table ------------------------------------------------------------

  static const defaultCourses = [
    Strings.courseStarter,
    Strings.courseMain,
    Strings.courseSides,
    Strings.courseDessert,
    Strings.courseCoffee,
  ];

  Future<void> loadSample(Map<String, dynamic> json) async {
    String gid(String id) => 'sample-$id';
    for (final g in (json['guests'] as List).cast<Map<String, dynamic>>()) {
      final guest = Guest(
        id: gid(g['id'] as String),
        name: g['name'] as String,
        likes: g['likes'] as String? ?? '',
        avoids: (g['avoids'] as List).cast<String>(),
        sample: true,
      );
      folio.guests[guest.id] = guest;
      await store.putGuest(guest);
    }
    for (final d in (json['dinners'] as List).cast<Map<String, dynamic>>()) {
      final menu = (d['menu'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as List).cast<String>()),
      );
      final names = [
        ...defaultCourses,
        ...menu.keys.where((k) => !defaultCourses.contains(k)),
      ];
      final courses = <Course>[];
      for (final name in names) {
        final keys = <String>[];
        for (final dishName in menu[name] ?? const <String>[]) {
          final key = dishKey(dishName);
          if (!folio.dishes.containsKey(key)) {
            final dish = Dish(key: key, name: tidyName(dishName), sample: true);
            folio.dishes[key] = dish;
            await store.putDish(dish);
          }
          keys.add(key);
        }
        courses.add(Course(name: name, dishKeys: keys));
      }
      final guestIds = (d['guests'] as List).cast<String>().map(gid).toList();
      final dinner = Dinner(
        id: 'sample-${d['id']}',
        date: Day.parse(d['date'] as String),
        occasion: d['occasion'] as String,
        guestIds: guestIds,
        courses: courses,
        seatCount: max(TableShape.round.minSeats, guestIds.length),
        seats: {for (var i = 0; i < guestIds.length; i++) i: guestIds[i]},
        sample: true,
      );
      folio.dinners[dinner.id] = dinner;
      await store.putDinner(dinner);
    }
    notifyListeners();
  }

  /// One-tap removal of everything from the sample table. Dishes the host
  /// has since used in their own dinners stay.
  Future<void> removeSample() async {
    folio.dinners.removeWhere((_, d) => d.sample);
    final sampleGuests = folio.guests.values
        .where((g) => g.sample)
        .map((g) => g.id)
        .toSet();
    folio.guests.removeWhere((id, _) => sampleGuests.contains(id));
    for (final id in folio.dinners.keys.toList()) {
      final d = folio.dinners[id]!;
      folio.dinners[id] = d.copyWith(
        guestIds: d.guestIds.where((g) => !sampleGuests.contains(g)).toList(),
        seats: Map.of(d.seats)..removeWhere((_, g) => sampleGuests.contains(g)),
      );
    }
    final used = folio.dinners.values.expand((d) => d.dishKeys).toSet();
    folio.dishes.removeWhere((k, d) => d.sample && !used.contains(k));
    await store.replaceAll(folio, settings);
    notifyListeners();
  }

  // Guests ------------------------------------------------------------------

  List<Guest> get guestsSorted =>
      folio.guests.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Future<Guest> addGuest(String name) async {
    final guest = Guest(id: _newId('g'), name: tidyName(name));
    folio.guests[guest.id] = guest;
    await store.putGuest(guest);
    notifyListeners();
    return guest;
  }

  Future<void> updateGuest(Guest guest) async {
    folio.guests[guest.id] = guest;
    await store.putGuest(guest);
    notifyListeners();
  }

  /// Deletes the guest everywhere: guest card, dinner lists, seats. Guard
  /// results and cards no longer mention them.
  Future<void> deleteGuest(String id) async {
    folio.guests.remove(id);
    for (final entry in folio.dinners.entries.toList()) {
      final d = entry.value;
      if (!d.guestIds.contains(id)) continue;
      folio.dinners[entry.key] = d.copyWith(
        guestIds: d.guestIds.where((g) => g != id).toList(),
        seats: Map.of(d.seats)..removeWhere((_, g) => g == id),
        keptAnyway: d.keptAnyway.where((k) => !k.contains('|$id|')).toSet(),
      );
    }
    await store.deleteGuest(id);
    notifyListeners();
  }

  // Dinners -----------------------------------------------------------------

  List<Dinner> get upcoming =>
      folio.dinners.values.where((d) => !d.date.isBefore(today)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<Dinner> get past =>
      folio.dinners.values.where((d) => d.date.isBefore(today)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  Future<Dinner> newDinner() async {
    final dinner = Dinner(
      id: _newId('d'),
      date: today,
      courses: [for (final c in defaultCourses) Course(name: c)],
    );
    folio.dinners[dinner.id] = dinner;
    await store.putDinner(dinner);
    notifyListeners();
    return dinner;
  }

  Future<void> saveDinner(Dinner dinner) async {
    folio.dinners[dinner.id] = dinner;
    await store.putDinner(dinner);
    notifyListeners();
  }

  Future<void> deleteDinner(String id) async {
    folio.dinners.remove(id);
    await store.deleteDinner(id);
    notifyListeners();
  }

  Future<void> setGuests(String dinnerId, List<String> guestIds) async {
    final d = folio.dinners[dinnerId]!;
    final keep = guestIds.toSet();
    await saveDinner(
      d.copyWith(
        guestIds: guestIds,
        seats: Map.of(d.seats)..removeWhere((_, g) => !keep.contains(g)),
      ),
    );
  }

  /// Adds a dish to a course, creating or updating its dish book entry.
  /// Never blocked by the guard.
  Future<void> addDish(
    String dinnerId,
    int course,
    String name, {
    String? notes,
  }) async {
    final key = dishKey(name);
    if (key.isEmpty) return;
    final existing = folio.dishes[key];
    final dish = existing == null
        ? Dish(key: key, name: tidyName(name), notes: notes?.trim() ?? '')
        : (notes == null ? existing : existing.copyWith(notes: notes.trim()));
    folio.dishes[key] = dish;
    await store.putDish(dish);
    final d = folio.dinners[dinnerId]!;
    final courses = [...d.courses];
    final c = courses[course];
    if (!c.dishKeys.contains(key)) {
      courses[course] = c.copyWith(dishKeys: [...c.dishKeys, key]);
    }
    await saveDinner(d.copyWith(courses: courses));
  }

  Future<void> removeDish(String dinnerId, int course, String key) async {
    final d = folio.dinners[dinnerId]!;
    final courses = [...d.courses];
    courses[course] = courses[course].copyWith(
      dishKeys: courses[course].dishKeys.where((k) => k != key).toList(),
    );
    await saveDinner(d.copyWith(courses: courses));
  }

  Future<void> updateDish(Dish dish) async {
    folio.dishes[dish.key] = dish;
    await store.putDish(dish);
    notifyListeners();
  }

  Future<void> keepAnyway(String dinnerId, GuardNote note) async {
    final d = folio.dinners[dinnerId]!;
    await saveDinner(d.copyWith(keptAnyway: {...d.keptAnyway, note.key}));
  }

  // Dish book ---------------------------------------------------------------

  List<Dish> get dishesSorted =>
      folio.dishes.values.toList()..sort((a, b) => a.key.compareTo(b.key));

  /// Dish book suggestions for the Add dish field.
  List<Dish> suggestDishes(String query) {
    final q = dishKey(query);
    if (q.isEmpty) return const [];
    return dishesSorted.where((d) => d.key.contains(q)).take(6).toList();
  }

  /// (dinner, guest ids) where [key] was on the menu, newest first.
  List<Dinner> dinnersWithDish(String key) =>
      folio.dinners.values.where((d) => d.dishKeys.contains(key)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  // Deletion and backup -----------------------------------------------------

  Future<void> deleteAll() async {
    await store.deleteAll();
    folio = Folio();
    settings = {};
    edition = null;
    notifyListeners();
  }

  /// Plain JSON for the encryption step only. Never written unencrypted.
  Uint8List backupPayload() =>
      Uint8List.fromList(utf8.encode(jsonEncode(folioToJson(folio, settings))));

  /// Replaces all data with a decrypted backup payload.
  Future<void> restorePayload(Uint8List payload) async {
    final (restored, restoredSettings) = folioFromJson(
      jsonDecode(utf8.decode(payload)) as Map<String, dynamic>,
    );
    await store.replaceAll(restored, restoredSettings);
    folio = restored;
    settings = restoredSettings;
    await _loadEdition();
    notifyListeners();
  }
}

extension on String {
  String characters3() => length <= 3 ? this : substring(0, 3);
}
