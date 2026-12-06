import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../game/content.dart';

/// Local progress and settings (shared_preferences only; nothing leaves
/// the device). Stars, bests, the Overtime best, and the four toggles.
/// Rewards from ads are never stored here.
class ProgressStore {
  ProgressStore._(this._prefs) {
    _stars = _readMap(_starsKey);
    _best = _readMap(_bestKey);
  }

  static const String _prefix = 'boiler_shift.';
  static const String _starsKey = '${_prefix}stars';
  static const String _bestKey = '${_prefix}best';
  static const String _overtimeKey = '${_prefix}overtime_best';
  static const String _musicKey = '${_prefix}music';
  static const String _sfxKey = '${_prefix}sfx';
  static const String _scanKey = '${_prefix}scanlines';
  static const String _hapticsKey = '${_prefix}haptics';

  /// Every key this store writes (tests check nothing else is stored).
  static const Set<String> keys = {
    _starsKey,
    _bestKey,
    _overtimeKey,
    _musicKey,
    _sfxKey,
    _scanKey,
    _hapticsKey,
  };

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  late Map<int, int> _stars;
  late Map<int, int> _best;

  Map<int, int> _readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in m.entries) int.parse(e.key): e.value as int};
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeMap(String key, Map<int, int> m) => _prefs.setString(
    key,
    jsonEncode({for (final e in m.entries) '${e.key}': e.value}),
  );

  int stars(int id) => _stars[id] ?? 0;
  int? best(int id) => _best[id];
  int? get overtimeBest => _prefs.getInt(_overtimeKey);

  bool unlocked(int id) => id == 1 || stars(id - 1) > 0;
  bool get overtimeUnlocked => stars(Content.overtimeAfter) > 0;
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);

  /// "Clock in" goes straight to the next shift: the first unlocked shift
  /// not yet cleared, or the last one when all are cleared.
  int get nextShift {
    for (var i = 1; i <= Content.shiftCount; i++) {
      if (unlocked(i) && stars(i) == 0) return i;
    }
    return Content.shiftCount;
  }

  /// Records a finished shift. Returns true for a new best score.
  Future<bool> recordShift(int id, {required int stars, required int score}) {
    if (stars > this.stars(id)) _stars[id] = stars;
    final prev = _best[id];
    final isBest = prev == null || score > prev;
    if (isBest) _best[id] = score;
    return Future.wait([
      _writeMap(_starsKey, _stars),
      _writeMap(_bestKey, _best),
    ]).then((_) => isBest);
  }

  Future<bool> recordOvertime(int score) async {
    final prev = overtimeBest;
    if (prev != null && score <= prev) return false;
    await _prefs.setInt(_overtimeKey, score);
    return true;
  }

  bool get music => _prefs.getBool(_musicKey) ?? true;
  bool get sfx => _prefs.getBool(_sfxKey) ?? true;
  bool get scanlines => _prefs.getBool(_scanKey) ?? true;
  bool get haptics => _prefs.getBool(_hapticsKey) ?? true;
  Future<void> setMusic(bool v) => _prefs.setBool(_musicKey, v);
  Future<void> setSfx(bool v) => _prefs.setBool(_sfxKey, v);
  Future<void> setScanlines(bool v) => _prefs.setBool(_scanKey, v);
  Future<void> setHaptics(bool v) => _prefs.setBool(_hapticsKey, v);

  /// Clears stars and bests (settings stay).
  Future<void> resetProgress() async {
    _stars = {};
    _best = {};
    await _prefs.remove(_starsKey);
    await _prefs.remove(_bestKey);
    await _prefs.remove(_overtimeKey);
  }
}
