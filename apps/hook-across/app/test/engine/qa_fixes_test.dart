// Builder tests for the QA attempt 1 fixes D1 (plurals), D2 (yarn over
// hook), D3 (mm sizes only in hook context) and D6 (display chunks).
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/result/diff_text.dart';

import '../support/table.dart';

void main() {
  group('D1: plural stitch abbreviations', () {
    test('plural keeps its case: TRS → DCS, Trs → Dcs', () {
      expect(toUs('TRS, Trs, trs'), 'DCS, Dcs, dcs');
    });

    test('plural change records the stem rule', () {
      final c = engine.convert('3 htrs', Dialect.uk);
      final ch = c.changes.single;
      expect(ch.original, 'htrs');
      expect(ch.replacement, 'hdcs');
      expect(ch.fromForm, 'htr');
      expect(ch.toForm, 'hdc');
    });

    test('post-stitch plurals: FPtrs → FPdcs', () {
      expect(toUs('2 FPtrs'), '2 FPdcs');
    });

    test('sts, trims, scss and words are untouched', () {
      const s = '6 sts, trims, scss, dcsx, trsy';
      expect(toUs(s), s);
      expect(toUk(s), s);
    });

    test('plurals count as evidence on the right side', () {
      expect(hitList(engine.detect('2 scs, 3 hdcs').usHits), 'sc ×1, hdc ×1');
      expect(engine.detect('dcs, trs').kind, VerdictKind.cantTell);
    });

    test('plurals round-trip', () {
      const uk = '3 trs, 2 dcs, 4 htrs, 2 dtrs, 1 trtrs';
      expect(toUk(toUs(uk)), uk);
    });
  });

  group('D2: yarn over hook', () {
    test('converts as one phrase, case kept', () {
      expect(toUk('YARN OVER HOOK'), 'YARN ROUND HOOK');
      expect(toUk('yarn over hook'), 'yarn round hook');
    });
  });

  group('D3: mm sizes get a US letter only as hook sizes', () {
    test('"hook" within 3 words, before or after', () {
      expect(toUs('5 mm crochet hook'), '5 mm (H-8) crochet hook');
      expect(toUs('Use a hook of 5 mm'), 'Use a hook of 5 mm (H-8)');
      expect(toUs('Hooks: 4 mm'), 'Hooks: 4 mm (G-6)');
    });

    test('a non-hook noun next to the size beats a nearby "hook"; "hook" '
        'more than 3 words away does not count', () {
      expect(
        toUs('hook the 6 mm safety eyes in'),
        'hook the 6 mm safety eyes in',
      );
      expect(
        toUs('6 mm safety eyes, then pick up the hook'),
        '6 mm safety eyes, then pick up the hook',
      );
    });

    test('a hook-size list: every size in the run gets its letter', () {
      expect(
        toUs('Hooks: 4 mm, 5 mm and 6 mm'),
        'Hooks: 4 mm (G-6), 5 mm (H-8) and 6 mm (J-10)',
      );
      expect(
        toUs('4 mm, 5 mm or 6 mm hooks'),
        '4 mm (G-6), 5 mm (H-8) or 6 mm (J-10) hooks',
      );
    });

    test('a line holding only sizes is a hook-size line', () {
      expect(toUs('Size:\n5 mm\n'), 'Size:\n5 mm (H-8)\n');
      expect(toUs('5 mm / 6 mm'), '5 mm (H-8) / 6 mm (J-10)');
    });

    test('other items on the same line keep their mm', () {
      expect(
        toUs('6 mm beads and a 4 mm hook'),
        '6 mm beads and a 4 mm (G-6) hook',
      );
      expect(toUs('Eyes: 9 mm'), 'Eyes: 9 mm');
      expect(toUs('Needles: 4 mm'), 'Needles: 4 mm');
    });

    test('D8: a run of sizes ends at a sentence end', () {
      expect(
        toUs('Hooks: 4 mm and 5 mm. 9 mm is fine too.'),
        'Hooks: 4 mm (G-6) and 5 mm (H-8). 9 mm is fine too.',
      );
      expect(toUs('Use a hook! 6 mm buttons'), 'Use a hook! 6 mm buttons');
    });

    test('D8: adjacency means only spaces (or a label colon) in between', () {
      expect(toUs('Hook 5mm; eyes 6mm'), 'Hook 5mm (H-8); eyes 6mm');
      expect(toUs('Buttons: 15 mm'), 'Buttons: 15 mm');
      expect(toUs('5 mm hook, 9 mm eyes'), '5 mm (H-8) hook, 9 mm eyes');
    });

    test('to UK is unaffected: mm sizes stay, letters convert', () {
      expect(toUk('9 mm safety eyes, H-8 hook'), '9 mm safety eyes, 5 mm hook');
    });
  });

  group('D6: display chunks', () {
    test('long lines are chunked, spans are never split, text is intact', () {
      final line = examplePattern().replaceAll('\n', ' ') * 30;
      final c = engine.convert(line, Dialect.uk);
      final doc = DiffDocument.converted(c);
      expect(doc.lineCount, greaterThan(10));
      final rebuilt = StringBuffer();
      for (var i = 0; i < doc.lineCount; i++) {
        final (a, b) = doc.lineRange(i);
        expect(b - a, lessThanOrEqualTo(DiffDocument.maxChunk));
        rebuilt.write(c.output.substring(a, b));
      }
      expect(rebuilt.toString(), c.output);
      for (final ch in c.changes) {
        var inside = false;
        for (var i = 0; i < doc.lineCount; i++) {
          final (a, b) = doc.lineRange(i);
          if (ch.start >= a && ch.end <= b) inside = true;
        }
        expect(inside, isTrue, reason: 'span ${ch.original} split');
      }
    });

    test('short lines are unchanged: one display line per text line', () {
      final c = engine.convert('a\nb\n\nc', Dialect.uk);
      final doc = DiffDocument.converted(c);
      expect(doc.lineCount, 4);
      expect(doc.lineRange(2), (4, 4));
    });

    test('text without whitespace is cut at maxChunk', () {
      final c = engine.convert('x' * 3000, Dialect.uk);
      final doc = DiffDocument.converted(c);
      expect(doc.lineCount, 3);
      expect(doc.lineRange(0), (0, DiffDocument.maxChunk));
    });
  });
}
