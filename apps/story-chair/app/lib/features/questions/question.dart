import 'dart:convert';

import 'package:flutter/services.dart';

import '../../app/strings.dart';

/// Deck ids, in display order. Content lives in `assets/questions/<lang>.json`.
const List<String> kDecks = [
  'childhood',
  'school',
  'work',
  'weddings',
  'festivals',
  'food',
  'music',
  'places',
  'lessons',
];

/// One question. Deck questions exist in both languages under the same id
/// (`q001`...); family-typed questions (`c...`) have a single text.
class Question {
  const Question({
    required this.id,
    required this.deck,
    required this.en,
    required this.hi,
  });

  final String id;
  final String deck;
  final String en;
  final String hi;

  bool get isCustom => deck == 'own';

  String text(AppLang lang) => lang == AppLang.hi ? hi : en;

  /// The same question in the other language, for the picture card. Empty for
  /// family-typed questions.
  String otherText(AppLang lang) {
    if (isCustom) return '';
    return lang == AppLang.hi ? en : hi;
  }
}

/// A question typed by the family helper. Stored in local prefs only.
class CustomQuestion {
  const CustomQuestion({required this.id, required this.text});

  final String id;
  final String text;

  Question toQuestion() => Question(id: id, deck: 'own', en: text, hi: text);

  Map<String, Object> toJson() => {'id': id, 'text': text};

  static CustomQuestion fromJson(Map<String, dynamic> j) =>
      CustomQuestion(id: j['id'] as String, text: j['text'] as String);
}

/// The bundled decks, both languages merged by id.
class QuestionBank {
  QuestionBank(this.questions) : _byId = {for (final q in questions) q.id: q};

  final List<Question> questions;
  final Map<String, Question> _byId;

  Question? byId(String id) => _byId[id];

  static Future<QuestionBank> load(AssetBundle bundle) async => parse(
    en: await bundle.loadString('assets/questions/en.json'),
    hi: await bundle.loadString('assets/questions/hi.json'),
  );

  /// Builds the bank from the two deck files; ids pair the languages.
  static QuestionBank parse({required String en, required String hi}) {
    final hiById = {for (final q in _parse(hi)) q.id: q};
    return QuestionBank([
      for (final q in _parse(en))
        Question(
          id: q.id,
          deck: q.deck,
          en: q.text,
          hi: hiById[q.id]?.text ?? q.text,
        ),
    ]);
  }

  static List<({String id, String deck, String text})> _parse(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in list.cast<Map<String, dynamic>>())
        (
          id: e['id'] as String,
          deck: e['deck'] as String,
          text: e['text'] as String,
        ),
    ];
  }
}

/// Persisted queue position: which question is current, and when it was last
/// answered.
class QuestionState {
  const QuestionState({
    this.currentId,
    this.answeredOn,
    this.used = const <String>[],
  });

  final String? currentId;

  /// Local date (yyyy-mm-dd) the current question was answered, or null.
  final String? answeredOn;

  /// Ids answered or skipped, in order. Deck questions are not repeated until
  /// every question of the chosen decks has been used.
  final List<String> used;

  Map<String, Object?> toJson() => {
    'currentId': currentId,
    'answeredOn': answeredOn,
    'used': used,
  };

  static QuestionState fromJson(Map<String, dynamic> j) => QuestionState(
    currentId: j['currentId'] as String?,
    answeredOn: j['answeredOn'] as String?,
    used: (j['used'] as List<dynamic>? ?? const []).cast<String>(),
  );
}

String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-'
    '${t.month.toString().padLeft(2, '0')}-'
    '${t.day.toString().padLeft(2, '0')}';

/// Pure queue rules (unit tested):
/// - one question per local day; an unanswered question stays until it is
///   answered or skipped with "Another question";
/// - family-typed questions come first;
/// - deck questions follow file order, filtered by the chosen decks, and
///   start over once all are used.
class QuestionQueue {
  const QuestionQueue({
    required this.bank,
    required this.custom,
    required this.decks,
  });

  final QuestionBank bank;
  final List<CustomQuestion> custom;
  final Set<String> decks;

  Question? lookup(String id) {
    for (final c in custom) {
      if (c.id == id) return c.toQuestion();
    }
    final q = bank.byId(id);
    if (q == null || !decks.contains(q.deck)) return null;
    return q;
  }

  /// The question to show today, and the state to persist with it.
  (Question?, QuestionState) today(QuestionState s, DateTime now) {
    final current = s.currentId == null ? null : lookup(s.currentId!);
    if (current != null) {
      final answered = s.answeredOn;
      if (answered == null || answered == dayKey(now)) return (current, s);
    }
    // Answered on an earlier day, deleted, or deck switched off: move on.
    return _advance(s);
  }

  /// Skips the current question ("Another question").
  (Question?, QuestionState) skip(QuestionState s) => _advance(s);

  QuestionState markAnswered(QuestionState s, DateTime now) => QuestionState(
    currentId: s.currentId,
    answeredOn: dayKey(now),
    used: s.used,
  );

  (Question?, QuestionState) _advance(QuestionState s) {
    final used = [...s.used];
    if (s.currentId != null && !used.contains(s.currentId)) {
      used.add(s.currentId!);
    }
    for (final c in custom) {
      if (!used.contains(c.id)) {
        return (c.toQuestion(), QuestionState(currentId: c.id, used: used));
      }
    }
    final pool = [
      for (final q in bank.questions)
        if (decks.contains(q.deck)) q,
    ];
    if (pool.isEmpty) return (null, QuestionState(used: used));
    var next = pool.where((q) => !used.contains(q.id)).firstOrNull;
    if (next == null) {
      // Every deck question used: start the cycle again, keeping custom ids.
      used.removeWhere((id) => bank.byId(id) != null);
      next = pool.firstWhere(
        (q) => q.id != s.currentId,
        orElse: () => pool.first,
      );
    }
    return (next, QuestionState(currentId: next.id, used: used));
  }
}
