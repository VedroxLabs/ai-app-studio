import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../game/content.dart';
import '../../game/engine/melody.dart';

/// Local progress and settings (shared_preferences only; nothing leaves the
/// device): stars, bests, Long Span bests, up to 20 kept melodies, the
/// last run's melody (title whistle), and the settings. Rewards from ads
/// are never stored here.
class ProgressStore {
  ProgressStore._(this._prefs) {
    _stars = _readMap(_starsKey);
    _best = _readMap(_bestKey);
    _combo = _readMap(_comboKey);
    _melodies = _readMelodies();
  }

  static const String _prefix = 'cable_harp.';
  static const String _starsKey = '${_prefix}stars';
  static const String _bestKey = '${_prefix}best';
  static const String _comboKey = '${_prefix}combo';
  static const String _longBestKey = '${_prefix}long_best';
  static const String _longMetresKey = '${_prefix}long_metres';
  static const String _melodiesKey = '${_prefix}melodies';
  static const String _lastMelodyKey = '${_prefix}last_melody';
  static const String _musicKey = '${_prefix}music';
  static const String _sfxKey = '${_prefix}sfx';
  static const String _hapticsKey = '${_prefix}haptics';
  static const String _offsetKey = '${_prefix}beat_offset_ms';

  /// Every key this store writes (tests check nothing else is stored).
  static const Set<String> keys = {
    _starsKey,
    _bestKey,
    _comboKey,
    _longBestKey,
    _longMetresKey,
    _melodiesKey,
    _lastMelodyKey,
    _musicKey,
    _sfxKey,
    _hapticsKey,
    _offsetKey,
  };

  static const int maxMelodies = 20;
  static const int minOffsetMs = -100;
  static const int maxOffsetMs = 100;

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  late Map<int, int> _stars;
  late Map<int, int> _best;
  late Map<int, int> _combo;
  late List<Melody> _melodies;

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

  List<Melody> _readMelodies() {
    final raw = _prefs.getString(_melodiesKey);
    if (raw == null) return [];
    try {
      return [
        for (final m in jsonDecode(raw) as List)
          Melody.fromJson(m as Map<String, dynamic>),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeMelodies() => _prefs.setString(
    _melodiesKey,
    jsonEncode([for (final m in _melodies) m.toJson()]),
  );

  int stars(int id) => _stars[id] ?? 0;
  int? best(int id) => _best[id];
  int? bestCombo(int id) => _combo[id];
  int? get longBest => _prefs.getInt(_longBestKey);
  int? get longMetres => _prefs.getInt(_longMetresKey);

  bool unlocked(int id) => id == 1 || stars(id - 1) > 0;
  bool get longUnlocked => stars(Content.longAfter) > 0;
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);

  /// "Play" goes to the next span: the first unlocked span not yet cleared,
  /// or the last one when all are cleared.
  int get nextSpan {
    for (var i = 1; i <= Content.spanCount; i++) {
      if (unlocked(i) && stars(i) == 0) return i;
    }
    return Content.spanCount;
  }

  /// Records a cleared span. Returns true for a new best score.
  Future<bool> recordSpan(
    int id, {
    required int stars,
    required int score,
    required int combo,
  }) async {
    if (stars > this.stars(id)) _stars[id] = stars;
    if (combo > (_combo[id] ?? -1)) _combo[id] = combo;
    final prev = _best[id];
    final isBest = prev == null || score > prev;
    if (isBest) _best[id] = score;
    await Future.wait([
      _writeMap(_starsKey, _stars),
      _writeMap(_bestKey, _best),
      _writeMap(_comboKey, _combo),
    ]);
    return isBest;
  }

  Future<bool> recordLong({required int score, required int metres}) async {
    if (metres > (longMetres ?? -1)) {
      await _prefs.setInt(_longMetresKey, metres);
    }
    final prev = longBest;
    if (prev != null && score <= prev) return false;
    await _prefs.setInt(_longBestKey, score);
    return true;
  }

  // ------------------------------------------------------------- melodies

  List<Melody> get melodies => List.unmodifiable(_melodies);
  bool get melodiesFull => _melodies.length >= maxMelodies;

  /// Keeps [m]. False (nothing stored) when 20 are already kept.
  Future<bool> keepMelody(Melody m) async {
    if (melodiesFull) return false;
    _melodies.add(m);
    await _writeMelodies();
    return true;
  }

  Future<void> renameMelody(int index, String name) async {
    _melodies[index].name = name;
    await _writeMelodies();
  }

  Future<void> deleteMelody(int index) async {
    _melodies.removeAt(index);
    await _writeMelodies();
  }

  Melody? get lastMelody {
    final raw = _prefs.getString(_lastMelodyKey);
    if (raw == null) return null;
    try {
      return Melody.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastMelody(Melody m) =>
      _prefs.setString(_lastMelodyKey, jsonEncode(m.toJson()));

  // ------------------------------------------------------------- settings

  bool get music => _prefs.getBool(_musicKey) ?? true;
  bool get sfx => _prefs.getBool(_sfxKey) ?? true;
  bool get haptics => _prefs.getBool(_hapticsKey) ?? true;
  int get beatOffsetMs =>
      (_prefs.getInt(_offsetKey) ?? 0).clamp(minOffsetMs, maxOffsetMs);
  Future<void> setMusic(bool v) => _prefs.setBool(_musicKey, v);
  Future<void> setSfx(bool v) => _prefs.setBool(_sfxKey, v);
  Future<void> setHaptics(bool v) => _prefs.setBool(_hapticsKey, v);
  Future<void> setBeatOffsetMs(int v) =>
      _prefs.setInt(_offsetKey, v.clamp(minOffsetMs, maxOffsetMs));

  /// Clears stars, bests and Long Span bests (melodies and settings stay).
  Future<void> resetProgress() async {
    _stars = {};
    _best = {};
    _combo = {};
    for (final k in [
      _starsKey,
      _bestKey,
      _comboKey,
      _longBestKey,
      _longMetresKey,
    ]) {
      await _prefs.remove(k);
    }
  }
}
