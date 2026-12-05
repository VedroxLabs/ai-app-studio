import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../engine/design.dart';
import '../../engine/gauge.dart';
import '../../engine/limits.dart';

int _idCounter = 0;

/// A locally unique id for designs and bands.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '-${(_idCounter++).toRadixString(36)}';

/// Local-only storage (shared_preferences) for designs and the units
/// setting. Nothing leaves the device and no permission is needed.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this._designs, this._unit);

  static const _designsKey = 'round_repeat.designs';
  static const _unitKey = 'round_repeat.unit';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final designs = <Design>[];
    final raw = prefs.getString(_designsKey);
    if (raw != null) {
      try {
        for (final entry in jsonDecode(raw) as List) {
          final d = Design.tryFromJson(entry);
          if (d != null && designs.length < maxDesigns) designs.add(d);
        }
      } catch (_) {
        // Corrupt data: start empty rather than crash.
      }
    }
    return AppStore._(
      prefs,
      designs,
      prefs.getString(_unitKey) == LengthUnit.inches.name
          ? LengthUnit.inches
          : LengthUnit.cm,
    );
  }

  final SharedPreferences _prefs;
  final List<Design> _designs;
  LengthUnit _unit;

  /// Most recently changed first.
  List<Design> get designs => List.unmodifiable(_designs);
  LengthUnit get unit => _unit;
  bool get isFull => _designs.length >= maxDesigns;

  Design? byId(String id) {
    for (final d in _designs) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Adds [design] at the top. Returns false (and adds nothing) at the
  /// 50-design limit.
  Future<bool> add(Design design) async {
    if (isFull) return false;
    _designs.insert(
      0,
      design.copyWith(updated: DateTime.now().millisecondsSinceEpoch),
    );
    await _save();
    return true;
  }

  /// Replaces the design with the same id and moves it to the top.
  Future<void> update(Design design) async {
    final i = _designs.indexWhere((d) => d.id == design.id);
    if (i < 0) return;
    _designs
      ..removeAt(i)
      ..insert(
        0,
        design.copyWith(updated: DateTime.now().millisecondsSinceEpoch),
      );
    await _save();
  }

  Future<void> delete(String id) async {
    _designs.removeWhere((d) => d.id == id);
    await _save();
  }

  Future<void> setUnit(LengthUnit unit) async {
    _unit = unit;
    notifyListeners();
    await _prefs.setString(_unitKey, unit.name);
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs.setString(
      _designsKey,
      jsonEncode([for (final d in _designs) d.toJson()]),
    );
  }
}
