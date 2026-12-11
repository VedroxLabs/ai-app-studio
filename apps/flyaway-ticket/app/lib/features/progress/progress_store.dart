import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../game/content.dart';

/// Local progress and settings (shared_preferences only; nothing leaves
/// the device): stars, best times and scores, the Daily Wind best, and the
/// four toggles. Rewards from ads are never stored here.
class ProgressStore {
  ProgressStore._(this._prefs) {
    _stars = _readMap(_starsKey);
    _bestScore = _readMap(_scoreKey);
    _bestTenths = _readMap(_timeKey);
  }

  static const String _prefix = 'flyaway_ticket.';
  static const String _starsKey = '${_prefix}stars';
  static const String _scoreKey = '${_prefix}best_score';
  static const String _timeKey = '${_prefix}best_time';
  static const String _dailyKey = '${_prefix}daily_best';
  static const String _musicKey = '${_prefix}music';
  static const String _sfxKey = '${_prefix}sfx';
  static const String _hapticsKey = '${_prefix}haptics';
  static const String _particlesKey = '${_prefix}reduce_particles';

  /// Every key this store writes (tests check nothing else is stored).
  static const Set<String> keys = {
    _starsKey,
    _scoreKey,
    _timeKey,
    _dailyKey,
    _musicKey,
    _sfxKey,
    _hapticsKey,
    _particlesKey,
  };

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  late Map<int, int> _stars;
  late Map<int, int> _bestScore;

  /// Best catch times in tenths of a second.
  late Map<int, int> _bestTenths;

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
  int? bestScore(int id) => _bestScore[id];
  double? bestTime(int id) {
    final t = _bestTenths[id];
    return t == null ? null : t / 10;
  }

  bool unlocked(int id) => id == 1 || stars(id - 1) > 0;
  bool get dailyUnlocked => stars(Content.dailyAfter) > 0;
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);

  /// "Chase" goes straight to the next chase: the first unlocked chase not
  /// yet caught, or the last one when all are caught.
  int get nextChase {
    for (var i = 1; i <= Content.chaseCount; i++) {
      if (unlocked(i) && stars(i) == 0) return i;
    }
    return Content.chaseCount;
  }

  /// Records a catch. Returns true for a new best score.
  Future<bool> recordCatch(
    int id, {
    required int stars,
    required int score,
    required double seconds,
  }) {
    if (stars > this.stars(id)) _stars[id] = stars;
    final prev = _bestScore[id];
    final isBest = prev == null || score > prev;
    if (isBest) _bestScore[id] = score;
    final tenths = (seconds * 10).round();
    final prevT = _bestTenths[id];
    if (prevT == null || tenths < prevT) _bestTenths[id] = tenths;
    return Future.wait([
      _writeMap(_starsKey, _stars),
      _writeMap(_scoreKey, _bestScore),
      _writeMap(_timeKey, _bestTenths),
    ]).then((_) => isBest);
  }

  /// Today's Daily Wind best time (seconds), or null.
  double? dailyBest(int date) {
    final raw = _prefs.getString(_dailyKey);
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2 || int.tryParse(parts[0]) != date) return null;
    final t = int.tryParse(parts[1]);
    return t == null ? null : t / 10;
  }

  /// Records a Daily Wind catch. True for a new best today.
  Future<bool> recordDaily(int date, double seconds) async {
    final prev = dailyBest(date);
    if (prev != null && seconds >= prev) return false;
    await _prefs.setString(_dailyKey, '$date:${(seconds * 10).round()}');
    return true;
  }

  bool get music => _prefs.getBool(_musicKey) ?? true;
  bool get sfx => _prefs.getBool(_sfxKey) ?? true;
  bool get haptics => _prefs.getBool(_hapticsKey) ?? true;
  bool get reduceParticles => _prefs.getBool(_particlesKey) ?? false;
  Future<void> setMusic(bool v) => _prefs.setBool(_musicKey, v);
  Future<void> setSfx(bool v) => _prefs.setBool(_sfxKey, v);
  Future<void> setHaptics(bool v) => _prefs.setBool(_hapticsKey, v);
  Future<void> setReduceParticles(bool v) => _prefs.setBool(_particlesKey, v);

  /// Clears stars, bests and the Daily Wind best (settings stay).
  Future<void> resetProgress() async {
    _stars = {};
    _bestScore = {};
    _bestTenths = {};
    await _prefs.remove(_starsKey);
    await _prefs.remove(_scoreKey);
    await _prefs.remove(_timeKey);
    await _prefs.remove(_dailyKey);
  }
}
