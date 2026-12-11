import 'dart:convert';

import 'package:flutter/services.dart';

import 'engine/generator.dart';
import 'engine/rolls.dart';
import 'engine/scenes.dart';

class FieldNote {
  const FieldNote(this.id, this.title, this.body);
  final String id;
  final String title;
  final String body;
}

/// All shipped content: 26 scene archetypes, 50 campaign rolls, field notes.
/// Lives in assets/ so it can be counted and audited.
class Content {
  Content({
    required this.scenes,
    required this.rolls,
    required this.chapters,
    required this.notes,
  });

  static const scenesPath = 'assets/levels/scenes.json';
  static const rollsPath = 'assets/levels/rolls.json';
  static const notesPath = 'assets/notes.json';

  factory Content.fromJsonStrings({
    required String scenes,
    required String rolls,
    required String notes,
  }) {
    final s = jsonDecode(scenes) as Map<String, dynamic>;
    final r = jsonDecode(rolls) as Map<String, dynamic>;
    final n = jsonDecode(notes) as Map<String, dynamic>;
    final archetypes = <String, Archetype>{};
    for (final j in s['scenes'] as List<dynamic>) {
      final a = Archetype.fromJson(j as Map<String, dynamic>);
      archetypes[a.id] = a;
    }
    return Content(
      scenes: archetypes,
      rolls: [
        for (final j in r['rolls'] as List<dynamic>)
          RollSpec.fromJson(j as Map<String, dynamic>),
      ],
      chapters: [
        for (final j in r['chapters'] as List<dynamic>)
          Chapter(
            (j as Map<String, dynamic>)['id'] as int,
            j['title'] as String,
          ),
      ],
      notes: [
        for (final j in n['notes'] as List<dynamic>)
          FieldNote(
            (j as Map<String, dynamic>)['id'] as String,
            j['title'] as String,
            j['body'] as String,
          ),
      ],
    );
  }

  static Future<Content> load(AssetBundle bundle) async =>
      Content.fromJsonStrings(
        scenes: await bundle.loadString(scenesPath),
        rolls: await bundle.loadString(rollsPath),
        notes: await bundle.loadString(notesPath),
      );

  final Map<String, Archetype> scenes;
  final List<RollSpec> rolls;
  final List<Chapter> chapters;
  final List<FieldNote> notes;

  List<String> get sceneIds => scenes.keys.toList(growable: false);

  RollSpec roll(int id) => rolls[id - 1];

  bool hasRoll(int id) => id >= 1 && id <= rolls.length;

  FieldNote? note(String? id) {
    if (id == null) return null;
    for (final n in notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  /// Roll that unlocks [noteId], or null.
  RollSpec? rollForNote(String noteId) {
    for (final r in rolls) {
      if (r.note == noteId) return r;
    }
    return null;
  }

  final Map<String, List<FrameSpec>> _cache = {};

  /// Frames of [roll], generated once and cached.
  List<FrameSpec> framesFor(RollSpec roll) => _cache.putIfAbsent(
    '${roll.kind.name}:${roll.id}:${roll.seed}',
    () => generateFrames(roll, scenes),
  );

  RollSpec daily(DateTime localDate) => RollSpec.daily(localDate, sceneIds);

  RollSpec free(int seed) => RollSpec.free(seed, sceneIds);
}
