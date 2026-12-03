import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

void main() {
  group('stitch conversion (AC2, AC3)', () {
    test('UK → US: no double conversion', () {
      expect(toUs('dtr, tr, dc, htr'), 'tr, dc, sc, hdc');
    });

    test('US → UK: no double conversion', () {
      expect(toUk('tr, dc, sc, hdc'), 'dtr, tr, dc, htr');
    });

    test('structure is kept', () {
      expect(
        toUs('*2 tr, miss 1* x3 [dc in next st] (6 sts)'),
        '*2 dc, skip 1* x3 [sc in next st] (6 sts)',
      );
    });

    test('case is kept: tr, Tr, TR', () {
      expect(toUs('tr Tr TR'), 'dc Dc DC');
    });

    test('long names convert', () {
      expect(
        toUs('double crochet, half treble crochet, treble crochet'),
        'single crochet, half double crochet, double crochet',
      );
    });

    test('UK "treble" on its own converts like treble crochet', () {
      expect(toUs('1 treble in each st'), '1 double crochet in each st');
    });

    test('US double treble / triple treble', () {
      expect(
        toUk('double treble, triple treble'),
        'triple treble, quadruple treble',
      );
    });

    test('decreases convert their stitch part', () {
      expect(toUs('tr2tog, dc3tog, htr2tog'), 'dc2tog, sc3tog, hdc2tog');
      expect(toUk('sc2tog, dc2tog'), 'dc2tog, tr2tog');
    });

    test('post stitches keep their prefix', () {
      expect(toUs('FPtr, BPtr, fpdc, BPDTR'), 'FPdc, BPdc, fpsc, BPTR');
      expect(toUk('FPdc around'), 'FPtr around');
    });

    test('numbers glued to a stitch: 2tr → 2dc', () {
      expect(toUs('2tr in next st'), '2dc in next st');
    });

    test('words containing a term are untouched', () {
      const s = 'track the trim, dcx, scale, hdcx, trsx';
      expect(toUs(s), s);
      expect(toUk(s), s);
    });

    test('shared terms stay: ch, ss, sl st, st, sts, sp', () {
      const s = 'ch 3, ss to join, sl st, 6 sts, ch-sp';
      expect(toUs(s), s);
      expect(toUk(s), s);
    });

    test('miss/skip, yrh/yo, tension/gauge, cast off/bind off', () {
      expect(
        toUs('miss 2, yrh, yarn round hook, tension, cast off'),
        'skip 2, yo, yarn over, gauge, bind off',
      );
      expect(
        toUk('skip 2, yo, yarn over, gauge, bind off'),
        'miss 2, yrh, yarn round hook, tension, cast off',
      );
    });

    test('US "sk" converts like skip', () {
      expect(toUk('sk 1 st'), 'miss 1 st');
    });

    test(
      'stocking stitch ↔ stockinette stitch; a Christmas stocking stays',
      () {
        expect(toUs('stocking stitch'), 'stockinette stitch');
        expect(toUk('Stockinette'), 'Stocking stitch');
        expect(toUs('Christmas stocking'), 'Christmas stocking');
      },
    );

    test('moss stitch is never swapped', () {
      expect(toUs('moss stitch'), 'moss stitch');
      expect(toUk('moss stitch'), 'moss stitch');
    });

    test('rule forms and positions are recorded', () {
      final c = engine.convert('2 tr, miss 1', Dialect.uk);
      expect(c.changedCount, 2);
      expect(c.ambiguousCount, 0);
      final first = c.changes.first;
      expect(first.original, 'tr');
      expect(first.replacement, 'dc');
      expect(first.fromForm, 'tr');
      expect(first.toForm, 'dc');
      expect(c.output.substring(first.start, first.end), 'dc');
      expect(c.source.substring(first.srcStart, first.srcEnd), 'tr');
    });

    test('multi-space phrase is matched', () {
      expect(toUs('half   treble'), 'half double');
    });

    test('change JSON round trip', () {
      final c = engine.convert('2 tr, 4-ply', Dialect.uk);
      for (final ch in c.changes) {
        final back = Change.fromJson(Map<String, dynamic>.from(ch.toJson()));
        expect(back.toJson(), ch.toJson());
      }
    });
  });
}
