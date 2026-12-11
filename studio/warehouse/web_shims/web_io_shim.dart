// Warehouse web preview only. Copied into a scratch build by
// scripts/build_warehouse.py; never part of an app's real source.
// A tiny stand-in for the dart:io File/Directory calls the apps use, kept in
// the browser's localStorage, plus path_provider's folder getters.
import 'dart:convert';

// Compression classes compile on the web but throw if used (PDF/zip export
// then fails in the preview only).
export 'dart:io' show ZLibCodec, ZLibEncoder, ZLibDecoder, gzip, GZipCodec;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

const _prefix = 'warehouse-fs:';

JSObject? get _ls {
  try {
    return globalContext['localStorage'] as JSObject?;
  } catch (_) {
    return null;
  }
}

final Map<String, String> _memory = {};

String? _get(String k) {
  try {
    final v = _ls?.callMethod<JSString?>('getItem'.toJS, (_prefix + k).toJS);
    return v?.toDart;
  } catch (_) {
    return _memory[k];
  }
}

void _set(String k, String v) {
  _memory[k] = v;
  try {
    _ls?.callMethod('setItem'.toJS, (_prefix + k).toJS, v.toJS);
  } catch (_) {}
}

void _remove(String k) {
  _memory.remove(k);
  try {
    _ls?.callMethod('removeItem'.toJS, (_prefix + k).toJS);
  } catch (_) {}
}

Iterable<String> _keys() {
  final out = <String>{..._memory.keys};
  try {
    final ls = _ls;
    if (ls != null) {
      final n = (ls['length'] as JSNumber).toDartInt;
      for (var i = 0; i < n; i++) {
        final k = ls.callMethod<JSString?>('key'.toJS, i.toJS)?.toDart;
        if (k != null && k.startsWith(_prefix)) out.add(k.substring(_prefix.length));
      }
    }
  } catch (_) {}
  return out;
}

class Platform {
  static const String pathSeparator = '/';
  static const bool isAndroid = false;
  static const bool isIOS = false;
}

class FileSystemException implements Exception {
  const FileSystemException([this.message = '']);
  final String message;
  @override
  String toString() => 'FileSystemException: $message';
}

abstract class FileSystemEntity {
  FileSystemEntity(this.path);
  final String path;
  Uri get uri => Uri.file(path);
}

class Directory extends FileSystemEntity {
  Directory(super.path);
  bool existsSync() => true;
  Future<bool> exists() async => true;
  void createSync({bool recursive = false}) {}
  Future<Directory> create({bool recursive = false}) async => this;
  void deleteSync({bool recursive = false}) {
    for (final k in _keys().toList()) {
      if (k.startsWith('$path/')) _remove(k);
    }
  }

  Future<Directory> delete({bool recursive = false}) async {
    deleteSync(recursive: recursive);
    return this;
  }

  Stream<FileSystemEntity> list() => Stream.fromIterable(listSync());
  List<FileSystemEntity> listSync() {
    final base = '$path/';
    return [
      for (final k in _keys())
        if (k.startsWith(base) && !k.substring(base.length).contains('/')) File(k),
    ];
  }
}

class File extends FileSystemEntity {
  File(super.path);
  bool existsSync() => _get(path) != null;
  Future<bool> exists() async => existsSync();
  String readAsStringSync() {
    final v = _get(path);
    if (v == null) throw FileSystemException('not found: $path');
    return v;
  }

  Future<String> readAsString() async => readAsStringSync();
  void writeAsStringSync(String s, {bool flush = false, Object? mode, Object? encoding}) =>
      _set(path, s);
  Future<File> writeAsString(String s, {bool flush = false, Object? mode, Object? encoding}) async {
    _set(path, s);
    return this;
  }

  // Files have no timestamps here; report them as just written so that
  // clean-up code never deletes them.
  DateTime lastModifiedSync() => DateTime.now();

  static const _b64 = '\u0000b64:';
  void writeAsBytesSync(List<int> bytes, {bool flush = false, Object? mode}) =>
      _set(path, _b64 + base64Encode(bytes));
  Future<File> writeAsBytes(List<int> bytes, {bool flush = false, Object? mode}) async {
    writeAsBytesSync(bytes);
    return this;
  }

  List<int> readAsBytesSync() {
    final v = readAsStringRaw();
    return v.startsWith(_b64) ? base64Decode(v.substring(_b64.length)) : utf8.encode(v);
  }

  Future<List<int>> readAsBytes() async => readAsBytesSync();
  String readAsStringRaw() {
    final v = _get(path);
    if (v == null) throw FileSystemException('not found: $path');
    return v;
  }

  int lengthSync() => readAsBytesSync().length;
  Future<int> length() async => lengthSync();
  void createSync({bool recursive = false}) {
    if (!existsSync()) _set(path, '');
  }

  Future<File> create({bool recursive = false}) async {
    createSync();
    return this;
  }

  void deleteSync() => _remove(path);
  Future<File> delete() async {
    _remove(path);
    return this;
  }

  File copySync(String to) {
    _set(to, readAsStringSync());
    return File(to);
  }

  File renameSync(String to) {
    _set(to, readAsStringSync());
    _remove(path);
    return File(to);
  }

  Future<File> rename(String to) async => renameSync(to);
}

Future<Directory> getApplicationDocumentsDirectory() async => Directory('/docs');
Future<Directory> getApplicationSupportDirectory() async => Directory('/support');
Future<Directory> getTemporaryDirectory() async => Directory('/tmp');
Future<Directory> getApplicationCacheDirectory() async => Directory('/cache');
