import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../game/level_catalog.dart';
import '../../game/logic/level_data.dart';

/// Local-only storage (shared_preferences) for stars, hints, work in
/// progress and settings. Nothing leaves the device.
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._prefs) {
    final raw = _prefs.getString(_starsKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((k, v) {
          final id = int.tryParse(k);
          if (id != null && v is int && v >= 1 && v <= 3) _stars[id] = v;
        });
      } catch (_) {
        // Corrupt data: start fresh rather than crash.
      }
    }
    final hints = _prefs.getInt(_hintsKey);
    _hints = (hints ?? freeHints).clamp(0, maxHints);
  }

  static const int freeHints = 3;
  static const int maxHints = 5;

  /// Level that must be finished before any ad may appear (spec).
  static const int firstAdLevel = 3;

  static const _starsKey = 'float_rule.stars';
  static const _hintsKey = 'float_rule.hints';
  static const _colourBlindKey = 'float_rule.colour_blind';
  static const _soundKey = 'float_rule.sound';
  static const _workKey = 'float_rule.work';

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  final Map<int, int> _stars = {};
  late int _hints;

  int starsFor(int levelId) => _stars[levelId] ?? 0;
  bool isCompleted(int levelId) => _stars.containsKey(levelId);

  /// True once level 3 is finished: no ads of any kind before that.
  bool get adsAllowed => isCompleted(firstAdLevel);

  int get totalStars => _stars.values.fold(0, (a, b) => a + b);
  int get hints => _hints;
  bool get colourBlind => _prefs.getBool(_colourBlindKey) ?? false;
  bool get sound => _prefs.getBool(_soundKey) ?? true;

  /// Saved work for one level, or null.
  String? get savedWork => _prefs.getString(_workKey);

  int starsInPack(LevelCatalog catalog, PackInfo pack) {
    var sum = 0;
    for (final l in catalog.levelsIn(pack)) {
      sum += starsFor(l.id);
    }
    return sum;
  }

  int completedInPack(LevelCatalog catalog, PackInfo pack) =>
      catalog.levelsIn(pack).where((l) => isCompleted(l.id)).length;

  bool isPackUnlocked(PackInfo pack) => totalStars >= pack.unlockStars;

  /// Open if its pack is open and it is the pack's first level or the level
  /// before it is finished.
  bool isLevelUnlocked(LevelCatalog catalog, LevelData level) {
    final pack = catalog.packOf(level);
    if (!isPackUnlocked(pack)) return false;
    if (isCompleted(level.id)) return true;
    final inPack = catalog.levelsIn(pack);
    if (inPack.first.id == level.id) return true;
    return isCompleted(level.id - 1);
  }

  /// Where "Play" / "Continue" goes: the first open, unfinished level.
  LevelData continueLevel(LevelCatalog catalog) {
    for (final l in catalog.levels) {
      if (!isCompleted(l.id) && isLevelUnlocked(catalog, l)) return l;
    }
    LevelData? last;
    for (final l in catalog.levels) {
      if (isCompleted(l.id)) last = l;
    }
    return last ?? catalog.levels.first;
  }

  /// Keeps the best result.
  Future<void> recordResult(int levelId, int stars) async {
    final best = stars > starsFor(levelId) ? stars : starsFor(levelId);
    _stars[levelId] = best.clamp(1, 3);
    await _prefs.remove(_workKey);
    notifyListeners();
    await _prefs.setString(
      _starsKey,
      jsonEncode({for (final e in _stars.entries) '${e.key}': e.value}),
    );
  }

  /// Spends a hint. Returns false if none are left.
  bool useHint() {
    if (_hints <= 0) return false;
    _hints--;
    notifyListeners();
    _prefs.setInt(_hintsKey, _hints);
    return true;
  }

  bool get canEarnHint => _hints < maxHints;

  /// One hint from an opt-in rewarded ad, up to [maxHints] held.
  Future<bool> addHint() async {
    if (!canEarnHint) return false;
    _hints++;
    notifyListeners();
    await _prefs.setInt(_hintsKey, _hints);
    return true;
  }

  Future<void> saveWork(String data) => _prefs.setString(_workKey, data);

  Future<void> setColourBlind(bool value) async {
    await _prefs.setBool(_colourBlindKey, value);
    notifyListeners();
  }

  Future<void> setSound(bool value) async {
    await _prefs.setBool(_soundKey, value);
    notifyListeners();
  }
}
