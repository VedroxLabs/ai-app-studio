import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../engine/batch.dart';
import '../engine/limits.dart';

/// Thrown by [LedgerStore.add] when [Limits.maxBatches] batches exist.
class BatchLimitReached implements Exception {
  const BatchLimitReached();
}

/// Batches, runs and clip tests as one JSON file in app-private storage
/// (no permission needed). Nothing leaves the device.
class LedgerStore extends ChangeNotifier {
  LedgerStore._(this._file, this._batches, this._nextId);

  static const fileName = 'ledger.json';

  /// Where the ledger lives. Tests replace it with a temporary folder.
  static Future<Directory> Function() directory =
      getApplicationSupportDirectory;

  final File _file;
  final List<Batch> _batches;
  int _nextId;
  bool _writeQueued = false;

  static Future<LedgerStore> load() async {
    final dir = await directory();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    var batches = <Batch>[];
    var nextId = 1;
    if (file.existsSync()) {
      try {
        final j = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        batches = [for (final b in j['batches'] as List) ?Batch.tryFromJson(b)];
        nextId = j['nextId'] is int ? j['nextId'] as int : 1;
      } catch (e) {
        // Unreadable file: keep a copy, start empty rather than crash.
        debugPrint('Ledger unreadable: $e');
        try {
          file.copySync('${file.path}.bad');
        } catch (_) {}
      }
    }
    for (final b in batches) {
      if (b.id >= nextId) nextId = b.id + 1;
    }
    return LedgerStore._(file, batches, nextId);
  }

  List<Batch> get batches => List.unmodifiable(_batches);

  Batch? byId(int id) {
    for (final b in _batches) {
      if (b.id == id) return b;
    }
    return null;
  }

  bool get isFull => _batches.length >= Limits.maxBatches;

  int newId() => _nextId++;

  Future<void> add(Batch batch) async {
    if (isFull) throw const BatchLimitReached();
    _batches.add(batch);
    await _changed();
  }

  /// Call after mutating a batch in place (edit, run, clip test, dump).
  Future<void> update(Batch batch) => _changed();

  Future<void> delete(int id) async {
    _batches.removeWhere((b) => b.id == id);
    await _changed();
  }

  Future<void> _changed() async {
    notifyListeners();
    // Several changes in one turn are written once, in a microtask, as a
    // temp file then a rename, so a crash mid-write never leaves a half
    // file. Synchronous IO: the ledger is small (kilobytes) and this keeps
    // ordering trivial.
    if (_writeQueued) return;
    _writeQueued = true;
    await Future<void>.microtask(_write);
  }

  void _write() {
    _writeQueued = false;
    final data = jsonEncode({
      'version': 1,
      'nextId': _nextId,
      'batches': [for (final b in _batches) b.toJson()],
    });
    try {
      final tmp = File('${_file.path}.tmp');
      tmp.writeAsStringSync(data, flush: true);
      tmp.renameSync(_file.path);
    } catch (e) {
      debugPrint('Ledger write failed: $e');
    }
  }
}
