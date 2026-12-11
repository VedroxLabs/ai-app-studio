import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/engine.dart';
import 'saved_pattern.dart';

/// Thrown by [AppStore.save] when 100 patterns are already saved.
class SaveLimitReached implements Exception {
  const SaveLimitReached();
}

/// Local-only storage. Nothing leaves the device.
///
/// - shared_preferences holds only small data: the index of cards (title,
///   direction, date, counts) and the glossary filter.
/// - Each pattern body (source, converted text, diff, evidence) is one JSON
///   file in the app's private documents folder ([patternsDirectory]), read
///   only when the pattern is opened. No permission is needed.
///
/// Android's shared_preferences is one XML file read whole at start-up and
/// rewritten whole on every write, so 100 bodies of up to 50,000 characters
/// must not live there (QA D4). Bodies saved by earlier builds under
/// `hook_across.pattern.<id>` are moved to files on load.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this._dir, this._index, this._glossaryFilter);

  static const _indexKey = 'hook_across.index';
  static const _legacyPatternPrefix = 'hook_across.pattern.';
  static const _filterKey = 'hook_across.glossary_filter';

  /// Where pattern bodies live. Tests replace it with a temporary folder.
  static Future<Directory> Function() patternsDirectory = _defaultDirectory;

  static Future<Directory> _defaultDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}${Platform.pathSeparator}patterns');
  }

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final dir = await patternsDirectory();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final index = _decodeIndex(prefs.getString(_indexKey)) ?? [];
    final filter = prefs.getString(_filterKey);
    final store = AppStore._(
      prefs,
      dir,
      index,
      TermCategory.values.where((c) => c.name == filter).firstOrNull,
    );
    await store._migrateLegacyBodies();
    await store._removeOrphanFiles();
    return store;
  }

  /// The stored index, or null if it cannot be read (corrupt data).
  static List<PatternSummary>? _decodeIndex(String? raw) {
    if (raw == null) return [];
    try {
      return [
        for (final entry in jsonDecode(raw) as List)
          ?PatternSummary.tryFromJson(entry),
      ];
    } catch (_) {
      return null;
    }
  }

  /// Re-reads the stored index before a write, so a second app instance
  /// (another MainActivity with its own engine, QA D7) never loses what this
  /// one saved, and vice versa. The stored index is the truth: each write
  /// applies one explicit change (add, rename, delete) to it.
  Future<void> _reloadIndex() async {
    try {
      await _prefs.reload();
    } catch (_) {
      return; // Keep what we have.
    }
    final stored = _decodeIndex(_prefs.getString(_indexKey));
    if (stored == null) return; // Corrupt: keep the in-memory list.
    _index
      ..clear()
      ..addAll(stored);
  }

  /// Picks up changes made by another app instance (called on resume).
  Future<void> refresh() async {
    await _reloadIndex();
    notifyListeners();
  }

  /// Body files younger than this are never removed as orphans: another
  /// instance may have written the file and not yet its index entry.
  static const Duration orphanGrace = Duration(minutes: 10);

  final SharedPreferences _prefs;
  final Directory _dir;
  final List<PatternSummary> _index;
  TermCategory? _glossaryFilter;

  /// Most recently saved first.
  List<PatternSummary> get patterns => List.unmodifiable(_index);
  bool get isFull => _index.length >= maxSavedPatterns;
  TermCategory? get glossaryFilter => _glossaryFilter;

  File _fileOf(String id) =>
      File('${_dir.path}${Platform.pathSeparator}$id.json');

  /// Moves bodies stored in shared_preferences by earlier builds into files.
  Future<void> _migrateLegacyBodies() async {
    final legacy = _prefs
        .getKeys()
        .where((k) => k.startsWith(_legacyPatternPrefix))
        .toList();
    for (final key in legacy) {
      final id = key.substring(_legacyPatternPrefix.length);
      final body = _prefs.getString(key);
      if (body != null && _index.any((s) => s.id == id)) {
        try {
          _fileOf(id).writeAsStringSync(body, flush: true);
        } catch (_) {
          continue; // Keep the old copy; try again next start.
        }
      }
      await _prefs.remove(key);
    }
  }

  /// Deletes body files whose pattern is in no stored index (a crash
  /// between writing the file and the index). The index is read fresh from
  /// storage, and files younger than [orphanGrace] are kept, so a file a
  /// second instance is still saving is never removed.
  Future<void> _removeOrphanFiles() async {
    await _reloadIndex();
    final ids = {for (final s in _index) '${s.id}.json'};
    final cutoff = DateTime.now().subtract(orphanGrace);
    try {
      for (final f in _dir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (!name.endsWith('.json') || ids.contains(name)) continue;
        if (f.lastModifiedSync().isAfter(cutoff)) continue;
        f.deleteSync();
      }
    } catch (_) {
      // Best effort.
    }
  }

  SavedPattern? open(String id) {
    final summary = _index.where((s) => s.id == id).firstOrNull;
    if (summary == null) return null;
    try {
      final raw = _fileOf(id).readAsStringSync();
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
    await _reloadIndex();
    if (isFull) {
      notifyListeners();
      throw const SaveLimitReached();
    }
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
    _fileOf(id).writeAsStringSync(jsonEncode(pattern.toJson()), flush: true);
    _index.insert(0, pattern.summary);
    await _saveIndex();
    return pattern;
  }

  Future<void> rename(String id, String title) async {
    await _reloadIndex();
    final i = _index.indexWhere((s) => s.id == id);
    if (i < 0) {
      notifyListeners(); // Deleted elsewhere: show the merged list.
      return;
    }
    _index[i] = _index[i].copyWith(title: title);
    await _saveIndex();
  }

  Future<void> delete(String id) async {
    await _reloadIndex();
    _index.removeWhere((s) => s.id == id);
    await _saveIndex();
    try {
      final f = _fileOf(id);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {
      // Removed from the index; the orphan is cleaned up on next start.
    }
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
