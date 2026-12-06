import 'dart:convert';

import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/storage/saved_pattern.dart';

import 'table.dart';

/// Saved-pattern storage for [n] patterns, built with the real engine.
Map<String, Object> savedPrefs(int n) {
  final conversion = engine.convert('2 tr, miss 1', Dialect.uk);
  final detection = engine.detect('2 tr, miss 1');
  final index = <Object>[];
  final values = <String, Object>{};
  for (var i = 0; i < n; i++) {
    final p = SavedPattern(
      summary: PatternSummary(
        id: 'p$i',
        title: 'Pattern $i',
        from: Dialect.uk,
        savedAt: DateTime(2026, 12, 1).add(Duration(minutes: n - i)),
        changed: conversion.changedCount,
        ambiguous: conversion.ambiguousCount,
      ),
      conversion: conversion,
      detection: detection,
    );
    index.add(p.summary.toJson());
    values['hook_across.pattern.p$i'] = jsonEncode(p.toJson());
  }
  values['hook_across.index'] = jsonEncode(index);
  return values;
}
