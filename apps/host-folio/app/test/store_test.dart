import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/cards/card_export.dart';
import 'package:host_folio/features/cards/card_layouts.dart';
import 'package:host_folio/features/cards/card_ops.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/guard/guard.dart';

import 'support.dart';

void main() {
  test(
    'sample table: fictional, no alcohol, creates and removes cleanly',
    () async {
      final json = sampleJson();
      final text = json.toString().toLowerCase();
      for (final w in [
        'wine',
        'beer',
        'cocktail',
        'champagne',
        'whisky',
        'gin ',
        'rum ',
        'vodka',
        'prosecco',
      ]) {
        expect(text.contains(w), isFalse, reason: w);
      }
      final c = await sampleController();
      expect(c.folio.guests, hasLength(6));
      expect(c.folio.dinners, hasLength(3));
      expect(c.folio.dishes.length, greaterThanOrEqualTo(14));
      expect(c.folio.hasSample, isTrue);

      // The host's own dinner reusing a sample dish keeps that dish.
      final mine = await c.newDinner();
      await c.addDish(mine.id, 3, 'Pear and cardamom tart');
      await c.removeSample();
      expect(c.folio.hasSample, isTrue, reason: 'reused sample dish stays');
      expect(c.folio.guests, isEmpty);
      expect(c.folio.dinners.keys, [mine.id]);
      final counts = await c.store.rowCounts();
      expect(counts['guests'], 0);
      expect(counts['dinners'], 1);
      expect(counts['dishes'], 1);
    },
  );

  test('delete guest removes rows, guard results and cards', () async {
    final c = await sampleController();
    final d3 = c.folio.dinners['sample-d3']!;
    expect(
      guardForDinner(
        c.folio,
        d3,
        today: c.today,
      ).values.expand((n) => n).map((n) => n.guestId),
      contains('sample-g1'),
    );
    final before = await c.store.rowCounts();
    await c.deleteGuest('sample-g1'); // Priya
    final after = await c.store.rowCounts();
    expect(after['guests'], before['guests']! - 1);
    expect(after['dinner_guests'], before['dinner_guests']! - 2);
    expect(after['seats'], before['seats']! - 2);

    final reloaded = await c.store.load();
    expect(reloaded.guests.containsKey('sample-g1'), isFalse);
    expect(
      reloaded.dinners.values.any((d) => d.guestIds.contains('sample-g1')),
      isFalse,
    );

    final d3now = c.folio.dinners['sample-d3']!;
    final texts = guardForDinner(
      c.folio,
      d3now,
      today: c.today,
    ).values.expand((n) => n).map((n) => n.text);
    expect(texts.any((t) => t.contains('Priya')), isFalse);

    final place = layoutById('place-tent');
    final faces = cardFaces(c, d3now, place);
    expect(faces, hasLength(3));
    final names = faces
        .expand((f) => f.ops)
        .whereType<TextOp>()
        .map((t) => t.text);
    expect(names.contains('Priya N.'), isFalse);
  });

  test('delete all removes every row', () async {
    final c = await sampleController();
    await c.deleteAll();
    final counts = await c.store.rowCounts();
    expect(counts.values.every((v) => v == 0), isTrue, reason: '$counts');
    expect(c.onboarded, isFalse);
    expect((await c.store.load()).guests, isEmpty);
  });

  test('dish book normalises names (case/space), no duplicates', () async {
    final c = await newController();
    final d = await c.newDinner();
    await c.addDish(d.id, 0, 'Roast  Squash soup ');
    await c.addDish(d.id, 1, 'roast squash SOUP');
    expect(c.folio.dishes.keys, ['roast squash soup']);
    expect(c.folio.dishes.values.single.name, 'Roast Squash soup');
    expect(c.suggestDishes('SQUASH').single.key, 'roast squash soup');
    expect(c.folio.dinners[d.id]!.courses[0].dishKeys, ['roast squash soup']);
    expect(dishKey('  A   b '), 'a b');
  });
}
