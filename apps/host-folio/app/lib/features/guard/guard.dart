import '../../app/strings.dart';
import '../data/models.dart';

/// The served-before / avoids guard (spec core loop, U1, HF-4).
///
/// A reminder from the host's own notes. It never blocks anything: callers
/// show the notes inline and let the host "Keep anyway".
enum GuardKind { servedBefore, plannedAlso, avoids }

class GuardNote {
  const GuardNote({
    required this.kind,
    required this.guestId,
    required this.dishKey,
    required this.text,
    this.otherDinnerId,
    this.otherDate,
    this.phrase,
  });

  final GuardKind kind;
  final String guestId;
  final String dishKey;

  /// Display text in the HF-4 form.
  final String text;
  final String? otherDinnerId;
  final Day? otherDate;
  final String? phrase;

  /// Stable id used for "Keep anyway" (per dinner).
  String get key => switch (kind) {
    GuardKind.avoids => 'a|$guestId|$dishKey|${phrase!.toLowerCase()}',
    _ => 's|$guestId|$dishKey',
  };
}

/// Words that carry no food meaning in an Avoids phrase.
const _stopWords = {
  'a',
  'an',
  'the',
  'of',
  'and',
  'or',
  'with',
  'without',
  'in',
  'on',
  'at',
  'to',
  'for',
  'any',
  'too',
  'much',
  'very',
  'really',
  'not',
  'no',
  'never',
  'fond',
  'prefers',
  'prefer',
  'likes',
  'like',
  'dislikes',
  'dislike',
  'avoid',
  'avoids',
  'hates',
  'hate',
  'after',
  'before',
  'dinner',
  'lunch',
  'supper',
  'breakfast',
  'please',
  'only',
  'food',
  'dish',
  'dishes',
  'eat',
  'eats',
  'doesn',
  'does',
  'don',
  't',
  's',
  'won',
  'keen',
  'big',
  'fan',
  'less',
  'more',
  'extra',
  'mild',
  'small',
  'large',
  'portion',
  'portions',
};

/// Phrase openers that read badly after "avoids".
const _verbOpeners = {
  'not',
  'no',
  'never',
  'prefers',
  'prefer',
  'dislikes',
  'avoids',
  'avoid',
  'hates',
  'only',
  'doesn\'t',
  'does',
  'won\'t',
  'less',
  'likes',
};

/// Simple singular form: case-insensitive, plural "s"/"es" removed.
String singular(String word) {
  final w = word.toLowerCase();
  if (w.length > 4 && w.endsWith('es')) {
    final stem = w.substring(0, w.length - 2);
    if (RegExp(r'(s|x|z|ch|sh|o)$').hasMatch(stem)) return stem;
  }
  if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) {
    return w.substring(0, w.length - 1);
  }
  return w;
}

Set<String> _words(String text) =>
    RegExp(r"[a-zA-ZÀ-ɏ']+")
        .allMatches(text)
        .map((m) => singular(m.group(0)!.replaceAll("'", '')))
        .where((w) => w.isNotEmpty)
        .toSet();

/// The meaningful words of an Avoids phrase, in singular form.
Set<String> phraseTerms(String phrase) =>
    RegExp(r"[a-zA-ZÀ-ɏ']+")
        .allMatches(phrase)
        .map((m) => m.group(0)!.toLowerCase())
        .where((w) => w.length >= 3 && !_stopWords.contains(w))
        .map(singular)
        .toSet();

/// True when [phrase] matches the dish [name] or [notes].
bool avoidsMatches(String phrase, String name, String notes) {
  final terms = phraseTerms(phrase);
  if (terms.isEmpty) return false;
  final words = _words('$name $notes');
  return terms.any(words.contains);
}

String _avoidsText(Guest guest, String phrase) {
  final first = phrase.trim().split(RegExp(r'\s+')).first.toLowerCase();
  return _verbOpeners.contains(first)
      ? Strings.guardAvoidsPhrase(guest.shortName, phrase.trim())
      : Strings.guardAvoids(guest.shortName, phrase.trim());
}

/// Guard notes for [dishKey] if it were on [dinner]'s menu. Used both for the
/// menu (inline per dish) and for the Add dish sheet before confirming.
List<GuardNote> guardForDish({
  required Folio folio,
  required Dinner dinner,
  required String dishKey,
  required String dishName,
  String dishNotes = '',
  required Day today,
}) {
  final notes = <GuardNote>[];
  for (final guestId in dinner.guestIds) {
    final guest = folio.guests[guestId];
    if (guest == null) continue;

    // Served before / also planned.
    Dinner? lastPast;
    Dinner? nextPlanned;
    for (final other in folio.dinners.values) {
      if (other.id == dinner.id) continue;
      if (!other.guestIds.contains(guestId)) continue;
      if (!other.dishKeys.contains(dishKey)) continue;
      if (other.date.isBefore(today)) {
        if (lastPast == null || lastPast.date.isBefore(other.date)) {
          lastPast = other;
        }
      } else {
        if (nextPlanned == null || other.date.isBefore(nextPlanned.date)) {
          nextPlanned = other;
        }
      }
    }
    if (lastPast != null) {
      notes.add(
        GuardNote(
          kind: GuardKind.servedBefore,
          guestId: guestId,
          dishKey: dishKey,
          otherDinnerId: lastPast.id,
          otherDate: lastPast.date,
          text: Strings.guardServed(
            guest.shortName,
            Strings.dateLong(lastPast.date),
          ),
        ),
      );
    } else if (nextPlanned != null) {
      notes.add(
        GuardNote(
          kind: GuardKind.plannedAlso,
          guestId: guestId,
          dishKey: dishKey,
          otherDinnerId: nextPlanned.id,
          otherDate: nextPlanned.date,
          text: Strings.guardPlanned(
            guest.shortName,
            Strings.dateLong(nextPlanned.date),
          ),
        ),
      );
    }

    // Avoids phrases against the dish name and the host's dish notes.
    for (final phrase in guest.avoids) {
      if (avoidsMatches(phrase, dishName, dishNotes)) {
        notes.add(
          GuardNote(
            kind: GuardKind.avoids,
            guestId: guestId,
            dishKey: dishKey,
            phrase: phrase,
            text: _avoidsText(guest, phrase),
          ),
        );
      }
    }
  }
  return notes;
}

/// All guard notes for a dinner's menu, by dish key. Includes dismissed ones;
/// use [activeNotes] for what to flag.
Map<String, List<GuardNote>> guardForDinner(
  Folio folio,
  Dinner dinner, {
  required Day today,
}) {
  final result = <String, List<GuardNote>>{};
  for (final key in dinner.dishKeys.toSet()) {
    final dish = folio.dishes[key];
    final notes = guardForDish(
      folio: folio,
      dinner: dinner,
      dishKey: key,
      dishName: dish?.name ?? key,
      dishNotes: dish?.notes ?? '',
      today: today,
    );
    if (notes.isNotEmpty) result[key] = notes;
  }
  return result;
}

/// Notes not dismissed with "Keep anyway".
List<GuardNote> activeNotes(Dinner dinner, Iterable<GuardNote> notes) =>
    notes.where((n) => !dinner.keptAnyway.contains(n.key)).toList();

/// Number of active notes for the dinner (summary strip and list badge).
int activeNoteCount(Folio folio, Dinner dinner, {required Day today}) =>
    guardForDinner(
      folio,
      dinner,
      today: today,
    ).values.map((n) => activeNotes(dinner, n).length).fold(0, (a, b) => a + b);
