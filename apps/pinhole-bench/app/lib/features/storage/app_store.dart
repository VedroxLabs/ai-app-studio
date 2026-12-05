import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

/// Thrown when a list is full (spec limits).
class LimitReached implements Exception {
  const LimitReached();
}

/// Local-only storage: one JSON file in the app's private documents folder.
/// No permission is needed and nothing leaves the device.
class AppStore extends ChangeNotifier {
  AppStore._(this._file, Map<String, dynamic> data)
    : _cameras = _list(data['cameras'], Camera.fromJson),
      _films = _list(data['films'], Film.fromJson),
      _frames = _list(data['frames'], Frame.fromJson),
      _solar = _list(data['solar'], SolarCard.fromJson);

  static const String fileName = 'needle_hour.json';

  /// Where the data file lives. Tests replace it with a temporary folder.
  static Future<Directory> Function() directory =
      getApplicationDocumentsDirectory;

  final File _file;
  final List<Camera> _cameras;
  final List<Film> _films;
  final List<Frame> _frames;
  final List<SolarCard> _solar;
  int _nextId = DateTime.now().microsecondsSinceEpoch;

  static List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) {
    if (raw is! List) return [];
    final out = <T>[];
    for (final e in raw) {
      try {
        out.add(parse(e as Map<String, dynamic>));
      } catch (_) {
        // Skip one damaged entry rather than lose the rest.
      }
    }
    return out;
  }

  static Future<AppStore> load() async {
    final dir = await directory();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    var data = <String, dynamic>{};
    if (file.existsSync()) {
      try {
        data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      } catch (_) {
        data = {};
      }
    }
    return AppStore._(file, data);
  }

  List<Camera> get cameras => List.unmodifiable(_cameras);
  List<Film> get films => List.unmodifiable(_films);
  List<Frame> get frames => List.unmodifiable(_frames);
  List<SolarCard> get solarCards => List.unmodifiable(_solar);

  String newId() => (_nextId++).toRadixString(36);

  Camera? camera(String id) => _cameras.where((c) => c.id == id).firstOrNull;
  Film? film(String id) => _films.where((f) => f.id == id).firstOrNull;

  /// Writes the whole file (small: a few KB). Synchronous, so two quick
  /// saves never interleave; written to a temp file and renamed, so a crash
  /// mid-write never leaves a half file.
  Future<void> _save() async {
    notifyListeners();
    final tmp = File('${_file.path}.tmp');
    tmp.writeAsStringSync(
      jsonEncode({
        'version': 1,
        'cameras': [for (final c in _cameras) c.toJson()],
        'films': [for (final f in _films) f.toJson()],
        'frames': [for (final f in _frames) f.toJson()],
        'solar': [for (final s in _solar) s.toJson()],
      }),
      flush: true,
    );
    tmp.renameSync(_file.path);
  }

  static void _upsert<T>(List<T> list, T item, String Function(T) id, int max) {
    final i = list.indexWhere((e) => id(e) == id(item));
    if (i >= 0) {
      list[i] = item;
    } else {
      if (list.length >= max) throw const LimitReached();
      list.add(item);
    }
  }

  Future<void> saveCamera(Camera c) async {
    _upsert(_cameras, c, (e) => e.id, maxCameras);
    await _save();
  }

  Future<void> deleteCamera(String id) async {
    _cameras.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> saveFilm(Film f) async {
    _upsert(_films, f, (e) => e.id, maxFilms);
    await _save();
  }

  Future<void> deleteFilm(String id) async {
    _films.removeWhere((f) => f.id == id);
    await _save();
  }

  Future<void> saveFrame(Frame f) async {
    _upsert(_frames, f, (e) => e.id, maxFrames);
    await _save();
  }

  Future<void> deleteFrame(String id) async {
    _frames.removeWhere((f) => f.id == id);
    await _save();
  }

  Future<void> clearFrames() async {
    _frames.clear();
    await _save();
  }

  Future<void> saveSolar(SolarCard s) async {
    _upsert(_solar, s, (e) => e.id, maxSolarCards);
    await _save();
  }

  Future<void> deleteSolar(String id) async {
    _solar.removeWhere((s) => s.id == id);
    await _save();
  }

  @visibleForTesting
  String get path => _file.path;
}
