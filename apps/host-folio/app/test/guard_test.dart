import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/guard/guard.dart';

import 'support.dart';

void main() {
  test('served before: guest name and date (HF-4 form)', () async {
    final c = await sampleController();
    final d3 = c.folio.dinners['sample-d3']!;
    final notes = guardForDinner(c.folio, d3, today: c.today);
    final tart = notes[dishKey('Pear and cardamom tart')]!;
    expect(
      tart.map((n) => n.text),
      contains('From your notes: Priya had this on 12 Oct 2026'),
    );
    // Mei and Lucas had it on 14 Nov.
    expect(
      tart.map((n) => n.text),
      containsAll([
        'From your notes: Mei had this on 14 Nov 2026',
        'From your notes: Lucas had this on 14 Nov 2026',
      ]),
    );
  });

  test('planned elsewhere: "also planned for"', () async {
    final c = await sampleController();
    // Mei is at the planned 3 Jan dinner, which serves the fish stew.
    final d1 = c.folio.dinners['sample-d1']!;
    final notes = guardForDish(
      folio: c.folio,
      dinner: d1.copyWith(guestIds: ['sample-g5']),
      dishKey: dishKey('Saffron fish stew'),
      dishName: 'Saffron fish stew',
      today: c.today,
    );
    expect(notes.single.kind, GuardKind.plannedAlso);
    expect(
      notes.single.text,
      'From your notes: also planned for Mei on 3 Jan 2027',
    );
  });

  test('avoids match: case-insensitive, simple plural', () async {
    final c = await sampleController();
    final d3 = c.folio.dinners['sample-d3']!;
    final notes = guardForDinner(c.folio, d3, today: c.today);
    expect(
      notes[dishKey('Mushroom and chestnut tartlets')]!.map((n) => n.text),
      contains('Your note says: Priya avoids mushrooms'),
    );
    expect(avoidsMatches('olives', 'Olive tapenade', ''), isTrue);
    expect(
      avoidsMatches('not fond of coriander', 'Herb salad', 'lots of Coriander'),
      isTrue,
    );
    expect(avoidsMatches('tomatoes', 'Tomato tart', ''), isTrue);
    expect(
      avoidsMatches('prefers tea after dinner', 'Lamb shoulder', ''),
      isFalse,
    );
    expect(singular('dishes'), 'dish');
    expect(singular('glass'), 'glass');
  });

  test(
    're-runs on guest, dish and date edits; keep anyway; never blocks',
    () async {
      final c = await newController();
      final priya = await c.addGuest('Priya N.');
      final dan = await c.addGuest('Daniel O.');
      await c.updateGuest(priya.copyWith(avoids: ['mushrooms']));

      final past = await c.newDinner();
      await c.saveDinner(
        c.folio.dinners[past.id]!.copyWith(date: const Day(2026, 10, 12)),
      );
      await c.setGuests(past.id, [priya.id]);
      await c.addDish(past.id, 3, 'Pear tart');

      final next = await c.newDinner();
      int count() =>
          activeNoteCount(c.folio, c.folio.dinners[next.id]!, today: c.today);

      // Dish first, no guests: no notes. Adding the dish is never blocked.
      await c.addDish(next.id, 3, 'pear  TART');
      expect(c.folio.dinners[next.id]!.dishKeys, ['pear tart']);
      expect(count(), 0);
      // Guest edit re-runs the guard.
      await c.setGuests(next.id, [dan.id, priya.id]);
      expect(count(), 1);
      // Dish edit re-runs the guard (avoids).
      await c.addDish(next.id, 1, 'Wild mushroom risotto');
      expect(count(), 2);
      // Date edit: move the earlier dinner into the future -> "also planned".
      await c.saveDinner(
        c.folio.dinners[past.id]!.copyWith(date: const Day(2027, 2, 14)),
      );
      final notes = guardForDinner(
        c.folio,
        c.folio.dinners[next.id]!,
        today: c.today,
      );
      expect(notes['pear tart']!.single.kind, GuardKind.plannedAlso);
      expect(notes['pear tart']!.single.text, contains('14 Feb 2027'));
      // Keep anyway dismisses per dinner.
      await c.keepAnyway(next.id, notes['pear tart']!.single);
      expect(count(), 1);
      expect(c.folio.dinners[next.id]!.dishKeys, contains('pear tart'));
      // Persisted.
      final reloaded = await c.store.load();
      expect(reloaded.dinners[next.id]!.keptAnyway, hasLength(1));
    },
  );

  test('guard copy avoids health and safety words (HF-4)', () {
    final source = File('lib/app/strings.dart')
        .readAsStringSync()
        .toLowerCase();
    final literals = RegExp(r"'([^']*)'")
        .allMatches(source)
        .map((m) => m.group(1)!)
        .join('\n');
    for (final word in [
      'allergy',
      'allergen',
      'safe',
      'dietary safety',
      'medical',
    ]) {
      expect(literals.contains(word), isFalse, reason: word);
    }
  });
}
