import 'dart:math';

import '../data/models.dart';

/// Seat geometry and the "sat together" / "Mix it up" logic.
///
/// Round tables: seat i sits beside i-1 and i+1 (wrapping). Long tables:
/// seats 0..top-1 run along the top side and top..n-1 along the bottom side,
/// left to right; neighbours sit side by side on the same side or directly
/// across (same column).
class TableGeometry {
  TableGeometry(this.shape, this.seatCount);

  final TableShape shape;
  final int seatCount;

  int get topCount => (seatCount + 1) ~/ 2;

  /// (row, column) of a long-table seat. Row 0 is the top side.
  (int, int) longPosition(int seat) =>
      seat < topCount ? (0, seat) : (1, seat - topCount);

  /// Seats that count as neighbours of [seat].
  List<int> neighbours(int seat) {
    final n = seatCount;
    if (n < 2) return const [];
    if (shape == TableShape.round) {
      if (n == 2) return [1 - seat];
      return {(seat + n - 1) % n, (seat + 1) % n}.toList();
    }
    final result = <int>[];
    final (row, col) = longPosition(seat);
    for (var other = 0; other < n; other++) {
      if (other == seat) continue;
      final (r, c) = longPosition(other);
      final besides = r == row && (c - col).abs() == 1;
      final across = r != row && c == col;
      if (besides || across) result.add(other);
    }
    return result;
  }

  /// Every neighbouring seat pair once, as (lower, higher).
  List<(int, int)> neighbourPairs() {
    final pairs = <(int, int)>[];
    for (var s = 0; s < seatCount; s++) {
      for (final o in neighbours(s)) {
        if (o > s) pairs.add((s, o));
      }
    }
    return pairs;
  }

  bool areNeighbours(int a, int b) => neighbours(a).contains(b);
}

/// Unordered guest pair key.
String pairKey(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

/// Pairs of guests that sat side by side (or across a long table) the last
/// time both attended a dinner before [dinner]. Value: that dinner's date.
Map<String, Day> lastTimeNeighbours(Folio folio, Dinner dinner) {
  final earlier =
      folio.dinners.values
          .where((d) => d.id != dinner.id && d.date.isBefore(dinner.date))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date)); // newest first
  final result = <String, Day>{};
  final decided = <String>{};
  final guests = dinner.guestIds;
  for (var i = 0; i < guests.length; i++) {
    for (var j = i + 1; j < guests.length; j++) {
      final key = pairKey(guests[i], guests[j]);
      for (final d in earlier) {
        if (!d.guestIds.contains(guests[i]) ||
            !d.guestIds.contains(guests[j])) {
          continue;
        }
        // The last dinner both attended decides.
        decided.add(key);
        if (satTogether(d, guests[i], guests[j])) result[key] = d.date;
        break;
      }
    }
  }
  return result;
}

/// Whether [a] and [b] were neighbours at [dinner].
bool satTogether(Dinner dinner, String a, String b) {
  int? seatOf(String g) {
    for (final e in dinner.seats.entries) {
      if (e.value == g) return e.key;
    }
    return null;
  }

  final sa = seatOf(a);
  final sb = seatOf(b);
  if (sa == null || sb == null) return false;
  return TableGeometry(dinner.shape, dinner.seatCount).areNeighbours(sa, sb);
}

/// A hint shown on the Table screen.
class SatTogetherHint {
  const SatTogetherHint(
    this.seatA,
    this.seatB,
    this.guestA,
    this.guestB,
    this.date,
  );

  final int seatA;
  final int seatB;
  final String guestA;
  final String guestB;
  final Day date;
}

/// Current neighbour pairs at [dinner] that also sat together last time.
List<SatTogetherHint> satTogetherHints(Folio folio, Dinner dinner) {
  final last = lastTimeNeighbours(folio, dinner);
  final geo = TableGeometry(dinner.shape, dinner.seatCount);
  final hints = <SatTogetherHint>[];
  for (final (a, b) in geo.neighbourPairs()) {
    final ga = dinner.seats[a];
    final gb = dinner.seats[b];
    if (ga == null || gb == null) continue;
    final date = last[pairKey(ga, gb)];
    if (date != null) hints.add(SatTogetherHint(a, b, ga, gb, date));
  }
  return hints;
}

/// Number of repeat neighbour pairs in a seating.
int repeatCount(
  TableGeometry geo,
  Map<int, String> seats,
  Set<String> repeats,
) {
  var count = 0;
  for (final (a, b) in geo.neighbourPairs()) {
    final ga = seats[a];
    final gb = seats[b];
    if (ga != null && gb != null && repeats.contains(pairKey(ga, gb))) count++;
  }
  return count;
}

/// "Mix it up": seats all of [dinner]'s guests (up to the seat count) so that
/// as few as possible sit next to someone they sat with last time. Exhaustive
/// branch and bound with a node budget, so a zero-repeat seating is found
/// whenever one exists on any table this app allows in practice.
Map<int, String> mixItUp(
  Folio folio,
  Dinner dinner, {
  int seed = 7,
  int nodeBudget = 400000,
}) {
  final geo = TableGeometry(dinner.shape, dinner.seatCount);
  final repeats = lastTimeNeighbours(folio, dinner).keys.toSet();
  final guests = dinner.guestIds.take(dinner.seatCount).toList()
    ..shuffle(Random(seed));
  final n = dinner.seatCount;
  final empties = n - guests.length;

  // Seat order: for long tables go column by column so "across" neighbours
  // are decided early; round tables go around.
  final order = <int>[];
  if (dinner.shape == TableShape.long) {
    for (var c = 0; c < geo.topCount; c++) {
      order.add(c);
      final bottom = geo.topCount + c;
      if (bottom < n) order.add(bottom);
    }
  } else {
    order.addAll(List.generate(n, (i) => i));
  }
  final position = {for (var i = 0; i < order.length; i++) order[i]: i};
  // Neighbours placed before each step.
  final earlierNeighbours = [
    for (final seat in order)
      [
        for (final o in geo.neighbours(seat))
          if (position[o]! < position[seat]!) o,
      ],
  ];

  final current = <int, String?>{};
  final used = List.filled(guests.length, false);
  var best = <int, String>{};
  var bestCost = 1 << 30;
  var nodes = 0;
  var emptiesLeft = empties;

  void search(int step, int cost) {
    if (cost >= bestCost || nodes > nodeBudget) return;
    nodes++;
    if (step == order.length) {
      bestCost = cost;
      best = {
        for (final e in current.entries)
          if (e.value != null) e.key: e.value!,
      };
      return;
    }
    final seat = order[step];
    for (var g = 0; g < guests.length; g++) {
      if (used[g]) continue;
      var add = 0;
      for (final o in earlierNeighbours[step]) {
        final other = current[o];
        if (other != null && repeats.contains(pairKey(other, guests[g]))) add++;
      }
      used[g] = true;
      current[seat] = guests[g];
      search(step + 1, cost + add);
      used[g] = false;
      current.remove(seat);
      if (bestCost == 0) return;
    }
    if (emptiesLeft > 0) {
      emptiesLeft--;
      current[seat] = null;
      search(step + 1, cost);
      current.remove(seat);
      emptiesLeft++;
    }
  }

  search(0, 0);
  return best;
}
