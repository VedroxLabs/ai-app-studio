import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../projects/project.dart';
import '../runway/runway.dart';
import '../units/units.dart';

/// Local-only storage for projects, readings and settings. Nothing leaves
/// the device.
class AppStore extends ChangeNotifier {
  AppStore._(
    this._prefs,
    this._projects,
    this._weightUnit,
    this._lengthUnit,
    this._bindOffRows,
  );

  static const _projectsKey = 'yarn_runway.projects';
  static const _weightKey = 'yarn_runway.weight_unit';
  static const _lengthKey = 'yarn_runway.length_unit';
  static const _bindOffKey = 'yarn_runway.bind_off_rows';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final projects = <Project>[];
    final raw = prefs.getString(_projectsKey);
    if (raw != null) {
      try {
        for (final entry in jsonDecode(raw) as List) {
          final p = Project.tryFromJson(entry);
          if (p != null) projects.add(p);
        }
      } catch (_) {
        // Corrupt data: start empty rather than crash.
      }
    }
    final bindOff = prefs.getDouble(_bindOffKey);
    return AppStore._(
      prefs,
      projects,
      prefs.getString(_weightKey) == WeightUnit.ounces.name
          ? WeightUnit.ounces
          : WeightUnit.grams,
      prefs.getString(_lengthKey) == LengthUnit.inches.name
          ? LengthUnit.inches
          : LengthUnit.cm,
      bindOffChoices.contains(bindOff) ? bindOff! : defaultBindOffRows,
    );
  }

  final SharedPreferences _prefs;
  final List<Project> _projects;
  WeightUnit _weightUnit;
  LengthUnit _lengthUnit;
  double _bindOffRows;

  /// Most recently updated first.
  List<Project> get projects => List.unmodifiable(_projects);
  WeightUnit get weightUnit => _weightUnit;
  LengthUnit get lengthUnit => _lengthUnit;
  double get bindOffRows => _bindOffRows;

  Project? byId(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Memoised per (immutable) project and bind-off allowance, so rebuilds
  /// of Projects and Verdict do not rerun the runway simulation.
  final _results = Expando<(double, RunwayResult?)>();

  RunwayResult? resultFor(Project p) {
    final cached = _results[p];
    if (cached != null && cached.$1 == _bindOffRows) return cached.$2;
    final r = p.result(bindOffRows: _bindOffRows);
    _results[p] = (_bindOffRows, r);
    return r;
  }

  /// Adds [project] with a fresh id and returns it.
  Future<Project> add(Project project) async {
    final saved = project.copyWith(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    _projects.insert(0, saved);
    await _saveProjects();
    return saved;
  }

  /// Replaces the project with the same id and moves it to the top.
  Future<void> update(Project project) async {
    final i = _projects.indexWhere((p) => p.id == project.id);
    if (i < 0) return;
    _projects
      ..removeAt(i)
      ..insert(0, project);
    await _saveProjects();
  }

  Future<void> delete(String id) async {
    _projects.removeWhere((p) => p.id == id);
    await _saveProjects();
  }

  Future<void> setWeightUnit(WeightUnit unit) async {
    _weightUnit = unit;
    notifyListeners();
    await _prefs.setString(_weightKey, unit.name);
  }

  Future<void> setLengthUnit(LengthUnit unit) async {
    _lengthUnit = unit;
    notifyListeners();
    await _prefs.setString(_lengthKey, unit.name);
  }

  Future<void> setBindOffRows(double rows) async {
    _bindOffRows = rows;
    notifyListeners();
    await _prefs.setDouble(_bindOffKey, rows);
  }

  Future<void> _saveProjects() async {
    notifyListeners();
    await _prefs.setString(
      _projectsKey,
      jsonEncode([for (final p in _projects) p.toJson()]),
    );
  }
}
