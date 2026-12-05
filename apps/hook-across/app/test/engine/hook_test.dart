import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

void main() {
  group('hook sizes (AC4)', () {
    test('"H-8 hook" → "5 mm hook" (to UK)', () {
      expect(toUk('H-8 hook'), '5 mm hook');
    });

    test('"H/8" → "5 mm"', () {
      expect(toUk('use an H/8.'), 'use an 5 mm.');
    });

    test('"5 mm" → "5 mm (H-8)" (to US)', () {
      expect(toUs('5 mm'), '5 mm (H-8)');
    });

    test('5 mm to US and back to UK is 5 mm', () {
      expect(toUk(toUs('5 mm')), '5 mm');
    });

    test('paired forms collapse to mm (to UK)', () {
      expect(toUk('5 mm (H-8)'), '5 mm');
      expect(toUk('H-8 (5 mm)'), '5 mm');
      expect(toUk('5mm/H-8'), '5mm');
    });

    test('a letter already attached is not added twice (to US)', () {
      expect(toUs('5 mm (H-8)'), '5 mm (H-8)');
      expect(toUs('H-8 (5 mm)'), 'H-8 (5 mm)');
    });

    test('mm size without a US letter stays as it is', () {
      expect(toUs('4.5 mm'), '4.5 mm');
      expect(toUs('7 mm hook'), '7 mm hook');
    });

    test('decimal and glued forms: 5.0mm, 2,25 mm', () {
      expect(toUs('5.0mm'), '5.0mm (H-8)');
      expect(toUs('2,25 mm'), '2,25 mm (B-1)');
    });

    test('old UK "size 8 hook" → mm (to US)', () {
      expect(toUs('size 8 hook'), '4 mm (G-6) hook');
      expect(toUs('No. 6 hook'), '5 mm (H-8) hook');
      expect(toUs('size 7 crochet hook'), '4.5 mm crochet hook');
    });

    test('old UK number in a US pattern is flagged, not guessed (to UK)', () {
      final c = engine.convert('size 8 hook', Dialect.us);
      expect(c.output, 'size 8 hook');
      expect(c.ambiguousCount, 1);
      expect(c.changes.single.note, table.hookNumberNote);
    });

    test('a lone "G" is untouched', () {
      expect(toUk('G'), 'G');
      expect(toUk('Row G: work G sts'), 'Row G: work G sts');
    });

    test('bare letter after "size " converts', () {
      expect(toUk('size G'), 'size 4 mm');
      expect(toUk('size I'), 'size 5.5 mm');
    });

    test('bare letter before " hook" converts', () {
      expect(toUk('a G hook'), 'a 4 mm hook');
      expect(toUk('a K crochet hook'), 'a 6.5 mm crochet hook');
    });

    test('"I hook" is the pronoun, not size I', () {
      expect(toUk('I hook loosely'), 'I hook loosely');
    });

    test('K-10½ and K-10.5', () {
      expect(toUk('K-10½ hook, K-10.5'), '6.5 mm hook, 6.5 mm');
    });

    test('lowercase letter forms', () {
      expect(toUk('h-8'), '5 mm');
    });

    test('large sizes with combined letters', () {
      expect(toUk('M/N-13, N/P-15'), '9 mm, 10 mm');
      expect(toUs('15 mm, 16 mm, 19 mm'), '15 mm (P/Q), 16 mm (Q), 19 mm (S)');
    });

    test('every US letter form converts to its mm', () {
      for (final h in table.hooks) {
        for (final f in h.us) {
          expect(toUk('$f hook'), '${h.mmLabel} hook', reason: f);
        }
      }
    });

    test('every mm with a letter gains it (to US)', () {
      for (final h in table.hooks) {
        final label = h.usLabel;
        final expected = label == null ? h.mmLabel : '${h.mmLabel} ($label)';
        expect(toUs(h.mmLabel), expected, reason: h.mm);
      }
    });

    test('every mm-with-letter round-trips to UK', () {
      for (final h in table.hooks) {
        expect(toUk(toUs(h.mmLabel)), h.mmLabel, reason: h.mm);
      }
    });

    test('hook changes are in the Hooks category', () {
      final c = engine.convert('H-8 hook', Dialect.us);
      expect(c.changes.single.category, TermCategory.hooks);
      expect(c.changes.single.fromForm, 'H-8');
      expect(c.changes.single.toForm, '5 mm');
    });
  });
}
