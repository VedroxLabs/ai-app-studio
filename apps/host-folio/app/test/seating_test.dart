import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/seating/seating.dart';
import 'package:host_folio/features/table/table_screen.dart';

Folio _fixture() {
  final f = Folio();
  for (final g in ['a', 'b', 'c', 'd', 'e', 'f']) {
    f.guests[g] = Guest(id: g, name: g.toUpperCase());
  }
  // Last time: a b c d e f around a round table of 6.
  f.dinners['old'] = const Dinner(
    id: 'old',
    date: Day(2026, 10, 12),
    guestIds: ['a', 'b', 'c', 'd', 'e', 'f'],
    seatCount: 6,
    seats: {0: 'a', 1: 'b', 2: 'c', 3: 'd', 4: 'e', 5: 'f'},
  );
  return f;
}

void main() {
  test('round and long table neighbours', () {
    final round = TableGeometry(TableShape.round, 6);
    expect(round.neighbours(0)..sort(), [1, 5]);
    final long = TableGeometry(TableShape.long, 8); // 4 top, 4 bottom
    expect(long.neighbours(0)..sort(), [1, 4]); // beside and across
    expect(long.neighbours(5)..sort(), [1, 4, 6]);
    expect(long.areNeighbours(0, 5), isFalse); // diagonal
  });

  test('"sat together" hint for last-time neighbours', () {
    final f = _fixture();
    final now = const Dinner(
      id: 'now',
      date: Day(2026, 12, 20),
      guestIds: ['a', 'b', 'c', 'd'],
      seatCount: 4,
      seats: {0: 'a', 1: 'b', 2: 'd', 3: 'c'},
    );
    f.dinners['now'] = now;
    final hints = satTogetherHints(f, now);
    // a-b sat together; b-d did not; d-c did; c-a did not.
    final pairs = hints.map((h) => pairKey(h.guestA, h.guestB)).toSet();
    expect(pairs, {pairKey('a', 'b'), pairKey('c', 'd')});
    expect(hints.first.date, const Day(2026, 10, 12));
  });

  test('across a long table counts; a later dinner overrides', () {
    final f = _fixture();
    f.dinners['mid'] = const Dinner(
      id: 'mid',
      date: Day(2026, 11, 1),
      guestIds: ['a', 'b'],
      shape: TableShape.long,
      seatCount: 4,
      seats: {0: 'a', 2: 'b'}, // directly across (top 0, bottom 0)
    );
    final now = const Dinner(
      id: 'now',
      date: Day(2026, 12, 1),
      guestIds: ['a', 'b'],
      seatCount: 2,
      seats: {0: 'a', 1: 'b'},
    );
    expect(
      lastTimeNeighbours(f, now)[pairKey('a', 'b')],
      const Day(2026, 11, 1),
    );
    f.dinners['mid'] = f.dinners['mid']!.copyWith(
      seats: const {0: 'a', 3: 'b'},
    );
    expect(lastTimeNeighbours(f, now), isEmpty);
  });

  test('Mix it up never adds a repeat when one can be avoided', () {
    for (final shape in TableShape.values) {
      for (var seed = 0; seed < 20; seed++) {
        final f = _fixture();
        final now = Dinner(
          id: 'now',
          date: const Day(2026, 12, 20),
          guestIds: const ['a', 'b', 'c', 'd', 'e', 'f'],
          shape: shape,
          seatCount: 6,
        );
        final seats = mixItUp(f, now, seed: seed);
        expect(seats.values.toSet(), hasLength(6));
        final geo = TableGeometry(shape, 6);
        final repeats = lastTimeNeighbours(f, now).keys.toSet();
        expect(repeatCount(geo, seats, repeats), 0, reason: '$shape $seed');
      }
    }
  });

  test('Mix it up with spare seats seats everyone', () {
    final f = _fixture();
    final now = const Dinner(
      id: 'now',
      date: Day(2026, 12, 20),
      guestIds: ['a', 'b', 'c'],
      seatCount: 8,
      shape: TableShape.long,
    );
    final seats = mixItUp(f, now);
    expect(seats.values.toSet(), {'a', 'b', 'c'});
    expect(
      repeatCount(
        TableGeometry(TableShape.long, 8),
        seats,
        lastTimeNeighbours(f, now).keys.toSet(),
      ),
      0,
    );
  });

  test('drag/drop move swaps and unseats', () {
    var seats = <int, String>{0: 'a', 1: 'b'};
    seats = moveGuest(seats, 'a', 1); // drop a on b's seat: swap
    expect(seats, {1: 'a', 0: 'b'});
    seats = moveGuest(seats, 'c', 0); // new guest on occupied seat: b unseated
    expect(seats, {1: 'a', 0: 'c'});
    seats = moveGuest(seats, 'a', null);
    expect(seats, {0: 'c'});
  });
}
