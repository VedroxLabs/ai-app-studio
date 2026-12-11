import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only storage (shared_preferences): stars, unlocked field notes,
/// daily-roll results and settings. Nothing leaves the device. Stars are
/// progress only and are never spent; there is no currency.
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._prefs) {
    _stars.addAll(_readIntMap(_starsKey));
    _daily.addAll(_readIntMap(_dailyKey));
    _notes.addAll(_prefs.getStringList(_notesKey) ?? const []);
  }

  /// Daily roll unlocks after a star on this roll.
  static const int dailyAfter = 5;

  /// Free play unlocks after a star on this roll.
  static const int freeAfter = 10;

  static const _starsKey = 'meterless.stars';
  static const _notesKey = 'meterless.notes';
  static const _dailyKey = 'meterless.daily';
  static const _soundKey = 'meterless.sound';
  static const _hapticsKey = 'meterless.haptics';

  static Future<ProgressStore> load() async =>
      ProgressStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  final Map<int, int> _stars = {};
  final Map<int, int> _daily = {};
  final Set<String> _notes = {};

  Map<int, int> _readIntMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return const {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in map.entries)
          if (int.tryParse(e.key) != null && e.value is int)
            int.parse(e.key): e.value as int,
      };
    } catch (_) {
      return const {}; // Corrupt data: start fresh rather than crash.
    }
  }

  Future<void> _writeIntMap(String key, Map<int, int> m) => _prefs.setString(
    key,
    jsonEncode({for (final e in m.entries) '${e.key}': e.value}),
  );

  int starsFor(int roll) => _stars[roll] ?? 0;
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);

  /// Roll 1 is always open; roll N opens with a star on roll N−1.
  bool isUnlocked(int roll) => roll <= 1 || starsFor(roll - 1) >= 1;

  bool get dailyUnlocked => starsFor(dailyAfter) >= 1;
  bool get freeUnlocked => starsFor(freeAfter) >= 1;

  /// Where "Load film" goes: the first open roll without a star, or the
  /// last roll if all are done.
  int continueRoll(int rollCount) {
    for (var r = 1; r <= rollCount; r++) {
      if (isUnlocked(r) && starsFor(r) == 0) return r;
    }
    return rollCount;
  }

  bool allDone(int rollCount) {
    for (var r = 1; r <= rollCount; r++) {
      if (starsFor(r) == 0) return false;
    }
    return true;
  }

  /// Keeps the best result. Returns true if [stars] is a new best.
  Future<bool> recordRoll(int roll, int stars) async {
    if (stars <= starsFor(roll)) return false;
    _stars[roll] = stars.clamp(0, 3);
    notifyListeners();
    await _writeIntMap(_starsKey, _stars);
    return true;
  }

  bool isNoteUnlocked(String id) => _notes.contains(id);
  Set<String> get unlockedNotes => Set.unmodifiable(_notes);

  /// Returns true if the note was newly unlocked.
  Future<bool> unlockNote(String id) async {
    if (!_notes.add(id)) return false;
    notifyListeners();
    await _prefs.setStringList(_notesKey, _notes.toList()..sort());
    return true;
  }

  int? dailyStars(int dateSeed) => _daily[dateSeed];

  Future<void> recordDaily(int dateSeed, int stars) async {
    final best = _daily[dateSeed];
    if (best != null && best >= stars) return;
    _daily[dateSeed] = stars;
    // Keep the last 60 days only.
    final keys = _daily.keys.toList()..sort();
    while (keys.length > 60) {
      _daily.remove(keys.removeAt(0));
    }
    notifyListeners();
    await _writeIntMap(_dailyKey, _daily);
  }

  bool get sound => _prefs.getBool(_soundKey) ?? true;
  bool get haptics => _prefs.getBool(_hapticsKey) ?? true;

  Future<void> setSound(bool v) async {
    await _prefs.setBool(_soundKey, v);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    await _prefs.setBool(_hapticsKey, v);
    notifyListeners();
  }

  /// Clears stars, notes and daily results (settings stay).
  Future<void> reset() async {
    _stars.clear();
    _notes.clear();
    _daily.clear();
    notifyListeners();
    await _prefs.remove(_starsKey);
    await _prefs.remove(_notesKey);
    await _prefs.remove(_dailyKey);
  }
}
