import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

void main() {
  group('yarn weights (AC4)', () {
    test('DK → light worsted', () {
      expect(toUs('DK cotton'), 'light worsted cotton');
    });

    test('light worsted → DK (capitals kept)', () {
      expect(toUk('light worsted'), 'DK');
      expect(toUk('Light worsted yarn'), 'DK yarn');
    });

    test('double knitting → light worsted', () {
      expect(toUs('double knitting'), 'light worsted');
    });

    test('chunky ↔ bulky', () {
      expect(toUs('chunky'), 'bulky');
      expect(toUk('bulky'), 'chunky');
    });

    test('super chunky ↔ super bulky (longest match)', () {
      expect(toUs('super chunky'), 'super bulky');
      expect(toUk('Super Bulky'), 'Super chunky');
    });

    test('US fingering → UK 4-ply', () {
      expect(toUk('fingering'), '4-ply');
    });

    test('UK 4-ply → US is ambiguous and unchanged', () {
      final c = engine.convert('4-ply wool', Dialect.uk);
      expect(c.output, '4-ply wool');
      expect(c.ambiguousCount, 1);
      expect(c.changedCount, 0);
      expect(c.changes.single.isAmbiguous, isTrue);
      expect(c.changes.single.note, isNotEmpty);
    });

    test('UK "4 ply" (space) is ambiguous too', () {
      expect(engine.convert('4 ply', Dialect.uk).ambiguousCount, 1);
    });

    test('UK aran → aran (worsted)', () {
      expect(toUs('aran'), 'aran (worsted)');
      expect(toUs('Aran'), 'Aran (worsted)');
    });

    test('UK aran (worsted) is not doubled', () {
      expect(toUs('aran (worsted)'), 'aran (worsted)');
    });

    test('US aran (worsted) → UK aran', () {
      expect(toUk('aran (worsted)'), 'aran');
    });

    test('US worsted → UK is ambiguous and unchanged', () {
      final c = engine.convert('worsted weight', Dialect.us);
      expect(c.output, 'worsted weight');
      expect(c.ambiguousCount, 1);
    });

    test('light worsted is not flagged as worsted', () {
      final c = engine.convert('light worsted', Dialect.us);
      expect(c.ambiguousCount, 0);
      expect(c.changedCount, 1);
    });

    test('DK round trip', () {
      expect(toUk(toUs('DK')), 'DK');
    });

    test('ball band ↔ yarn label', () {
      expect(toUs('see the ball band'), 'see the yarn label');
      expect(toUk('yarn label'), 'ball band');
    });

    test('summary counts changed and ambiguous separately', () {
      final c = engine.convert('DK or 4-ply, chunky', Dialect.uk);
      expect(c.changedCount, 2);
      expect(c.ambiguousCount, 1);
    });

    test('yarn changes are in the Yarn category', () {
      final c = engine.convert('DK', Dialect.uk);
      expect(c.changes.single.category, TermCategory.yarn);
    });

    test('glued words are not yarn weights ("DKs", "chunkyish")', () {
      expect(toUs('DKs chunkyish'), 'DKs chunkyish');
    });
  });
}
