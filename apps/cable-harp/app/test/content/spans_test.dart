// AC 3: all 30 span files and 20 Long Span seeds pass the span rules
// (varied spacing, no repeated rows, lengths on the main-cable curve, every
// cable reachable from the previous one) and follow the difficulty curve.
import 'dart:io';

import 'package:cable_harp/game/content.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:cable_harp/game/engine/span.dart';
import 'package:cable_harp/game/engine/span_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/helpers.dart';

void main() {
  test('exactly 30 span files plus long_span.json', () {
    final files =
        Directory('assets/levels')
            .listSync()
            .map((f) => f.uri.pathSegments.last)
            .where((n) => n.endsWith('.json'))
            .toList()
          ..sort();
    expect(
      files,
      [
        for (var i = 1; i <= 30; i++)
          'span_${i.toString().padLeft(2, '0')}.json',
        'long_span.json',
      ]..sort(),
    );
    for (var id = 1; id <= 30; id++) {
      expect(diskContent.span(id).id, id);
    }
  });

  for (var id = 1; id <= 30; id++) {
    test('span $id passes the span rules', () {
      final s = diskContent.span(id);
      expect(SpanRules.violations(s), isEmpty);
    });
  }

  test('20 Long Span seeds pass the span rules over their first 60 cables', () {
    for (var seed = 1; seed <= 20; seed++) {
      final (span, grower) = diskContent.longRules.create(seed);
      grower.extendTo(span, 4000);
      expect(
        span.cables.length,
        greaterThanOrEqualTo(60),
        reason: 'seed $seed',
      );
      expect(
        SpanRules.violations(span, upTo: 60),
        isEmpty,
        reason: 'seed $seed',
      );
      for (var i = 1; i < span.cables.length; i++) {
        expect(
          SpanRules.reachable(span, i - 1, i),
          isTrue,
          reason: 'seed $seed cable $i',
        );
      }
      expect(span.wind!.period, 30, reason: 'a gust every 30 s');
    }
  });

  test('Long Span is seeded: same seed, same bridge; new seed, new bridge', () {
    final (a, ga) = diskContent.longRules.create(7);
    final (b, gb) = diskContent.longRules.create(7);
    final (c, gc) = diskContent.longRules.create(8);
    for (final (s, g) in [(a, ga), (b, gb), (c, gc)]) {
      g.extendTo(s, 2000);
    }
    expect([for (final x in a.cables) x.x], [for (final x in b.cables) x.x]);
    expect([
      for (final x in a.cables) x.x,
    ], isNot([for (final x in c.cables) x.x]));
  });

  group('difficulty curve', () {
    test('modes and tempi per section', () {
      for (var id = 1; id <= 30; id++) {
        final s = diskContent.span(id);
        final want = id <= 10
            ? ScaleMode.pentatonic
            : id <= 20
            ? ScaleMode.dorian
            : ScaleMode.mixolydian;
        expect(s.mode, want, reason: 'span $id');
        expect(Content.modeOf(id), want);
      }
    });

    test('cable counts', () {
      for (var id = 1; id <= 30; id++) {
        final n = diskContent.span(id).cables.length;
        final (lo, hi) = id <= 3
            ? (8, 12)
            : id <= 10
            ? (12, 18)
            : id <= 20
            ? (16, 22)
            : (18, 26);
        expect(n, inInclusiveRange(lo, hi), reason: 'span $id');
      }
      expect(diskContent.span(1).cables.length, 8);
      expect(diskContent.span(30).cables.length, 26);
    });

    test('what is new: wind from 4, cradles from 7, fog and two cradles '
        'from 11', () {
      for (var id = 1; id <= 30; id++) {
        final s = diskContent.span(id);
        expect(s.wind != null, id >= 4, reason: 'wind, span $id');
        final cradles = id < 7 ? 0 : (id <= 10 ? 1 : 2);
        expect(s.cradles.length, cradles, reason: 'cradles, span $id');
        expect(s.fog.isNotEmpty, id >= 11, reason: 'fog, span $id');
      }
      expect(diskContent.span(1).hint, 'first');
      expect(diskContent.span(4).hint, 'wind');
      expect(diskContent.span(5).hint, 'tuck');
      expect(diskContent.span(7).hint, 'cradle');
      expect(diskContent.span(11).hint, 'fog');
      // Gusts come more often in the last section.
      expect(
        diskContent.span(21).wind!.period,
        lessThan(diskContent.span(11).wind!.period),
      );
    });

    test('span 1: close cables, no wind, generous, drums at 25 s', () {
      final s = diskContent.span(1);
      expect(s.wind, isNull);
      expect(s.fallGrace, 60);
      expect(s.drumsAt, 25);
      final gaps = SpanRules.spacings(s.cables);
      expect(gaps.every((g) => g <= 56), isTrue);
    });

    test('spans 11-30 have wider gaps than spans 1-10', () {
      double widest(int from, int to) => [
        for (var id = from; id <= to; id++)
          ...SpanRules.spacings(diskContent.span(id).cables),
      ].reduce((a, b) => a > b ? a : b);
      expect(widest(11, 30), greaterThan(widest(1, 10)));
    });
  });

  test('[C2] every span ends at a tower or the anchorage', () {
    for (var id = 1; id <= 30; id++) {
      final s = diskContent.span(id);
      expect(s.end, id % 10 == 0 ? SpanEnd.anchorage : SpanEnd.tower);
    }
  });
}
