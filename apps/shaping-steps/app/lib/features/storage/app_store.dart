import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../plan/plan_models.dart';
import '../plan/plan_text.dart';

/// A plan the user saved, with their progress.
class SavedPlan {
  const SavedPlan({
    required this.id,
    required this.name,
    required this.spec,
    required this.step,
    required this.total,
  });

  final String id;
  final String name;
  final PlanSpec spec;

  /// 0-based index of the step being worked. Equals [total] when complete.
  final int step;

  /// Number of steps in the plan.
  final int total;

  bool get isComplete => step >= total;

  SavedPlan withStep(int value) => SavedPlan(
    id: id,
    name: name,
    spec: spec,
    step: value.clamp(0, total),
    total: total,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'spec': spec.toJson(),
    'step': step,
  };

  /// Returns null for entries that no longer make a valid plan.
  static SavedPlan? tryFromJson(Object? json) {
    try {
      final map = (json! as Map).cast<String, Object?>();
      final spec = PlanSpec.fromJson(
        (map['spec']! as Map).cast<String, Object?>(),
      );
      final total = computePlan(spec).steps.length;
      return SavedPlan(
        id: map['id']! as String,
        name: map['name']! as String,
        spec: spec,
        step: (map['step']! as int).clamp(0, total),
        total: total,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Local-only storage for plans, progress and settings. Nothing leaves the
/// device.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this._plans, this._terminology, this._keepScreenOn);

  static const _plansKey = 'shaping_steps.plans';
  static const _terminologyKey = 'shaping_steps.terminology';
  static const _keepScreenOnKey = 'shaping_steps.keep_screen_on';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final plans = <SavedPlan>[];
    final raw = prefs.getString(_plansKey);
    if (raw != null) {
      try {
        for (final entry in jsonDecode(raw) as List) {
          final plan = SavedPlan.tryFromJson(entry);
          if (plan != null) plans.add(plan);
        }
      } catch (_) {
        // Corrupt data: start with an empty list rather than crash.
      }
    }
    final term = prefs.getString(_terminologyKey) == Terminology.uk.name
        ? Terminology.uk
        : Terminology.us;
    return AppStore._(
      prefs,
      plans,
      term,
      prefs.getBool(_keepScreenOnKey) ?? true,
    );
  }

  final SharedPreferences _prefs;
  final List<SavedPlan> _plans;
  Terminology _terminology;
  bool _keepScreenOn;

  /// Newest first.
  List<SavedPlan> get plans => List.unmodifiable(_plans);
  Terminology get terminology => _terminology;
  bool get keepScreenOn => _keepScreenOn;

  SavedPlan? byId(String id) {
    for (final p in _plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<SavedPlan> add(String name, PlanSpec spec) async {
    final plan = SavedPlan(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      spec: spec,
      step: 0,
      total: computePlan(spec).steps.length,
    );
    _plans.insert(0, plan);
    await _savePlans();
    return plan;
  }

  Future<SavedPlan?> setStep(String id, int step) async {
    final i = _plans.indexWhere((p) => p.id == id);
    if (i < 0) return null;
    _plans[i] = _plans[i].withStep(step);
    await _savePlans();
    return _plans[i];
  }

  Future<void> delete(String id) async {
    _plans.removeWhere((p) => p.id == id);
    await _savePlans();
  }

  Future<void> setTerminology(Terminology value) async {
    _terminology = value;
    notifyListeners();
    await _prefs.setString(_terminologyKey, value.name);
  }

  Future<void> setKeepScreenOn(bool value) async {
    _keepScreenOn = value;
    notifyListeners();
    await _prefs.setBool(_keepScreenOnKey, value);
  }

  Future<void> _savePlans() async {
    notifyListeners();
    await _prefs.setString(
      _plansKey,
      jsonEncode([for (final p in _plans) p.toJson()]),
    );
  }
}
