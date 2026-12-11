// QA (attempt 1): conversion correctness on real-world pattern snippets.
//
// Covers mixed patterns, abbreviations inside words, hook sizes, yarn, the
// "Christmas stocking" trap, span integrity of every change, and three
// defects (D1 plural stitch forms, D2 "yarn over hook", D3 mm sizes of
// non-hook items).
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

/// Every change's spans must point at its text in source and output, and the
/// output must be the source with exactly those spans replaced.
void expectSpansConsistent(Conversion c) {
  final rebuilt = StringBuffer();
  var copied = 0;
  var lastEnd = 0;
  for (final ch in c.changes) {
    expect(c.source.substring(ch.srcStart, ch.srcEnd), ch.original);
    expect(c.output.substring(ch.start, ch.end), ch.replacement);
    expect(ch.start, greaterThanOrEqualTo(lastEnd), reason: 'overlap');
    lastEnd = ch.end;
    rebuilt
      ..write(c.source.substring(copied, ch.srcStart))
      ..write(ch.replacement);
    copied = ch.srcEnd;
  }
  rebuilt.write(c.source.substring(copied));
  expect(rebuilt.toString(), c.output);
}

void main() {
  group('detector on real-world text', () {
    test('a UK pattern that names US terms in its key is Mostly UK', () {
      final d = engine.detect(
        'UK terms (US in brackets): htr (hdc), miss (skip).\n'
        'Row 1: 2 htr, miss 1, 3 htr, miss 1, htr to end.\n'
        'Row 2: htr in each st, miss last st.',
      );
      expect(d.kind, VerdictKind.mostlyUk);
      expect(d.conflicts.map((h) => h.term), containsAll(['hdc', 'skip']));
    });

    test('words that contain a term are not evidence', () {
      final d = engine.detect(
        'Dismiss the scrap yarn; yoke; scarf; mission; Hdcx; disc; tension2',
      );
      // "tension2": digits may touch a term, so this one counts.
      expect(d.usHits, isEmpty);
      expect(d.ukHits.map((h) => h.term), ['tension']);
    });

    test('shared-only text is Can\'t tell, never a guess', () {
      final d = engine.detect(
        'Rnd 1: ch 4, 12 tr in ring, ss to join. '
        'Rnd 2: ch 3, 2 dc in each st, sl st to top of ch.',
      );
      expect(d.kind, VerdictKind.cantTell);
      expect(d.preselect, isNull);
    });
  });

  group('stitches', () {
    test('mixed real-world UK line, structure and case kept', () {
      const uk =
          'Rnd 3: Ch 3 (counts as 1 Tr), *2 tr in next st, 1 dc, '
          'miss 1 st, tr2tog, FPtr around next st* x6; [dtr, ch 2] twice. '
          '(24 sts)';
      final c = engine.convert(uk, Dialect.uk);
      expect(
        c.output,
        'Rnd 3: Ch 3 (counts as 1 Dc), *2 dc in next st, 1 sc, '
        'skip 1 st, dc2tog, FPdc around next st* x6; [tr, ch 2] twice. '
        '(24 sts)',
      );
      expectSpansConsistent(c);
    });

    test('abbreviations inside words are never touched', () {
      for (final s in [
        'scarf',
        'disc',
        'mission',
        'dismiss',
        'trim',
        'stretch',
        'yolk',
        'yoke',
        'hdcx',
        'chain',
        'adc',
        'sts',
        'stitch',
      ]) {
        expect(toUs(s), s, reason: s);
        expect(toUk(s), s, reason: s);
      }
    });

    test('Christmas stocking stays a stocking in both directions', () {
      const uk =
          'Christmas stocking: work in stocking stitch, hang the '
          'stocking by its loop.';
      expect(
        toUs(uk),
        'Christmas stocking: work in stockinette stitch, hang the '
        'stocking by its loop.',
      );
      expect(toUk('Christmas Stocking, 2 sc'), 'Christmas Stocking, 2 dc');
      expect(toUk('STOCKING'), 'STOCKING');
    });

    test('post stitches and decreases keep their prefixes and suffixes', () {
      expect(
        toUs('FPtr, BPtr, fptr, BPtr2tog, htr3tog, dtr2tog'),
        'FPdc, BPdc, fpdc, BPdc2tog, hdc3tog, tr2tog',
      );
      expect(
        toUk('FPdc, BPdc, FPsc, BPtr, sc2tog, hdc2tog'),
        'FPtr, BPtr, FPdc, BPdtr, dc2tog, htr2tog',
      );
    });

    test('a change list rebuilds the output exactly', () {
      for (final from in Dialect.values) {
        final c = engine.convert(
          '${examplePattern()}\nH-8 hook, size 8 hook, 5 mm (H-8), DK, '
          '4-ply, worsted, yarn over, yrh, FPtr2tog\tsc\t\tdc',
          from,
        );
        expectSpansConsistent(c);
      }
    });
  });

  group('hooks and yarn', () {
    test('hook pairs in real layouts', () {
      expect(
        toUk('Hook: 5 mm (H-8). Also US H/8 (5 mm).'),
        'Hook: 5 mm. Also 5 mm.',
      );
      expect(
        toUs('Hook: 5mm, 4.00 mm, 3,5 mm, 4.5 mm.'),
        'Hook: 5mm (H-8), 4.00 mm (G-6), 3,5 mm (E-4), 4.5 mm.',
      );
      expect(toUs('5 mm (H-8) hook'), '5 mm (H-8) hook');
    });

    test(
      'bare letters only next to "size" or "hook"; the pronoun I is safe',
      () {
        expect(
          toUk('Row G: sc. Colour H. Grade I.'),
          'Row G: dc. Colour H. Grade I.',
        );
        expect(
          toUk('I hook the loop; size I hook'),
          'I hook the loop; size 5.5 mm hook',
        );
        expect(toUk('H hook'), '5 mm hook');
      },
    );

    test('old UK numbers: to US converts, US source is flagged', () {
      expect(toUs('size 8 hook'), '4 mm (G-6) hook');
      final c = engine.convert('size 8 hook', Dialect.us);
      expect(c.output, 'size 8 hook');
      expect(c.ambiguousCount, 1);
      expect(toUs('size 8'), 'size 8', reason: 'no "hook": could be anything');
    });

    test('yarn weights', () {
      expect(
        toUs('DK, double knitting, chunky, super chunky, aran'),
        'light worsted, light worsted, bulky, super bulky, aran (worsted)',
      );
      final uk = engine.convert('4-ply cotton', Dialect.uk);
      expect(uk.output, '4-ply cotton');
      expect(uk.ambiguousCount, 1);
      final us = engine.convert('worsted wool', Dialect.us);
      expect(us.output, 'worsted wool');
      expect(us.ambiguousCount, 1);
    });
  });

  group('D1: plural stitch abbreviations', () {
    test('UK → US: "trs", "dcs", "htrs", "dtrs" convert like the singular', () {
      final c = engine.convert(
        'work 3 trs, 2 dcs, 4 htrs and 2 dtrs',
        Dialect.uk,
      );
      expect(c.output, 'work 3 dcs, 2 scs, 4 hdcs and 2 trs');
      expectSpansConsistent(c);
    });

    test('US → UK: "scs", "dcs", "hdcs", "trs" convert like the singular', () {
      expect(
        toUk('work 3 scs, 2 dcs, 4 hdcs and 2 trs'),
        'work 3 dcs, 2 trs, 4 htrs and 2 dtrs',
      );
    });

    test('plural forms count as evidence', () {
      final d = engine.detect('4 htrs, miss 1');
      expect(d.ukHits.fold(0, (a, h) => a + h.count), 2);
    });
  });

  group('D2: "yarn over hook"', () {
    test(
      'US "yarn over hook" becomes "yarn round hook", not "… hook hook"',
      () {
        expect(
          toUk('Yarn over hook and pull through'),
          'Yarn round hook and pull through',
        );
        expect(toUk('yarn over, insert hook'), 'yarn round hook, insert hook');
      },
    );
  });

  group('D3: millimetre sizes of things that are not hooks', () {
    test(
      'to US, safety eyes, buttons, beads and needles get no hook letter',
      () {
        for (final s in [
          '9 mm safety eyes',
          'two 6 mm safety eyes',
          'Safety eyes: 12mm',
          '4 x 15 mm buttons',
          '6 mm beads',
          '4 mm knitting needles',
        ]) {
          final c = engine.convert(s, Dialect.uk);
          expect(c.changedCount, 0, reason: '"$s" → "${c.output}"');
        }
      },
    );

    test('hook sizes still get their letter', () {
      expect(toUs('5 mm hook'), '5 mm (H-8) hook');
      expect(toUs('Hook: 5 mm'), 'Hook: 5 mm (H-8)');
      expect(toUs('5 mm'), '5 mm (H-8)');
    });
  });
}
