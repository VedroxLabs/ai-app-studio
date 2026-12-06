import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:baithak_voice/app/app_config.dart';
import 'package:baithak_voice/features/questions/question.dart';

import 'helpers.dart';

void main() {
  group('content [U4, SC-14]', () {
    final enRaw = jsonDecode(
      File('assets/questions/en.json').readAsStringSync(),
    ) as List<dynamic>;
    final hiRaw = jsonDecode(
      File('assets/questions/hi.json').readAsStringSync(),
    ) as List<dynamic>;

    test('at least the quota per language, target 365', () {
      expect(
        enRaw.length,
        greaterThanOrEqualTo(AppConfig.minQuestionsPerLanguage),
      );
      expect(
        hiRaw.length,
        greaterThanOrEqualTo(AppConfig.minQuestionsPerLanguage),
      );
      expect(enRaw.length, 365);
      expect(hiRaw.length, 365);
    });

    test('languages pair by id and deck; ids unique; decks known', () {
      final enIds = [for (final e in enRaw) (e as Map)['id']];
      final hiIds = [for (final e in hiRaw) (e as Map)['id']];
      expect(enIds, hiIds);
      expect(enIds.toSet().length, enIds.length);
      for (var i = 0; i < enRaw.length; i++) {
        final deck = (enRaw[i] as Map)['deck'];
        expect(kDecks, contains(deck));
        expect((hiRaw[i] as Map)['deck'], deck);
      }
      for (final d in kDecks) {
        expect(
          enRaw.where((e) => (e as Map)['deck'] == d).length,
          greaterThan(35),
        );
      }
    });

    test('Hindi decks are written in Devanagari', () {
      final devanagari = RegExp('[ऀ-ॿ]');
      for (final e in hiRaw) {
        expect((e as Map)['text'] as String, matches(devanagari));
      }
    });

    test('no illness, death, money, child-directed or brand prompts', () {
      final banned = RegExp(
        r'\b(sick|ill|illness|hospital|doctor|medicine|disease|death|died|die|dead|'
        r'funeral|grief|money|salary|rupees?|paid|pay|price|cost|loan|debt|wealth|'
        r'kids|bedtime|memory|brain|AI|film|movie|cinema|actor|actress|'
        r'whatsapp|facebook|youtube|bollywood)\b',
        caseSensitive: false,
      );
      final bannedHi = RegExp(
        'बीमार|अस्पताल|दवा|डॉक्टर|मृत्यु|मौत|पैसा|पैसे|वेतन|तनख़्वाह|रुपय|क़र्ज़|कर्ज|फ़िल्म|फिल्म',
      );
      for (final e in enRaw) {
        expect((e as Map)['text'] as String, isNot(matches(banned)));
      }
      for (final e in hiRaw) {
        expect((e as Map)['text'] as String, isNot(matches(bannedHi)));
      }
    });
  });

  group('queue', () {
    final bank = loadBank();
    final day1 = DateTime(2026, 12, 7, 9);
    final day1Late = DateTime(2026, 12, 7, 22);
    final day2 = DateTime(2026, 12, 8, 8);
    QuestionQueue queue({
      List<CustomQuestion> custom = const [],
      Set<String>? decks,
    }) =>
        QuestionQueue(bank: bank, custom: custom, decks: decks ?? {...kDecks});

    test('first question is the first deck question', () {
      final (q, s) = queue().today(const QuestionState(), day1);
      expect(q!.id, 'q001');
      expect(s.currentId, 'q001');
    });

    test('an unanswered question stays on later days', () {
      final (q1, s1) = queue().today(const QuestionState(), day1);
      final (q2, _) = queue().today(s1, day2);
      expect(q2!.id, q1!.id);
    });

    test(
      'answered: same question for the rest of the day, next one tomorrow',
      () {
        final (q1, s1) = queue().today(const QuestionState(), day1);
        final answered = queue().markAnswered(s1, day1);
        expect(queue().today(answered, day1Late).$1!.id, q1!.id);
        final (q2, s2) = queue().today(answered, day2);
        expect(q2!.id, isNot(q1.id));
        expect(s2.used, contains(q1.id));
        expect(s2.answeredOn, isNull);
      },
    );

    test('Another question skips and never repeats until the cycle ends', () {
      var (q, s) = queue().today(const QuestionState(), day1);
      final seen = <String>{q!.id};
      for (var i = 0; i < 50; i++) {
        (q, s) = queue().skip(s);
        expect(seen.add(q!.id), isTrue);
      }
    });

    test('family-typed questions come first', () {
      const custom = [
        CustomQuestion(id: 'c1', text: 'How did you meet Nana?'),
        CustomQuestion(id: 'c2', text: 'Tell us about the farm.'),
      ];
      var (q, s) = queue(custom: custom).today(const QuestionState(), day1);
      expect(q!.id, 'c1');
      expect(q.isCustom, isTrue);
      (q, s) = queue(custom: custom).skip(s);
      expect(q!.id, 'c2');
      (q, s) = queue(custom: custom).skip(s);
      expect(q!.isCustom, isFalse);
    });

    test('a new custom question jumps ahead of the deck queue', () {
      var (q, s) = queue().today(const QuestionState(), day1);
      s = queue().markAnswered(s, day1);
      const custom = [CustomQuestion(id: 'c9', text: 'Your first bicycle?')];
      (q, s) = queue(custom: custom).today(s, day2);
      expect(q!.id, 'c9');
    });

    test('only chosen decks are used', () {
      var (q, s) = queue(decks: {'food'}).today(const QuestionState(), day1);
      for (var i = 0; i < 20; i++) {
        expect(q!.deck, 'food');
        (q, s) = queue(decks: {'food'}).skip(s);
      }
    });

    test('switching a deck off moves on from its current question', () {
      final (q1, s1) = queue().today(const QuestionState(), day1);
      expect(q1!.deck, 'childhood');
      final (q2, _) = queue(decks: {'music'}).today(s1, day1);
      expect(q2!.deck, 'music');
    });

    test('no decks and no custom questions: no question', () {
      final (q, _) = queue(decks: {}).today(const QuestionState(), day1);
      expect(q, isNull);
    });

    test('the cycle starts again after every question was used', () {
      final decks = {'lessons'};
      var (q, s) = queue(decks: decks).today(const QuestionState(), day1);
      for (var i = 0; i < 45; i++) {
        (q, s) = queue(decks: decks).skip(s);
        expect(q, isNotNull);
        expect(q!.deck, 'lessons');
      }
    });

    test('the other language is available for the picture card', () {
      final q = bank.byId('q001')!;
      expect(q.en, isNot(q.hi));
    });
  });
}
