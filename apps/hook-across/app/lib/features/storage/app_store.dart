import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/engine.dart';
import 'saved_pattern.dart';

/// Thrown by [AppStore.save] when 100 patterns are already saved.
class SaveLimitReached implements Exception {
  const SaveLimitReached();
}

/// Local-only storage (shared_preferences) for saved patterns and the
/// glossary filter. Nothing leaves the device.
///
/// The list of cards is one small index entry. Each pattern's text, diff and
/// evidence sit in their own entry, decoded only when it is opened.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this._index, this._glossaryFilter);

  static const _indexKey = 'hook_across.index';
  static const _patternPrefix = 'hook_across.pattern.';
  static const _filterKey = 'hook_across.glossary_filter';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = <PatternSummary>[];
    final raw = prefs.getString(_indexKey);
    if (raw != null) {
      try {
        for (final entry in jsonDecode(raw) as List) {
          final s = PatternSummary.tryFromJson(entry);
          if (s != null) index.add(s);
        }
      } catch (_) {
        // Corrupt data: start empty rather than crash.
      }
    }
    final filter = prefs.getString(_filterKey);
    return AppStore._(
      prefs,
      index,
      TermCategory.values.where((c) => c.name == filter).firstOrNull,
    );
  }

  final SharedPreferences _prefs;
  final List<PatternSummary> _index;
  TermCategory? _glossaryFilter;

  /// Most recently saved first.
  List<PatternSummary> get patterns => List.unmodifiable(_index);
  bool get isFull => _index.length >= maxSavedPatterns;
  TermCategory? get glossaryFilter => _glossaryFilter;

  SavedPattern? open(String id) {
    final summary = _index.where((s) => s.id == id).firstOrNull;
    if (summary == null) return null;
    final raw = _prefs.getString('$_patternPrefix$id');
    if (raw == null) return null;
    try {
      return SavedPattern.tryFromJson(summary, jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  /// Saves a conversion under [title]. Throws [SaveLimitReached] at 100.
  Future<SavedPattern> save({
    required String title,
    required Conversion conversion,
    required Detection detection,
  }) async {
    if (isFull) throw const SaveLimitReached();
    final now = DateTime.now();
    var id = now.microsecondsSinceEpoch.toString();
    while (_index.any((s) => s.id == id)) {
      id = '${id}x';
    }
    final pattern = SavedPattern(
      summary: PatternSummary(
        id: id,
        title: title,
        from: conversion.from,
        savedAt: now,
        changed: conversion.changedCount,
        ambiguous: conversion.ambiguousCount,
      ),
      conversion: conversion,
      detection: detection,
    );
    await _prefs.setString('$_patternPrefix$id', jsonEncode(pattern.toJson()));
    _index.insert(0, pattern.summary);
    await _saveIndex();
    return pattern;
  }

  Future<void> rename(String id, String title) async {
    final i = _index.indexWhere((s) => s.id == id);
    if (i < 0) return;
    _index[i] = _index[i].copyWith(title: title);
    await _saveIndex();
  }

  Future<void> delete(String id) async {
    _index.removeWhere((s) => s.id == id);
    await _prefs.remove('$_patternPrefix$id');
    await _saveIndex();
  }

  Future<void> setGlossaryFilter(TermCategory? filter) async {
    _glossaryFilter = filter;
    notifyListeners();
    if (filter == null) {
      await _prefs.remove(_filterKey);
    } else {
      await _prefs.setString(_filterKey, filter.name);
    }
  }

  Future<void> _saveIndex() async {
    notifyListeners();
    await _prefs.setString(
      _indexKey,
      jsonEncode([for (final s in _index) s.toJson()]),
    );
  }
}
