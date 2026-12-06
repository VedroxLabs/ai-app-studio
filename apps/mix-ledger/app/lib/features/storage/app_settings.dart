import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/clip.dart';
import '../engine/formats.dart';

/// App options in shared_preferences (settings only, no ledger data).
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs, this._defaults, this._table, this._multiplier);

  static const _formatsKey = 'mix_ledger.formats';
  static const _multiplierKey = 'mix_ledger.clip_multiplier';
  static const _askedKey = 'mix_ledger.notifications_asked';

  final SharedPreferences _prefs;
  final FormatTable _defaults;
  FormatTable _table;
  int _multiplier;

  static Future<AppSettings> load(FormatTable defaults) async {
    final prefs = await SharedPreferences.getInstance();
    var table = defaults;
    final raw = prefs.getString(_formatsKey);
    if (raw != null) {
      try {
        final stored = [
          for (final f in jsonDecode(raw) as List) ?FilmFormat.tryFromJson(f),
        ];
        if (stored.isNotEmpty) table = FormatTable(stored);
      } catch (_) {}
    }
    final m = prefs.getInt(_multiplierKey);
    return AppSettings._(
      prefs,
      defaults,
      table,
      ClipRule.multipliers.contains(m) ? m! : ClipRule.defaultMultiplier,
    );
  }

  FormatTable get formats => _table;
  FormatTable get defaultFormats => _defaults;

  Future<void> setFormats(FormatTable table) async {
    _table = table;
    notifyListeners();
    await _prefs.setString(_formatsKey, jsonEncode(table.toJson()));
  }

  int get clipMultiplier => _multiplier;

  Future<void> setClipMultiplier(int tenths) async {
    _multiplier = tenths;
    notifyListeners();
    await _prefs.setInt(_multiplierKey, tenths);
  }

  bool get notificationsAsked => _prefs.getBool(_askedKey) ?? false;

  Future<void> markNotificationsAsked() => _prefs.setBool(_askedKey, true);
}
